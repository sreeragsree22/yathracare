<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CheckProviderApproval
{
    /**
     * Handle an incoming request.
     *
     * @param  \Closure(\Illuminate\Http\Request): (\Symfony\Component\HttpFoundation\Response)  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthenticated.'
            ], 401);
        }

        $profile = null;
        if ($request->is('api/driver/*')) {
            $profile = $user->driver;
        } elseif ($request->is('api/mechanic/*')) {
            $profile = $user->mechanic;
        } else {
            $profile = $user->provider;
        }

        if (!$profile) {
            return response()->json([
                'success' => false,
                'message' => 'Profile not found.'
            ], 404);
        }

        if ($profile->status !== 'APPROVED') {
            return response()->json([
                'success' => false,
                'message' => 'Dashboard access denied. Profile status is: ' . $profile->status,
                'status' => $profile->status,
                'rejection_reason' => $profile->rejection_reason ?? null
            ], 403);
        }

        return $next($request);
    }
}
