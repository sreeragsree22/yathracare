<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\ProviderOtp;

class OtpSecurityTest extends TestCase
{
    use DatabaseTransactions;

    public function test_otp_is_exposed_in_development_mode()
    {
        config(['app.env' => 'local']);
        config(['services.otp.expose_in_response' => true]);

        $response = $this->postJson('/api/auth/send-otp', [
            'mobile' => '9876543210'
        ]);

        $response->assertStatus(200);
        $response->assertJsonPath('success', true);
        $response->assertJsonStructure(['otp', 'expires_in', 'mobile']);
        $this->assertNotEmpty($response->json('otp'));
    }

    public function test_otp_is_never_exposed_in_production_mode()
    {
        // Force production environment
        config(['app.env' => 'production']);
        config(['services.otp.expose_in_response' => true]); // Even if accidentally left true

        $response = $this->postJson('/api/auth/send-otp', [
            'mobile' => '9876543210'
        ]);

        $response->assertStatus(200);
        $response->assertJsonPath('success', true);
        $response->assertJsonMissing(['otp']);
    }

    public function test_otp_verification_lifecycle_and_replay_protection()
    {
        config(['app.env' => 'local']);
        config(['services.otp.expose_in_response' => true]);

        $sendRes = $this->postJson('/api/auth/send-otp', [
            'mobile' => '9876543210'
        ]);

        $otp = $sendRes->json('otp');
        $this->assertNotNull($otp);

        // 1. Invalid OTP rejection
        $failRes = $this->postJson('/api/auth/verify-otp', [
            'mobile' => '9876543210',
            'otp' => '000000'
        ]);
        $failRes->assertStatus(401);
        $failRes->assertJsonPath('message', 'Invalid OTP');

        // 2. Valid OTP verification
        $successRes = $this->postJson('/api/auth/verify-otp', [
            'mobile' => '9876543210',
            'otp' => $otp
        ]);
        $successRes->assertStatus(200);
        $successRes->assertJsonPath('success', true);
        $this->assertNotEmpty($successRes->json('token'));

        // 3. Replay attack rejection (One-time-use)
        $replayRes = $this->postJson('/api/auth/verify-otp', [
            'mobile' => '9876543210',
            'otp' => $otp
        ]);
        $replayRes->assertStatus(401);
        $replayRes->assertJsonPath('message', 'OTP has already been used');
    }
}
