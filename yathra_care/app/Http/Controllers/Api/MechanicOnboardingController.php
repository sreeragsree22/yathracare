<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Mechanic;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MechanicOnboardingController extends Controller
{
    public function submitDetails(Request $request)
    {
        $request->validate([
            'full_name' => 'required|string|max:255',
            'mobile_number' => 'nullable|string|max:255',
            'contact_number' => 'nullable|string|max:255',
            'whatsapp_number' => 'nullable|string|max:255',
            'email_address' => 'nullable|email|max:255',
            'gender' => 'nullable|string',
            'address' => 'nullable|string',
            'work_area_name' => 'nullable|string',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'id_type' => 'nullable|string',
            'id_number' => 'nullable|string',
            'languages' => 'nullable|array',
            'owns_vehicle' => 'boolean',
            'about_me' => 'nullable|string|max:500',
            'specialization_data' => 'nullable|array',
        ]);

        $user = $request->user();

        try {
            $mechanic = Mechanic::firstOrNew(['user_id' => $user->id]);

            $scalarFields = [
                'full_name', 'email_address', 'gender', 'address', 'work_area_name',
                'latitude', 'longitude', 'id_type', 'id_number', 'languages',
                'owns_vehicle', 'about_me'
            ];
            foreach ($scalarFields as $field) {
                if ($request->exists($field) && $request->input($field) !== null) {
                    $mechanic->{$field} = $request->input($field);
                }
            }

            if ($request->filled('contact_number') || $request->filled('mobile_number')) {
                $contactNumber = $request->input('contact_number') ?? $request->input('mobile_number');
                $mobileNumber = $request->input('mobile_number') ?? $request->input('contact_number');
                $mechanic->contact_number = $contactNumber;
                $mechanic->mobile_number = $mobileNumber;
            }
            if ($request->filled('whatsapp_number')) {
                $mechanic->whatsapp_number = $request->input('whatsapp_number');
            } elseif (empty($mechanic->whatsapp_number) && !empty($mechanic->contact_number)) {
                $mechanic->whatsapp_number = $mechanic->contact_number;
            }

            if ($request->exists('specialization_data') && is_array($request->input('specialization_data'))) {
                $existingSpec = is_array($mechanic->specialization_data) ? $mechanic->specialization_data : [];
                $mechanic->specialization_data = array_merge(
                    $existingSpec,
                    array_filter($request->input('specialization_data'), fn($v) => $v !== null)
                );
            }

            // Preserve APPROVED status if already approved; otherwise set UNDER_REVIEW
            if ($mechanic->status !== 'APPROVED') {
                $mechanic->status = 'UNDER_REVIEW';
            }

            $mechanic->save();

            return response()->json([
                'success' => true,
                'message' => 'Mechanic onboarding details submitted successfully.',
                'data' => $mechanic->fresh(),
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to submit mechanic details.',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
