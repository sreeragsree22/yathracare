<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Driver;
use App\Models\ProviderRating;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class DriverController extends Controller
{
    public function dashboard(Request $request)
    {
        $user = $request->user();
        $driver = Driver::where('user_id', $user->id)->first();

        $avgRating = 0.0;
        $completedTrips = 0;
        if ($driver) {
            $ratingQuery = \App\Models\ProviderRating::where('category_id', 'driver')
                ->where('branch_id', (string) $driver->id);
            $avgRating = round((float) ($ratingQuery->avg('rating') ?? 0), 1);

            if (Schema::hasTable('user_service_bookings') && Schema::hasColumn('user_service_bookings', 'provider_id')) {
                $completedTrips = DB::table('user_service_bookings')
                    ->where('category_slug', 'driver')
                    ->where('provider_id', $driver->id)
                    ->where('status', 'completed')
                    ->count();
            }
        }

        return response()->json([
            'success' => true,
            'data' => [
                'driver_name' => $driver?->full_name ?? ($user->name ?? ''),
                'is_online' => (bool) ($driver?->is_online ?? false),
                'status' => $driver?->status ?? 'DRAFT',
                'total_earnings' => 0.0,
                'active_hours' => 0,
                'completed_trips' => $completedTrips,
                'rating' => $avgRating,
                'recent_trips' => [],
            ]
        ]);
    }

    public function profile(Request $request)
    {
        $user = $request->user();
        $driver = \App\Models\Driver::where('user_id', $user->id)->first();

        if (!$driver) {
            return response()->json([
                'success' => false,
                'message' => 'Driver profile not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $driver,
            'custom_brands' => app(\App\Services\CustomBrandService::class)->getUserCustomBrands($user),
        ]);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();
        $driver = \App\Models\Driver::firstOrNew(['user_id' => $user->id]);

        $request->validate([
            'full_name' => $driver->exists ? 'sometimes|required|string|max:255' : 'required|string|max:255',
            'mobile_number' => 'nullable|string|max:20',
            'contact_number' => 'nullable|string|max:20',
            'whatsapp_number' => 'nullable|string|max:20',
            'age' => 'nullable|string|max:10',
            'work_area_name' => 'nullable|string|max:255',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'brands_experienced' => 'nullable|array',
            'brands_experienced.*' => 'string|max:80',
            'custom_brands' => 'nullable|array',
            'custom_brands.*.name' => 'required_with:custom_brands|string|max:80',
            'custom_brands.*.vehicle_category' => 'nullable|string|max:100',
            'vehicle_category' => 'nullable|string|max:100',
        ]);

        $scalarFields = [
            'full_name', 'email_address', 'age', 'gender', 'address', 'work_area_name',
            'latitude', 'longitude', 'id_number', 'years_of_experience', 'availability',
            'languages', 'services_offered', 'vehicle_categories',
            'safe_and_trusted', 'on_time_service', 'clean_and_hygiene', 'about_me',
            'profile_image_path'
        ];
        foreach ($scalarFields as $field) {
            if ($request->exists($field) && $request->input($field) !== null) {
                $driver->{$field} = $request->input($field);
            }
        }

        $customBrandService = app(\App\Services\CustomBrandService::class);
        if ($request->has('brands_experienced') || $request->has('custom_brands')) {
            $fallbackCat = $request->input('vehicle_category')
                ?? ($driver->vehicle_categories[0] ?? ($request->input('vehicle_categories.0') ?? null));
            $syncedBrands = $customBrandService->syncBrandsFromProviderSave(
                $user,
                $request->has('brands_experienced') ? (array) $request->input('brands_experienced', []) : [],
                $request->has('custom_brands') ? (array) $request->input('custom_brands') : null,
                $fallbackCat
            );
            if ($request->has('brands_experienced')) {
                $driver->brands_experienced = $syncedBrands;
            }
        }

        // Support mobile_number fallback to contact_number or vice versa ONLY when supplied
        if ($request->filled('contact_number') || $request->filled('mobile_number')) {
            $contactNumber = $request->input('contact_number') ?? $request->input('mobile_number');
            $mobileNumber = $request->input('mobile_number') ?? $request->input('contact_number');
            $driver->contact_number = $contactNumber;
            $driver->mobile_number = $mobileNumber;
        }
        if ($request->filled('whatsapp_number')) {
            $driver->whatsapp_number = $request->input('whatsapp_number');
        } elseif (empty($driver->whatsapp_number) && !empty($driver->contact_number)) {
            $driver->whatsapp_number = $driver->contact_number;
        }

        if (!$driver->exists && empty($driver->status)) {
            $driver->status = 'DRAFT';
        }

        $driver->save();

        return response()->json([
            'success' => true,
            'message' => 'Driver profile updated successfully',
            'data' => $driver->fresh(),
            'custom_brands' => $customBrandService->getUserCustomBrands($user),
        ]);
    }

    public function updateStatus(Request $request)
    {
        $status = $request->input('is_online', true);
        
        $user = $request->user();
        $driver = $user->driver ?? \App\Models\Driver::where('user_id', $user->id)->first();
        
        if ($driver) {
            $driver->update(['is_online' => $status]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status updated successfully',
            'data' => [
                'is_online' => $driver ? $driver->is_online : $status
            ]
        ]);
    }
}
