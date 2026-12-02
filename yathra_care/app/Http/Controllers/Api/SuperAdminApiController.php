<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderBusinessAssignment;
use App\Models\ProviderRating;
use App\Models\Driver;
use App\Models\Mechanic;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SuperAdminApiController extends Controller
{
    public const SUPPORTED_BUSINESS_TYPES = [
        'workshop' => 'Workshop',
        'fuel' => 'Fuel',
        'taxi_service' => 'Taxi Service',
        'doorstep_service' => 'Doorstep Service',
        'towing' => 'Towing',
        'service_station' => 'Service Station',
        'ev_charging' => 'EV Charging',
        'vehicle_detailing' => 'Vehicle Detailing',
        'pollution_check' => 'Pollution Check',
        'market_place' => 'Market Place',
        'vehicle_scrap' => 'Vehicle Scrap',
        'ambulance' => 'Ambulance',
        'rental' => 'Rental',
        'tyre_repair' => 'Tyre Repair',
        'vehicle_care' => 'Vehicle Care',
        'parking' => 'Parking',
        'accessories' => 'Accessories',
        'driver' => 'Driver',
        'mechanic' => 'Mechanic',
    ];

    /**
     * List all providers with search, filter, and pagination.
     */
    public function index(Request $request)
    {
        $query = Provider::with(['user', 'businessAssignments', 'ratings'])
            ->orderBy('created_at', 'desc');

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('business_name', 'like', "%{$search}%")
                  ->orWhere('owner_name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('id', $search);
            });
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('business_type')) {
            $businessType = $request->business_type;
            $normalizedType = str_replace('-', '_', $businessType);
            $query->where(function ($q) use ($normalizedType, $businessType) {
                $q->whereHas('businessAssignments', function ($aq) use ($normalizedType, $businessType) {
                    $aq->where('business_type_slug', $normalizedType)
                       ->orWhere('business_type_slug', $businessType);
                })->orWhereJsonContains('business_types', $normalizedType)
                  ->orWhereJsonContains('business_types', $businessType);
            });
        }

        $perPage = $request->input('per_page', 15);
        $providers = $query->paginate($perPage);

        return response()->json([
            'success' => true,
            'data' => $providers
        ]);
    }

    public function pendingProviders(Request $request)
    {
        $request->merge(['status' => 'UNDER_REVIEW']);
        return $this->index($request);
    }

    public function providerDetails($id)
    {
        $provider = Provider::with([
            'user',
            'locations',
            'providerServices.service.category',
            'documents',
            'businessAssignments',
            'ratings' => function ($q) {
                $q->orderBy('created_at', 'desc');
            }
        ])->findOrFail($id);

        $driverProfile = $provider->user ? Driver::where('user_id', $provider->user->id)->first() : null;
        $mechanicProfile = $provider->user ? Mechanic::where('user_id', $provider->user->id)->first() : null;

        return response()->json([
            'success' => true,
            'data' => [
                'provider' => $provider,
                'driver_profile' => $driverProfile,
                'mechanic_profile' => $mechanicProfile,
                'average_rating' => $provider->average_rating,
                'total_reviews' => $provider->total_reviews,
                'assigned_business_types' => $provider->businessAssignments->pluck('business_type_slug'),
            ]
        ]);
    }

    public function updateProviderStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:APPROVED,REJECTED,UNDER_REVIEW,SUSPENDED',
            'rejection_reason' => 'nullable|string|max:1000'
        ]);

        $provider = Provider::findOrFail($id);
        $provider->status = $request->status;
        $provider->rejection_reason = $request->status === 'REJECTED' ? $request->rejection_reason : null;
        $provider->save();

        if ($provider->user) {
            Driver::where('user_id', $provider->user->id)->update([
                'status' => $request->status,
                'rejection_reason' => $provider->rejection_reason,
            ]);
            Mechanic::where('user_id', $provider->user->id)->update([
                'status' => $request->status,
                'rejection_reason' => $provider->rejection_reason,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Provider status updated successfully.',
            'data' => $provider
        ]);
    }

    /**
     * Assign business types to a provider via API.
     */
    public function assignBusinessTypes(Request $request, $id)
    {
        $request->validate([
            'business_types' => 'required|array',
            'business_types.*' => 'string'
        ]);

        $provider = Provider::findOrFail($id);
        $validKeys = array_keys(self::SUPPORTED_BUSINESS_TYPES);

        $cleanedTypes = [];
        foreach ($request->business_types as $type) {
            $normalized = str_replace('-', '_', $type);
            if (in_array($normalized, $validKeys)) {
                $cleanedTypes[] = $normalized;
            }
        }
        $cleanedTypes = array_unique($cleanedTypes);

        DB::transaction(function () use ($provider, $cleanedTypes, $request) {
            $provider->businessAssignments()->whereNotIn('business_type_slug', $cleanedTypes)->delete();

            $currentSlugs = $provider->businessAssignments()->pluck('business_type_slug')->toArray();
            $adminIdentifier = $request->user() ? $request->user()->email ?? (string)$request->user()->id : 'SuperAdmin';

            foreach ($cleanedTypes as $slug) {
                if (!in_array($slug, $currentSlugs)) {
                    ProviderBusinessAssignment::create([
                        'provider_id' => $provider->id,
                        'business_type_slug' => $slug,
                        'assigned_by' => $adminIdentifier,
                    ]);
                }
            }

            $provider->business_types = $cleanedTypes;
            $provider->save();
        });

        return response()->json([
            'success' => true,
            'message' => 'Business types assigned successfully.',
            'data' => [
                'provider_id' => $provider->id,
                'assigned_business_types' => $provider->fresh()->businessAssignments->pluck('business_type_slug'),
            ]
        ]);
    }

    /**
     * Return live Dashboard metrics for Super Admin API.
     */
    public function dashboardMetrics(Request $request)
    {
        $totalProviders = Provider::count();
        $pendingApprovals = Provider::where('status', 'UNDER_REVIEW')->count();
        $approvedProviders = Provider::where('status', 'APPROVED')->count();
        $rejectedProviders = Provider::where('status', 'REJECTED')->count();
        $suspendedProviders = Provider::where('status', 'SUSPENDED')->count();
        $draftProviders = Provider::where('status', 'DRAFT')->count();

        $totalDrivers = Driver::count();
        $totalMechanics = Mechanic::count();

        $averageCustomerRating = ProviderRating::avg('rating');
        $averageCustomerRating = $averageCustomerRating ? round($averageCustomerRating, 1) : null;
        $totalReviews = ProviderRating::count();

        $assignedStats = ProviderBusinessAssignment::select('business_type_slug', DB::raw('count(*) as count'))
            ->groupBy('business_type_slug')
            ->pluck('count', 'business_type_slug')
            ->toArray();

        $providersByBusinessType = [];
        foreach (self::SUPPORTED_BUSINESS_TYPES as $slug => $title) {
            $count = $assignedStats[$slug] ?? 0;
            $jsonCount = Provider::whereJsonContains('business_types', $slug)
                ->orWhereJsonContains('business_types', str_replace('_', '-', $slug))
                ->count();
            $providersByBusinessType[$slug] = [
                'title' => $title,
                'count' => max($count, $jsonCount)
            ];
        }

        $recentProviders = Provider::with('user')
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get();

        $recentReviews = ProviderRating::with('provider')
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get();

        return response()->json([
            'success' => true,
            'data' => [
                'total_providers' => $totalProviders,
                'pending_approvals' => $pendingApprovals,
                'approved_providers' => $approvedProviders,
                'rejected_providers' => $rejectedProviders,
                'suspended_providers' => $suspendedProviders,
                'draft_providers' => $draftProviders,
                'total_drivers' => $totalDrivers,
                'total_mechanics' => $totalMechanics,
                'average_customer_rating' => $averageCustomerRating,
                'total_reviews' => $totalReviews,
                'providers_by_business_type' => $providersByBusinessType,
                'recent_providers' => $recentProviders,
                'recent_reviews' => $recentReviews,
            ]
        ]);
    }

    /**
     * Verify or reject a provider document.
     */
    public function verifyDocument(Request $request, $documentId)
    {
        $request->validate([
            'status' => 'required|in:APPROVED,REJECTED,PENDING',
            'rejection_reason' => 'nullable|string|max:1000'
        ]);

        $document = \App\Models\ProviderDocument::findOrFail($documentId);
        $document->status = $request->status;
        $document->rejection_reason = $request->status === 'REJECTED' ? $request->rejection_reason : null;
        $document->reviewed_by = $request->user() ? ($request->user()->email ?? (string) $request->user()->id) : 'SuperAdmin';
        $document->verified_at = $request->status === 'APPROVED' ? now() : null;
        $document->save();

        // If this document is tied to a branch, check if branch document verification should be updated
        if ($document->branch_id) {
            $branch = \App\Models\ProviderLocation::where('provider_id', $document->provider_id)
                ->where(function ($q) use ($document) {
                    $q->where('branch_id', $document->branch_id)->orWhere('id', $document->branch_id);
                })
                ->first();
            if ($branch && $request->status === 'APPROVED') {
                $branch->update(['is_document_verified' => true]);
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Document verification status updated successfully.',
            'data' => $document
        ]);
    }

    /**
     * Create/register a new provider and assign business verticals via API.
     */
    public function storeProvider(Request $request)
    {
        $request->validate([
            'mobile' => ['required', 'regex:/^[0-9]{10}$/'],
            'owner_name' => 'nullable|string|max:255',
            'business_name' => 'nullable|string|max:255',
            'email' => 'nullable|email|max:255',
            'business_types' => 'nullable|array',
            'business_types.*' => 'string',
            'status' => 'nullable|in:DRAFT,UNDER_REVIEW,APPROVED,SUSPENDED',
            'address' => 'nullable|string|max:500',
        ]);

        $mobile = $request->mobile;
        $providerUserEmail = $mobile . '@provider.yathracare.com';

        $provider = \Illuminate\Support\Facades\DB::transaction(function () use ($request, $mobile, $providerUserEmail) {
            $user = User::firstOrCreate(
                ['email' => $providerUserEmail],
                [
                    'name' => $request->owner_name ?: ('Provider ' . $mobile),
                    'password' => \Illuminate\Support\Facades\Hash::make(uniqid('prov_pwd_', true)),
                    'is_superadmin' => 0,
                ]
            );

            if ($request->filled('owner_name') && $user->name === 'Provider User') {
                $user->name = $request->owner_name;
                $user->save();
            }

            $provider = Provider::firstOrNew(['user_id' => $user->id]);
            $isNew = !$provider->exists;

            if ($isNew || $request->filled('business_name')) {
                $provider->business_name = $request->business_name ?: ($provider->business_name ?: ('Business ' . $mobile));
            }
            if ($isNew || $request->filled('owner_name')) {
                $provider->owner_name = $request->owner_name ?: ($provider->owner_name ?: 'Pending');
            }
            if ($request->filled('email')) {
                $provider->email = $request->email;
            }

            $existingContacts = is_array($provider->contact_numbers) ? $provider->contact_numbers : [];
            if (!in_array($mobile, $existingContacts)) {
                $existingContacts[] = $mobile;
            }
            $provider->contact_numbers = array_values(array_unique($existingContacts));

            if ($isNew || $request->filled('status')) {
                $provider->status = $request->status ?: ($provider->status ?: 'UNDER_REVIEW');
            }

            $validKeys = array_keys(self::SUPPORTED_BUSINESS_TYPES);
            $selectedTypes = $request->input('business_types', []);
            $cleanedTypes = [];
            foreach ($selectedTypes as $type) {
                $normalized = str_replace('-', '_', $type);
                if (in_array($normalized, $validKeys)) {
                    $cleanedTypes[] = $normalized;
                }
            }
            $cleanedTypes = array_values(array_unique($cleanedTypes));

            if (!empty($cleanedTypes)) {
                $provider->business_types = $cleanedTypes;
            }

            $provider->save();

            if (!empty($cleanedTypes)) {
                $adminIdentifier = auth()->user() ? auth()->user()->email ?? (string)auth()->id() : 'SuperAdmin';
                foreach ($cleanedTypes as $slug) {
                    ProviderBusinessAssignment::firstOrCreate(
                        [
                            'provider_id' => $provider->id,
                            'business_type_slug' => $slug,
                        ],
                        [
                            'assigned_by' => $adminIdentifier,
                        ]
                    );
                }
            }

            if ($request->filled('address')) {
                \App\Models\ProviderLocation::firstOrCreate(
                    [
                        'provider_id' => $provider->id,
                        'is_primary' => true,
                    ],
                    [
                        'branch_id' => 'branch_' . time() . '_' . rand(100, 999),
                        'name' => $request->business_name ? ($request->business_name . ' Main Branch') : 'Main Branch',
                        'address' => $request->address,
                        'contact_number' => $mobile,
                        'working_days' => 'Mon-Sun',
                        'working_hours' => '09:00 AM - 09:00 PM',
                        'enabled_service_category_ids' => $cleanedTypes,
                    ]
                );
            }

            return $provider->load(['user', 'businessAssignments', 'locations']);
        });

        return response()->json([
            'success' => true,
            'message' => 'Provider account created and configured successfully.',
            'data' => [
                'provider' => $provider,
                'mobile' => $mobile,
                'assigned_business_types' => $provider->businessAssignments->pluck('business_type_slug'),
            ]
        ], 201);
    }

    /*
    |--------------------------------------------------------------------------
    | Super Admin Slider Banners & Ads Management APIs
    |--------------------------------------------------------------------------
    */
    public function listBanners(Request $request)
    {
        $banners = \App\Models\BannerAd::orderBy('display_order', 'asc')->orderBy('id', 'desc')->get();
        return response()->json([
            'success' => true,
            'data' => $banners->map(function ($banner) {
                return [
                    'id' => $banner->id,
                    'title' => $banner->title,
                    'subtitle' => $banner->subtitle,
                    'banner_image_url' => $banner->formatted_image_url,
                    'action_type' => $banner->action_type,
                    'target_category' => $banner->target_category,
                    'target_url' => $banner->target_url,
                    'display_order' => $banner->display_order,
                    'is_active' => (bool)$banner->is_active,
                    'created_at' => $banner->created_at,
                ];
            }),
        ]);
    }

    public function storeBanner(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:150',
            'subtitle' => 'nullable|string|max:255',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,webp,svg|max:4096',
            'image_url' => 'nullable|string|max:500',
            'action_type' => 'required|in:category,url,none',
            'target_category' => 'nullable|string|max:80',
            'target_url' => 'nullable|string|max:500',
            'display_order' => 'nullable|integer',
            'is_active' => 'nullable|boolean',
        ]);

        $imagePath = $request->image_url;
        if ($request->hasFile('image')) {
            $image = $request->file('image');
            $imageName = 'banner_' . time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/banners');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $imagePath = 'uploads/banners/' . $imageName;
        }

        $banner = \App\Models\BannerAd::create([
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imagePath,
            'action_type' => $request->action_type,
            'target_category' => $request->target_category,
            'target_url' => $request->target_url,
            'display_order' => $request->input('display_order', 0),
            'is_active' => $request->has('is_active') ? (bool)$request->is_active : true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Banner ad created successfully',
            'data' => [
                'id' => $banner->id,
                'title' => $banner->title,
                'subtitle' => $banner->subtitle,
                'banner_image_url' => $banner->formatted_image_url,
                'action_type' => $banner->action_type,
                'target_category' => $banner->target_category,
                'target_url' => $banner->target_url,
                'display_order' => $banner->display_order,
                'is_active' => (bool)$banner->is_active,
            ]
        ], 201);
    }

    public function updateBanner(Request $request, $id)
    {
        $banner = \App\Models\BannerAd::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:150',
            'subtitle' => 'nullable|string|max:255',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,webp,svg|max:4096',
            'image_url' => 'nullable|string|max:500',
            'action_type' => 'required|in:category,url,none',
            'target_category' => 'nullable|string|max:80',
            'target_url' => 'nullable|string|max:500',
            'display_order' => 'nullable|integer',
            'is_active' => 'required|boolean',
        ]);

        $imagePath = $banner->image_url;
        if ($request->filled('image_url')) {
            $imagePath = $request->image_url;
        }

        if ($request->hasFile('image')) {
            if ($banner->image_url && file_exists(public_path($banner->image_url))) {
                @unlink(public_path($banner->image_url));
            }
            $image = $request->file('image');
            $imageName = 'banner_' . time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/banners');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $imagePath = 'uploads/banners/' . $imageName;
        }

        $banner->update([
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imagePath,
            'action_type' => $request->action_type,
            'target_category' => $request->target_category,
            'target_url' => $request->target_url,
            'display_order' => $request->input('display_order', 0),
            'is_active' => (bool)$request->is_active,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Banner ad updated successfully',
            'data' => [
                'id' => $banner->id,
                'title' => $banner->title,
                'subtitle' => $banner->subtitle,
                'banner_image_url' => $banner->formatted_image_url,
                'action_type' => $banner->action_type,
                'target_category' => $banner->target_category,
                'target_url' => $banner->target_url,
                'display_order' => $banner->display_order,
                'is_active' => (bool)$banner->is_active,
            ]
        ]);
    }

    public function destroyBanner($id)
    {
        $banner = \App\Models\BannerAd::findOrFail($id);

        if ($banner->image_url && file_exists(public_path($banner->image_url))) {
            @unlink(public_path($banner->image_url));
        }

        $banner->delete();

        return response()->json([
            'success' => true,
            'message' => 'Banner ad deleted successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Super Admin Demo Videos Management APIs
    |--------------------------------------------------------------------------
    */
    public function listDemoVideos(Request $request)
    {
        $videos = \App\Models\DemoVideo::orderBy('display_order', 'asc')->orderBy('id', 'desc')->get();
        return response()->json([
            'success' => true,
            'data' => $videos->map(function ($video) {
                return [
                    'id' => $video->id,
                    'title' => $video->title,
                    'description' => $video->description,
                    'video_url' => $video->formatted_video_url,
                    'thumbnail_url' => $video->formatted_thumbnail_url,
                    'duration_seconds' => $video->duration_seconds,
                    'display_order' => $video->display_order,
                    'is_active' => (bool)$video->is_active,
                    'created_at' => $video->created_at,
                ];
            }),
        ]);
    }

    public function storeDemoVideo(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:180',
            'description' => 'nullable|string|max:1000',
            'video_file' => 'nullable|mimes:mp4,mov,avi,webm|max:51200',
            'video_url' => 'nullable|string|max:500',
            'thumbnail_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'thumbnail_url' => 'nullable|string|max:500',
            'duration_seconds' => 'nullable|integer|min:1',
            'display_order' => 'nullable|integer',
            'is_active' => 'nullable|boolean',
        ]);

        $videoPath = $request->video_url;
        if ($request->hasFile('video_file')) {
            $file = $request->file('video_file');
            $fileName = 'video_' . time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/videos');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $fileName);
            $videoPath = 'uploads/videos/' . $fileName;
        }

        $thumbPath = $request->thumbnail_url;
        if ($request->hasFile('thumbnail_file')) {
            $thumb = $request->file('thumbnail_file');
            $thumbName = 'thumb_' . time() . '_' . uniqid() . '.' . $thumb->getClientOriginalExtension();
            $destThumb = public_path('uploads/videos/thumbnails');
            if (!file_exists($destThumb)) {
                mkdir($destThumb, 0777, true);
            }
            $thumb->move($destThumb, $thumbName);
            $thumbPath = 'uploads/videos/thumbnails/' . $thumbName;
        }

        $video = \App\Models\DemoVideo::create([
            'title' => $request->title,
            'description' => $request->description,
            'video_url' => $videoPath,
            'thumbnail_url' => $thumbPath,
            'duration_seconds' => $request->input('duration_seconds', 60),
            'display_order' => $request->input('display_order', 0),
            'is_active' => $request->has('is_active') ? (bool)$request->is_active : true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Demo video created successfully',
            'data' => [
                'id' => $video->id,
                'title' => $video->title,
                'description' => $video->description,
                'video_url' => $video->formatted_video_url,
                'thumbnail_url' => $video->formatted_thumbnail_url,
                'duration_seconds' => $video->duration_seconds,
                'display_order' => $video->display_order,
                'is_active' => (bool)$video->is_active,
            ]
        ], 201);
    }

    public function updateDemoVideo(Request $request, $id)
    {
        $video = \App\Models\DemoVideo::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:180',
            'description' => 'nullable|string|max:1000',
            'video_file' => 'nullable|mimes:mp4,mov,avi,webm|max:51200',
            'video_url' => 'nullable|string|max:500',
            'thumbnail_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'thumbnail_url' => 'nullable|string|max:500',
            'duration_seconds' => 'nullable|integer|min:1',
            'display_order' => 'nullable|integer',
            'is_active' => 'required|boolean',
        ]);

        $videoPath = $video->video_url;
        if ($request->filled('video_url')) {
            $videoPath = $request->video_url;
        }
        if ($request->hasFile('video_file')) {
            if ($video->video_url && file_exists(public_path($video->video_url))) {
                @unlink(public_path($video->video_url));
            }
            $file = $request->file('video_file');
            $fileName = 'video_' . time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destPath = public_path('uploads/videos');
            if (!file_exists($destPath)) {
                mkdir($destPath, 0777, true);
            }
            $file->move($destPath, $fileName);
            $videoPath = 'uploads/videos/' . $fileName;
        }

        $thumbPath = $video->thumbnail_url;
        if ($request->filled('thumbnail_url')) {
            $thumbPath = $request->thumbnail_url;
        }
        if ($request->hasFile('thumbnail_file')) {
            if ($video->thumbnail_url && file_exists(public_path($video->thumbnail_url))) {
                @unlink(public_path($video->thumbnail_url));
            }
            $thumb = $request->file('thumbnail_file');
            $thumbName = 'thumb_' . time() . '_' . uniqid() . '.' . $thumb->getClientOriginalExtension();
            $destThumb = public_path('uploads/videos/thumbnails');
            if (!file_exists($destThumb)) {
                mkdir($destThumb, 0777, true);
            }
            $thumb->move($destThumb, $thumbName);
            $thumbPath = 'uploads/videos/thumbnails/' . $thumbName;
        }

        $video->update([
            'title' => $request->title,
            'description' => $request->description,
            'video_url' => $videoPath,
            'thumbnail_url' => $thumbPath,
            'duration_seconds' => $request->input('duration_seconds', 60),
            'display_order' => $request->input('display_order', 0),
            'is_active' => (bool)$request->is_active,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Demo video updated successfully',
            'data' => [
                'id' => $video->id,
                'title' => $video->title,
                'description' => $video->description,
                'video_url' => $video->formatted_video_url,
                'thumbnail_url' => $video->formatted_thumbnail_url,
                'duration_seconds' => $video->duration_seconds,
                'display_order' => $video->display_order,
                'is_active' => (bool)$video->is_active,
            ]
        ]);
    }

    public function destroyDemoVideo($id)
    {
        $video = \App\Models\DemoVideo::findOrFail($id);

        if ($video->video_url && file_exists(public_path($video->video_url))) {
            @unlink(public_path($video->video_url));
        }
        if ($video->thumbnail_url && file_exists(public_path($video->thumbnail_url))) {
            @unlink(public_path($video->thumbnail_url));
        }

        $video->delete();

        return response()->json([
            'success' => true,
            'message' => 'Demo video deleted successfully',
        ]);
    }
}
