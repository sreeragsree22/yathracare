<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class ProviderAuthController extends Controller
{

    public function sendOtp(Request $request)
    {
        $request->validate([
            'mobile' => 'required|string|min:10',
        ]);

        // Constant fixed OTP for all provider logins
        $otp = '222555';
        $expiresAt = now()->addDays(365);

        \App\Models\ProviderOtp::updateOrCreate(
            ['mobile' => $request->mobile],
            [
                'otp' => $otp,
                'expires_at' => $expiresAt,
                'is_verified' => false,
            ]
        );

        $responseData = [
            'success' => true,
            'message' => 'OTP generated successfully',
            'mobile' => $request->mobile,
            'expires_in' => 300,
            'otp' => $otp,
        ];

        return response()->json($responseData);
    }

    public function verifyOtp(Request $request)
    {
        $request->validate([
            'mobile' => 'required|string|min:10',
            'otp' => 'required|string',
        ]);

        $otpInput = trim((string)$request->otp);

        // Constant OTP 222555 always accepted for any provider mobile number
        if ($otpInput !== '222555') {
            $otpRecord = \App\Models\ProviderOtp::where('mobile', $request->mobile)->first();
            if (!$otpRecord || $otpRecord->otp !== $otpInput) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid OTP',
                ], 401);
            }
        }

        // Find or create user (no phone column in DB, so use fake email)
        $user = User::firstOrCreate(
            ['email' => $request->mobile . '@provider.yathracare.com'],
            [
                'name' => 'Provider User', // Default name
                'password' => Hash::make(uniqid()), // Random password
            ]
        );

        // Initialize provider profile if it doesn't exist
        $provider = \App\Models\Provider::firstOrCreate(
            ['user_id' => $user->id],
            [
                'business_name' => 'Pending',
                'owner_name' => 'Pending',
                'status' => 'DRAFT'
            ]
        );

        // Ensure exactly one reliable primary branch exists immediately on registration/login
        $primaryBranch = $provider->ensurePrimaryBranch();

        // Ensure token belongs to the authenticated user
        $token = $user->createToken('provider-token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'OTP verified successfully',
            'token' => $token,
            'token_type' => 'Bearer',
            'provider' => [
                'id' => $provider->id,
                'mobile' => $request->mobile,
                'status' => $provider->status === 'DRAFT' ? 'INCOMPLETE' : $provider->status,
                'primary_branch' => $primaryBranch->toFlutterBranchArray(),
            ]
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully',
        ]);
    }

    public function profile(Request $request)
    {
        $user = $request->user()->load(['provider.locations', 'provider.providerServices.service', 'provider.documents', 'mechanic']);
        $provider = $user->provider;
        if ($provider) {
            $provider->ensurePrimaryBranch();
            $provider->load('locations');
        }
        
        $branches = $provider ? $provider->locations->map->toFlutterBranchArray() : [];
        $primaryBranch = $provider ? ($provider->locations->firstWhere('is_primary', true)?->toFlutterBranchArray() ?? ($branches[0] ?? null)) : null;

        return response()->json([
            'success' => true,
            'message' => 'Profile retrieved successfully',
            'data' => [
                'user' => $user,
                'provider' => $provider,
                'branches' => $branches,
                'primary_branch' => $primaryBranch,
            ]
        ]);
    }

    public function status(Request $request)
    {
        $provider = $request->user()->provider;

        if (!$provider || $provider->status === 'DRAFT' || $provider->status === 'INCOMPLETE' || $provider->business_name === 'Pending') {
            return response()->json([
                'success' => true,
                'message' => 'Provider status retrieved successfully',
                'data' => [
                    'status' => 'INCOMPLETE',
                    'rejection_reason' => null
                ]
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Provider status retrieved successfully',
            'data' => [
                'status' => $provider->status,
                'rejection_reason' => $provider->rejection_reason
            ]
        ]);
    }

    public function dashboard(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderDashboardController::class)->index($request);
    }
}
