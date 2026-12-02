<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderRating;
use App\Models\ProviderService;
use App\Models\UserFavorite;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Validation\Rule;

class UserApiController extends Controller
{
    /**
     * User App OTP Generation (always 805555)
     */
    public function sendOtp(Request $request): JsonResponse
    {
        $request->validate([
            'mobile' => 'required|string|min:10',
        ]);

        $otp = '805555';

        \App\Models\ProviderOtp::updateOrCreate(
            ['mobile' => $request->mobile],
            [
                'otp' => $otp,
                'expires_at' => now()->addDays(365),
                'is_verified' => false,
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'OTP sent successfully',
            'mobile' => $request->mobile,
            'otp' => $otp,
            'expires_in' => 300,
        ]);
    }

    /**
     * User App OTP Verification (always accepts 805555)
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $request->validate([
            'mobile' => 'required|string|min:10',
            'otp' => 'required|string',
        ]);

        $otpInput = trim((string)$request->otp);

        if ($otpInput !== '805555') {
            $record = \App\Models\ProviderOtp::where('mobile', $request->mobile)->first();
            if (!$record || $record->otp !== $otpInput) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid OTP',
                ], 401);
            }
        }

        // Find or create customer user
        $user = \App\Models\User::firstOrCreate(
            ['email' => $request->mobile . '@user.yathracare.com'],
            [
                'name' => 'User ' . substr($request->mobile, -4),
                'password' => \Illuminate\Support\Facades\Hash::make(uniqid()),
            ]
        );

        if (Schema::hasColumn('users', 'mobile') && empty($user->mobile)) {
            $user->update(['mobile' => $request->mobile]);
        }

        $token = $user->createToken('user-auth-token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'OTP verified successfully',
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'mobile' => $request->mobile,
            ]
        ]);
    }

    /**
     * Standard category list with canonical slug mapping and asset icon mapping
     */
    protected array $supportedCategories = [
        'workshop' => ['name' => 'Workshop', 'icon' => 'workshop.png', 'type' => 'branch'],
        'fuel' => ['name' => 'Fuel Service', 'icon' => 'fuel.png', 'type' => 'branch'],
        'taxi_service' => ['name' => 'Taxi Service', 'icon' => 'taxi service.png', 'type' => 'branch'],
        'doorstep_service' => ['name' => 'Doorstep Service', 'icon' => 'doorstep.png', 'type' => 'branch'],
        'towing' => ['name' => 'Towing Service', 'icon' => 'towing.png', 'type' => 'branch'],
        'service_station' => ['name' => 'Service Station', 'icon' => 'service station.png', 'type' => 'branch'],
        'ev_charging' => ['name' => 'EV Charging Station', 'icon' => 'charging-station.png', 'type' => 'branch'],
        'vehicle_detailing' => ['name' => 'Vehicle Detailing', 'icon' => 'vehicle details.png', 'type' => 'branch'],
        'pollution_check' => ['name' => 'Pollution Check', 'icon' => 'vehicle-pollution.png', 'type' => 'branch'],
        'market_place' => ['name' => 'Market Place', 'icon' => 'trade.png', 'type' => 'branch'],
        'vehicle_scrap' => ['name' => 'Vehicle Scrap', 'icon' => 'vehicle_scrap.png', 'type' => 'branch'],
        'ambulance' => ['name' => 'Ambulance', 'icon' => 'ambulance.png', 'type' => 'branch'],
        'rental' => ['name' => 'Rental', 'icon' => 'rental.png', 'type' => 'branch'],
        'tyre_repair' => ['name' => 'Tyre Repair', 'icon' => 'tyre repair.png', 'type' => 'branch'],
        'vehicle_care' => ['name' => 'Vehicle Care', 'icon' => 'vehicle_care.png', 'type' => 'branch'],
        'parking' => ['name' => 'Parking', 'icon' => 'parking.png', 'type' => 'branch'],
        'accessories' => ['name' => 'Accessories', 'icon' => 'accessories.png', 'type' => 'branch'],
        'mechanic' => ['name' => 'Mechanic', 'icon' => 'mechanic.png', 'type' => 'on_demand_mechanic'],
        'drivers' => ['name' => 'Drivers', 'icon' => 'taxi-driver.png', 'type' => 'on_demand_driver'],
    ];

    protected function getCategoryDisplayName(string $category): string
    {
        $normalized = $this->normalizeCategorySlug($category);
        if (isset($this->supportedCategories[$normalized])) {
            return is_array($this->supportedCategories[$normalized])
                ? $this->supportedCategories[$normalized]['name']
                : $this->supportedCategories[$normalized];
        }
        return ucwords(str_replace('_', ' ', $normalized));
    }
    protected array $categoryModelMap = [
        'workshop' => \App\Models\ProviderWorkshop::class,
        'fuel' => \App\Models\ProviderFuelBusiness::class,
        'taxi_service' => \App\Models\ProviderTaxiService::class,
        'doorstep_service' => \App\Models\ProviderDoorstepService::class,
        'towing' => \App\Models\ProviderTowingService::class,
        'service_station' => \App\Models\ProviderServiceStation::class,
        'ev_charging' => \App\Models\ProviderEvChargingBusiness::class,
        'vehicle_detailing' => \App\Models\ProviderVehicleDetailingBusiness::class,
        'pollution_check' => \App\Models\ProviderPollutionCheckBusiness::class,
        'market_place' => \App\Models\ProviderMarketPlace::class,
        'marketplace' => \App\Models\ProviderMarketPlace::class,
        'vehicle_scrap' => \App\Models\ProviderVehicleScrapBusiness::class,
        'ambulance' => \App\Models\ProviderAmbulanceService::class,
        'rental' => \App\Models\ProviderRentalService::class,
        'tyre_repair' => \App\Models\ProviderTyreRepairBusiness::class,
        'vehicle_care' => \App\Models\ProviderVehicleCareBusiness::class,
        'parking' => \App\Models\ProviderParkingBusiness::class,
        'accessories' => \App\Models\ProviderAccessoriesBusiness::class,
    ];

    /**
     * 1. GET /api/user/services/categories
     * Returns all active categories, mechanics, and drivers without service counts.
     */
    public function getCategories(Request $request): JsonResponse
    {
        $categories = [];

        foreach ($this->supportedCategories as $slug => $meta) {
            $name = $meta['name'];
            $iconFile = $meta['icon'];
            $type = $meta['type'];

            $categories[] = [
                'id' => $slug,
                'slug' => $slug,
                'name' => $name,
                'service_type' => $type,
                'icon_url' => url('/icons/categories/' . rawurlencode($iconFile)),
            ];
        }

        return response()->json([
            'success' => true,
            'data' => $categories,
        ]);
    }

    /**
     * 2. GET /api/user/services/{category}/list
     * Listing with spatial proximity calculation, search, and filtering.
     */
    public function listServices(Request $request, string $category): JsonResponse
    {
        $category = $this->normalizeCategorySlug($category);
        if (!array_key_exists($category, $this->supportedCategories)) {
            return response()->json([
                'success' => false,
                'message' => "Category '{$category}' is not supported.",
            ], 404);
        }

        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $radiusKm = (float) $request->query('radius_km', 50); // Default 50km
        $search = trim((string) $request->query('search', ''));
        $sortBy = strtolower(trim((string) $request->query('sort_by', 'distance')));
        $vehicleType = strtolower(trim((string) $request->query('vehicle_type', '')));
        $fuelType = strtolower(trim((string) $request->query('fuel_type', '')));
        $brandFilter = strtolower(trim((string) ($request->query('brand') ?? $request->query('brand_slug') ?? '')));
        $openOnly = filter_var($request->query('is_open', $request->query('open_now', false)), FILTER_VALIDATE_BOOLEAN);
        $verifiedOnly = filter_var($request->query('is_verified', $request->query('verified', false)), FILTER_VALIDATE_BOOLEAN);
        $minRating = $request->query('min_rating') !== null && $request->query('min_rating') !== ''
            ? (float) $request->query('min_rating')
            : null;

        // Query active branches (search also matches provider business_name & services below)
        $branches = ProviderLocation::query()
            ->with(['provider'])
            ->where('status', 'ACTIVE')
            ->get();

        // Filter branches that have $category enabled
        $matching = $branches->filter(fn($b) => $this->branchSupportsCategory($b, $category));

        $items = [];
        foreach ($matching as $branch) {
            if ($verifiedOnly && !$branch->is_document_verified) {
                continue;
            }

            $distanceKm = null;
            $distanceText = null;
            $etaText = null;

            if ($userLat !== null && $userLng !== null && $branch->latitude !== null && $branch->longitude !== null) {
                $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$branch->latitude, (float)$branch->longitude);
                if ($distanceKm > $radiusKm) {
                    continue; // Exceeds radius filter
                }
                $distanceText = round($distanceKm, 1) . ' km away';
                $mins = max(5, (int) round(($distanceKm / 30) * 60)); // Avg 30 km/h in city
                $etaText = $mins <= 10 ? '5-10 mins' : ($mins <= 20 ? '15-20 mins' : "{$mins} mins");
            }

            $serviceData = $this->getBranchCategoryServiceData($branch, $category);
            $servicesSummary = $this->getServicesSummary($branch->provider_id, $branch->branch_id, $category);

            // Search filter (matches branch name, address, landmark, provider business name, or offered services)
            if ($search !== '') {
                $needle = mb_strtolower($search);
                $haystack = mb_strtolower(implode(' ', array_filter([
                    $branch->name,
                    $branch->address,
                    $branch->landmark,
                    $branch->provider?->business_name,
                    $servicesSummary,
                ])));
                if (!str_contains($haystack, $needle)) {
                    continue;
                }
            }

            $vehicleTypesAvailable = $this->extractBranchVehicleTypes($serviceData, $category);
            $rentalCategory = $category === 'rental' ? $this->resolveRentalCategory($serviceData, $vehicleTypesAvailable) : null;

            // vehicle_type filter (e.g. car, bike, two wheeler, four wheeler, commercial)
            if ($vehicleType !== '' && $vehicleType !== 'all') {
                if (!$this->matchesVehicleTypeFilter($vehicleTypesAvailable, $vehicleType, $category, $serviceData)) {
                    continue;
                }
            }

            // fuel_type filter (for fuel category)
            if ($fuelType !== '' && $fuelType !== 'all') {
                $availFuels = $this->extractStringList($serviceData['available_fuel_types'] ?? ($serviceData['fuel_types'] ?? []));
                $matchedFuel = false;
                foreach ($availFuels as $f) {
                    if (str_contains(strtolower($f), $fuelType)) {
                        $matchedFuel = true;
                        break;
                    }
                }
                if (!$matchedFuel) {
                    continue;
                }
            }

            // brand filter
            if ($brandFilter !== '' && $brandFilter !== 'all') {
                $branchBrands = $this->extractStringList($serviceData['brands_supported'] ?? ($serviceData['brands'] ?? ($serviceData['supported_tyre_brands'] ?? [])));
                $brandNeedle = str_replace(['-', '_'], ' ', $brandFilter);
                $matchedBrand = str_contains(strtolower($branch->name), $brandNeedle);
                foreach ($branchBrands as $bName) {
                    if (str_contains(strtolower($bName), $brandNeedle) || str_contains($brandNeedle, strtolower($bName))) {
                        $matchedBrand = true;
                        break;
                    }
                }
                if (!$matchedBrand) {
                    continue;
                }
            }

            // Dynamic is_open
            $workingDays = $this->normalizeScheduleValue($branch->working_days, 'Mon - Sat');
            $workingHours = $this->normalizeScheduleValue($branch->working_hours, '09:00 AM - 06:00 PM');
            $timingInfo = $this->resolveTimingStatus($workingDays, $workingHours);

            if ($openOnly && !$timingInfo['is_open']) {
                continue;
            }

            // Reviews & rating summary
            $ratingData = $this->getBranchRatingSummary($branch->branch_id, $category, $branch->provider_id);
            if ($minRating !== null && (float)$ratingData['average_rating'] < $minRating) {
                continue;
            }

            // Fetch main photo
            $photoUrl = $this->getBranchCategoryPhoto($branch->provider_id, $branch->branch_id, $category);

            $items[] = [
                'id' => $branch->branch_id,
                'branch_id' => $branch->branch_id,
                'provider_id' => $branch->provider_id,
                'name' => $branch->name,
                'category_badge' => $this->getCategoryDisplayName($category),
                'category_slug' => $category,
                'image_url' => $photoUrl,
                'rating' => $ratingData['average_rating'],
                'review_count' => $ratingData['review_count'],
                'is_open' => $timingInfo['is_open'],
                'closes_at_text' => $timingInfo['closes_at_text'],
                'working_days' => $workingDays,
                'working_hours' => $workingHours,
                'timings' => [
                    'working_days' => $workingDays,
                    'working_hours' => $workingHours,
                    'is_open_now' => $timingInfo['is_open'],
                    'closes_at_text' => $timingInfo['closes_at_text'],
                ],
                'is_verified' => (bool) $branch->is_document_verified,
                'distance_km' => $distanceKm,
                'distance_text' => $distanceText ?? 'Nearby',
                'eta_text' => $etaText ?? '15-20 mins',
                'location_text' => $branch->landmark ?: $branch->address,
                'contact_number' => $branch->contact_number,
                'services_summary' => $servicesSummary,
                'vehicle_types_available' => $vehicleTypesAvailable,
                'rental_category' => $rentalCategory,
            ];
        }

        // Sorting
        usort($items, function ($a, $b) use ($sortBy) {
            if ($sortBy === 'rating') {
                $cmp = $b['rating'] <=> $a['rating'];
                if ($cmp !== 0) return $cmp;
                return $b['review_count'] <=> $a['review_count'];
            }
            if ($sortBy === 'reviews') {
                $cmp = $b['review_count'] <=> $a['review_count'];
                if ($cmp !== 0) return $cmp;
                return $b['rating'] <=> $a['rating'];
            }
            if ($a['distance_km'] === null && $b['distance_km'] === null) return 0;
            if ($a['distance_km'] === null) return 1;
            if ($b['distance_km'] === null) return -1;
            return $a['distance_km'] <=> $b['distance_km'];
        });

        $catDisplayName = $this->getCategoryDisplayName($category);
        $totalCount = count($items);

        // Optional pagination when client explicitly passes page
        $pagination = null;
        if ($request->has('page')) {
            $page = max(1, (int)$request->query('page', 1));
            $perPage = max(1, min(50, (int)$request->query('per_page', 15)));
            $items = array_values(array_slice($items, ($page - 1) * $perPage, $perPage));
            $pagination = [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $totalCount,
                'last_page' => max(1, (int) ceil($totalCount / $perPage)),
            ];
        }

        $dataPayload = [
            'category' => $category,
            'category_name' => $catDisplayName,
            'total_count' => $totalCount,
            'user_location' => ($userLat && $userLng) ? [
                'latitude' => (float)$userLat,
                'longitude' => (float)$userLng,
            ] : null,
            'items' => array_values($items),
        ];
        if ($pagination !== null) {
            $dataPayload['pagination'] = $pagination;
        }

