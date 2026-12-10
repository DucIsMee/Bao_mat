# Báo cáo tăng cường bảo mật Website PHP

## 1. Mục tiêu
Báo cáo mô tả các cải tiến bảo mật đã triển khai cho hệ thống đặt bàn nhà hàng Golden Spoons và hướng dẫn kiểm chứng.

## 2. Các lỗ hổng đã xử lý

### 2.1. Thiếu xác thực trạng thái thanh toán
- Trước đây hệ thống có API cho phép người dùng đăng nhập tự gọi và đổi trạng thái booking thành `paid`.
- Đường dẫn `/booking/confirm-payment/{id}` đã bị loại bỏ cùng hàm xử lý phía server.
- Trạng thái thanh toán chỉ được cập nhật khi webhook SePay xác thực thành công.

### 2.2. Xác thực webhook chưa an toàn
- Webhook kiểm tra secret bằng `hash_equals` để tránh so sánh chuỗi theo timing attack.
- Thêm giới hạn 60 webhook mỗi phút.
- Tiếp tục kiểm tra loại chuyển khoản `in`, mã booking, số tiền và giao dịch trùng.
- Migration bổ sung ràng buộc unique cho `reference_number` để tránh ghi trùng giao dịch.

### 2.3. Đăng nhập và OTP dễ bị tấn công brute-force
- Login giới hạn 5 lần/phút theo route throttle.
- Gửi OTP giới hạn 3 lần/phút.
- Xác thực OTP giới hạn 10 lần/phút.
- OTP được tạo bằng `random_int` và lưu bằng chuỗi băm thay vì lưu mã plaintext.
- OTP có thời hạn 5 phút.

### 2.4. Chính sách mật khẩu chưa đủ mạnh
- Đăng ký và đổi mật khẩu yêu cầu ít nhất 10 ký tự.
- Mật khẩu phải có chữ hoa, chữ thường, số và ký tự đặc biệt.
- Tên đăng nhập giới hạn ký tự an toàn.

### 2.5. Thông tin rò rỉ qua chức năng quên mật khẩu
- Khi email không tồn tại, hệ thống trả thông báo chung thay vì xác nhận tài khoản.
- Mật khẩu tạm gồm chữ, số và ký tự đặc biệt.

## 3. Security headers
Middleware mới thiết lập:
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: strict-origin-when-cross-origin`
- `Permissions-Policy`
- `Content-Security-Policy`
- `Strict-Transport-Security` khi truy cập HTTPS

## 4. Cấu hình bảo mật môi trường
File `.env.example` bổ sung cấu hình session:
- `SESSION_HTTP_ONLY=true`
- `SESSION_SAME_SITE=lax`
- `SESSION_SECURE_COOKIE=false` cho môi trường HTTP local; đặt `true` khi triển khai HTTPS.

Tuyệt đối không commit file `.env` và phải dùng secret SePay ngẫu nhiên, đủ mạnh.

## 5. Các biện pháp bảo vệ bổ sung đã triển khai
- **Chống CSRF:** các biểu mẫu gửi yêu cầu thay đổi dữ liệu có token `@csrf` của Laravel; biểu mẫu đăng ký AJAX cũng gửi CSRF token.
- **Kiểm tra dữ liệu đầu vào:** các luồng đăng ký, cập nhật hồ sơ, đặt bàn, tìm kiếm và quản trị dùng validation phía server; một số giá trị nhạy cảm như trạng thái booking và phương thức thanh toán được giới hạn bằng danh sách cho phép.
- **Phân quyền và bảo vệ booking:** nhóm route quản trị/khách hàng yêu cầu đăng nhập và middleware kiểm tra vai trò. Các thao tác xem, hủy và kiểm tra trạng thái booking chỉ truy vấn booking thuộc người dùng hiện tại; trang xác nhận cũng từ chối truy cập nếu booking không thuộc người dùng đó.
- **Bảo vệ vòng đời session:** session được tạo lại sau khi đăng nhập; khi đăng xuất, session bị vô hiệu hóa và CSRF token được tạo lại.

## 6. Kiểm thử
Kiểm tra bằng:

```powershell
cd "c:\Users\darkj\OneDrive\Documents\Project\Website_PHP\website"
php artisan test
php artisan migrate
```

Test smoke response kiểm tra:
- Trang chủ trả HTTP 200.
- Response có `X-Content-Type-Options`.
- Response có `X-Frame-Options`.

## 7. Danh sách kiểm tra OWASP có liên quan
- A01 Broken Access Control: middleware phân quyền admin/customer; loại API tự xác nhận thanh toán.
- A02 Cryptographic Failures: OTP và mật khẩu được băm; secret nằm trong môi trường.
- A04 Insecure Design: thanh toán chỉ được xác nhận qua luồng webhook tin cậy.
- A07 Authentication Failures: throttle, OTP hết hạn, chính sách mật khẩu mạnh.
- A09 Security Logging and Monitoring: webhook ghi log lỗi; có thể mở rộng logging đăng nhập và đổi mật khẩu.

## 8. Hạn chế còn cần triển khai
- Bật HTTPS và cấu hình `SESSION_SECURE_COOKIE=true` trên production.
- Thêm MFA cho tài khoản admin.
- Thêm dashboard audit log cho đăng nhập, đổi quyền và thay đổi booking.
- Chuyển OTP và session sang Redis trong môi trường nhiều máy chủ.
- Thêm chữ ký HMAC riêng nếu SePay hỗ trợ; khi đó xác thực phải so sánh HMAC của raw body thay vì chỉ header secret.
