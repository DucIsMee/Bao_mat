<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class LoginRedirectTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_login_redirects_to_a_working_dashboard(): void
    {
        User::create([
            'username' => 'admin-test',
            'email' => 'admin-test@example.test',
            'password' => Hash::make('temporary-test-password'),
            'role' => 'admin',
        ]);

        $this->post('/login', [
            'username' => 'admin-test',
            'password' => 'temporary-test-password',
        ])->assertRedirect(route('admin.dashboard'));

        $this->get(route('admin.dashboard'))->assertOk();
    }
}
