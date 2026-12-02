<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Mechanic;
use App\Models\ProviderRating;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class MechanicController extends Controller
{
    public function dashboard(Request $request)
    {
        $user = $request->user();
        $mechanic = Mechanic::where('user_id', $user->id)->first();

        $avgRating = 0.0;
        $reviewCount = 0;
        $completedCount = 0;
        $monthlyCompleted = 0;

        if ($mechanic) {
            $ratingQuery = \App\Models\ProviderRating::where('category_id', 'mechanic')
                ->where('branch_id', (string) $mechanic->id);
            $reviewCount = $ratingQuery->count();
            $avgRating = $reviewCount > 0 ? round((float) $ratingQuery->avg('rating'), 1) : 0.0;

            if (Schema::hasTable('user_service_bookings') && Schema::hasColumn('user_service_bookings', 'provider_id')) {
                $completedCount = DB::table('user_service_bookings')
                    ->where('category_slug', 'mechanic')
                    ->where('provider_id', $mechanic->id)
                    ->where('status', 'completed')
                    ->count();

                $monthlyCompleted = DB::table('user_service_bookings')
                    ->where('category_slug', 'mechanic')
                    ->where('provider_id', $mechanic->id)
                    ->where('status', 'completed')
                    ->whereYear('created_at', now()->year)
                    ->whereMonth('created_at', now()->month)
                    ->count();
            } else {
                $spec = is_array($mechanic->specialization_data)
                    ? $mechanic->specialization_data
                    : (json_decode((string) $mechanic->specialization_data, true) ?: []);
                $completedCount = isset($spec['jobs_completed']) ? (int) $spec['jobs_completed'] : 0;
            }
        }

        $targetRating = 4.8;
        $neededReviews = $reviewCount < 6 ? max(0, 6 - $reviewCount) : 0;

        return response()->json([
            'success' => true,
            'data' => [
                'mechanic_name' => $mechanic?->full_name ?? ($user->name ?? ''),
                'is_online' => (bool) ($mechanic?->is_online ?? false),
                'status' => $mechanic?->status ?? 'DRAFT',
                'new_jobs_count' => 0,
                'accepted_jobs_count' => 0,
                'completed_requests_count' => $completedCount,
                'new_service_requests' => [],
                'current_job' => null,
                'rewards_summary' => [
                    'current_rating' => $avgRating,
                    'target_rating' => $targetRating,
                    'needed_reviews' => $neededReviews,
                    'wallet_balance' => 0,
                    'monthly_completed' => $monthlyCompleted,
                    'monthly_target' => 25,
                ]
            ]
        ]);
    }

    public function profile(Request $request)
    {
        $user = $request->user();
        $mechanic = \App\Models\Mechanic::where('user_id', $user->id)->first();

        if (!$mechanic) {
            return response()->json([
                'success' => false,
                'message' => 'Mechanic profile not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $mechanic,
            'custom_brands' => app(\App\Services\CustomBrandService::class)->getUserCustomBrands($user),
        ]);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();
        $mechanic = \App\Models\Mechanic::firstOrNew(['user_id' => $user->id]);

        $request->validate([
            'full_name' => $mechanic->exists ? 'sometimes|required|string|max:255' : 'required|string|max:255',
            'mobile_number' => 'nullable|string|max:20',
            'contact_number' => 'nullable|string|max:20',
            'whatsapp_number' => 'nullable|string|max:20',
            'work_area_name' => 'nullable|string|max:255',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
        ]);

        $scalarFields = [
            'full_name', 'email_address', 'gender', 'address', 'work_area_name',
            'latitude', 'longitude', 'id_type', 'id_number', 'languages',
            'owns_vehicle', 'about_me', 'profile_image_path', 'profile_image'
        ];
        foreach ($scalarFields as $field) {
            if ($request->exists($field) && $request->input($field) !== null) {
                $mechanic->{$field} = $request->input($field);
            }
        }

        if ($request->exists('specialization_data') && is_array($request->input('specialization_data'))) {
            $existingSpec = is_array($mechanic->specialization_data) ? $mechanic->specialization_data : [];
            $mechanic->specialization_data = array_merge(
                $existingSpec,
                array_filter($request->input('specialization_data'), fn($v) => $v !== null)
            );
        }

        // Support mobile_number fallback to contact_number or vice versa ONLY when at least one is supplied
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

        // Preserve existing approval status; only set DRAFT for brand-new records
        if (!$mechanic->exists && empty($mechanic->status)) {
            $mechanic->status = 'DRAFT';
        }

        $mechanic->save();

        return response()->json([
            'success' => true,
            'message' => 'Mechanic profile updated successfully',
            'data' => $mechanic->fresh()
        ]);
    }

    /**
     * Dedicated Endpoint for Mechanic Step 2: Specialization, Working Hours & Capacity
     */
    public function updateSpecialization(Request $request)
    {
        $request->validate([
            'primary_specializations' => 'nullable|array',
            'vehicle_categories' => 'nullable|array',
            'vehicle_types' => 'nullable|array',
            'years_of_experience' => 'nullable|string',
            'availability' => 'nullable|string',
            'jobs_completed' => 'nullable|integer',
            'brands_experienced' => 'nullable|array',
            'brands_experienced.*' => 'string|max:80',
            'custom_brands' => 'nullable|array',
            'custom_brands.*.name' => 'required_with:custom_brands|string|max:80',
            'custom_brands.*.vehicle_category' => 'nullable|string|max:100',
            'vehicle_category' => 'nullable|string|max:100',
            'service_types' => 'nullable|array',
            'working_days' => 'nullable|array',
            'start_time' => 'nullable|string',
            'end_time' => 'nullable|string',
            'working_distance' => 'nullable|string',
            'certifications' => 'nullable|array',
        ]);

        $user = $request->user();
        $mechanic = \App\Models\Mechanic::firstOrCreate(['user_id' => $user->id]);

        $specializationData = $request->only([
            'primary_specializations', 'vehicle_categories', 'vehicle_types',
            'years_of_experience', 'availability', 'jobs_completed',
            'brands_experienced', 'service_types', 'working_days',
            'start_time', 'end_time', 'working_distance', 'certifications'
        ]);

        // Merge with existing specialization data if present
        $existing = $mechanic->specialization_data ?? [];
        $merged = array_merge($existing, array_filter($specializationData, function ($v) {
            return $v !== null;
        }));

        $customBrandService = app(\App\Services\CustomBrandService::class);
        if ($request->has('brands_experienced') || $request->has('custom_brands')) {
            $fallbackCat = $request->input('vehicle_category')
                ?? ($merged['vehicle_categories'][0] ?? ($merged['vehicle_types'][0] ?? null));
            $syncedBrands = $customBrandService->syncBrandsFromProviderSave(
                $user,
                $request->has('brands_experienced') ? (array) $request->input('brands_experienced', []) : [],
                $request->has('custom_brands') ? (array) $request->input('custom_brands') : null,
                $fallbackCat
            );
            if ($request->has('brands_experienced')) {
                $merged['brands_experienced'] = $syncedBrands;
            }
        }

        $mechanic->update([
            'specialization_data' => $merged
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Mechanic specialization updated successfully',
            'data' => [
                'mechanic_id' => $mechanic->id,
                'specialization_data' => $mechanic->specialization_data,
                'custom_brands' => $customBrandService->getUserCustomBrands($user),
            ]
        ]);
    }

    public function updateStatus(Request $request)
    {
        $status = $request->input('is_online', true);

        $user = $request->user();
        $mechanic = $user->mechanic;

        if ($mechanic) {
            $mechanic->update(['is_online' => $status]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status updated successfully',
            'data' => [
                'is_online' => $mechanic ? $mechanic->is_online : $status
            ]
        ]);
    }
}
