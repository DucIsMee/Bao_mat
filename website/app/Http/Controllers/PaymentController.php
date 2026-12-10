<?php

namespace App\Http\Controllers;
use App\Models\Booking;
use App\Models\Transaction;
use App\Jobs\SendPaymentSuccessEmailJob;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class PaymentController extends Controller
{

    public function generateVietQr($booking)
    {
        $bankCode = config('payment.bank_code');
        $accountNo = config('payment.account_no');
        $accountName = config('payment.account_name');

        $amount = $booking->total_price;
        $content = "BOOKING-" . str_pad($booking->id, 6, '0', STR_PAD_LEFT);

        // VietQR API
        return "https://img.vietqr.io/image/{$bankCode}-{$accountNo}-compact.png"
            . "?amount={$amount}"
            . "&addInfo={$content}"
            . "&accountName=" . urlencode($accountName);
    }

    public function handle(Request $request)//done
    {

        try {
            $authorization = trim((string) $request->header('Authorization'));
            $secret = trim((string) config('payment.secret'));
            $expected = 'Apikey ' . $secret;

            if ($secret === '' || !hash_equals($expected, $authorization)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $validator = validator($request->all(), [
                'transferType' => 'required|string|in:in',
                'transferAmount' => 'required|numeric|min:1|max:9999999999999.99',
                'referenceCode' => 'required|string|max:255',
                'gateway' => 'required|string|max:255',
                'transactionDate' => 'nullable|date',
                'accountNumber' => 'nullable|string|max:255',
                'subAccount' => 'nullable|string|max:255',
                'accumulated' => 'nullable|numeric|min:0|max:9999999999999.99',
                'code' => 'nullable|string|max:255',
                'content' => 'nullable|string|max:10000',
                'description' => 'nullable|string|max:10000',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid webhook payload',
                    'errors' => $validator->errors(),
                ], 422);
            }

            $validated = $validator->validated();
            $content = trim($validated['content'] ?? $validated['description'] ?? '');

            preg_match(
                '/BOOKING[-_ ]?0*(\d+)/i',
                $content,
                $matches
            );

            if (empty($matches)) {

                return response()->json([
                    'success' => false,
                    'message' => 'Invalid booking code'
                ], 400);
            }

            $bookingId = (int) $matches[1];

            $booking = Booking::find($bookingId);

            if (!$booking) {

                return response()->json([

                    'success' => false,

                    'message' => 'Booking not found'

                ], 404);
            }

            if ($validated['transferAmount'] < $booking->total_price) {
                return response()->json([
                    'success' => false,
                    'message' => 'Amount mismatch'
                ], 400);
            }

            $exists = Transaction::where('reference_number', $validated['referenceCode'])->exists();

            if ($exists) {

                return response()->json([

                    'success' => true,

                    'message' => 'Duplicate transaction'

                ]);
            }

            Transaction::create([

                'booking_id' => $booking->id,

                'gateway' => $validated['gateway'],

                'transaction_date' => $validated['transactionDate'] ?? null,

                'account_number' => $validated['accountNumber'] ?? null,

                'sub_account' => $validated['subAccount'] ?? null,

                'amount_in' => $validated['transferAmount'],

                'amount_out' => 0,

                'accumulated' => $validated['accumulated'] ?? 0,

                'code' => $validated['code'] ?? null,

                'transaction_content' => $content,

                'reference_number' => $validated['referenceCode'],

                'body' => $validated['description'] ?? null,

                'raw_data' => $validated
            ]);

            if (
                $booking->payment_status
                === 'paid'
            ) {

                return response()->json([

                    'success' => true,

                    'message' => 'Already paid'
                ]);
            }

            $booking->update([

                'payment_status' => 'paid',

                'payment_method' => 'bank_transfer',

                'status' => 'confirmed',

                'paid_at' => now(),

                'confirmed_at' => now()
            ]);

            SendPaymentSuccessEmailJob::dispatch(
                $booking
            );

            return response()->json([

                'success' => true,

                'message' => 'Payment success'
            ]);

        } catch (\Exception $e) {
            Log::error('SePay webhook error', [
                'message' => $e->getMessage(),
            ]);

            return response()->json([

                'success' => false,

                'message' => 'Webhook error'

            ], 500);
        }
    }

}