        return response()->json([
            'success' => true,
            'message' => "{$catDisplayName} listings retrieved successfully",
            'data' => $dataPayload,
        ]);
    }

    /**
     * 3. GET /api/user/services/{category}/details/{branch_id}
     * Comprehensive Detail View for any branch & category.
     */
    public function getServiceDetails(Request $request, string $category, string $branchId): JsonResponse
    {
        $category = $this->normalizeCategorySlug($category);
        if (!array_key_exists($category, $this->supportedCategories)) {
            return response()->json([
                'success' => false,
                'message' => "Category '{$category}' is not supported.",
            ], 404);
        }

        $branch = ProviderLocation::where(function ($q) use ($branchId) {
                $q->where('branch_id', $branchId)
                  ->orWhere('id', $branchId);
            })
            ->where('status', 'ACTIVE')
            ->first();

        if (!$branch) {
            return response()->json([
                'success' => false,
                'message' => "Branch '{$branchId}' not found or inactive.",
            ], 404);
        }

        if (!$this->branchSupportsCategory($branch, $category)) {
            return response()->json([
                'success' => false,
                'message' => "Service '{$this->getCategoryDisplayName($category)}' is not enabled for branch '{$branch->name}'.",
            ], 422);
        }

        $provider = $branch->provider;
        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');

        $distanceKm = null;
        $distanceText = null;
        $etaText = null;
        if ($userLat !== null && $userLng !== null && $branch->latitude !== null && $branch->longitude !== null) {
            $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$branch->latitude, (float)$branch->longitude);
            $distanceText = round($distanceKm, 1) . ' km away';
            $mins = max(5, (int) round(($distanceKm / 30) * 60));
            $etaText = $mins <= 10 ? '5-10 mins' : ($mins <= 20 ? '15-20 mins' : "{$mins} mins");
        }

        // Timing
        $workingDays = $this->normalizeScheduleValue($branch->working_days, 'Mon - Sat');
        $workingHours = $this->normalizeScheduleValue($branch->working_hours, '09:00 AM - 06:00 PM');
        $timingInfo = $this->resolveTimingStatus($workingDays, $workingHours);

        // Rating and reviews preview
        $ratingSummary = $this->getBranchRatingSummary($branch->branch_id, $category, $branch->provider_id);
        $recentReviews = $this->getRecentReviewsPreview($branch->branch_id, $category, $branch->provider_id);

        // Retrieve business details from category model
        $serviceData = $this->getBranchCategoryServiceData($branch, $category);

        // Photos gallery
        $photos = $this->getBranchCategoryPhotoGallery($branch->provider_id, $branch->branch_id, $category);

        // Catalog services offered
        $servicesOffered = $this->getOfferedCatalogServices($branch->provider_id, $branch->branch_id, $category);

        // Construct category-specific schema
        $categorySpecificData = $this->buildCategorySpecificData($category, $serviceData, $branch);

        // Resolve dynamic staff availability and counts
        $staffMap = $provider ? ($provider->staff_availability ?? []) : [];
        $cleanCategory = str_replace('-', '_', strtolower($category));
        $catStaff = $staffMap[$cleanCategory] ?? null;

        $allocatedCount = null;
        $primaryCount = null;
        $secondaryCount = null;
        $primaryRole = null;

        if (is_array($catStaff)) {
            $branchAlloc = $catStaff['branch_staff_allocation'] ?? [];
            $canonicalBranchId = (string)($branch->branch_id ?: ('branch_' . $branch->id));

            if (isset($branchAlloc[$canonicalBranchId])) {
                $allocatedCount = (int)$branchAlloc[$canonicalBranchId];
            } elseif (isset($branchAlloc[(string)$branch->id])) {
                $allocatedCount = (int)$branchAlloc[(string)$branch->id];
            }

            $primaryCount = isset($catStaff['primary_count']) ? (int)$catStaff['primary_count'] : null;
            $secondaryCount = isset($catStaff['secondary_count']) ? (int)$catStaff['secondary_count'] : null;
            $primaryRole = !empty($catStaff['primary_role']) ? trim((string)$catStaff['primary_role']) : null;

            // Fallback for single-branch or unpartitioned allocation
            if ($allocatedCount === null && ($primaryCount !== null || $secondaryCount !== null)) {
                $allocatedCount = (int)$primaryCount + (int)$secondaryCount;
            }
        }

        // Determine specific staff counts
        $mechanicCount = 0;
        $driverCount = 0;
        $towingVehicleCount = 0;

        if ($cleanCategory === 'workshop') {
            $mechanicCount = $primaryCount ?? ($allocatedCount ?? (int)($branch->mechanic_count ?? 0));
        } elseif ($cleanCategory === 'towing') {
            $driverCount = $primaryCount ?? ($allocatedCount ?? (int)($branch->driver_count ?? 0));
            $towingVehicleCount = (int)($branch->towing_vehicle_count ?? ($allocatedCount ?? 0));
        } elseif (in_array($cleanCategory, ['taxi_service', 'taxi', 'ambulance'])) {
            $driverCount = $primaryCount ?? ($allocatedCount ?? (int)($branch->driver_count ?? 0));
        }

        // Fall back to direct branch table attributes if available
        if ($mechanicCount === 0 && !empty($branch->mechanic_count)) {
            $mechanicCount = (int)$branch->mechanic_count;
        }
        if ($driverCount === 0 && !empty($branch->driver_count)) {
            $driverCount = (int)$branch->driver_count;
        }
        if ($towingVehicleCount === 0 && !empty($branch->towing_vehicle_count)) {
            $towingVehicleCount = (int)$branch->towing_vehicle_count;
        }

        // Total staff for display
        $totalStaff = $allocatedCount ?? ($mechanicCount ?: ($driverCount ?: 0));

        // Format staff_count text dynamically
        if ($totalStaff > 0) {
            if ($cleanCategory === 'workshop') {
                $staffCountText = $totalStaff === 1 ? '1 Certified Technician' : "{$totalStaff} Certified Technicians";
            } elseif ($primaryRole) {
                $staffCountText = "{$totalStaff} {$primaryRole}";
            } else {
                $staffCountText = "{$totalStaff} Staff Members";
            }
        } elseif (in_array($cleanCategory, ['workshop', 'towing', 'ambulance', 'taxi_service', 'taxi'])) {
            $staffCountText = 'Staff on Call';
        } else {
            $staffCountText = null;
        }

        $vehiclesSupportedCats = [
            'workshop', 'towing', 'vehicle_detailing', 'driver', 'doorstep_service',
            'parking', 'service_station', 'accessories', 'vehicle_care', 'vehicle_scrap'
        ];
        $brandsSupportedCats = [
            'workshop', 'taxi_service', 'driver', 'vehicle_detailing', 'rental',
            'market_place', 'marketplace', 'accessories', 'vehicle_care', 'doorstep_service', 'service_station'
        ];

        $supportedVehicles = [];
        if (in_array($cleanCategory, $vehiclesSupportedCats)) {
            $rawVehicles = $serviceData['vehicles_supported'] ?? ($serviceData['vehicles_serviced'] ?? ($serviceData['supported_vehicles'] ?? []));
            $supportedVehicles = is_array($rawVehicles) ? array_values(array_unique(array_filter($rawVehicles))) : (is_string($rawVehicles) ? (json_decode($rawVehicles, true) ?: [$rawVehicles]) : []);
        }

        $supportedBrands = [];
        if (in_array($cleanCategory, $brandsSupportedCats)) {
            $rawBrands = $serviceData['brands_supported'] ?? ($serviceData['brands'] ?? ($serviceData['supported_brands'] ?? []));
            $supportedBrands = is_array($rawBrands) ? array_values(array_unique(array_filter($rawBrands))) : (is_string($rawBrands) ? (json_decode($rawBrands, true) ?: [$rawBrands]) : []);
        }

        $aboutText = !empty($serviceData['about']) ? trim((string)$serviceData['about']) : null;
        $expYears = isset($serviceData['years_of_experience']) && $serviceData['years_of_experience'] !== '' && $serviceData['years_of_experience'] !== null ? (int)$serviceData['years_of_experience'] : null;
        $custServed = isset($serviceData['customers_served']) && $serviceData['customers_served'] !== '' && $serviceData['customers_served'] !== null ? (int)$serviceData['customers_served'] : null;
        $paymentMethods = isset($serviceData['payment_methods']) && is_array($serviceData['payment_methods']) ? array_values(array_filter($serviceData['payment_methods'])) : [];

        $response = [
            'id' => $branch->branch_id,
            'branch_id' => $branch->branch_id,
            'provider_id' => $branch->provider_id,
            'category_id' => $category,
            'name' => $branch->name,
            'legal_name' => $provider ? $provider->business_name : $branch->name,
            'thumbnail_url' => count($photos) > 0 ? $photos[0] : null,
            'photos' => $photos,
            'location' => [
                'address' => $branch->address,
                'landmark' => $branch->landmark,
                'latitude' => $branch->latitude ? (float)$branch->latitude : null,
                'longitude' => $branch->longitude ? (float)$branch->longitude : null,
                'distance_km' => $distanceKm,
                'distance_text' => $distanceText ?? 'Nearby',
                'eta_text' => $etaText ?? '15-20 mins',
            ],
            'contact' => [
                'phone' => $branch->contact_number,
                'whatsapp' => $branch->whatsapp_number ?: $branch->contact_number,
                'email' => $serviceData['email'] ?? ($provider ? $provider->email : null),
            ],
            'timings' => [
                'working_days' => $workingDays,
                'working_hours' => $workingHours,
                'is_open_now' => $timingInfo['is_open'],
                'closes_at_text' => $timingInfo['closes_at_text'],
            ],
            'rating_summary' => $ratingSummary,
            'verification' => [
                'is_verified' => (bool)$branch->is_document_verified,
                'status' => $branch->status,
            ],
            'about' => $aboutText,
            'experience_years' => $expYears,
            'customers_served' => $custServed,
            'staff_count' => $staffCountText,
            'mechanic_count' => $mechanicCount,
            'driver_count' => $driverCount,
            'towing_vehicle_count' => $towingVehicleCount,
            'payment_methods' => $paymentMethods,
            'services_offered' => $servicesOffered,
            'supported_vehicles' => $supportedVehicles,
            'supported_brands' => $supportedBrands,
            'available_vehicle_types' => $categorySpecificData['available_vehicle_types'] ?? [],
            'category_specific_data' => $categorySpecificData,
            'reviews_preview' => [
                'average_rating' => $ratingSummary['average_rating'],
                'total_reviews' => $ratingSummary['review_count'],
                'distribution' => $ratingSummary['distribution'],
                'recent_reviews' => $recentReviews,
            ],
        ];

        return response()->json([
            'success' => true,
            'message' => "{$this->getCategoryDisplayName($category)} details retrieved successfully",
            'data' => $response,
        ]);
    }

    /**
     * 4. GET /api/user/branches/{branch_id}/reviews
     * Strictly branch-isolated reviews retrieval.
     */
    public function getBranchReviews(Request $request, string $branchId): JsonResponse
    {
        $branch = ProviderLocation::where('branch_id', $branchId)->first();
        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found.'], 404);
        }

        $category = $request->query('category_id');

        $this->ensureProviderRatingsReplyColumn();

        // Strictly branch-scoped query (No fallback to provider-wide reviews)
        $query = ProviderRating::where('branch_id', $branchId);

        if ($category && Schema::hasColumn('provider_ratings', 'category_id')) {
            $query->where(function ($q) use ($category) {
                $q->where('category_id', $category)->orWhereNull('category_id');
            });
        }

        $summary = $this->getBranchRatingSummary($branchId, $category ?: 'general', $branch->provider_id);
        $reviews = $query->with('customer')->orderBy('created_at', 'desc')->paginate((int)$request->query('per_page', 10));

        $formatted = array_map(function ($rev) {
            // Determine the best customer name:
            // 1. If customer relationship exists and has a non-default name, prefer that.
            // 2. Otherwise check customer_name on review record.
            // 3. Fallback to 'Customer' if still empty or 'Provider User'.
            $userName = null;
            if (is_object($rev)) {
                $customer = $rev->customer;
                $dbName = $rev->customer_name;
                $userModelName = $customer?->name;
            } else {
                $dbName = $rev['customer_name'] ?? null;
                $userModelName = isset($rev['customer']['name']) ? $rev['customer']['name'] : null;
            }

            if (!empty($userModelName) && $userModelName !== 'Provider User') {
                $userName = $userModelName;
            } elseif (!empty($dbName) && $dbName !== 'Provider User') {
                $userName = $dbName;
            } elseif (!empty($userModelName)) {
                $userName = $userModelName;
            } else {
                $userName = $dbName ?: 'Customer';
            }

            $id = is_object($rev) ? $rev->id : $rev['id'];
            $rating = is_object($rev) ? (float)$rev->rating : (float)$rev['rating'];
            $createdAt = is_object($rev) ? $rev->created_at : $rev['created_at'];
            $reviewText = is_object($rev) ? $rev->review_text : $rev['review_text'];
            $reply = is_object($rev) ? ($rev->reply ?? null) : ($rev['reply'] ?? null);

            return [
                'id' => $id,
                'user_name' => $userName,
                'customer_name' => $userName,
                'rating' => $rating,
                'date_text' => date('d M Y', strtotime($createdAt)),
                'comment' => $reviewText,
                'reply' => $reply,
            ];
        }, $reviews->items());

        return response()->json([
            'success' => true,
            'data' => [
                'branch_id' => $branchId,
                'category_id' => $category,
                'rating_summary' => $summary,
                'reviews' => $formatted,
                'pagination' => [
                    'current_page' => $reviews->currentPage(),
                    'last_page' => $reviews->lastPage(),
                    'per_page' => $reviews->perPage(),
                    'total' => $reviews->total(),
                ]
            ]
        ]);
    }

    /**
     * 5. POST /api/user/branches/{branch_id}/reviews
     */
    public function submitBranchReview(Request $request, string $branchId): JsonResponse
    {
        $request->validate([
            'rating' => 'required|numeric|min:1|max:5',
            'review_text' => 'nullable|string|max:1000',
            'category_id' => 'nullable|string',
            'customer_name' => 'nullable|string|max:255',
        ]);

        $branch = ProviderLocation::where('branch_id', $branchId)->first();
        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found.'], 404);
        }

        $this->ensureProviderRatingsReplyColumn();

        $user = $request->user();

        // Resolve customer name with high accuracy:
        // 1. Explicit customer_name from request body takes highest precedence
        // 2. Authenticated user's real name (if not default 'Provider User')
        // 3. Authenticated user's name or fallback
        $passedName = trim((string)$request->input('customer_name'));
        if ($passedName !== '') {
            $customerName = $passedName;
            // Update user record if user account still has placeholder 'Provider User'
            if ($user && ($user->name === 'Provider User' || empty($user->name))) {
                $user->update(['name' => $passedName]);
            }
        } elseif ($user && !empty($user->name) && $user->name !== 'Provider User') {
            $customerName = $user->name;
        } elseif ($user && !empty($user->name)) {
            $customerName = $user->name;
        } else {
            $customerName = 'Customer';
        }

        $rating = ProviderRating::create([
            'provider_id' => $branch->provider_id,
            'branch_id' => $branchId,
            'category_id' => $request->category_id,
            'customer_id' => $user ? $user->id : null,
            'customer_name' => $customerName,
            'rating' => (int) round($request->rating), // Store directly 1-5 rating scale
            'review_text' => $request->review_text,
            'reply' => $request->input('reply'),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Review submitted successfully',
            'data' => [
                'id' => $rating->id,
                'rating' => (float)$request->rating,
                'review_text' => $rating->review_text,
                'created_at' => $rating->created_at->toIso8601String(),
            ]
        ], 201);
    }

    /**
     * User-Level Reviews & Feedback: Reviewed and To-Review bookings
     */
    public function getUserReviews(Request $request): JsonResponse
    {
        $this->ensureServiceBookingsTable();
        $this->ensureProviderRatingsReplyColumn();
        $user = $request->user();

        // 1. All reviews submitted by this authenticated user
        $userReviews = ProviderRating::where('customer_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->get();

        $branchIds = $userReviews->pluck('branch_id')->filter()->unique()->toArray();
        $branches = ProviderLocation::whereIn('branch_id', $branchIds)->get()->keyBy('branch_id');

        $reviewed = $userReviews->map(function ($r) use ($branches) {
            $branch = $branches->get($r->branch_id);
            return [
                'review_id' => $r->id,
                'branch_id' => $r->branch_id,
                'branch_name' => $branch ? $branch->name : 'Service Branch',
                'category_slug' => $r->category_id ?: 'general',
                'booking_reference' => $r->booking_reference,
                'rating' => (float)$r->rating,
                'review_text' => $r->review_text,
                'reply' => $r->reply,
                'created_at' => $r->created_at?->toIso8601String(),
            ];
        })->values();

        // 2. Eligible completed bookings that have not yet been reviewed by this user
        $completedBookings = DB::table('user_service_bookings')
            ->where('user_id', $user->id)
            ->where('status', 'completed')
            ->orderBy('created_at', 'desc')
            ->get();

        // Extract reviewed booking references or (branch_id) pairs
        $reviewedReferences = $userReviews->pluck('booking_reference')->filter()->toArray();
        $reviewedBranchMap = $userReviews->pluck('branch_id')->filter()->toArray();

        $toReview = $completedBookings->filter(function ($b) use ($reviewedReferences, $reviewedBranchMap) {
            if (!empty($b->booking_number) && in_array($b->booking_number, $reviewedReferences)) {
                return false;
            }
            return true;
        })->map(function ($b) {
            return [
                'booking_id' => $b->id,
                'booking_number' => $b->booking_number,
                'branch_id' => $b->branch_id ?? null,
                'branch_name' => $b->branch_name ?: 'Authorized Service Center',
                'category_slug' => $b->category_slug ?: 'general',
                'service_name' => $b->service_name,
                'vehicle_details' => $b->vehicle_details,
                'completed_at' => $b->booking_date ?: ($b->created_at ?: now()->toIso8601String()),
                'total_amount' => (float)$b->total_amount,
            ];
        })->values();

        return response()->json([
            'success' => true,
            'message' => 'User reviews and pending reviews retrieved successfully',
            'data' => [
                'reviewed' => $reviewed,
                'to_review' => $toReview,
            ]
        ]);
    }

    /**
     * Brand-Based Service Centre Filtering across all categories
     */
    public function getBrandServiceCentres(Request $request, string $brand_slug): JsonResponse
    {
        $normalizedBrandSlug = strtolower(trim($brand_slug));
        $normalizedBrandName = ucwords(str_replace(['-', '_'], ' ', $normalizedBrandSlug));

        // 1. Resolve brand metadata
        $brandData = [
            'id' => null,
            'name' => $normalizedBrandName,
            'slug' => $normalizedBrandSlug,
            'logo_url' => asset('superadmin_assets/img/logo-small.png'),
        ];

        if (Schema::hasTable('brands')) {
            $dbBrand = \App\Models\Brand::where('slug', $normalizedBrandSlug)
                ->orWhere('name', 'like', "%{$normalizedBrandName}%")
                ->first();
            if ($dbBrand) {
                $logo = asset('superadmin_assets/img/logo-small.png');
                if (!empty($dbBrand->logo)) {
                    $logo = (str_starts_with($dbBrand->logo, 'http://') || str_starts_with($dbBrand->logo, 'https://'))
                        ? $dbBrand->logo
                        : asset($dbBrand->logo);
                }
                $brandData = [
                    'id' => $dbBrand->id,
                    'name' => $dbBrand->name,
                    'slug' => $dbBrand->slug ?: $normalizedBrandSlug,
                    'logo_url' => $logo,
                ];
            }
        }

        // 2. Query active branches
        $category = $this->normalizeCategorySlug((string) $request->query('category', 'all'));
        if ($category === '') {
            $category = 'all';
        }
        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $radiusKm = (float) $request->query('radius_km', 50);
        $search = trim((string) $request->query('search', ''));
        $sortBy = strtolower(trim((string) $request->query('sort_by', 'distance')));

        $branches = ProviderLocation::query()
            ->with(['provider'])
            ->where('status', 'ACTIVE')
            ->get();

        // Canonical category titles map
        $categoryNameMap = [
            'workshop' => 'Workshop',
            'service_station' => 'Service Station',
            'ev_charging' => 'EV Charging',
            'towing' => 'Towing',
            'tyre_repair' => 'Tyre Repair',
            'accessories' => 'Accessories',
            'vehicle_care' => 'Vehicle Care',
            'parking' => 'Parking',
            'pollution_check' => 'Pollution Check',
            'vehicle_scrap' => 'Vehicle Scrap',
            'ambulance' => 'Ambulance',
            'taxi_service' => 'Taxi Service',
            'rental' => 'Rentals',
            'doorstep_service' => 'Doorstep Service',
            'market_place' => 'Market Place',
        ];

        $brandSupportingCats = [
            'workshop', 'service_station', 'vehicle_care', 'doorstep_service',
            'accessories', 'market_place', 'rental', 'taxi_service', 'vehicle_detailing',
        ];
        $brandKeywords = array_values(array_unique(array_filter([
            strtolower($brandData['name']),
            $normalizedBrandSlug,
            strtolower($normalizedBrandName),
            strtolower(explode(' ', $brandData['name'])[0] ?? ''),
        ])));

        // Inspect actual brand support per branch from configured category records
        $branchBrandMap = [];
        $brandEligibleBranches = $branches->filter(function ($b) use ($brandKeywords, $brandSupportingCats, &$branchBrandMap) {
            $enabled = is_array($b->enabled_service_category_ids) ? $b->enabled_service_category_ids : [];
            $normalizedEnabled = array_values(array_unique(array_map(fn($c) => $this->normalizeCategorySlug((string) $c), $enabled)));

            $collectedBrands = [];
            foreach (array_intersect($normalizedEnabled, $brandSupportingCats) as $catSlug) {
                $catData = $this->getBranchCategoryServiceData($b, $catSlug);
                $catBrands = $this->extractStringList($catData['brands_supported'] ?? ($catData['brands'] ?? ($catData['supported_brands'] ?? [])));
                $collectedBrands = array_merge($collectedBrands, $catBrands);
            }
            $collectedBrands = array_values(array_unique($collectedBrands));
            $branchBrandMap[$b->branch_id] = $collectedBrands;

            foreach ($collectedBrands as $cb) {
                $cbLower = strtolower($cb);
                foreach ($brandKeywords as $kw) {
                    if ($kw !== '' && (str_contains($cbLower, $kw) || str_contains($kw, $cbLower))) {
                        return true;
                    }
                }
            }

            $branchText = strtolower($b->name . ' ' . ($b->provider?->business_name ?? ''));
            foreach ($brandKeywords as $kw) {
                if ($kw !== '' && str_contains($branchText, $kw)) {
                    return true;
                }
            }

            return false;
        });

        // Compute available categories across eligible branches
        $availableCategories = collect($brandEligibleBranches)
            ->flatMap(function ($b) use ($brandSupportingCats) {
                $enabled = is_array($b->enabled_service_category_ids) ? $b->enabled_service_category_ids : [];
                $normalized = array_map(fn($c) => $this->normalizeCategorySlug((string) $c), $enabled);
                return array_values(array_intersect($normalized, $brandSupportingCats));
            })
            ->unique()
            ->values()
            ->map(function ($catId) use ($categoryNameMap) {
                return [
                    'id' => $catId,
                    'name' => $categoryNameMap[$catId] ?? ucwords(str_replace('_', ' ', $catId)),
                ];
            })
            ->prepend(['id' => 'all', 'name' => 'All'])
            ->values()
            ->all();

        // Filter by requested category & search
        $filtered = $brandEligibleBranches->filter(function ($b) use ($category, $search) {
            if ($category !== 'all' && !$this->branchSupportsCategory($b, $category)) {
                return false;
            }
            if ($search !== '') {
                $needle = mb_strtolower($search);
                $haystack = mb_strtolower(implode(' ', array_filter([
                    $b->name,
                    $b->address,
                    $b->landmark,
                    $b->provider?->business_name,
                ])));
                if (!str_contains($haystack, $needle)) {
                    return false;
                }
            }
            return true;
        });

        $items = [];
        foreach ($filtered as $branch) {
            $distanceKm = null;
            $distanceText = null;

            if ($userLat !== null && $userLng !== null && $branch->latitude !== null && $branch->longitude !== null) {
                $dist = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$branch->latitude, (float)$branch->longitude);
                if ($dist > $radiusKm) {
                    continue;
                }
                $distanceKm = round($dist, 1);
                $distanceText = "{$distanceKm} km away";
            }

            $enabled = is_array($branch->enabled_service_category_ids) ? $branch->enabled_service_category_ids : [];
            $primaryCategory = $category !== 'all'
                ? $category
                : ($this->normalizeCategorySlug((string) ($enabled[0] ?? 'workshop')) ?: 'workshop');

            $ratingData = $this->getBranchRatingSummary($branch->branch_id, $primaryCategory, $branch->provider_id);
            $photoUrl = $this->getBranchCategoryPhoto($branch->provider_id, $branch->branch_id, $primaryCategory);

            $workingDays = $this->normalizeScheduleValue($branch->working_days, 'Mon - Sat');
            $workingHours = $this->normalizeScheduleValue($branch->working_hours, '09:00 AM - 06:00 PM');
            $timingInfo = $this->resolveTimingStatus($workingDays, $workingHours);

            $isAuthorized = str_contains(strtolower($branch->name), 'authorized') ||
                            str_contains(strtolower($branch->name), strtolower($brandData['name']));

            $supportedBrands = $branchBrandMap[$branch->branch_id] ?? [];

            $items[] = [
                'branch_id' => $branch->branch_id,
                'name' => $branch->name,
                'provider_name' => $branch->provider?->business_name ?: $branch->name,
                'category_id' => $primaryCategory,
                'is_authorized' => $isAuthorized,
                'photo_url' => $photoUrl,
                'address' => $branch->address,
                'landmark' => $branch->landmark,
                'contact_number' => $branch->contact_number,
                'latitude' => $branch->latitude !== null ? (float)$branch->latitude : null,
                'longitude' => $branch->longitude !== null ? (float)$branch->longitude : null,
                'distance_km' => $distanceKm,
                'distance_text' => $distanceText,
                'rating' => $ratingData['average_rating'] ?? 0.0,
                'review_count' => $ratingData['review_count'] ?? 0,
                'working_days' => $workingDays,
                'working_hours' => $workingHours,
                'is_open' => $timingInfo['is_open'],
                'supported_brands' => $supportedBrands,
                'enabled_categories' => $enabled ?: [$primaryCategory],
            ];
        }

        usort($items, function ($a, $b) use ($sortBy) {
            if ($sortBy === 'rating') {
                return $b['rating'] <=> $a['rating'];
            }
            if ($a['distance_km'] === null && $b['distance_km'] === null) return 0;
            if ($a['distance_km'] === null) return 1;
            if ($b['distance_km'] === null) return -1;
            return $a['distance_km'] <=> $b['distance_km'];
        });

        // Pagination
        $page = max(1, (int)$request->query('page', 1));
        $perPage = max(1, min(50, (int)$request->query('per_page', 15)));
        $total = count($items);
        $pagedItems = array_values(array_slice($items, ($page - 1) * $perPage, $perPage));

        return response()->json([
            'success' => true,
            'data' => [
                'brand' => $brandData,
                'available_categories' => $availableCategories,
                'service_centres' => $pagedItems,
                'pagination' => [
                    'current_page' => $page,
                    'per_page' => $perPage,
                    'total' => $total,
                    'last_page' => max(1, (int) ceil($total / $perPage)),
                ]
            ]
        ]);
    }

    /**
     * Ensure provider_ratings has reply column
     */
    private function ensureProviderRatingsReplyColumn(): void
    {
        static $checked = false;
        if ($checked) return;

        if (Schema::hasTable('provider_ratings') && !Schema::hasColumn('provider_ratings', 'reply')) {
            try {
                Schema::table('provider_ratings', function (Blueprint $table) {
                    $table->text('reply')->nullable()->after('review_text');
                });
            } catch (\Throwable $e) {}
        }
        $checked = true;
    }

    /**
     * Ensure user_favorites table exists with correct schema and indices
     */
    private function ensureUserFavoritesTableExists(): void
    {
        if (!Schema::hasTable('user_favorites')) {
            Schema::create('user_favorites', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('user_id')->index();
                $table->string('branch_id')->index();
                $table->string('category_id')->index();
                $table->timestamps();

                $table->unique(['user_id', 'branch_id', 'category_id']);
            });
        }
    }

    /**
     * 6. GET /api/user/favorites
     */
    public function getFavorites(Request $request): JsonResponse
    {
        $this->ensureUserFavoritesTableExists();

        $user = $request->user();
        $favs = UserFavorite::where('user_id', $user->id)->get();

        $items = [];
        foreach ($favs as $f) {
            $branch = ProviderLocation::where('branch_id', $f->branch_id)->first();
            if ($branch) {
                $items[] = [
                    'id' => $f->id,
                    'branch_id' => $f->branch_id,
                    'category_id' => $f->category_id,
                    'branch_name' => $branch->name,
                    'address' => $branch->address,
                    'photo' => $this->getBranchCategoryPhoto($branch->provider_id, $branch->branch_id, $f->category_id),
                ];
            }
        }

        return response()->json([
            'success' => true,
            'data' => $items,
        ]);
    }

    /**
     * 7. POST /api/user/favorites/toggle
     */
    public function toggleFavorite(Request $request): JsonResponse
    {
        $this->ensureUserFavoritesTableExists();

        $request->validate([
            'branch_id' => 'required|string',
            'category_id' => 'required|string',
        ]);

        $user = $request->user();
        $branchId = $request->branch_id;
        $categoryId = $request->category_id;

        $existing = UserFavorite::where('user_id', $user->id)
            ->where('branch_id', $branchId)
            ->where('category_id', $categoryId)
            ->first();

        if ($existing) {
            $existing->delete();
            return response()->json([
                'success' => true,
                'is_favorite' => false,
                'message' => 'Removed from favorites',
            ]);
        }

        UserFavorite::create([
            'user_id' => $user->id,
            'branch_id' => $branchId,
            'category_id' => $categoryId,
        ]);

        return response()->json([
            'success' => true,
            'is_favorite' => true,
            'message' => 'Added to favorites',
        ]);
    }

    // ------------------------------------------------------------------------
    // Mechanics & Drivers Dedicated Endpoints
    // ------------------------------------------------------------------------

    /**
     * GET /api/user/mechanics/list
     */
    public function listMechanics(Request $request): JsonResponse
    {
        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $radiusKm = (float) $request->query('radius_km', 50);
        $search = trim((string) $request->query('search', ''));
        $vehicleType = strtolower(trim((string) $request->query('vehicle_type', '')));
        $availableOnly = filter_var($request->query('is_available', $request->query('online_only', false)), FILTER_VALIDATE_BOOLEAN);
        $sortBy = strtolower(trim((string) $request->query('sort_by', 'distance')));

        $mechanics = \App\Models\Mechanic::query()->get();
        $items = [];

        foreach ($mechanics as $m) {
            if ($availableOnly && !$m->is_online) {
                continue;
            }

            $spec = is_array($m->specialization_data) ? $m->specialization_data : (json_decode($m->specialization_data, true) ?: []);

            $distanceKm = null;
            if ($userLat !== null && $userLng !== null && $m->latitude !== null && $m->longitude !== null) {
                $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$m->latitude, (float)$m->longitude);
                if ($distanceKm > $radiusKm) {
                    continue;
                }
            }

            $formatted = $this->formatMechanicItem($m, $spec, $distanceKm);

            if ($search !== '') {
                $needle = mb_strtolower($search);
                $haystack = mb_strtolower(implode(' ', array_merge(
                    [$formatted['name'], $formatted['work_area'], $m->address, $formatted['specialization']],
                    $formatted['skills_list'],
                    $formatted['vehicle_categories']
                )));
                if (!str_contains($haystack, $needle)) {
                    continue;
                }
            }

            if ($vehicleType !== '' && $vehicleType !== 'all') {
                if (!$this->matchesVehicleTypeFilter($formatted['vehicle_categories'], $vehicleType, 'mechanic', $spec)) {
                    continue;
                }
            }

            $items[] = $formatted;
        }

        usort($items, function ($a, $b) use ($sortBy) {
            if ($sortBy === 'rating') {
                return $b['rating'] <=> $a['rating'];
            }
            if ($a['distance_km'] === null && $b['distance_km'] === null) return 0;
            if ($a['distance_km'] === null) return 1;
            if ($b['distance_km'] === null) return -1;
            return $a['distance_km'] <=> $b['distance_km'];
        });

        return response()->json([
            'success' => true,
            'message' => 'Mechanics retrieved successfully',
            'data' => [
                'total_count' => count($items),
                'items' => array_values($items),
            ],
        ]);
    }

    /**
     * GET /api/user/mechanics/{id}
     */
    public function getMechanicDetails(Request $request, string $id): JsonResponse
    {
        $m = \App\Models\Mechanic::find($id);
        if (!$m) {
            return response()->json(['success' => false, 'message' => 'Mechanic not found'], 404);
        }

        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $distanceKm = null;

        if ($userLat !== null && $userLng !== null && $m->latitude !== null && $m->longitude !== null) {
            $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$m->latitude, (float)$m->longitude);
        }

        $spec = is_array($m->specialization_data) ? $m->specialization_data : (json_decode($m->specialization_data, true) ?: []);

        return response()->json([
            'success' => true,
            'data' => $this->formatMechanicItem($m, $spec, $distanceKm),
        ]);
    }

    /**
     * GET /api/user/drivers/list
     */
    public function listDrivers(Request $request): JsonResponse
    {
        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $radiusKm = (float) $request->query('radius_km', 50);
        $search = trim((string) $request->query('search', ''));
        $vehicleType = strtolower(trim((string) $request->query('vehicle_type', '')));
        $availabilityFilter = strtolower(trim((string) $request->query('availability', '')));
        $availableOnly = filter_var($request->query('is_available', $request->query('online_only', false)), FILTER_VALIDATE_BOOLEAN);
        $sortBy = strtolower(trim((string) $request->query('sort_by', 'distance')));

        $drivers = \App\Models\Driver::query()->get();
        $items = [];

        foreach ($drivers as $d) {
            if ($availableOnly && !$d->is_online) {
                continue;
            }

            if ($availabilityFilter !== '' && $availabilityFilter !== 'all') {
                if (!str_contains(strtolower((string) $d->availability), $availabilityFilter)) {
                    continue;
                }
            }

            $distanceKm = null;
            if ($userLat !== null && $userLng !== null && $d->latitude !== null && $d->longitude !== null) {
                $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$d->latitude, (float)$d->longitude);
                if ($distanceKm > $radiusKm) {
                    continue;
                }
            }

            $formatted = $this->formatDriverItem($d, $distanceKm);

            if ($search !== '') {
                $needle = mb_strtolower($search);
                $haystack = mb_strtolower(implode(' ', array_merge(
                    [$formatted['name'], $formatted['work_area'], $d->address],
                    $formatted['services_offered'],
                    $formatted['vehicle_categories'],
                    $formatted['supported_brands']
                )));
                if (!str_contains($haystack, $needle)) {
                    continue;
                }
            }

            if ($vehicleType !== '' && $vehicleType !== 'all') {
                if (!$this->matchesVehicleTypeFilter($formatted['vehicle_categories'], $vehicleType, 'driver')) {
                    continue;
                }
            }

            $items[] = $formatted;
        }

        usort($items, function ($a, $b) use ($sortBy) {
            if ($sortBy === 'rating') {
                return $b['rating'] <=> $a['rating'];
            }
            if ($a['distance_km'] === null && $b['distance_km'] === null) return 0;
            if ($a['distance_km'] === null) return 1;
            if ($b['distance_km'] === null) return -1;
            return $a['distance_km'] <=> $b['distance_km'];
        });

        return response()->json([
            'success' => true,
            'message' => 'Drivers retrieved successfully',
            'data' => [
                'total_count' => count($items),
                'items' => array_values($items),
            ],
        ]);
    }

    /**
     * GET /api/user/drivers/{id}
     */
    public function getDriverDetails(Request $request, string $id): JsonResponse
    {
        $d = \App\Models\Driver::find($id);
        if (!$d) {
            return response()->json(['success' => false, 'message' => 'Driver not found'], 404);
        }

        $userLat = $request->query('latitude');
        $userLng = $request->query('longitude');
        $distanceKm = null;

        if ($userLat !== null && $userLng !== null && $d->latitude !== null && $d->longitude !== null) {
            $distanceKm = $this->calculateHaversineDistance((float)$userLat, (float)$userLng, (float)$d->latitude, (float)$d->longitude);
        }

        return response()->json([
            'success' => true,
            'data' => $this->formatDriverItem($d, $distanceKm),
        ]);
    }

    private function formatMechanicItem(\App\Models\Mechanic $m, array $spec, ?float $distanceKm): array
    {
        $distanceText = $distanceKm !== null ? (round($distanceKm, 1) . ' km away') : 'Nearby';
        if ($distanceKm !== null) {
            $mins = max(5, (int) round(($distanceKm / 30) * 60));
            $etaText = $mins <= 10 ? '5-10 mins' : ($mins <= 20 ? '15-20 mins' : "{$mins} mins");
        } else {
            $etaText = '15-20 mins';
        }

        $skills = $this->extractStringList($spec['skills'] ?? ($spec['primary_specializations'] ?? ($spec['service_types'] ?? [])));
        $specialization = $spec['specialization'] ?? (!empty($skills) ? $skills[0] : null);
        $rawExp = $spec['experience_years'] ?? ($spec['years_of_experience'] ?? null);
        $experience = $rawExp !== null && $rawExp !== '' ? (int) filter_var((string) $rawExp, FILTER_SANITIZE_NUMBER_INT) : null;
        $jobsCompleted = isset($spec['jobs_completed']) && $spec['jobs_completed'] !== '' ? (int) $spec['jobs_completed'] : null;

        $vehicleCategories = $this->extractStringList($spec['vehicle_categories'] ?? ($spec['vehicle_types'] ?? []));
        $workingDaysList = $this->extractStringList($spec['working_days'] ?? []);
        $workingDays = !empty($workingDaysList) ? implode(', ', $workingDaysList) : null;
        $workingHours = (!empty($spec['start_time']) && !empty($spec['end_time']))
            ? trim($spec['start_time']) . ' - ' . trim($spec['end_time'])
            : ($spec['working_hours'] ?? null);

        $ratingSummary = $this->getBranchRatingSummary((string) $m->id, 'mechanic', 0);

        return [
            'id' => (string) $m->id,
            'name' => $m->full_name,
            'rating' => $ratingSummary['average_rating'],
            'review_count' => $ratingSummary['review_count'],
            'experience_years' => $experience,
            'jobs_completed' => $jobsCompleted,
            'specialization' => $specialization,
            'skills_list' => $skills,
            'eta_text' => $etaText,
            'distance_km' => $distanceKm,
            'distance_text' => $distanceText,
            'is_available' => (bool) $m->is_online,
            'is_verified' => strtoupper((string) $m->status) === 'APPROVED',
            'photo_path' => $m->profile_image_path ? $this->formatStorageUrl($m->profile_image_path) : null,
            'work_area' => $m->work_area_name ?: $m->address,
            'languages' => is_array($m->languages) ? implode(', ', $m->languages) : ($m->languages ?: ''),
            'about_text' => $m->about_me ?: '',
            'vehicle_categories' => $vehicleCategories,
            'brands_experienced' => $this->extractStringList($spec['brands_experienced'] ?? []),
            'working_days' => $workingDays,
            'working_hours' => $workingHours,
            'contact_number' => $m->contact_number ?: $m->mobile_number,
            'whatsapp_number' => $m->whatsapp_number ?: $m->mobile_number,
        ];
    }

    private function formatDriverItem(\App\Models\Driver $d, ?float $distanceKm): array
    {
        $distanceText = $distanceKm !== null ? (round($distanceKm, 1) . ' km away') : 'Nearby';
        if ($distanceKm !== null) {
            $mins = max(5, (int) round(($distanceKm / 30) * 60));
            $etaText = $mins <= 10 ? '5-10 mins' : ($mins <= 20 ? '15-20 mins' : "{$mins} mins");
        } else {
            $etaText = '15-20 mins';
        }

        $ratingSummary = $this->getBranchRatingSummary((string) $d->id, 'driver', 0);
        $expStr = !empty($d->years_of_experience)
            ? (str_contains(strtolower((string) $d->years_of_experience), 'year') ? (string) $d->years_of_experience : "{$d->years_of_experience} Years Exp")
            : '';

        return [
            'id' => (string) $d->id,
            'name' => $d->full_name,
            'image_path' => $d->profile_image_path ? $this->formatStorageUrl($d->profile_image_path) : null,
            'rating' => $ratingSummary['average_rating'],
            'review_count' => $ratingSummary['review_count'],
            'distance_km' => $distanceKm,
            'distance_text' => $distanceText,
            'location_text' => $d->work_area_name ?: $d->address,
            'phone_number' => $d->contact_number ?: $d->mobile_number,
            'whatsapp_number' => $d->whatsapp_number ?: $d->mobile_number,
            'services_offered' => $this->extractStringList($d->services_offered ?? []),
            'is_open' => (bool) $d->is_online,
            'experience' => $expStr,
            'jobs_completed' => null,
            'work_area' => $d->work_area_name ?: $d->address,
            'languages' => is_array($d->languages) ? implode(', ', $d->languages) : ($d->languages ?: ''),
            'about_text' => $d->about_me ?: '',
            'eta_text' => $etaText,
            'is_verified' => strtoupper((string) $d->status) === 'APPROVED',
            'age' => $d->age !== null ? (string) $d->age : '',
            'vehicle_type' => '',
            'status_text' => $d->is_online ? 'Available' : 'Offline',
            'vehicle_categories' => $this->extractStringList($d->vehicle_categories ?? []),
            'working_days' => null,
            'working_hours' => null,
            'supported_brands' => $this->extractStringList($d->brands_experienced ?? []),
            'gender' => $d->gender ?: '',
            'availability_type' => $d->availability ?: '',
        ];
    }

    private function normalizeCategorySlug(string $category): string
    {
        $slug = str_replace('-', '_', strtolower(trim($category)));
        return $slug === 'marketplace' ? 'market_place' : $slug;
    }

    private function branchSupportsCategory(ProviderLocation $branch, string $category): bool
    {
        $target = $this->normalizeCategorySlug($category);
        $enabled = is_array($branch->enabled_service_category_ids) ? $branch->enabled_service_category_ids : [];
        foreach ($enabled as $cat) {
            if ($this->normalizeCategorySlug((string) $cat) === $target) {
                return true;
            }
        }
        return false;
    }

    private function getBranchCategoryServiceData(ProviderLocation $branch, string $category): array
    {
        $category = $this->normalizeCategorySlug($category);
        $modelClass = $this->categoryModelMap[$category] ?? null;
        if (!$modelClass || !class_exists($modelClass)) {
            return [];
        }

        $detailRow = $modelClass::where('provider_id', $branch->provider_id)
            ->where(function ($q) use ($branch) {
                $q->where('branch_id', $branch->branch_id)
                  ->orWhere('branch_id', (string) $branch->id);
            })
            ->first();

        if (!$detailRow && $branch->is_primary) {
            $detailRow = $modelClass::where('provider_id', $branch->provider_id)
                ->whereNull('branch_id')
                ->first();
        }

        if (!$detailRow) {
            return [];
        }

        $rawServiceData = $detailRow->service_data;
        $serviceData = is_string($rawServiceData)
            ? (json_decode($rawServiceData, true) ?: [])
            : (is_array($rawServiceData) ? $rawServiceData : []);

        $mergeAttrs = [
            'about', 'years_of_experience', 'customers_served', 'service_radius', 'service_area',
            'vehicles_supported', 'vehicles_serviced', 'brands_supported', 'brands', 'payment_methods',
            'available_fuel_types', 'fuel_types', 'station_highlights', 'amenities', 'station_amenities',
            'popular_vehicles', 'taxi_vehicles', 'total_ev_slots', 'available_ev_slots', 'total_slots',
            'total_parking_slots', 'available_slots', 'available_parking_slots', 'available_vehicle_types',
            'available_car_types', 'available_bike_types', 'popular_cars', 'popular_bikes', 'car_rental',
            'bike_rental', 'ambulance_types', 'is_licensed', 'is_insured', 'has_24x7_live_support',
            'no_hidden_charges', 'is_registered', 'has_expert_staff', 'cctv_live_support_available',
        ];
        foreach ($mergeAttrs as $attr) {
            if (!isset($serviceData[$attr]) && isset($detailRow->$attr) && $detailRow->$attr !== null) {
                $serviceData[$attr] = $detailRow->$attr;
            }
        }

        return $serviceData;
    }

    private function extractStringList($raw): array
    {
        if ($raw === null || $raw === '') {
            return [];
        }
        if (is_string($raw)) {
            $decoded = json_decode($raw, true);
            $arr = is_array($decoded) ? $decoded : array_map('trim', explode(',', $raw));
        } elseif (is_array($raw)) {
            $arr = $raw;
        } else {
            return [];
        }

        $out = [];
        foreach ($arr as $item) {
            if (is_scalar($item) && !is_bool($item)) {
                $s = trim((string) $item);
                if ($s !== '') {
                    $out[] = $s;
                }
            }
        }
        return array_values(array_unique($out));
    }

    private function extractBranchVehicleTypes(array $serviceData, string $category): array
    {
        if ($category === 'rental') {
            $carRental = is_array($serviceData['car_rental'] ?? null) ? $serviceData['car_rental'] : (is_string($serviceData['car_rental'] ?? null) ? (json_decode($serviceData['car_rental'], true) ?: []) : []);
            $bikeRental = is_array($serviceData['bike_rental'] ?? null) ? $serviceData['bike_rental'] : (is_string($serviceData['bike_rental'] ?? null) ? (json_decode($serviceData['bike_rental'], true) ?: []) : []);
            $cars = $this->extractStringList($carRental['available_car_types'] ?? ($serviceData['available_car_types'] ?? []));
            $bikes = $this->extractStringList($bikeRental['available_bike_types'] ?? ($serviceData['available_bike_types'] ?? []));
            return array_values(array_unique(array_merge(
                $cars,
                $bikes,
                $this->extractStringList($serviceData['available_vehicle_types'] ?? ($serviceData['vehicles_supported'] ?? []))
            )));
        }

        return array_values(array_unique(array_merge(
            $this->extractStringList($serviceData['vehicles_supported'] ?? []),
            $this->extractStringList($serviceData['vehicles_serviced'] ?? []),
            $this->extractStringList($serviceData['available_vehicle_types'] ?? []),
            $this->extractStringList($serviceData['vehicle_types'] ?? []),
            $this->extractStringList($serviceData['accepted_vehicle_types'] ?? [])
        )));
    }

    private function resolveRentalCategory(array $serviceData, array $vehicleTypes): ?string
    {
        $carRental = is_array($serviceData['car_rental'] ?? null) ? $serviceData['car_rental'] : (is_string($serviceData['car_rental'] ?? null) ? (json_decode($serviceData['car_rental'], true) ?: []) : []);
        $bikeRental = is_array($serviceData['bike_rental'] ?? null) ? $serviceData['bike_rental'] : (is_string($serviceData['bike_rental'] ?? null) ? (json_decode($serviceData['bike_rental'], true) ?: []) : []);

        $hasCars = !empty($carRental['available_car_types']) || !empty($carRental['popular_rental_cars']) || !empty($carRental['popular_cars']) || !empty($serviceData['available_car_types']) || !empty($serviceData['popular_cars']);
        $hasBikes = !empty($bikeRental['available_bike_types']) || !empty($bikeRental['popular_rental_bikes']) || !empty($bikeRental['popular_bikes']) || !empty($serviceData['available_bike_types']) || !empty($serviceData['popular_bikes']);

        if (!$hasCars || !$hasBikes) {
            foreach ($vehicleTypes as $vt) {
                $l = strtolower($vt);
                if (str_contains($l, 'bike') || str_contains($l, 'two wheeler') || str_contains($l, 'scooter') || str_contains($l, 'motorcycle')) {
                    $hasBikes = true;
                }
                if (str_contains($l, 'car') || str_contains($l, 'four wheeler') || str_contains($l, 'sedan') || str_contains($l, 'suv') || str_contains($l, 'hatchback')) {
                    $hasCars = true;
                }
            }
        }

        if ($hasCars && $hasBikes) return 'both';
        if ($hasCars) return 'car';
        if ($hasBikes) return 'bike';
        return null;
    }

    private function matchesVehicleTypeFilter(array $vehicleTypes, string $filter, string $category, array $serviceData = []): bool
    {
        $f = strtolower(trim($filter));
        if ($f === '' || $f === 'all') {
            return true;
        }

        if ($category === 'rental') {
            $rentalCat = $this->resolveRentalCategory($serviceData, $vehicleTypes);
            if ($rentalCat === 'both') return true;
            if ($rentalCat !== null && $f === $rentalCat) return true;
        }

        $bikeTerms = ['bike', 'two wheeler', 'two-wheeler', '2 wheeler', 'scooter', 'cruiser', 'motorcycle', 'moped', 'commuter', 'sports'];
        $carTerms = ['car', 'four wheeler', 'four-wheeler', '4 wheeler', 'hatchback', 'sedan', 'suv', 'muv', 'van', 'luxury'];

        foreach ($vehicleTypes as $vt) {
            $l = strtolower($vt);
            if (str_contains($l, $f) || str_contains($f, $l)) {
                return true;
            }
            if (in_array($f, ['bike', 'two wheeler', 'two_wheeler', '2w'], true)) {
                foreach ($bikeTerms as $term) {
                    if (str_contains($l, $term)) return true;
                }
            }
            if (in_array($f, ['car', 'four wheeler', 'four_wheeler', '4w'], true)) {
                foreach ($carTerms as $term) {
                    if (str_contains($l, $term)) return true;
                }
            }
        }

        return false;
    }

    private function normalizeScheduleValue($raw, string $fallback): string
    {
        if ($raw === null) {
            return $fallback;
        }
        if (is_array($raw)) {
            $flat = array_values(array_filter(array_map('trim', array_map('strval', $raw))));
            return !empty($flat) ? implode(', ', $flat) : $fallback;
        }
        $str = trim((string) $raw);
        if ($str === '') {
            return $fallback;
        }
        $decoded = json_decode($str, true);
        if (json_last_error() === JSON_ERROR_NONE) {
            if (is_array($decoded)) {
                $flat = array_values(array_filter(array_map('trim', array_map('strval', $decoded))));
                return !empty($flat) ? implode(', ', $flat) : $fallback;
            }
            if (is_string($decoded) && trim($decoded) !== '') {
                return trim($decoded);
            }
        }
        return trim($str, "\"' ");
    }

    private function calculateHaversineDistance(float $lat1, float $lon1, float $lat2, float $lon2): float
    {
        $earthRadius = 6371; // km
        $dLat = deg2rad($lat2 - $lat1);
        $dLon = deg2rad($lon2 - $lon1);
        $a = sin($dLat / 2) * sin($dLat / 2) +
             cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
             sin($dLon / 2) * sin($dLon / 2);
        $c = 2 * atan2(sqrt($a), sqrt(1 - $a));
        return $earthRadius * $c;
    }

    private function resolveTimingStatus($workingDays, $workingHours): array
    {
        $daysStr = $this->normalizeScheduleValue($workingDays, '');
        $hoursStr = $this->normalizeScheduleValue($workingHours, '');

        if ($hoursStr === '') {
            return ['is_open' => true, 'closes_at_text' => 'Open Today'];
        }

        if (str_contains(strtolower($hoursStr), '24 hour') || str_contains(strtolower($hoursStr), '24/7') || str_contains(strtolower($hoursStr), '24x7')) {
            return ['is_open' => true, 'closes_at_text' => 'Open 24 Hours'];
        }

        $parts = explode('-', $hoursStr);
        if (count($parts) === 2) {
            $opensAt = trim($parts[0]);
            $closesAt = trim($parts[1]);
            $isOpen = true;

            try {
                $now = \Carbon\Carbon::now('Asia/Kolkata');
                $openTime = \Carbon\Carbon::parse($now->format('Y-m-d') . ' ' . $opensAt, 'Asia/Kolkata');
                $closeTime = \Carbon\Carbon::parse($now->format('Y-m-d') . ' ' . $closesAt, 'Asia/Kolkata');
                if ($closeTime->lessThanOrEqualTo($openTime)) {
                    $closeTime->addDay();
                }
                $isOpen = $now->between($openTime, $closeTime);
            } catch (\Throwable $e) {
                $isOpen = true;
            }

            return [
                'is_open' => $isOpen,
                'closes_at_text' => $isOpen ? "Closes at {$closesAt}" : "Opens at {$opensAt}",
            ];
        }

        return ['is_open' => true, 'closes_at_text' => 'Open Today'];
    }

    private function getBranchRatingSummary(string $branchId, string $category, int $providerId): array
    {
        $hasCatCol = Schema::hasColumn('provider_ratings', 'category_id');

        // Strictly branch-scoped query
        $query = ProviderRating::where('branch_id', $branchId);

        if ($category && $category !== 'general' && $hasCatCol) {
            $query->where(function ($q) use ($category) {
                $q->where('category_id', $category)->orWhereNull('category_id');
            });
        }

        $ratings = $query->get();

        if ($ratings->isEmpty()) {
            return [
                'average_rating' => 0.0,
                'review_count' => 0,
                'distribution' => [
                    'five_star' => 0,
                    'four_star' => 0,
                    'three_star' => 0,
                    'two_star' => 0,
                    'one_star' => 0,
                ],
            ];
        }

        $totalCount = $ratings->count();
        $avg = round($ratings->avg('rating'), 1);

        // Calculate actual star distribution percentages
        $starCounts = [
            5 => 0,
            4 => 0,
            3 => 0,
            2 => 0,
            1 => 0,
        ];

        foreach ($ratings as $r) {
            $star = (int) round($r->rating);
            if ($star >= 5) $starCounts[5]++;
            elseif ($star === 4) $starCounts[4]++;
            elseif ($star === 3) $starCounts[3]++;
            elseif ($star === 2) $starCounts[2]++;
            else $starCounts[1]++;
        }

        return [
            'average_rating' => $avg,
            'review_count' => $totalCount,
            'distribution' => [
                'five_star' => round(($starCounts[5] / $totalCount) * 100),
                'four_star' => round(($starCounts[4] / $totalCount) * 100),
                'three_star' => round(($starCounts[3] / $totalCount) * 100),
                'two_star' => round(($starCounts[2] / $totalCount) * 100),
                'one_star' => round(($starCounts[1] / $totalCount) * 100),
            ],
        ];
    }

    private function getRecentReviewsPreview(string $branchId, string $category, int $providerId): array
    {
        $hasCatCol = Schema::hasColumn('provider_ratings', 'category_id');

        // Strictly branch-scoped (and category-scoped when column exists) query
        $query = ProviderRating::where('branch_id', $branchId);

        if ($category && $category !== 'general' && $hasCatCol) {
            $query->where(function ($q) use ($category) {
                $q->where('category_id', $category)->orWhereNull('category_id');
            });
        }

        $reviews = $query->with('customer')->orderBy('created_at', 'desc')->take(3)->get();

        if ($reviews->isEmpty()) {
            return [];
        }

        return $reviews->map(function ($r) {
            $customer = $r->customer;
            $userName = null;
            if ($customer && !empty($customer->name) && $customer->name !== 'Provider User') {
                $userName = $customer->name;
            } elseif (!empty($r->customer_name) && $r->customer_name !== 'Provider User') {
                $userName = $r->customer_name;
            } elseif ($customer && !empty($customer->name)) {
                $userName = $customer->name;
            } else {
                $userName = $r->customer_name ?: 'Customer';
            }

            return [
                'id' => (string)$r->id,
                'user_name' => $userName,
                'customer_name' => $userName,
                'rating' => (float)$r->rating,
                'date_text' => $r->created_at->diffForHumans(),
                'comment' => $r->review_text ?: 'Great experience!',
                'reply' => $r->reply ?? null,
            ];
        })->toArray();
    }

    private function getBranchCategoryPhotoGallery(int $providerId, string $branchId, string $category): array
    {
        $gallery = [];
        $provider = Provider::find($providerId);
        if (!$provider) return $gallery;

        $key = "{$branchId}:{$category}";

        // 1. Check main_photos for this branch & category
        if (is_array($provider->main_photos) && isset($provider->main_photos[$key])) {
            $gallery[] = $this->formatStorageUrl($provider->main_photos[$key]);
        }

        // 2. Check work_photos for this branch & category (exact key or category prefix like repair)
        if (is_array($provider->work_photos)) {
            // Exact match
            if (isset($provider->work_photos[$key]) && is_array($provider->work_photos[$key])) {
                foreach ($provider->work_photos[$key] as $w) {
                    $gallery[] = $this->formatStorageUrl($w);
                }
            }

            // Check aliases/related work photo keys for this branch (e.g. workshop uses repair, repair_0, repair_1)
            $aliases = [$category];
            if ($category === 'workshop') {
                $aliases = ['workshop', 'repair', 'repair_0', 'repair_1'];
            }

            foreach ($aliases as $alias) {
                $aliasKey = "{$branchId}:{$alias}";
                if ($aliasKey !== $key && isset($provider->work_photos[$aliasKey]) && is_array($provider->work_photos[$aliasKey])) {
                    foreach ($provider->work_photos[$aliasKey] as $w) {
                        $gallery[] = $this->formatStorageUrl($w);
                    }
                }
            }
        }

        // 3. Fallback: If no category-specific main photo was uploaded yet, check other photos uploaded for this branch
        if (empty($gallery) && is_array($provider->main_photos)) {
            foreach ($provider->main_photos as $k => $path) {
                if (str_starts_with($k, "{$branchId}:")) {
                    $gallery[] = $this->formatStorageUrl($path);
                    break;
                }
            }
        }

        return array_values(array_unique($gallery));
    }

    private function getBranchCategoryPhoto(int $providerId, string $branchId, string $category): ?string
    {
        $gallery = $this->getBranchCategoryPhotoGallery($providerId, $branchId, $category);
        return !empty($gallery) ? $gallery[0] : null;
    }

    private function formatStorageUrl(string $path): string
    {
        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            // Strip accidental /public/ segment on live shared hosting setups
            return str_replace('/public/storage/', '/storage/app/public/', $path);
        }

        $cleanPath = ltrim($path, '/');
        // Handle files located in storage
        if (app()->environment('production') || str_contains(config('app.url', ''), 'relaxplzz.com') || (request()->header('host') && str_contains(request()->header('host'), 'relaxplzz.com'))) {
            return 'https://relaxplzz.com/yatracare/storage/app/public/' . $cleanPath;
        }

        return asset('storage/' . $cleanPath);
    }

    private function getServicesSummary(int $providerId, string $branchId, string $category): string
    {
        $services = ProviderService::where('provider_id', $providerId)
            ->where(function ($q) use ($branchId) {
                $q->where('branch_id', $branchId)
                  ->orWhereNull('branch_id')
                  ->orWhere('branch_id', '');
            })
            ->with(['service.category'])
            ->get();

        $names = $services->filter(function ($ps) use ($category) {
            if (!$ps->service) return false;
            $catSlug = $ps->service->category ? $ps->service->category->slug : $ps->service->category_id;
            return (string)$catSlug === (string)$category;
        })->map(function ($ps) {
            return $ps->service->name;
        })->values()->take(3)->toArray();

        return !empty($names) ? implode(', ', $names) : $this->getCategoryDisplayName($category);
    }

    private function getOfferedCatalogServices(int $providerId, string $branchId, string $category): array
    {
        $services = ProviderService::where('provider_id', $providerId)
            ->where(function ($q) use ($branchId) {
                $q->where('branch_id', $branchId)
                  ->orWhereNull('branch_id')
                  ->orWhere('branch_id', '');
            })
            ->with(['service.category'])
            ->get();

        // Icon name mapping helper based on service name / slug
        $resolveServiceIcon = function ($service) {
            if (!$service) return null;
            if (!empty($service->image)) {
                return $this->formatStorageUrl($service->image);
            }
            if (!empty($service->icon_svg_path)) {
                return $this->formatStorageUrl($service->icon_svg_path);
            }

            $name = strtolower($service->name);
            if (str_contains($name, 'ac')) return url('/icons/services/ac_icon.svg');
            if (str_contains($name, 'engine')) return url('/icons/services/engine.svg');
            if (str_contains($name, 'tyre') || str_contains($name, 'puncture')) return url('/icons/services/tyre.svg');
            if (str_contains($name, 'battery')) return url('/icons/services/battery.svg');
            if (str_contains($name, 'electrical')) return url('/icons/services/electrical.svg');
            if (str_contains($name, 'wash') || str_contains($name, 'clean')) return url('/icons/services/car_wash.svg');
            if (str_contains($name, 'oil')) return url('/icons/services/oil%20change.svg');
            if (str_contains($name, 'parking')) return url('/icons/services/covered%20parking.svg');
            if (str_contains($name, 'cctv')) return url('/icons/services/cctv.svg');
            if (str_contains($name, 'towing')) return url('/icons/services/car_toeing.svg');
            if (str_contains($name, 'coating') || str_contains($name, 'ceramic')) return url('/icons/services/ceramic.svg');
            if (str_contains($name, 'ppf') || str_contains($name, 'paint')) return url('/icons/services/ppf.svg');
            if (str_contains($name, 'ambulance')) return url('/icons/services/ambulance.svg');

            return url('/icons/services/services.svg');
        };

        $list = [];
        foreach ($services as $ps) {
            if (!$ps->service) continue;
            $catSlug = $ps->service->category ? $ps->service->category->slug : $ps->service->category_id;
            if ((string)$catSlug === (string)$category) {
                $list[] = [
                    'id' => (string) $ps->service_id,
                    'name' => $ps->service->name,
                    'icon_url' => $resolveServiceIcon($ps->service),
                ];
            }
        }
        return $list;
    }

    private function buildCategorySpecificData(string $category, array $serviceData, ProviderLocation $branch): array
    {
        // Notice: price matrix / "starts from" is omitted per user instruction
        switch ($category) {
            case 'ev_charging':
                $available = isset($serviceData['available_ev_slots']) && $serviceData['available_ev_slots'] !== ''
                    ? (int)$serviceData['available_ev_slots']
                    : (isset($serviceData['available_slots']) && $serviceData['available_slots'] !== '' ? (int)$serviceData['available_slots'] : null);

                $total = isset($serviceData['total_ev_slots']) && $serviceData['total_ev_slots'] !== ''
                    ? (int)$serviceData['total_ev_slots']
                    : (isset($serviceData['total_slots']) && $serviceData['total_slots'] !== '' ? (int)$serviceData['total_slots'] : null);

                // If total was not explicitly provided, but available_ev_slots was (provider entered capacity)
                if ($total === null && $available !== null) {
                    $total = $available;
                }

                if ($available !== null && $total !== null && $total !== $available) {
                    $slotsText = "{$available} Available / {$total} Total";
                } elseif ($total !== null) {
                    $slotsText = "Total {$total} Slots";
                } elseif ($available !== null) {
                    $slotsText = "{$available} Slots Available";
                } else {
                    $slotsText = null;
                }

                return [
                    'total_slots' => $total,
                    'available_slots' => ($total !== null && $available === $total) ? null : $available,
                    'slots_text' => $slotsText,
                    'amenities' => $serviceData['amenities'] ?? ($serviceData['station_amenities'] ?? []),
                    'station_highlights' => $serviceData['station_highlights'] ?? ($serviceData['highlights'] ?? []),
                    'connectors_available' => $serviceData['connectors_available'] ?? [],
                ];

            case 'parking':
                $total = isset($serviceData['total_parking_slots']) && $serviceData['total_parking_slots'] !== ''
                    ? (int)$serviceData['total_parking_slots']
                    : (isset($serviceData['total_slots']) && $serviceData['total_slots'] !== '' ? (int)$serviceData['total_slots'] : null);
                $available = isset($serviceData['available_slots']) && $serviceData['available_slots'] !== ''
                    ? (int)$serviceData['available_slots']
                    : (isset($serviceData['available_parking_slots']) && $serviceData['available_parking_slots'] !== '' ? (int)$serviceData['available_parking_slots'] : null);

                if ($available !== null && $total !== null && $total !== $available) {
                    $slotsText = "{$available} Slots Available / {$total} Total";
                } elseif ($total !== null) {
                    $slotsText = "Total {$total} Slots";
                } elseif ($available !== null) {
                    $slotsText = "{$available} Slots Available";
                } else {
                    $slotsText = null;
                }

                return [
                    'total_slots' => $total,
                    'total_parking_slots' => $total,
                    'available_slots' => $available,
                    'available_parking_slots' => $available,
                    'slots_text' => $slotsText,
                    'amenities' => $serviceData['amenities'] ?? [],
                    'station_highlights' => $serviceData['station_highlights'] ?? [],
                ];

            case 'fuel':
                $fuelTypes = $serviceData['available_fuel_types'] 
                    ?? ($serviceData['fuel_types'] ?? []);
                $amenities = $serviceData['station_amenities'] 
                    ?? ($serviceData['amenities'] ?? []);
                $highlights = $serviceData['station_highlights'] 
                    ?? ($serviceData['highlights'] ?? []);
                $preorder = $serviceData['pre_order_fuel_available'] 
                    ?? ($serviceData['reorder_fuel_available'] ?? false);

                return [
                    'available_fuel_types' => is_array($fuelTypes) ? array_values(array_unique(array_filter($fuelTypes))) : (is_string($fuelTypes) ? (json_decode($fuelTypes, true) ?: [$fuelTypes]) : []),
                    'preorder_fuel_available' => (bool)$preorder,
                    'amenities' => is_array($amenities) ? array_values(array_unique(array_filter($amenities))) : (is_string($amenities) ? (json_decode($amenities, true) ?: [$amenities]) : []),
                    'station_highlights' => is_array($highlights) ? array_values(array_unique(array_filter($highlights))) : (is_string($highlights) ? (json_decode($highlights, true) ?: [$highlights]) : []),
                    'highlights' => is_array($highlights) ? array_values(array_unique(array_filter($highlights))) : (is_string($highlights) ? (json_decode($highlights, true) ?: [$highlights]) : []),
                ];

            case 'towing':
                $radiusRaw = $serviceData['service_radius'] ?? ($serviceData['service_area'] ?? null);
                return [
                    'service_radius_km' => $radiusRaw !== null ? (int) filter_var((string) $radiusRaw, FILTER_SANITIZE_NUMBER_INT) : null,
                    'is_licensed' => (bool)($serviceData['valid_commercial_towing_license'] ?? ($serviceData['commercial_towing_licence'] ?? ($serviceData['is_licensed'] ?? false))),
                    'is_insured' => (bool)($serviceData['fully_insured_transit_service'] ?? ($serviceData['fully_insured_transit'] ?? ($serviceData['is_insured'] ?? false))),
                    'has_24x7_live_support' => (bool)($serviceData['live_support_24x7'] ?? ($serviceData['has_24x7_live_support'] ?? false)),
                    'no_hidden_charges' => (bool)($serviceData['no_hidden_charges_guarantee'] ?? ($serviceData['no_hidden_charges'] ?? false)),
                ];

            case 'taxi_service':
                $availableTypes = $this->extractStringList($serviceData['vehicle_types'] ?? ($serviceData['available_vehicle_types'] ?? []));
                $supportedServices = $this->extractStringList($serviceData['supported_services'] ?? ($serviceData['services_offered'] ?? []));
                $defaultVehicleType = $availableTypes[0] ?? '';

                $rawVehicles = $serviceData['taxi_vehicles'] ?? ($serviceData['taxi_fleet_cars'] ?? ($serviceData['car_fleet_data'] ?? []));
                if (is_string($rawVehicles)) {
                    $rawVehicles = json_decode($rawVehicles, true) ?: [];
                }
                $formattedCars = [];
                if (is_array($rawVehicles)) {
                    foreach ($rawVehicles as $idx => $v) {
                        if (is_array($v)) {
                            $rawSeats = $v['seating_capacity'] ?? ($v['seats'] ?? null);
                            $rawImg = $v['image_path'] ?? ($v['image_url'] ?? null);
                            $formattedCars[] = [
                                'id' => $v['id'] ?? ('tv_' . ($idx + 1)),
                                'name' => $v['name'] ?? ($v['model_name'] ?? ''),
                                'model_name' => $v['model_name'] ?? ($v['name'] ?? ''),
                                'license_plate' => $v['license_plate'] ?? ($v['car_number'] ?? ''),
                                'category' => $v['category'] ?? ($v['vehicle_type'] ?? $defaultVehicleType),
                                'seating_capacity' => ($rawSeats !== null && $rawSeats !== '') ? (int) $rawSeats : null,
                                'color' => $v['color'] ?? '',
                                'is_available' => (bool)($v['is_available'] ?? true),
                                'image_path' => is_string($rawImg) && trim($rawImg) !== '' ? $this->formatStorageUrl(trim($rawImg)) : null,
                            ];
                        } elseif (is_string($v) && trim($v) !== '') {
                            $formattedCars[] = [
                                'id' => 'tv_' . ($idx + 1),
                                'name' => trim($v),
                                'model_name' => trim($v),
                                'license_plate' => '',
                                'category' => $defaultVehicleType,
                                'seating_capacity' => null,
                                'color' => '',
                                'is_available' => true,
                                'image_path' => null,
                            ];
                        }
                    }
                }

                return [
                    'fleet_vehicles' => $formattedCars,
                    'taxi_vehicles' => $formattedCars,
                    'vehicles' => $formattedCars,
                    'available_vehicle_types' => $availableTypes,
                    'supported_services' => $supportedServices,
                ];

            case 'rental':
                $carRental = $serviceData['car_rental'] ?? ($serviceData['car_rental_config'] ?? []);
                if (is_string($carRental)) { $carRental = json_decode($carRental, true) ?: []; }
                $bikeRental = $serviceData['bike_rental'] ?? ($serviceData['bike_rental_config'] ?? []);
                if (is_string($bikeRental)) { $bikeRental = json_decode($bikeRental, true) ?: []; }

                $popularCars = $carRental['popular_rental_cars']
                    ?? ($carRental['popular_cars']
                    ?? ($serviceData['popular_rental_cars']
                    ?? ($serviceData['popular_cars'] ?? [])));
                if (is_string($popularCars)) { $popularCars = json_decode($popularCars, true) ?: []; }

                $popularBikes = $bikeRental['popular_rental_bikes']
                    ?? ($bikeRental['popular_bikes']
                    ?? ($serviceData['popular_rental_bikes']
                    ?? ($serviceData['popular_bikes'] ?? [])));
                if (is_string($popularBikes)) { $popularBikes = json_decode($popularBikes, true) ?: []; }

                $carTypes = $this->extractStringList($carRental['available_car_types'] ?? ($serviceData['available_car_types'] ?? []));
                $bikeTypes = $this->extractStringList($bikeRental['available_bike_types'] ?? ($serviceData['available_bike_types'] ?? []));

                $deliveryAvailable = (bool)($carRental['doorstep_car_delivery_available']
                    ?? ($bikeRental['doorstep_bike_delivery_available']
                    ?? ($serviceData['doorstep_car_delivery_available']
                    ?? ($serviceData['doorstep_bike_delivery_available']
                    ?? ($serviceData['car_delivery_available']
                    ?? ($serviceData['delivery_available'] ?? false))))));

                $mergedAvailTypes = array_values(array_unique(array_filter(array_merge($carTypes, $bikeTypes))));

                return [
                    'delivery_available' => $deliveryAvailable,
                    'available_car_types' => $carTypes,
                    'available_bike_types' => $bikeTypes,
                    'available_vehicle_types' => $mergedAvailTypes,
                    'popular_cars' => is_array($popularCars) ? array_values($popularCars) : [],
                    'popular_rental_cars' => is_array($popularCars) ? array_values($popularCars) : [],
                    'popular_bikes' => is_array($popularBikes) ? array_values($popularBikes) : [],
                    'popular_rental_bikes' => is_array($popularBikes) ? array_values($popularBikes) : [],
                ];

            case 'vehicle_scrap':
                $scrapRadiusRaw = $serviceData['pickup_radius'] ?? ($serviceData['service_radius'] ?? ($serviceData['service_area'] ?? null));
                $scrapRadius = $scrapRadiusRaw !== null ? (int) filter_var((string) $scrapRadiusRaw, FILTER_SANITIZE_NUMBER_INT) : null;
                $isRegistered = (bool)($serviceData['government_registered_facility'] ?? ($serviceData['govt_registered_facility'] ?? ($serviceData['is_registered'] ?? false)));
                $isPickup = (bool)($serviceData['is_pickup_available'] ?? ($serviceData['free_pickup'] ?? ($scrapRadius !== null)));
                $expertStaff = $serviceData['expert_staff'] ?? (!empty($serviceData['expert_staff_technicians']) || !empty($serviceData['has_expert_staff']) ? 'Certified Evaluators' : null);

                return [
                    'is_registered_rvsf' => $isRegistered,
                    'is_pickup_available' => $isPickup,
                    'pickup_radius_km' => $scrapRadius,
                    'expert_staff' => $expertStaff,
                    'licence_verified' => (bool)($serviceData['license_verified'] ?? ($serviceData['licence_verified'] ?? false)),
                    'live_support_24x7' => (bool)($serviceData['live_support_24x7'] ?? false),
                    'no_hidden_charges' => (bool)($serviceData['no_hidden_charges_guarantee'] ?? ($serviceData['no_hidden_charges'] ?? false)),
                ];

            case 'ambulance':
                $ambTypes = $this->extractStringList($serviceData['ambulance_types'] ?? ($serviceData['ambulance_type'] ?? []));
                $ambRadiusRaw = $serviceData['service_radius'] ?? ($serviceData['service_area'] ?? null);
                return [
                    'ambulance_type' => $ambTypes,
                    'service_radius_km' => $ambRadiusRaw !== null ? (int) filter_var((string) $ambRadiusRaw, FILTER_SANITIZE_NUMBER_INT) : null,
                    'emergency_hotline' => $branch->contact_number,
                    'oxygen_supported' => isset($serviceData['oxygen_supported']) ? (bool)$serviceData['oxygen_supported'] : null,
                    'icu_available' => isset($serviceData['icu_available']) ? (bool)$serviceData['icu_available'] : null,
                    'ventilator_available' => isset($serviceData['ventilator_available']) ? (bool)$serviceData['ventilator_available'] : null,
                    'is_24x7_active' => (bool)($serviceData['live_support_24x7'] ?? ($branch->is_24x7_available ?? false)),
                ];

            case 'vehicle_care':
                return [
                    'cctv_live_support_available' => (bool)($serviceData['cctv_live_support_available'] ?? false),
                ];

            case 'market_place':
            case 'marketplace':
                $popular = $serviceData['popular_vehicles'] ?? ($serviceData['popular_cars'] ?? []);
                $availTypes = $serviceData['available_vehicle_types'] ?? ($serviceData['vehicle_types'] ?? []);
                if (is_string($availTypes)) { $availTypes = json_decode($availTypes, true) ?: [$availTypes]; }
                return [
                    'popular_vehicles' => is_array($popular) ? $popular : (json_decode($popular, true) ?: []),
                    'popular_cars' => is_array($popular) ? $popular : (json_decode($popular, true) ?: []),
                    'available_vehicle_types' => is_array($availTypes) ? array_values(array_unique(array_filter($availTypes))) : [],
                ];

            default:
                return $serviceData;
        }
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: User Profile & Personal Info
    |--------------------------------------------------------------------------
    */
    private function ensureUserProfileColumns(): void
    {
        static $checked = false;
        if ($checked) {
            return;
        }

        if (Schema::hasTable('users')) {
            try {
                Schema::table('users', function (Blueprint $table) {
                    if (!Schema::hasColumn('users', 'mobile')) {
                        $table->string('mobile', 20)->nullable()->after('email');
                    }
                    if (!Schema::hasColumn('users', 'avatar')) {
                        $table->string('avatar')->nullable()->after('email');
                    }
                    if (!Schema::hasColumn('users', 'date_of_birth')) {
                        $table->date('date_of_birth')->nullable()->after('avatar');
                    }
                    if (!Schema::hasColumn('users', 'gender')) {
                        $table->string('gender', 20)->nullable()->after('date_of_birth');
                    }
                });
            } catch (\Throwable $e) {}
        }
        $checked = true;
    }

    public function getProfile(Request $request): JsonResponse
    {
        $this->ensureUserProfileColumns();
        $user = $request->user();

        // 1. Resolve mobile accurately (from users.mobile or from auth email pattern)
        $mobile = $user->mobile;
        if (empty($mobile) && str_contains((string)$user->email, '@')) {
            $prefix = explode('@', $user->email)[0];
            if (preg_match('/^[0-9]+$/', $prefix)) {
                $mobile = $prefix;
            }
        }

        $avatarUrl = null;
        if (!empty($user->avatar)) {
            $avatarUrl = $this->formatStorageUrl($user->avatar);
        }

        $dob = !empty($user->date_of_birth) ? \Carbon\Carbon::parse($user->date_of_birth)->format('Y-m-d') : null;
        $gender = !empty($user->gender) ? strtolower(trim($user->gender)) : null;

        return response()->json([
            'success' => true,
            'message' => 'Profile retrieved successfully',
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'mobile' => $mobile ?? '',
                'avatar_url' => $avatarUrl,
                'date_of_birth' => $dob,
                'dob' => $dob,
                'gender' => $gender,
                'created_at' => $user->created_at?->toIso8601String(),
                'is_phone_verified' => true,
                'is_email_verified' => !empty($user->email_verified_at),
            ]
        ]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $this->ensureUserProfileColumns();
        $user = $request->user();

        $request->validate([
            'name' => 'nullable|string|max:255',
            'email' => [
                'nullable',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($user->id),
            ],
            'avatar' => 'nullable|file|image|max:4096',
            'date_of_birth' => 'nullable|date',
            'dob' => 'nullable|date',
            'gender' => 'nullable|string|in:male,female,other,Male,Female,Other',
            'mobile' => [
                'nullable',
                'string',
                'min:10',
                'max:20',
                Rule::unique('users', 'mobile')->ignore($user->id),
            ],
        ]);

        $updateData = [];
        if ($request->has('name') && $request->name !== null) {
            $updateData['name'] = trim($request->name);
        }
        if ($request->has('email') && $request->email !== null) {
            $newEmail = strtolower(trim($request->email));
            if ($newEmail !== strtolower((string)$user->email)) {
                $updateData['email'] = $newEmail;
            }
        }
        if ($request->hasFile('avatar')) {
            $path = $request->file('avatar')->store('avatars', 'public');
            $updateData['avatar'] = $path;
        }

        // Handle Date of Birth (supports date_of_birth and dob)
        $dobInput = $request->input('date_of_birth') ?? $request->input('dob');
        if ($dobInput !== null) {
            $updateData['date_of_birth'] = !empty($dobInput) ? \Carbon\Carbon::parse($dobInput)->format('Y-m-d') : null;
        }

        // Handle Gender
        if ($request->has('gender') && $request->gender !== null) {
            $updateData['gender'] = strtolower(trim($request->gender));
        }

        // Only update mobile if explicitly passed and valid
        if ($request->filled('mobile')) {
            $cleanMobile = preg_replace('/[^0-9]/', '', $request->mobile);
            if (strlen($cleanMobile) >= 10) {
                $updateData['mobile'] = $cleanMobile;
            }
        }

        if (!empty($updateData)) {
            $user->update($updateData);
            $user->refresh();
        }

        // Resolve mobile accurately
        $mobile = $user->mobile;
        if (empty($mobile) && str_contains((string)$user->email, '@')) {
            $prefix = explode('@', $user->email)[0];
            if (preg_match('/^[0-9]+$/', $prefix)) {
                $mobile = $prefix;
            }
        }

        $avatarUrl = null;
        if (!empty($user->avatar)) {
            $avatarUrl = $this->formatStorageUrl($user->avatar);
        }

        $dob = !empty($user->date_of_birth) ? \Carbon\Carbon::parse($user->date_of_birth)->format('Y-m-d') : null;
        $gender = !empty($user->gender) ? strtolower(trim($user->gender)) : null;

        return response()->json([
            'success' => true,
            'message' => 'Profile updated successfully',
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'mobile' => $mobile ?? '',
                'avatar_url' => $avatarUrl,
                'date_of_birth' => $dob,
                'dob' => $dob,
                'gender' => $gender,
            ]
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: Saved Addresses
    |--------------------------------------------------------------------------
    */
    private function ensureUserAddressesTable(): void
    {
        if (!Schema::hasTable('user_addresses')) {
            try {
                Schema::create('user_addresses', function (Blueprint $table) {
                    $table->id();
                    $table->unsignedBigInteger('user_id')->index();
                    $table->string('label')->default('Home');
                    $table->string('address_line1');
                    $table->string('address_line2')->nullable();
                    $table->string('landmark')->nullable();
                    $table->string('city')->default('Kochi');
                    $table->string('state')->default('Kerala');
                    $table->string('pincode')->nullable();
                    $table->decimal('latitude', 10, 8)->nullable();
                    $table->decimal('longitude', 11, 8)->nullable();
                    $table->boolean('is_default')->default(false);
                    $table->timestamps();
                });
            } catch (\Throwable $e) {}
        }
    }

    public function listAddresses(Request $request): JsonResponse
    {
        $this->ensureUserAddressesTable();
        $user = $request->user();

        $addresses = DB::table('user_addresses')
            ->where('user_id', $user->id)
            ->orderByDesc('is_default')
            ->orderByDesc('id')
            ->get()
            ->map(function ($a) {
                return [
                    'id' => $a->id,
                    'label' => $a->label,
                    'address_line1' => $a->address_line1,
                    'address_line2' => $a->address_line2,
                    'landmark' => $a->landmark,
                    'city' => $a->city,
                    'state' => $a->state,
                    'pincode' => $a->pincode,
                    'latitude' => $a->latitude !== null ? (float)$a->latitude : null,
                    'longitude' => $a->longitude !== null ? (float)$a->longitude : null,
                    'is_default' => (bool)$a->is_default,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $addresses,
        ]);
    }

    public function storeAddress(Request $request): JsonResponse
    {
        $this->ensureUserAddressesTable();
        $user = $request->user();

        $request->validate([
            'label' => 'nullable|string|max:50',
            'address_line1' => 'required|string|max:255',
            'address_line2' => 'nullable|string|max:255',
            'landmark' => 'nullable|string|max:255',
            'city' => 'nullable|string|max:100',
            'state' => 'nullable|string|max:100',
            'pincode' => 'nullable|string|max:20',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'is_default' => 'nullable|boolean',
        ]);

        $isDefault = (bool)($request->is_default ?? false);
        if ($isDefault) {
            DB::table('user_addresses')->where('user_id', $user->id)->update(['is_default' => false]);
        }

        $id = DB::table('user_addresses')->insertGetId([
            'user_id' => $user->id,
            'label' => $request->label ?: 'Home',
            'address_line1' => $request->address_line1,
            'address_line2' => $request->address_line2,
            'landmark' => $request->landmark,
            'city' => $request->city ?: 'Kochi',
            'state' => $request->state ?: 'Kerala',
            'pincode' => $request->pincode,
            'latitude' => $request->latitude,
            'longitude' => $request->longitude,
            'is_default' => $isDefault,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Address saved successfully',
            'data' => [
                'id' => $id,
                'label' => $request->label ?: 'Home',
                'address_line1' => $request->address_line1,
                'city' => $request->city ?: 'Kochi',
                'is_default' => $isDefault,
            ]
        ], 201);
    }

    public function updateAddress(Request $request, $id): JsonResponse
    {
        $this->ensureUserAddressesTable();
        $user = $request->user();

        $address = DB::table('user_addresses')->where('id', $id)->where('user_id', $user->id)->first();
        if (!$address) {
            return response()->json(['success' => false, 'message' => 'Address not found'], 404);
        }

        $updateData = [];
        foreach (['label', 'address_line1', 'address_line2', 'landmark', 'city', 'state', 'pincode', 'latitude', 'longitude'] as $field) {
            if ($request->has($field)) {
                $updateData[$field] = $request->input($field);
            }
        }

        if ($request->has('is_default')) {
            $isDefault = (bool)$request->is_default;
            if ($isDefault) {
                DB::table('user_addresses')->where('user_id', $user->id)->update(['is_default' => false]);
            }
            $updateData['is_default'] = $isDefault;
        }

        $updateData['updated_at'] = now();
        DB::table('user_addresses')->where('id', $id)->update($updateData);

        return response()->json([
            'success' => true,
            'message' => 'Address updated successfully',
        ]);
    }

    public function destroyAddress(Request $request, $id): JsonResponse
    {
        $this->ensureUserAddressesTable();
        $user = $request->user();

        $deleted = DB::table('user_addresses')->where('id', $id)->where('user_id', $user->id)->delete();
        if (!$deleted) {
            return response()->json(['success' => false, 'message' => 'Address not found'], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Address deleted successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: User Vehicles & Garage
    |--------------------------------------------------------------------------
    */
    private function ensureUserVehiclesTable(): void
    {
        static $checked = false;
        if ($checked) {
            return;
        }

        if (!Schema::hasTable('user_vehicles')) {
            try {
                Schema::create('user_vehicles', function (Blueprint $table) {
                    $table->id();
                    $table->unsignedBigInteger('user_id')->index();
                    $table->string('vehicle_type')->default('car'); // car, bike, commercial
                    $table->string('brand');
                    $table->string('model');
                    $table->string('variant')->nullable();
                    $table->string('fuel_type')->nullable(); // petrol, diesel, ev, cng
                    $table->string('registration_number');
                    $table->integer('year')->nullable();
                    $table->string('color')->nullable();
                    $table->string('image_url')->nullable();
                    $table->boolean('is_active')->default(true);
                    $table->timestamps();
                });
            } catch (\Throwable $e) {}
        } else {
            // Ensure image_url column exists if table was created previously
            if (!Schema::hasColumn('user_vehicles', 'image_url')) {
                try {
                    Schema::table('user_vehicles', function (Blueprint $table) {
                        $table->string('image_url')->nullable()->after('color');
                    });
                } catch (\Throwable $e) {}
            }
        }
        $checked = true;
    }

    public function listVehicles(Request $request): JsonResponse
    {
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        $vehicles = DB::table('user_vehicles')
            ->where('user_id', $user->id)
            ->orderByDesc('is_active')
            ->orderByDesc('id')
            ->get()
            ->map(function ($v) {
                $imageUrl = null;
                if (!empty($v->image_url)) {
                    $imageUrl = $this->formatStorageUrl($v->image_url);
                }

                return [
                    'id' => $v->id,
                    'vehicle_type' => $v->vehicle_type,
                    'brand' => $v->brand,
                    'model' => $v->model,
                    'variant' => $v->variant,
                    'fuel_type' => $v->fuel_type,
                    'registration_number' => $v->registration_number,
                    'year' => $v->year !== null ? (int)$v->year : null,
                    'color' => $v->color,
                    'image_url' => $imageUrl,
                    'vehicle_image' => $imageUrl,
                    'is_active' => (bool)$v->is_active,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $vehicles,
        ]);
    }

    public function storeVehicle(Request $request): JsonResponse
    {
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        $request->validate([
            'vehicle_type' => 'required|string',
            'brand' => 'nullable|string|max:100',
            'model' => 'required|string|max:100',
            'variant' => 'nullable|string|max:100',
            'fuel_type' => 'nullable|string|max:50',
            'registration_number' => 'required|string|max:50',
            'year' => 'nullable|integer',
            'color' => 'nullable|string|max:50',
            'is_active' => 'nullable|boolean',
            'image' => 'nullable|file|image|max:10240',
            'vehicle_image' => 'nullable|file|image|max:10240',
            'photo' => 'nullable|file|image|max:10240',
            'image_url' => 'nullable|string|max:500',
        ]);

        $imagePath = $request->image_url;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('user_vehicles', 'public');
        } elseif ($request->hasFile('vehicle_image')) {
            $imagePath = $request->file('vehicle_image')->store('user_vehicles', 'public');
        } elseif ($request->hasFile('photo')) {
            $imagePath = $request->file('photo')->store('user_vehicles', 'public');
        }

        $isActive = (bool)($request->is_active ?? true);
        if ($isActive) {
            DB::table('user_vehicles')->where('user_id', $user->id)->update(['is_active' => false]);
        }

        $brandVal = $request->filled('brand') ? $request->brand : ($request->model ?: 'Vehicle');

        $id = DB::table('user_vehicles')->insertGetId([
            'user_id' => $user->id,
            'vehicle_type' => strtolower($request->vehicle_type),
            'brand' => $brandVal,
            'model' => $request->model,
            'variant' => $request->variant,
            'fuel_type' => strtolower($request->fuel_type ?: 'petrol'),
            'registration_number' => strtoupper($request->registration_number),
            'year' => $request->year,
            'color' => $request->color,
            'image_url' => $imagePath,
            'is_active' => $isActive,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $imageUrl = null;
        if (!empty($imagePath)) {
            $imageUrl = $this->formatStorageUrl($imagePath);
        }

        return response()->json([
            'success' => true,
            'message' => 'Vehicle added successfully',
            'data' => [
                'id' => $id,
                'vehicle_type' => strtolower($request->vehicle_type),
                'registration_number' => strtoupper($request->registration_number),
                'brand' => $brandVal,
                'model' => $request->model,
                'variant' => $request->variant,
                'fuel_type' => strtolower($request->fuel_type ?: 'petrol'),
                'year' => $request->year,
                'color' => $request->color,
                'image_url' => $imageUrl,
                'vehicle_image' => $imageUrl,
                'is_active' => $isActive,
            ]
        ], 201);
    }

    public function updateVehicle(Request $request, $id): JsonResponse
    {
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        $vehicle = DB::table('user_vehicles')->where('id', $id)->where('user_id', $user->id)->first();
        if (!$vehicle) {
            return response()->json(['success' => false, 'message' => 'Vehicle not found or unauthorized'], 404);
        }

        $request->validate([
            'vehicle_type' => 'nullable|string',
            'brand' => 'nullable|string|max:100',
            'model' => 'nullable|string|max:100',
            'variant' => 'nullable|string|max:100',
            'fuel_type' => 'nullable|string|max:50',
            'registration_number' => 'nullable|string|max:50',
            'year' => 'nullable|integer',
            'color' => 'nullable|string|max:50',
            'is_active' => 'nullable|boolean',
            'image' => 'nullable|file|image|max:10240',
            'vehicle_image' => 'nullable|file|image|max:10240',
            'photo' => 'nullable|file|image|max:10240',
            'image_url' => 'nullable|string|max:500',
        ]);

        $updateData = [];
        foreach (['vehicle_type', 'brand', 'model', 'variant', 'fuel_type', 'registration_number', 'year', 'color', 'image_url'] as $field) {
            if ($request->has($field)) {
                $val = $request->input($field);
                if ($field === 'registration_number' && $val !== null) {
                    $val = strtoupper($val);
                } elseif (($field === 'vehicle_type' || $field === 'fuel_type') && $val !== null) {
                    $val = strtolower($val);
                }
                $updateData[$field] = $val;
            }
        }

        $newImageFile = null;
        if ($request->hasFile('image')) {
            $newImageFile = $request->file('image');
        } elseif ($request->hasFile('vehicle_image')) {
            $newImageFile = $request->file('vehicle_image');
        } elseif ($request->hasFile('photo')) {
            $newImageFile = $request->file('photo');
        }

        if ($newImageFile) {
            // Delete old physical image if it exists on local public disk
            if (!empty($vehicle->image_url) && !str_starts_with($vehicle->image_url, 'http')) {
                \Illuminate\Support\Facades\Storage::disk('public')->delete($vehicle->image_url);
            }
            $imagePath = $newImageFile->store('user_vehicles', 'public');
            $updateData['image_url'] = $imagePath;
        }

        if ($request->has('is_active')) {
            $isActive = (bool)$request->is_active;
            if ($isActive) {
                DB::table('user_vehicles')->where('user_id', $user->id)->update(['is_active' => false]);
            }
            $updateData['is_active'] = $isActive;
        }

        $updateData['updated_at'] = now();
        DB::table('user_vehicles')->where('id', $id)->update($updateData);

        $fresh = DB::table('user_vehicles')->where('id', $id)->first();
        $imageUrl = null;
        if (!empty($fresh->image_url)) {
            $imageUrl = $this->formatStorageUrl($fresh->image_url);
        }

        return response()->json([
            'success' => true,
            'message' => 'Vehicle updated successfully',
            'data' => [
                'id' => $fresh->id,
                'vehicle_type' => $fresh->vehicle_type,
                'brand' => $fresh->brand,
                'model' => $fresh->model,
                'variant' => $fresh->variant,
                'fuel_type' => $fresh->fuel_type,
                'registration_number' => $fresh->registration_number,
                'year' => $fresh->year,
                'color' => $fresh->color,
                'image_url' => $imageUrl,
                'vehicle_image' => $imageUrl,
                'is_active' => (bool)$fresh->is_active,
            ]
        ]);
    }

    public function destroyVehicle(Request $request, $id): JsonResponse
    {
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        $vehicle = DB::table('user_vehicles')->where('id', $id)->where('user_id', $user->id)->first();
        if (!$vehicle) {
            return response()->json(['success' => false, 'message' => 'Vehicle not found'], 404);
        }

        // 1. Delete vehicle physical photo if stored locally
        if (!empty($vehicle->image_url) && !str_starts_with($vehicle->image_url, 'http')) {
            \Illuminate\Support\Facades\Storage::disk('public')->delete($vehicle->image_url);
        }

        // 2. Delete associated vehicle documents and physical files
        if (Schema::hasTable('user_vehicle_documents')) {
            $docs = DB::table('user_vehicle_documents')->where('vehicle_id', $id)->get();
            foreach ($docs as $doc) {
                if (!empty($doc->file_path)) {
                    \Illuminate\Support\Facades\Storage::disk('public')->delete($doc->file_path);
                }
            }
            DB::table('user_vehicle_documents')->where('vehicle_id', $id)->delete();
        }

        DB::table('user_vehicles')->where('id', $id)->where('user_id', $user->id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Vehicle removed successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: Vehicle Documents Vault
    |--------------------------------------------------------------------------
    */
    private function ensureUserVehicleDocumentsTable(): void
    {
        if (!Schema::hasTable('user_vehicle_documents')) {
            try {
                Schema::create('user_vehicle_documents', function (Blueprint $table) {
                    $table->id();
                    $table->unsignedBigInteger('vehicle_id')->index();
                    $table->unsignedBigInteger('user_id')->index();
                    $table->string('document_type'); // rc_book, insurance, pollution, fitness, driving_license, other
                    $table->string('title');
                    $table->string('document_number')->nullable();
                    $table->string('issuer')->nullable();
                    $table->date('expiry_date')->nullable();
                    $table->string('file_path');
                    $table->string('preview_path')->nullable();
                    $table->string('status')->default('VALID');
                    $table->timestamps();
                });
            } catch (\Throwable $e) {}
        } else {
            if (!Schema::hasColumn('user_vehicle_documents', 'issuer')) {
                try {
                    Schema::table('user_vehicle_documents', function (Blueprint $table) {
                        $table->string('issuer')->nullable()->after('document_number');
                    });
                } catch (\Throwable $e) {}
            }
        }
    }

    public function listVehicleDocuments(Request $request, $vehicleId): JsonResponse
    {
        $this->ensureUserVehicleDocumentsTable();
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        // Validate vehicle ownership strictly
        $vehicle = DB::table('user_vehicles')
            ->where('id', $vehicleId)
            ->where('user_id', $user->id)
            ->first();

        // If the vehicle doesn't belong to the user or doesn't exist, return empty data
        if (!$vehicle) {
            return response()->json([
                'success' => true,
                'data' => [],
            ]);
        }

        $docs = DB::table('user_vehicle_documents')
            ->where('vehicle_id', $vehicleId)
            ->where('user_id', $user->id)
            ->orderBy('id', 'desc')
            ->get()
            ->map(function ($d) {
                $fileUrl = $this->formatStorageUrl($d->file_path);
                $previewUrl = !empty($d->preview_path)
                    ? $this->formatStorageUrl($d->preview_path)
                    : $fileUrl;

                $status = 'VALID';
                if (!empty($d->expiry_date)) {
                    $days = now()->diffInDays(\Carbon\Carbon::parse($d->expiry_date), false);
                    if ($days < 0) {
                        $status = 'EXPIRED';
                    } elseif ($days <= 30) {
                        $status = 'EXPIRING_SOON';
                    }
                }

                return [
                    'id' => $d->id,
                    'vehicle_id' => $d->vehicle_id,
                    'document_type' => $d->document_type,
                    'title' => $d->title,
                    'document_number' => $d->document_number,
                    'issuer' => $d->issuer ?? null,
                    'expiry_date' => $d->expiry_date,
                    'file_url' => $fileUrl,
                    'preview_url' => $previewUrl,
                    'status' => $status,
                    'created_at' => $d->created_at,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $docs,
        ]);
    }

    public function storeVehicleDocument(Request $request, $vehicleId): JsonResponse
    {
        $this->ensureUserVehicleDocumentsTable();
        $this->ensureUserVehiclesTable();
        $user = $request->user();

        // Verify that vehicle belongs to this authenticated user
        $vehicle = DB::table('user_vehicles')
            ->where('id', $vehicleId)
            ->where('user_id', $user->id)
            ->first();

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Vehicle not found or unauthorized'
            ], 404);
        }

        $request->validate([
            'document_type' => 'nullable|string|max:100',
            'title' => 'required|string|max:150',
            'document_number' => 'nullable|string|max:100',
            'issuer' => 'nullable|string|max:150',
            'expiry_date' => 'nullable|date',
            'file' => 'required|file|mimes:pdf,jpeg,png,jpg|max:10240',
        ]);

        // Smart document_type normalization:
        // 1. If standard type or known shortcut is passed, map to clean slug
        // 2. Otherwise derive a clean slug from document_type or title, fallback to 'other'
        $rawDocType = trim((string)($request->input('document_type') ?: ''));
        $rawTitle = trim((string)$request->input('title'));

        $typeAliases = [
            'drvng' => 'driving_license',
            'dl' => 'driving_license',
            'license' => 'driving_license',
            'driving' => 'driving_license',
            'driving_license' => 'driving_license',
            'rc' => 'rc_book',
            'rc_book' => 'rc_book',
            'registration' => 'rc_book',
            'ins' => 'insurance',
            'insurance' => 'insurance',
            'puc' => 'pollution',
            'pollution' => 'pollution',
            'fitness' => 'fitness',
            'fc' => 'fitness',
            'other' => 'other',
        ];

        $docTypeSlug = '';
        if ($rawDocType !== '') {
            $lower = strtolower(str_replace([' ', '-'], '_', $rawDocType));
            $docTypeSlug = $typeAliases[$lower] ?? $lower;
        }

        if ($docTypeSlug === '') {
            $titleLower = strtolower(str_replace([' ', '-'], '_', $rawTitle));
            foreach ($typeAliases as $k => $canonical) {
                if (str_contains($titleLower, $k)) {
                    $docTypeSlug = $canonical;
                    break;
                }
            }
        }

        if ($docTypeSlug === '') {
            $docTypeSlug = \Illuminate\Support\Str::slug($rawTitle) ?: 'other';
        }

        $file = $request->file('file');
        $filePath = $file->store('user_documents', 'public');
        $id = DB::table('user_vehicle_documents')->insertGetId([
            'vehicle_id' => $vehicleId,
            'user_id' => $user->id,
            'document_type' => $docTypeSlug,
            'title' => $rawTitle,
            'document_number' => $request->document_number,
            'issuer' => $request->issuer,
            'expiry_date' => $request->expiry_date,
            'file_path' => $filePath,
            'preview_path' => $filePath,
            'status' => 'VALID',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $fileUrl = $this->formatStorageUrl($filePath);

        return response()->json([
            'success' => true,
            'message' => 'Document uploaded successfully',
            'data' => [
                'id' => $id,
                'vehicle_id' => (int)$vehicleId,
                'document_type' => $docTypeSlug,
                'title' => $rawTitle,
                'document_number' => $request->document_number,
                'issuer' => $request->issuer,
                'file_url' => $fileUrl,
                'preview_url' => $fileUrl,
                'expiry_date' => $request->expiry_date,
            ]
        ], 201);
    }

    public function destroyVehicleDocument(Request $request, $documentId): JsonResponse
    {
        $this->ensureUserVehicleDocumentsTable();
        $user = $request->user();

        $doc = DB::table('user_vehicle_documents')
            ->where('id', $documentId)
            ->where('user_id', $user->id)
            ->first();

        if (!$doc) {
            return response()->json(['success' => false, 'message' => 'Document not found or unauthorized'], 404);
        }

        // Clean up file from disk
        if (!empty($doc->file_path) && \Illuminate\Support\Facades\Storage::disk('public')->exists($doc->file_path)) {
            \Illuminate\Support\Facades\Storage::disk('public')->delete($doc->file_path);
        }

        DB::table('user_vehicle_documents')->where('id', $documentId)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Document deleted successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: Notifications
    |--------------------------------------------------------------------------
    */
    private function ensureUserNotificationsTable(): void
    {
        if (!Schema::hasTable('user_notifications')) {
            try {
                Schema::create('user_notifications', function (Blueprint $table) {
                    $table->id();
                    $table->unsignedBigInteger('user_id')->index();
                    $table->string('title');
                    $table->text('body');
                    $table->string('type')->default('general');
                    $table->string('action_url')->nullable();
                    $table->boolean('is_read')->default(false);
                    $table->timestamps();
                });
            } catch (\Throwable $e) {}
        }
    }

    public function listNotifications(Request $request): JsonResponse
    {
        $this->ensureUserNotificationsTable();
        $user = $request->user();

        $items = DB::table('user_notifications')
            ->where('user_id', $user->id)
            ->orderByDesc('created_at')
            ->get();

        // Seed default initial notifications if empty so the screen is never blank
        if ($items->isEmpty()) {
            DB::table('user_notifications')->insert([
                [
                    'user_id' => $user->id,
                    'title' => 'Welcome to YathraCare',
                    'body' => 'Book reliable vehicle services, on-demand mechanics, and 24x7 roadside assistance anytime.',
                    'type' => 'welcome',
                    'action_url' => 'yatracare://home',
                    'is_read' => false,
                    'created_at' => now(),
                    'updated_at' => now(),
                ],
                [
                    'user_id' => $user->id,
                    'title' => 'Add Your Vehicle to Digital Garage',
                    'body' => 'Store RC, Insurance, and PUC certificates safely and receive renewal expiry alerts.',
                    'type' => 'document_alert',
                    'action_url' => 'yatracare://garage',
                    'is_read' => false,
                    'created_at' => now()->subHours(2),
                    'updated_at' => now()->subHours(2),
                ],
            ]);

            $items = DB::table('user_notifications')
                ->where('user_id', $user->id)
                ->orderByDesc('created_at')
                ->get();
        }

        $unreadCount = $items->where('is_read', false)->count();

        $formatted = $items->map(function ($n) {
            return [
                'id' => (string)$n->id,
                'title' => $n->title,
                'body' => $n->body,
                'type' => $n->type,
                'action_url' => $n->action_url,
                'is_read' => (bool)$n->is_read,
                'created_at' => $n->created_at ? \Carbon\Carbon::parse($n->created_at)->toIso8601String() : null,
            ];
        })->values();

        return response()->json([
            'success' => true,
            'data' => [
                'unread_count' => $unreadCount,
                'notifications' => $formatted,
            ]
        ]);
    }

    public function markNotificationAsRead(Request $request, $id): JsonResponse
    {
        $this->ensureUserNotificationsTable();
        $user = $request->user();

        DB::table('user_notifications')
            ->where('id', $id)
            ->where('user_id', $user->id)
            ->update(['is_read' => true, 'updated_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Notification marked as read',
        ]);
    }

    public function markAllNotificationsAsRead(Request $request): JsonResponse
    {
        $this->ensureUserNotificationsTable();
        $user = $request->user();

        DB::table('user_notifications')
            ->where('user_id', $user->id)
            ->update(['is_read' => true, 'updated_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'All notifications marked as read',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Foundations: Banners, Brands & Demo Videos
    |--------------------------------------------------------------------------
    */
    public function getBanners(Request $request): JsonResponse
    {
        // 1. Ensure table exists dynamically if not yet created on this environment
        if (!Schema::hasTable('banner_ads')) {
            try {
                Schema::create('banner_ads', function (Blueprint $table) {
                    $table->id();
                    $table->string('title');
                    $table->string('subtitle')->nullable();
                    $table->text('image_url')->nullable();
                    $table->string('action_type')->default('category');
                    $table->string('target_category')->nullable();
                    $table->text('target_url')->nullable();
                    $table->integer('display_order')->default(0);
                    $table->boolean('is_active')->default(true);
                    $table->timestamps();
                });
            } catch (\Exception $e) {
                // Table might have been created concurrently
            }
        }

        // Check dynamic banner ads table uploaded by Super Admin
        if (Schema::hasTable('banner_ads')) {
            $dbBanners = \App\Models\BannerAd::where('is_active', true)
                ->orderBy('display_order', 'asc')
                ->orderBy('id', 'desc')
                ->get();

            if ($dbBanners->isNotEmpty()) {
                return response()->json([
                    'success' => true,
                    'data' => $dbBanners->map(function ($banner) {
                        return [
                            'id' => $banner->id,
                            'title' => $banner->title,
                            'subtitle' => $banner->subtitle,
                            'banner_image_url' => $banner->formatted_image_url,
                            'image_url' => $banner->formatted_image_url,
                            'image' => $banner->formatted_image_url,
                            'action_type' => $banner->action_type,
                            'target_category' => $banner->target_category,
                            'target_url' => $banner->target_url,
                            'is_active' => (bool)$banner->is_active,
                        ];
                    }),
                ]);
            }
        }

        // Fallback banners if table is empty
        $banners = [
            [
                'id' => 1,
                'title' => 'Monsoon Care Package',
                'subtitle' => 'Get free 40-point vehicle inspection at certified workshops',
                'banner_image_url' => asset('assets/images/workshop.png'),
                'image_url' => asset('assets/images/workshop.png'),
                'image' => asset('assets/images/workshop.png'),
                'action_type' => 'category',
                'target_category' => 'workshop',
                'is_active' => true,
            ],
            [
                'id' => 2,
                'title' => '24x7 Roadside Assistance',
                'subtitle' => 'Immediate towing and on-demand mechanics at flat rates',
                'banner_image_url' => asset('assets/images/towing.png'),
                'image_url' => asset('assets/images/towing.png'),
                'image' => asset('assets/images/towing.png'),
                'action_type' => 'category',
                'target_category' => 'towing',
                'is_active' => true,
            ],
            [
                'id' => 3,
                'title' => 'Fast EV Charging Hubs',
                'subtitle' => 'Locate high-speed DC fast chargers across Kerala',
                'banner_image_url' => asset('assets/images/charging-station.png'),
                'image_url' => asset('assets/images/charging-station.png'),
                'image' => asset('assets/images/charging-station.png'),
                'action_type' => 'category',
                'target_category' => 'ev_charging',
                'is_active' => true,
            ],
        ];

        return response()->json([
            'success' => true,
            'data' => $banners,
        ]);
    }

    private function formatBrandLogoUrl(?string $logo): string
    {
        if (empty($logo)) {
            return asset('superadmin_assets/img/logo-small.png');
        }
        $clean = ltrim(trim((string) $logo), '/');
        if (str_starts_with($clean, 'http://') || str_starts_with($clean, 'https://')) {
            return $clean;
        }
        if (str_starts_with($clean, 'uploads/') || str_starts_with($clean, 'superadmin_assets/') || str_starts_with($clean, 'assets/')) {
            return asset($clean);
        }
        return $this->formatStorageUrl($clean);
    }

    public function getBrands(Request $request): JsonResponse
    {
        $category = trim((string) $request->query('vehicle_category', 'all'));
        $catLower = strtolower($category);

        // Check if database brands exist
        if (Schema::hasTable('brands')) {
            $brandQuery = \App\Models\Brand::where('status', 1);
            $hasVehicleCategory = Schema::hasColumn('brands', 'vehicle_category');

            if ($catLower !== '' && $catLower !== 'all' && $hasVehicleCategory) {
                $aliasMap = [
                    'car' => 'Cars & SUVs',
                    'cars' => 'Cars & SUVs',
                    'four wheeler' => 'Cars & SUVs',
                    'bike' => 'Motorcycles & Scooters',
                    'bikes' => 'Motorcycles & Scooters',
                    'two wheeler' => 'Motorcycles & Scooters',
                    'ev' => 'Electric Vehicle Brands',
                    'electric' => 'Electric Vehicle Brands',
                ];
                $resolvedCategory = $aliasMap[$catLower] ?? $category;
                $brandQuery->where('vehicle_category', $resolvedCategory);
            }

            $dbBrands = $brandQuery->orderBy('name', 'asc')->get();

            if ($dbBrands->isNotEmpty()) {
                $mapped = $dbBrands->map(function ($b) {
                    return [
                        'id' => $b->id,
                        'name' => $b->name,
                        'slug' => $b->slug ?? \Illuminate\Support\Str::slug((string) $b->name),
                        'logo_url' => $this->formatBrandLogoUrl($b->logo),
                        'vehicle_category' => $b->vehicle_category ?? 'Cars & SUVs',
                    ];
                })->values();

                return response()->json([
                    'success' => true,
                    'data' => $mapped,
                ]);
            }
        }

        // Standard automotive brand catalog fallback when DB brands table has not been seeded yet
        $brands = [
            ['id' => 1, 'name' => 'Maruti Suzuki', 'slug' => 'maruti-suzuki', 'logo_url' => $this->formatStorageUrl('brands/maruti.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 2, 'name' => 'Hyundai', 'slug' => 'hyundai', 'logo_url' => $this->formatStorageUrl('brands/hyundai.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 3, 'name' => 'Tata Motors', 'slug' => 'tata-motors', 'logo_url' => $this->formatStorageUrl('brands/tata.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 4, 'name' => 'Mahindra', 'slug' => 'mahindra', 'logo_url' => $this->formatStorageUrl('brands/mahindra.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 5, 'name' => 'Toyota', 'slug' => 'toyota', 'logo_url' => $this->formatStorageUrl('brands/toyota.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 6, 'name' => 'Honda', 'slug' => 'honda', 'logo_url' => $this->formatStorageUrl('brands/honda.png'), 'vehicle_category' => 'Cars & SUVs'],
            ['id' => 7, 'name' => 'Royal Enfield', 'slug' => 'royal-enfield', 'logo_url' => $this->formatStorageUrl('brands/re.png'), 'vehicle_category' => 'Motorcycles & Scooters'],
            ['id' => 8, 'name' => 'Hero MotoCorp', 'slug' => 'hero-motocorp', 'logo_url' => $this->formatStorageUrl('brands/hero.png'), 'vehicle_category' => 'Motorcycles & Scooters'],
            ['id' => 9, 'name' => 'Bajaj Auto', 'slug' => 'bajaj-auto', 'logo_url' => $this->formatStorageUrl('brands/bajaj.png'), 'vehicle_category' => 'Motorcycles & Scooters'],
            ['id' => 10, 'name' => 'TVS Motor', 'slug' => 'tvs-motor', 'logo_url' => $this->formatStorageUrl('brands/tvs.png'), 'vehicle_category' => 'Motorcycles & Scooters'],
            ['id' => 11, 'name' => 'Yamaha', 'slug' => 'yamaha', 'logo_url' => $this->formatStorageUrl('brands/yamaha.png'), 'vehicle_category' => 'Motorcycles & Scooters'],
        ];

        if ($catLower !== '' && $catLower !== 'all') {
            $brands = array_values(array_filter($brands, fn($b) => strtolower($b['vehicle_category']) === $catLower));
        }

        return response()->json([
            'success' => true,
            'data' => $brands,
        ]);
    }

    /**
     * Category-wise vehicle & brand catalog driven by Super Admin Brand & VehicleType tables.
     */
    public function getVehicleBrandCatalog(Request $request): JsonResponse
    {
        $canonicalOrder = \App\Http\Controllers\SuperAdmin\BrandController::CANONICAL_CATEGORIES;

        $categoryNames = $canonicalOrder;
        if (Schema::hasTable('vehicle_types')) {
            $dbCats = \App\Models\VehicleType::where('status', 1)
                ->orderBy('id', 'asc')
                ->pluck('name')
                ->toArray();
            if (!empty($dbCats)) {
                $ordered = [];
                foreach ($canonicalOrder as $c) {
                    if (in_array($c, $dbCats, true)) {
                        $ordered[] = $c;
                    }
                }
                foreach ($dbCats as $c) {
                    $clean = trim((string) $c);
                    if ($clean !== '' && !in_array($clean, $ordered, true)) {
                        $ordered[] = $clean;
                    }
                }
                $categoryNames = $ordered;
            }
        }

        $brandsByCategory = [];
        if (Schema::hasTable('brands')) {
            $hasVehicleCategory = Schema::hasColumn('brands', 'vehicle_category');
            $allBrands = \App\Models\Brand::where('status', 1)
                ->orderBy('name', 'asc')
                ->get();

            foreach ($allBrands as $b) {
                $cat = $hasVehicleCategory && !empty($b->vehicle_category)
                    ? trim((string) $b->vehicle_category)
                    : 'Cars & SUVs';
                if (!in_array($cat, $categoryNames, true)) {
                    $categoryNames[] = $cat;
                }
                $brandsByCategory[$cat][] = [
                    'id' => $b->id,
                    'name' => $b->name,
                    'slug' => $b->slug ?? \Illuminate\Support\Str::slug((string) $b->name),
                    'vehicle_category' => $cat,
                    'logo_url' => $this->formatBrandLogoUrl($b->logo),
                ];
            }
        }

        $categoriesPayload = [];
        foreach ($categoryNames as $catName) {
            $list = $brandsByCategory[$catName] ?? [];
            $categoriesPayload[] = [
                'name' => $catName,
                'slug' => \Illuminate\Support\Str::slug($catName),
                'brand_count' => count($list),
                'brands' => array_values($list),
            ];
        }

        return response()->json([
            'success' => true,
            'data' => [
                'categories' => $categoriesPayload,
            ],
        ]);
    }

    public function getDemoVideos(Request $request): JsonResponse
    {
        // 1. Ensure table exists dynamically if not yet created on this environment
        if (!Schema::hasTable('demo_videos')) {
            try {
                Schema::create('demo_videos', function (Blueprint $table) {
                    $table->id();
                    $table->string('title');
                    $table->text('description')->nullable();
                    $table->text('video_url')->nullable();
                    $table->text('thumbnail_url')->nullable();
                    $table->integer('duration_seconds')->default(60);
                    $table->integer('display_order')->default(0);
                    $table->boolean('is_active')->default(true);
                    $table->timestamps();
                });
            } catch (\Exception $e) {
                // Table might have been created concurrently
            }
        }

        // Check dynamic demo videos uploaded exclusively by Super Admin
        if (Schema::hasTable('demo_videos')) {
            $dbVideos = \App\Models\DemoVideo::where('is_active', true)
                ->orderBy('display_order', 'asc')
                ->orderBy('id', 'desc')
                ->get();

            if ($dbVideos->isNotEmpty()) {
                return response()->json([
                    'success' => true,
                    'data' => $dbVideos->map(function ($video) {
                        return [
                            'id' => $video->id,
                            'title' => $video->title,
                            'description' => $video->description,
                            'video_url' => $video->formatted_video_url,
                            'video' => $video->formatted_video_url,
                            'url' => $video->formatted_video_url,
                            'thumbnail_url' => $video->formatted_thumbnail_url,
                            'thumbnail' => $video->formatted_thumbnail_url,
                            'duration_seconds' => $video->duration_seconds,
                            'duration' => $video->duration_seconds,
                        ];
                    }),
                ]);
            }
        }

        $videos = [
            [
                'id' => 1,
                'title' => 'How to Book an Emergency Mechanic in 60 Seconds',
                'description' => 'Step-by-step walkthrough on requesting on-demand roadside assistance.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/mechanic_guide.mp4',
                'video' => 'https://relaxplzz.com/yatracare/storage/videos/mechanic_guide.mp4',
                'url' => 'https://relaxplzz.com/yatracare/storage/videos/mechanic_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/mechanic_guide.jpg',
                'thumbnail' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/mechanic_guide.jpg',
                'duration_seconds' => 95,
                'duration' => 95,
            ],
            [
                'id' => 2,
                'title' => 'Managing Vehicle Documents Digitally',
                'description' => 'Learn how to store RC, Insurance, and PUC in your YathraCare garage vault.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/docs_guide.mp4',
                'video' => 'https://relaxplzz.com/yatracare/storage/videos/docs_guide.mp4',
                'url' => 'https://relaxplzz.com/yatracare/storage/videos/docs_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/docs_guide.jpg',
                'thumbnail' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/docs_guide.jpg',
                'duration_seconds' => 120,
                'duration' => 120,
            ],
            [
                'id' => 3,
                'title' => 'Doorstep Car Detailing & Foam Wash',
                'description' => 'See our verified vehicle care partners deliver showroom finish at your home.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/detailing_guide.mp4',
                'video' => 'https://relaxplzz.com/yatracare/storage/videos/detailing_guide.mp4',
                'url' => 'https://relaxplzz.com/yatracare/storage/videos/detailing_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/detailing_guide.jpg',
                'thumbnail' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/detailing_guide.jpg',
                'duration_seconds' => 110,
                'duration' => 110,
            ]
        ];

        return response()->json([
            'success' => true,
            'data' => $videos,
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Emergency Contacts Management
    |--------------------------------------------------------------------------
    */
    private function ensureEmergencyContactsTable(): void
    {
        if (!Schema::hasTable('user_emergency_contacts')) {
            try {
                Schema::create('user_emergency_contacts', function (Blueprint $table) {
                    $table->id();
                    $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                    $table->string('name');
                    $table->string('relation')->nullable(); // e.g., Father, Spouse, Friend
                    $table->string('phone');
                    $table->boolean('is_primary')->default(false);
                    $table->timestamps();
                });
            } catch (\Exception $e) {}
        }
    }

    public function listEmergencyContacts(Request $request): JsonResponse
    {
        $this->ensureEmergencyContactsTable();
        $user = $request->user();

        $contacts = DB::table('user_emergency_contacts')
            ->where('user_id', $user->id)
            ->orderBy('is_primary', 'desc')
            ->orderBy('id', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $contacts->map(function ($c) {
                return [
                    'id' => $c->id,
                    'name' => $c->name,
                    'relation' => $c->relation ?? '',
                    'phone' => $c->phone,
                    'is_primary' => (bool)$c->is_primary,
                    'created_at' => $c->created_at,
                ];
            }),
        ]);
    }

    public function storeEmergencyContact(Request $request): JsonResponse
    {
        $this->ensureEmergencyContactsTable();
        $user = $request->user();

        $request->validate([
            'name' => 'required|string|max:100',
            'phone' => 'required|string|min:10|max:20',
            'relation' => 'nullable|string|max:50',
            'is_primary' => 'nullable|boolean',
        ]);

        $isPrimary = $request->boolean('is_primary');
        if ($isPrimary) {
            DB::table('user_emergency_contacts')->where('user_id', $user->id)->update(['is_primary' => false]);
        } else {
            $hasExisting = DB::table('user_emergency_contacts')->where('user_id', $user->id)->exists();
            if (!$hasExisting) {
                $isPrimary = true;
            }
        }

        $id = DB::table('user_emergency_contacts')->insertGetId([
            'user_id' => $user->id,
            'name' => $request->name,
            'relation' => $request->relation,
            'phone' => $request->phone,
            'is_primary' => $isPrimary,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $created = DB::table('user_emergency_contacts')->where('id', $id)->first();

        return response()->json([
            'success' => true,
            'message' => 'Emergency contact added successfully',
            'data' => [
                'id' => $created->id,
                'name' => $created->name,
                'relation' => $created->relation ?? '',
                'phone' => $created->phone,
                'is_primary' => (bool)$created->is_primary,
            ]
        ], 201);
    }

    public function updateEmergencyContact(Request $request, $id): JsonResponse
    {
        $this->ensureEmergencyContactsTable();
        $user = $request->user();

        $contact = DB::table('user_emergency_contacts')
            ->where('id', $id)
            ->where('user_id', $user->id)
            ->first();

        if (!$contact) {
            return response()->json(['success' => false, 'message' => 'Emergency contact not found'], 404);
        }

        $request->validate([
            'name' => 'sometimes|required|string|max:100',
            'phone' => 'sometimes|required|string|min:10|max:20',
            'relation' => 'nullable|string|max:50',
            'is_primary' => 'nullable|boolean',
        ]);

        $isPrimary = $request->has('is_primary') ? $request->boolean('is_primary') : (bool)$contact->is_primary;
        if ($isPrimary) {
            DB::table('user_emergency_contacts')->where('user_id', $user->id)->update(['is_primary' => false]);
        }

        DB::table('user_emergency_contacts')->where('id', $id)->update([
            'name' => $request->input('name', $contact->name),
            'relation' => $request->input('relation', $contact->relation),
            'phone' => $request->input('phone', $contact->phone),
            'is_primary' => $isPrimary,
            'updated_at' => now(),
        ]);

        $updated = DB::table('user_emergency_contacts')->where('id', $id)->first();

        return response()->json([
            'success' => true,
            'message' => 'Emergency contact updated successfully',
            'data' => [
                'id' => $updated->id,
                'name' => $updated->name,
                'relation' => $updated->relation ?? '',
                'phone' => $updated->phone,
                'is_primary' => (bool)$updated->is_primary,
            ]
        ]);
    }

    public function destroyEmergencyContact(Request $request, $id): JsonResponse
    {
        $this->ensureEmergencyContactsTable();
        $user = $request->user();

        $deleted = DB::table('user_emergency_contacts')
            ->where('id', $id)
            ->where('user_id', $user->id)
            ->delete();

        if (!$deleted) {
            return response()->json(['success' => false, 'message' => 'Emergency contact not found'], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Emergency contact removed successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Emergency SOS Trigger & Nearby Emergency Responders
    |--------------------------------------------------------------------------
    */
    private function ensureEmergencySosLogsTable(): void
    {
        if (!Schema::hasTable('emergency_sos_logs')) {
            try {
                Schema::create('emergency_sos_logs', function (Blueprint $table) {
                    $table->id();
                    $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
                    $table->string('user_name')->nullable();
                    $table->string('user_phone')->nullable();
                    $table->decimal('latitude', 10, 7)->nullable();
                    $table->decimal('longitude', 10, 7)->nullable();
                    $table->text('address')->nullable();
                    $table->string('emergency_type')->default('general'); // breakdown, medical, accident, towing, general
                    $table->unsignedBigInteger('vehicle_id')->nullable();
                    $table->text('note')->nullable();
                    $table->string('status')->default('PENDING'); // PENDING, DISPATCHED, RESOLVED, CANCELLED
                    $table->timestamps();
                });
            } catch (\Exception $e) {}
        }
    }

    public function triggerSos(Request $request): JsonResponse
    {
        $this->ensureEmergencySosLogsTable();
        $user = $request->user();

        $validated = $request->validate([
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'address' => 'nullable|string|max:500',
            'emergency_type' => 'nullable|string|max:50',
            'vehicle_id' => 'nullable|integer',
            'note' => 'nullable|string|max:500',
        ]);

        $logId = DB::table('emergency_sos_logs')->insertGetId([
            'user_id' => $user?->id,
            'user_name' => $user?->name ?? 'User',
            'user_phone' => $user?->phone,
            'latitude' => $validated['latitude'] ?? null,
            'longitude' => $validated['longitude'] ?? null,
            'address' => $validated['address'] ?? null,
            'emergency_type' => $validated['emergency_type'] ?? 'general',
            'vehicle_id' => $validated['vehicle_id'] ?? null,
            'note' => $validated['note'] ?? null,
            'status' => 'PENDING',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        // Find nearby emergency responder branches (sorted nearest-first when coordinates provided)
        $nearbyResponders = [];
        $lat = isset($validated['latitude']) ? (float) $validated['latitude'] : null;
        $lng = isset($validated['longitude']) ? (float) $validated['longitude'] : null;
        $emergencyType = strtolower(trim((string) ($validated['emergency_type'] ?? 'general')));

        $preferredCategories = match (true) {
            str_contains($emergencyType, 'medical'), str_contains($emergencyType, 'ambulance'), str_contains($emergencyType, 'accident') => ['ambulance', 'towing', 'workshop'],
            str_contains($emergencyType, 'tow') => ['towing', 'workshop', 'doorstep_service'],
            str_contains($emergencyType, 'tyre'), str_contains($emergencyType, 'puncture') => ['tyre_repair', 'doorstep_service', 'towing', 'workshop'],
            default => ['towing', 'ambulance', 'workshop', 'doorstep_service', 'tyre_repair'],
        };

        $branches = DB::table('provider_locations')
            ->where('status', 'ACTIVE')
            ->get();

        $candidates = [];
        foreach ($branches as $branch) {
            $enabledCats = is_string($branch->enabled_service_category_ids)
                ? (json_decode($branch->enabled_service_category_ids, true) ?: [])
                : (is_array($branch->enabled_service_category_ids) ? $branch->enabled_service_category_ids : []);
            $resolvedCategory = $branch->category_id ?: ($enabledCats[0] ?? 'workshop');
            $allCats = array_map(fn($c) => $this->normalizeCategorySlug((string) $c), array_filter(array_merge([$branch->category_id], $enabledCats)));

            $priority = 99;
            foreach ($preferredCategories as $idx => $pref) {
                if (in_array($pref, $allCats, true)) {
                    $priority = $idx;
                    $resolvedCategory = $pref;
                    break;
                }
            }

            $distKm = null;
            if ($lat !== null && $lng !== null && !empty($branch->latitude) && !empty($branch->longitude)) {
                $theta = $lng - (float) $branch->longitude;
                $dist = sin(deg2rad($lat)) * sin(deg2rad((float) $branch->latitude)) +
                    cos(deg2rad($lat)) * cos(deg2rad((float) $branch->latitude)) * cos(deg2rad($theta));
                $dist = rad2deg(acos(min(max($dist, -1.0), 1.0))) * 60 * 1.1515 * 1.609344;
                $distKm = round($dist, 1);
            }

            $candidates[] = [
                'priority' => $priority,
                'dist' => $distKm ?? PHP_FLOAT_MAX,
                'payload' => [
                    'branch_id' => $branch->branch_id,
                    'name' => $branch->name,
                    'category' => $resolvedCategory,
                    'contact_number' => $branch->contact_number,
                    'address' => $branch->address,
                    'distance_km' => $distKm,
                    'distance_text' => $distKm !== null ? "{$distKm} km away" : 'Nearby',
                ],
            ];
        }

        usort($candidates, function ($a, $b) {
            if ($a['priority'] !== $b['priority']) {
                return $a['priority'] <=> $b['priority'];
            }
            return $a['dist'] <=> $b['dist'];
        });

        $nearbyResponders = array_map(fn($c) => $c['payload'], array_slice($candidates, 0, 5));

        // Standard 24x7 Emergency Helplines
        $helplines = [
            ['name' => 'National Emergency', 'number' => '112', 'type' => 'all_in_one'],
            ['name' => 'Police Helpline', 'number' => '100', 'type' => 'police'],
            ['name' => 'Ambulance & Medical', 'number' => '108', 'type' => 'medical'],
            ['name' => 'Roadside Highway Patrol', 'number' => '1033', 'type' => 'highway'],
            ['name' => 'YathraCare 24x7 Roadside Support', 'number' => '1800-928-4722', 'type' => 'yathracare_support'],
        ];

        return response()->json([
            'success' => true,
            'message' => 'Emergency SOS alert recorded. Help is on the way.',
            'data' => [
                'sos_id' => $logId,
                'status' => 'PENDING',
                'emergency_type' => $validated['emergency_type'] ?? 'general',
                'helplines' => $helplines,
                'nearby_responders' => $nearbyResponders,
                'created_at' => now()->toDateTimeString(),
            ]
        ]);
    }

    public function getEmergencyServices(Request $request): JsonResponse
    {
        $helplines = [
            [
                'id' => 'national_112',
                'icon' => '🆘',
                'title' => 'National Emergency Helpline',
                'number' => '112',
                'subtitle' => 'All-in-One 24x7 Support (Police, Fire, Medical)',
                'color' => '#2E7D32',
                'type' => 'all_in_one',
            ],
            [
                'id' => 'police_100',
                'icon' => '🚓',
                'title' => 'Police Control Room',
                'number' => '100',
                'subtitle' => 'Immediate Police Assistance',
                'color' => '#1565C0',
                'type' => 'police',
            ],
            [
                'id' => 'ambulance_108',
                'icon' => '🚑',
                'title' => 'Ambulance & Medical Emergency',
                'number' => '108',
                'subtitle' => 'Government Free Medical Emergency Service',
                'color' => '#C62828',
                'type' => 'medical',
            ],
            [
                'id' => 'highway_1033',
                'icon' => '🛣️',
                'title' => 'National Highway Helpline',
                'number' => '1033',
                'subtitle' => 'Highway breakdown, emergency towing & first aid',
                'color' => '#E65100',
                'type' => 'highway',
            ],
            [
                'id' => 'yathracare_sos',
                'icon' => '🛠️',
                'title' => 'YathraCare Emergency SOS Desk',
                'number' => '1800-928-4722',
                'subtitle' => 'Dedicated on-demand mechanic & flatbed towing dispatch',
                'color' => '#D32F2F',
                'type' => 'yathracare_support',
            ],
        ];

        return response()->json([
            'success' => true,
            'data' => $helplines,
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | User Recently Viewed Services & Branches
    |--------------------------------------------------------------------------
    */
    private function ensureRecentlyViewedTable(): void
    {
        if (!Schema::hasTable('user_recently_viewed')) {
            try {
                Schema::create('user_recently_viewed', function (Blueprint $table) {
                    $table->id();
                    $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                    $table->string('branch_id');
                    $table->string('category_id')->nullable();
                    $table->timestamp('viewed_at')->useCurrent();
                    $table->timestamps();

                    $table->unique(['user_id', 'branch_id']);
                });
            } catch (\Exception $e) {}
        }
    }

    public function getRecentlyViewed(Request $request): JsonResponse
    {
        $this->ensureRecentlyViewedTable();
        $user = $request->user();

        $records = DB::table('user_recently_viewed')
            ->where('user_id', $user->id)
            ->orderBy('viewed_at', 'desc')
            ->take(10)
            ->get();

        if ($records->isEmpty()) {
            return response()->json([
                'success' => true,
                'data' => [],
            ]);
        }

        $branchIds = $records->pluck('branch_id')->toArray();
        $branches = DB::table('provider_locations')
            ->whereIn('branch_id', $branchIds)
            ->get()
            ->keyBy('branch_id');

        $result = [];
        foreach ($records as $record) {
            $branch = $branches->get($record->branch_id);
            if ($branch) {
                $enabledCats = is_string($branch->enabled_service_category_ids)
                    ? (json_decode($branch->enabled_service_category_ids, true) ?: [])
                    : (is_array($branch->enabled_service_category_ids) ? $branch->enabled_service_category_ids : []);
                $category = $record->category_id ?: ($branch->category_id ?? ($enabledCats[0] ?? 'workshop'));

                $photo = !empty($branch->provider_id)
                    ? $this->getBranchCategoryPhoto((int) $branch->provider_id, $branch->branch_id, $category)
                    : null;

                $ratingData = $this->getBranchRatingSummary($branch->branch_id, $category, (int) $branch->provider_id);
                $avgRating = (float) ($ratingData['average_rating'] ?? 0.0);
                $reviewCount = (int) ($ratingData['review_count'] ?? 0);
                $reviewsText = $reviewCount === 1 ? '1 review' : "{$reviewCount} reviews";

                $timingInfo = $this->resolveTimingStatus($branch->working_days ?? null, $branch->working_hours ?? null);

                $result[] = [
                    'id' => $branch->branch_id,
                    'branch_id' => $branch->branch_id,
                    'provider_id' => (int) $branch->provider_id,
                    'title' => $branch->name,
                    'name' => $branch->name,
                    'category_id' => $category,
                    'service_type' => $category,
                    'rating' => number_format($avgRating, 1, '.', ''),
                    'average_rating' => $avgRating,
                    'review_count' => $reviewCount,
                    'reviews' => $reviewsText,
                    'is_verified' => (bool) ($branch->is_document_verified ?? false),
                    'is_open' => $timingInfo['is_open'],
                    'closes_at_text' => $timingInfo['closes_at_text'],
                    'location' => array_values(array_filter([trim($branch->address ?? ''), trim($branch->landmark ?? '')])),
                    'location_text' => implode(', ', array_filter([trim($branch->address ?? ''), trim($branch->landmark ?? '')])),
                    'photo_url' => $photo,
                    'image_path' => $photo,
                    'contact_number' => $branch->contact_number,
                    'viewed_at' => $record->viewed_at,
                ];
                continue;
            }

            // Fallback lookup when recently viewed record refers to an individual Mechanic or Driver
            $rawId = (string) $record->branch_id;
            $catLower = strtolower((string) ($record->category_id ?? ''));
            if ($catLower === 'mechanic' || str_starts_with(strtolower($rawId), 'mechanic_')) {
                $mechId = (int) preg_replace('/^mechanic_/i', '', $rawId);
                $m = $mechId > 0 ? \App\Models\Mechanic::find($mechId) : null;
                if ($m) {
                    $spec = is_array($m->specialization_data) ? $m->specialization_data : (json_decode((string) $m->specialization_data, true) ?: []);
                    $item = $this->formatMechanicItem($m, $spec, null);
                    $locText = (string) ($item['work_area'] ?? $m->address ?? '');
                    $revCount = (int) ($item['review_count'] ?? 0);
                    $avgRat = (float) ($item['rating'] ?? 0.0);
                    $result[] = [
                        'id' => $rawId,
                        'branch_id' => $rawId,
                        'provider_id' => (int) $m->id,
                        'title' => $m->full_name,
                        'name' => $m->full_name,
                        'category_id' => 'mechanic',
                        'service_type' => 'mechanic',
                        'rating' => number_format($avgRat, 1, '.', ''),
                        'average_rating' => $avgRat,
                        'review_count' => $revCount,
                        'reviews' => $revCount === 1 ? '1 review' : "{$revCount} reviews",
                        'is_verified' => $item['is_verified'],
                        'is_open' => $item['is_available'],
                        'closes_at_text' => $item['is_available'] ? 'Available Now' : 'Offline',
                        'location' => $locText !== '' ? [$locText] : [],
                        'location_text' => $locText,
                        'photo_url' => $item['photo_path'],
                        'image_path' => $item['photo_path'],
                        'contact_number' => $item['contact_number'],
                        'viewed_at' => $record->viewed_at,
                    ];
                }
            } elseif ($catLower === 'driver' || str_starts_with(strtolower($rawId), 'driver_')) {
                $drvId = (int) preg_replace('/^driver_/i', '', $rawId);
                $d = $drvId > 0 ? \App\Models\Driver::find($drvId) : null;
                if ($d) {
                    $item = $this->formatDriverItem($d, null);
                    $locText = (string) ($item['work_area'] ?? $d->address ?? '');
                    $revCount = (int) ($item['review_count'] ?? 0);
                    $avgRat = (float) ($item['rating'] ?? 0.0);
                    $result[] = [
                        'id' => $rawId,
                        'branch_id' => $rawId,
                        'provider_id' => (int) $d->id,
                        'title' => $d->full_name,
                        'name' => $d->full_name,
                        'category_id' => 'driver',
                        'service_type' => 'driver',
                        'rating' => number_format($avgRat, 1, '.', ''),
                        'average_rating' => $avgRat,
                        'review_count' => $revCount,
                        'reviews' => $revCount === 1 ? '1 review' : "{$revCount} reviews",
                        'is_verified' => $item['is_verified'],
                        'is_open' => $item['is_open'],
                        'closes_at_text' => $item['status_text'],
                        'location' => $locText !== '' ? [$locText] : [],
                        'location_text' => $locText,
                        'photo_url' => $item['image_path'],
                        'image_path' => $item['image_path'],
                        'contact_number' => $item['phone_number'],
                        'viewed_at' => $record->viewed_at,
                    ];
                }
            }
        }

        return response()->json([
            'success' => true,
            'data' => $result,
        ]);
    }

    public function recordRecentlyViewed(Request $request): JsonResponse
    {
        $this->ensureRecentlyViewedTable();
        $user = $request->user();

        $validated = $request->validate([
            'branch_id' => 'required|string|max:100',
            'category_id' => 'nullable|string|max:80',
        ]);

        $now = now();

        DB::table('user_recently_viewed')->upsert(
            [
                'user_id' => $user->id,
                'branch_id' => $validated['branch_id'],
                'category_id' => $validated['category_id'] ?? null,
                'viewed_at' => $now,
                'updated_at' => $now,
                'created_at' => $now,
            ],
            ['user_id', 'branch_id'],
            ['category_id', 'viewed_at', 'updated_at']
        );

        return response()->json([
            'success' => true,
            'message' => 'Recently viewed record updated successfully',
        ]);
    }

    public function clearRecentlyViewed(Request $request): JsonResponse
    {
        $this->ensureRecentlyViewedTable();
        $user = $request->user();

        DB::table('user_recently_viewed')->where('user_id', $user->id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Recently viewed history cleared successfully',
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Notification & Communication Preferences (Push / SMS / Email)
    |--------------------------------------------------------------------------
    */
    private function ensureNotificationPreferencesTable(): void
    {
        if (!Schema::hasTable('user_notification_preferences')) {
            try {
                Schema::create('user_notification_preferences', function (Blueprint $table) {
                    $table->id();
                    $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
                    $table->boolean('push_enabled')->default(true);
                    $table->boolean('sms_enabled')->default(true);
                    $table->boolean('email_enabled')->default(true);
                    $table->boolean('promotional_enabled')->default(false);
                    $table->boolean('service_updates_enabled')->default(true);
                    $table->timestamps();
                });
            } catch (\Exception $e) {}
        }
    }

    public function getNotificationPreferences(Request $request): JsonResponse
    {
        $this->ensureNotificationPreferencesTable();
        $user = $request->user();

        $pref = DB::table('user_notification_preferences')->where('user_id', $user->id)->first();
        if (!$pref) {
            $id = DB::table('user_notification_preferences')->insertGetId([
                'user_id' => $user->id,
                'push_enabled' => true,
                'sms_enabled' => true,
                'email_enabled' => true,
                'promotional_enabled' => false,
                'service_updates_enabled' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $pref = DB::table('user_notification_preferences')->where('id', $id)->first();
        }

        return response()->json([
            'success' => true,
            'data' => [
                'push_enabled' => (bool)$pref->push_enabled,
                'sms_enabled' => (bool)$pref->sms_enabled,
                'email_enabled' => (bool)$pref->email_enabled,
                'promotional_enabled' => (bool)$pref->promotional_enabled,
                'service_updates_enabled' => (bool)$pref->service_updates_enabled,
            ]
        ]);
    }

    public function updateNotificationPreferences(Request $request): JsonResponse
    {
        $this->ensureNotificationPreferencesTable();
        $user = $request->user();

        $current = DB::table('user_notification_preferences')->where('user_id', $user->id)->first();

        $data = [
            'push_enabled' => $request->has('push_enabled') ? $request->boolean('push_enabled') : ($current ? (bool)$current->push_enabled : true),
            'sms_enabled' => $request->has('sms_enabled') ? $request->boolean('sms_enabled') : ($current ? (bool)$current->sms_enabled : true),
            'email_enabled' => $request->has('email_enabled') ? $request->boolean('email_enabled') : ($current ? (bool)$current->email_enabled : true),
            'promotional_enabled' => $request->has('promotional_enabled') ? $request->boolean('promotional_enabled') : ($current ? (bool)$current->promotional_enabled : false),
            'service_updates_enabled' => $request->has('service_updates_enabled') ? $request->boolean('service_updates_enabled') : ($current ? (bool)$current->service_updates_enabled : true),
            'updated_at' => now(),
        ];

        if ($current) {
            DB::table('user_notification_preferences')->where('user_id', $user->id)->update($data);
        } else {
            $data['user_id'] = $user->id;
            $data['created_at'] = now();
            DB::table('user_notification_preferences')->insert($data);
        }

        return response()->json([
            'success' => true,
            'message' => 'Notification preferences updated successfully',
            'data' => [
                'push_enabled' => (bool)$data['push_enabled'],
                'sms_enabled' => (bool)$data['sms_enabled'],
                'email_enabled' => (bool)$data['email_enabled'],
                'promotional_enabled' => (bool)$data['promotional_enabled'],
                'service_updates_enabled' => (bool)$data['service_updates_enabled'],
            ]
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Service Booking / Activity History
    |--------------------------------------------------------------------------
    */
    private function ensureServiceBookingsTable(): void
    {
        if (!Schema::hasTable('user_service_bookings')) {
            try {
                Schema::create('user_service_bookings', function (Blueprint $table) {
                    $table->id();
                    $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                    $table->string('booking_number')->unique();
                    $table->string('category_slug'); // workshop, towing, etc.
                    $table->string('service_name');
                    $table->string('provider_name')->nullable();
                    $table->string('branch_name')->nullable();
                    $table->string('vehicle_details')->nullable();
                    $table->decimal('total_amount', 10, 2)->default(0);
                    $table->string('status')->default('completed'); // pending, ongoing, completed, cancelled
                    $table->timestamp('booking_date')->nullable();
                    $table->text('notes')->nullable();
                    $table->timestamps();
                });
            } catch (\Exception $e) {}
        }
    }

    public function listServiceHistory(Request $request): JsonResponse
    {
        $this->ensureServiceBookingsTable();
        $user = $request->user();

        $status = $request->query('status'); // all, completed, ongoing, cancelled
        $query = DB::table('user_service_bookings')->where('user_id', $user->id);

        if ($status && $status !== 'all') {
            $query->where('status', $status);
        }

        $bookings = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'success' => true,
            'data' => $bookings->map(function ($b) {
                return [
                    'id' => $b->id,
                    'booking_number' => $b->booking_number,
                    'category_slug' => $b->category_slug,
                    'service_name' => $b->service_name,
                    'provider_name' => $b->provider_name ?? '',
                    'branch_name' => $b->branch_name ?? '',
                    'vehicle_details' => $b->vehicle_details ?? '',
                    'total_amount' => (float)$b->total_amount,
                    'status' => $b->status,
                    'booking_date' => $b->booking_date,
                    'created_at' => $b->created_at,
                ];
            })->values(),
        ]);
    }

    public function getServiceHistoryDetails(Request $request, $id): JsonResponse
    {
        $this->ensureServiceBookingsTable();
        $user = $request->user();

        $booking = DB::table('user_service_bookings')
            ->where('id', $id)
            ->where('user_id', $user->id)
            ->first();

        if (!$booking) {
            return response()->json([
                'success' => false,
                'message' => 'Booking record not found',
                'data' => null,
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $booking->id,
                'booking_number' => $booking->booking_number,
                'category_slug' => $booking->category_slug,
                'service_name' => $booking->service_name,
                'provider_name' => $booking->provider_name ?? '',
                'branch_name' => $booking->branch_name ?? '',
                'vehicle_details' => $booking->vehicle_details ?? '',
                'total_amount' => (float)$booking->total_amount,
                'status' => $booking->status,
                'booking_date' => $booking->booking_date,
                'notes' => $booking->notes ?? '',
                'created_at' => $booking->created_at,
            ]
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | Help Centre / FAQ / Support
    |--------------------------------------------------------------------------
    */
    public function getHelpCentre(Request $request): JsonResponse
    {
        $supportInfo = [
            'helpline_number' => '+91 98765 43210',
            'support_email' => 'support@yathracare.com',
            'whatsapp_support' => '+91 98765 43210',
            'operational_hours' => '24x7 Roadside & Customer Assistance',
            'website_url' => 'https://relaxplzz.com/yatracare',
        ];

        $faqs = [
            [
                'id' => 1,
                'category' => 'SOS & Emergency',
                'question' => 'How does the Emergency SOS button work?',
                'answer' => 'Tapping the SOS button immediately alerts nearby certified roadside assistance mechanics and flatbed towing vehicles within a 10km radius with your live GPS location.'
            ],
            [
                'id' => 2,
                'category' => 'Garage & Documents',
                'question' => 'Is my vehicle document vault secure?',
                'answer' => 'Yes. All vehicle RC, Insurance, and PUC documents are encrypted and accessible only to your verified authenticated phone session.'
            ],
            [
                'id' => 3,
                'category' => 'Service Booking',
                'question' => 'How do I track my active service status?',
                'answer' => 'You can view ongoing service statuses in the Service History screen under the Ongoing tab, including real-time updates from the service center.'
            ],
            [
                'id' => 4,
                'category' => 'Payments & Invoicing',
                'question' => 'What payment methods are supported?',
                'answer' => 'We support UPI (GPay, PhonePe, Paytm), Credit/Debit cards, Net Banking, and direct Cash on Delivery at authorized service centers.'
            ],
            [
                'id' => 5,
                'category' => 'Account & Privacy',
                'question' => 'Can I delete my account and data?',
                'answer' => 'Yes. You can permanently delete your user account and all associated vehicles, addresses, and favorites at any time from Profile -> Delete Account.'
            ]
        ];

        return response()->json([
            'success' => true,
            'data' => [
                'support' => $supportInfo,
                'faqs' => $faqs,
            ]
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | User Logout & Permanent Delete Account
    |--------------------------------------------------------------------------
    */
    public function logout(Request $request): JsonResponse
    {
        $user = $request->user();
        if ($user && $user->currentAccessToken()) {
            $user->currentAccessToken()->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully'
        ]);
    }

    public function deleteAccount(Request $request): JsonResponse
    {
        $user = $request->user();
        if (!$user) {
            return response()->json(['success' => false, 'message' => 'User not found'], 404);
        }

        // Clean up user-related records
        try {
            DB::table('user_addresses')->where('user_id', $user->id)->delete();
            DB::table('user_vehicles')->where('user_id', $user->id)->delete();
            DB::table('user_vehicle_documents')->where('user_id', $user->id)->delete();
            DB::table('user_favorites')->where('user_id', $user->id)->delete();
            DB::table('user_notifications')->where('user_id', $user->id)->delete();
            if (Schema::hasTable('user_emergency_contacts')) {
                DB::table('user_emergency_contacts')->where('user_id', $user->id)->delete();
            }
            if (Schema::hasTable('user_notification_preferences')) {
                DB::table('user_notification_preferences')->where('user_id', $user->id)->delete();
            }
            if (Schema::hasTable('user_service_bookings')) {
                DB::table('user_service_bookings')->where('user_id', $user->id)->delete();
            }

            // Revoke all tokens
            $user->tokens()->delete();

            // Delete the user record
            $user->delete();
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to delete account: ' . $e->getMessage()
            ], 500);
        }

        return response()->json([
            'success' => true,
            'message' => 'Account and all associated personal data permanently deleted successfully'
        ]);
    }
}


