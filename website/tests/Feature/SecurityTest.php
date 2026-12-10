<?php

namespace Tests\Feature;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

class SecurityTest extends TestCase
{
    public function test_webhook_rejects_unauthenticated_requests_before_validating_payload(): void
    {
        config(['payment.secret' => 'test-secret']);

        $this->postJson('/webhook/sepay', [])
            ->assertStatus(401)
            ->assertJsonPath('message', 'Unauthorized');
    }

    public function test_both_webhook_routes_are_rate_limited(): void
    {
        foreach (['/webhook/sepay', '/api/sepay/webhook'] as $path) {
            $route = Route::getRoutes()->match(Request::create($path, 'POST'));

            $this->assertContains('throttle:60,1', $route->middleware());
        }
    }
}
