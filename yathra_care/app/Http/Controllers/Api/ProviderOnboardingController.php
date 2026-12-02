<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderService;
use App\Models\ProviderDocument;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ProviderOnboardingController extends Controller
{
    public function submitDetails(Request $request)
    {
        $request->validate([
            'business_name' => 'required|string|max:255',
            'owner_name' => 'required|string|max:255',
            'email' => 'nullable|email|max:255',
            'service_area' => 'nullable|string',
            'working_days' => 'nullable|string',
            'working_hours' => 'nullable|string',
            'contact_numbers' => 'nullable|array',
            'whatsapp_numbers' => 'nullable|array',
            'is_24x7_available' => 'boolean',
            'locations' => 'required|array',
            'locations.*.address' => 'required|string',
            'locations.*.latitude' => 'nullable|numeric',
            'locations.*.longitude' => 'nullable|numeric',
            'locations.*.mechanic_count' => 'nullable|integer',
            'locations.*.towing_vehicle_count' => 'nullable|integer',
            'locations.*.driver_count' => 'nullable|integer',
            'locations.*.fuel_van_count' => 'nullable|integer',
            'services' => 'nullable|array',
            'services.*.service_id' => 'required|exists:services,id',
            'services.*.category_id' => 'required|string',
        ]);

        $user = $request->user();

        return DB::transaction(function () use ($request, $user) {
            $provider = Provider::firstOrNew(['user_id' => $user->id]);
            $provider->business_name = $request->business_name;
            $provider->owner_name = $request->owner_name;
            if ($request->exists('email')) $provider->email = $request->email;
            if ($request->exists('service_area')) $provider->service_area = $request->service_area;
            if ($request->exists('working_days')) $provider->working_days = $request->working_days;
            if ($request->exists('working_hours')) $provider->working_hours = $request->working_hours;
            if ($request->exists('contact_numbers')) $provider->contact_numbers = $request->contact_numbers;
            if ($request->exists('whatsapp_numbers')) $provider->whatsapp_numbers = $request->whatsapp_numbers;
            if ($request->exists('is_24x7_available')) $provider->is_24x7_available = $request->is_24x7_available ?? false;
            if (!in_array(strtoupper((string) $provider->status), ['APPROVED', 'UNDER_REVIEW', 'ACTIVE'], true)) {
                $provider->status = 'UNDER_REVIEW';
            }
            $provider->save();

            // Update existing locations in-place when matched by branch_id/id/index to preserve branch IDs
            $existingLocations = $provider->locations()->orderBy('id', 'asc')->get();
            foreach ($request->locations as $index => $loc) {
                $requestedBranchId = $loc['id'] ?? $loc['branch_id'] ?? null;
                $existingLoc = null;
                if ($requestedBranchId) {
                    $existingLoc = $existingLocations->first(function ($b) use ($requestedBranchId) {
                        return (string) $b->branch_id === (string) $requestedBranchId || (string) $b->id === (string) $requestedBranchId;
                    });
                }
                if (!$existingLoc && isset($existingLocations[$index])) {
                    $existingLoc = $existingLocations[$index];
                }

                $branchData = [
                    'name' => !empty($loc['name'])
                        ? $loc['name']
                        : ($existingLoc?->name
                            ?: ($request->business_name
                                ? ($index === 0 ? $request->business_name : ($request->business_name . ' Branch ' . ($index + 1)))
                                : ($index === 0 ? 'Main Branch' : ('Branch ' . ($index + 1)))
                            )
                        ),
                    'address' => $loc['address'],
                    'landmark' => $loc['landmark'] ?? ($existingLoc?->landmark),
                    'latitude' => $loc['latitude'] ?? ($existingLoc?->latitude),
                    'longitude' => $loc['longitude'] ?? ($existingLoc?->longitude),
                    'is_primary' => $loc['is_primary'] ?? ($existingLoc ? $existingLoc->is_primary : ($index === 0)),
                    'contact_number' => $loc['contact_number'] ?? ($request->contact_numbers[0] ?? $existingLoc?->contact_number),
                    'whatsapp_number' => $loc['whatsapp_number'] ?? ($request->whatsapp_numbers[0] ?? $existingLoc?->whatsapp_number),
                    'working_days' => $loc['working_days'] ?? ($request->working_days ?: ($existingLoc?->working_days ?: 'Mon-Sun')),
                    'working_hours' => $loc['working_hours'] ?? ($request->working_hours ?: ($existingLoc?->working_hours ?: '09:00 AM - 09:00 PM')),
                    'mechanic_count' => $loc['mechanic_count'] ?? ($existingLoc?->mechanic_count ?? 0),
                    'towing_vehicle_count' => $loc['towing_vehicle_count'] ?? ($existingLoc?->towing_vehicle_count ?? 0),
                    'driver_count' => $loc['driver_count'] ?? ($existingLoc?->driver_count ?? 0),
                    'fuel_van_count' => $loc['fuel_van_count'] ?? ($existingLoc?->fuel_van_count ?? 0),
                    'status' => $existingLoc?->status ?: 'ACTIVE',
                ];

                if ($existingLoc) {
                    $existingLoc->update($branchData);
                } else {
                    $branchData['branch_id'] = $requestedBranchId ?: ('branch_' . time() . '_' . ($index + 1));
                    $provider->locations()->create($branchData);
                }
            }

            // Sync services while preserving existing ProviderService IDs
            if ($request->has('services')) {
                $desiredKeys = [];
                foreach ($request->services as $srv) {
                    $srvId = (int) $srv['service_id'];
                    $catId = (string) $srv['category_id'];
                    $desiredKeys["{$catId}:{$srvId}"] = ['service_id' => $srvId, 'category_id' => $catId];
                }
                $existingRows = $provider->providerServices()->get();
                foreach ($existingRows as $row) {
                    $key = "{$row->category_id}:{$row->service_id}";
                    if (!isset($desiredKeys[$key])) {
                        $row->delete();
                    } else {
                        unset($desiredKeys[$key]);
                    }
                }
                foreach ($desiredKeys as $toCreate) {
                    $provider->providerServices()->create($toCreate);
                }
            }

            return response()->json([
                'success' => true,
                'message' => 'Provider onboarding details submitted successfully.',
                'data' => $provider->fresh()->load(['locations', 'providerServices']),
            ]);
        });
    }

    public function getBusinessTypes(Request $request)
    {
        $allTypes = [
            ['id' => 'workshop', 'title' => 'Workshop', 'description' => 'Vehicle repair & maintenance', 'image_path' => 'assets/images/workshop.png'],
            ['id' => 'mechanic', 'title' => 'Mechanic', 'description' => 'On-road repair & Assistance', 'image_path' => 'assets/images/mechanic.png'],
            ['id' => 'fuel', 'title' => 'Fuel', 'description' => 'Fuel Delivery & Assistance', 'image_path' => 'assets/images/fuel.png'],
            ['id' => 'taxi_service', 'title' => 'Taxi Service', 'description' => 'Taxi & Cab Service', 'image_path' => 'assets/images/taxi_service.png'],
            ['id' => 'doorstep_service', 'title' => 'Doorstep Service', 'description' => 'Service at your location', 'image_path' => 'assets/images/doorstep_service.png'],
            ['id' => 'towing', 'title' => 'Towing', 'description' => 'Vehicle Towing & Transport', 'image_path' => 'assets/images/towing.png'],
            ['id' => 'service_station', 'title' => 'Service Station', 'description' => 'Reliable Vehicle Care', 'image_path' => 'assets/images/service_station.png'],
            ['id' => 'ev_charging', 'title' => 'EV Charging Station', 'description' => 'Fast EV Charging', 'image_path' => 'assets/images/ev_charging.png'],
            ['id' => 'vehicle_detailing', 'title' => 'Vehicle Detailing', 'description' => 'Premium Vehicle Detailing', 'image_path' => 'assets/images/vehicle_detailing.png'],
            ['id' => 'pollution_check', 'title' => 'Pollution Check', 'description' => 'Quick Emission Check', 'image_path' => 'assets/images/pollution_check.png'],
            ['id' => 'driver', 'title' => 'Driver', 'description' => 'Professional Driver Assistance', 'image_path' => 'assets/images/driver.png'],
            ['id' => 'market_place', 'title' => 'Market Place', 'description' => 'Trusted Vehicle Marketplace', 'image_path' => 'assets/images/market_place.png'],
            ['id' => 'vehicle_scrap', 'title' => 'Vehicle Scrap', 'description' => 'Easy Vehicle Scrapping', 'image_path' => 'assets/images/vehicle_scrap.png'],
            ['id' => 'ambulance', 'title' => 'Ambulance', 'description' => 'Emergency Medical Transport', 'image_path' => 'assets/images/ambulance.png'],
            ['id' => 'rental', 'title' => 'Rental', 'description' => 'Car & Bike Rental', 'image_path' => 'assets/images/rental.png'],
            ['id' => 'tyre_repair', 'title' => 'Tyre Repair', 'description' => 'Tyre Repair & Replacement', 'image_path' => 'assets/images/tyre_repair.png'],
            ['id' => 'vehicle_care', 'title' => 'Vehicle Care', 'description' => 'Car Wash & Detailing', 'image_path' => 'assets/images/vehicle_care.png'],
            ['id' => 'parking', 'title' => 'Parking', 'description' => 'Parking space Management', 'image_path' => 'assets/images/parking.png'],
            ['id' => 'accessories', 'title' => 'Accessories', 'description' => 'Vehicle Accessories & parts', 'image_path' => 'assets/images/accessories.png'],
        ];

        $user = $request->user();
        if ($user && $user->provider) {
            $assignedSlugs = $user->provider->businessAssignments()->pluck('business_type_slug')->map(function($s) {
                return str_replace('-', '_', $s);
            })->toArray();

            // If the provider has specific assignments assigned by Super Admin, filter to only those
            if (!empty($assignedSlugs)) {
                $filteredTypes = array_values(array_filter($allTypes, function ($item) use ($assignedSlugs) {
                    $itemNormalized = str_replace('-', '_', $item['id']);
                    return in_array($itemNormalized, $assignedSlugs);
                }));

                return response()->json([
                    'success' => true,
                    'data' => $filteredTypes
                ]);
            }
        }

        return response()->json([
            'success' => true,
            'data' => $allTypes
        ]);
    }

    public function selectBusinessType(Request $request)
    {
        $request->validate([
            'business_types' => 'required|array',
            'business_types.*' => 'string'
        ]);

        $user = $request->user();
        $provider = Provider::where('user_id', $user->id)->first();
        if (!$provider) {
            $provider = Provider::create([
                'user_id' => $user->id,
                'business_name' => 'Pending',
                'owner_name' => 'Pending',
                'status' => 'DRAFT'
            ]);
        }

        $assignedSlugs = $provider->businessAssignments()->pluck('business_type_slug')->map(function($s) {
            return str_replace('-', '_', $s);
        })->toArray();

        if (!empty($assignedSlugs)) {
            foreach ($request->business_types as $bt) {
                $normalizedBt = str_replace('-', '_', $bt);
                if (!in_array($normalizedBt, $assignedSlugs)) {
                    return response()->json([
                        'success' => false,
                        'message' => "Business type '{$bt}' has not been assigned to your provider account by Super Admin."
                    ], 403);
                }
            }
        }

        $existingTypes = is_array($provider->business_types) ? $provider->business_types : [];
        $mergedTypes = array_values(array_unique(array_filter(array_merge($existingTypes, $request->business_types))));
        $provider->update(['business_types' => $mergedTypes]);

        // Ensure provider has a primary branch with these selected business types
        $primaryBranch = $provider->ensurePrimaryBranch();

        // Also ensure primary branch enabled_service_category_ids includes all newly selected business types
        $primaryCats = is_array($primaryBranch->enabled_service_category_ids) ? $primaryBranch->enabled_service_category_ids : [];
        $nonIndiv = array_values(array_filter($mergedTypes, fn($t) => $t !== 'mechanic' && $t !== 'driver'));
        $updatedCats = array_values(array_unique(array_filter(array_merge($primaryCats, $nonIndiv))));
        if ($updatedCats != $primaryCats) {
            $primaryBranch->update(['enabled_service_category_ids' => $updatedCats]);
            $primaryBranch->refresh();
        }

        return response()->json([
            'success' => true,
            'message' => 'Business type selected successfully',
            'data' => $provider,
            'primary_branch' => $primaryBranch->toFlutterBranchArray(),
        ]);
    }

    /**
     * Submit business details supporting both composite and single-branch payloads.
     */
    public function submitBusinessDetails(Request $request)
    {
        $user = $request->user();
        $provider = Provider::where('user_id', $user->id)->firstOrFail();

        $allData = $request->all();
        if (empty($allData)) {
            return response()->json(['success' => false, 'message' => 'No business details provided.'], 422);
        }

        return DB::transaction(function () use ($provider, $user, $allData) {
            $storedDetails = $provider->business_details ?? [];
            $customBrandService = app(\App\Services\CustomBrandService::class);

            // If the payload is keyed by category (e.g. detailsMap, 'workshop', or composite key 'branch_1:workshop')
            foreach ($allData as $key => $details) {
                if (is_array($details)) {
                    $brandList = $details['brands_supported'] ?? ($details['brands'] ?? ($details['supported_tyre_brands'] ?? null));
                    $customBrandsInput = $details['custom_brands'] ?? null;
                    if (is_array($brandList) || is_array($customBrandsInput)) {
                        $fallbackCat = $details['vehicle_category']
                            ?? ($details['vehicles_supported'][0] ?? ($details['vehicles_serviced'][0] ?? null));
                        $synced = $customBrandService->syncBrandsFromProviderSave(
                            $user,
                            is_array($brandList) ? $brandList : [],
                            is_array($customBrandsInput) ? $customBrandsInput : null,
                            $fallbackCat
                        );
                        if (isset($details['brands_supported'])) {
                            $details['brands_supported'] = $synced;
                        }
                        if (isset($details['brands'])) {
                            $details['brands'] = $synced;
                        }
                        if (isset($details['supported_tyre_brands'])) {
                            $details['supported_tyre_brands'] = $synced;
                        }
                        unset($details['custom_brands']);
                    }

                    $existingCatDetails = (isset($storedDetails[$key]) && is_array($storedDetails[$key])) ? $storedDetails[$key] : [];
                    $storedDetails[$key] = array_merge($existingCatDetails, array_filter($details, fn($v) => $v !== null));

                    // Update common provider fields from details
                    if (!empty($details['business_name'])) {
                        $provider->update([
                            'business_name' => $details['business_name'],
                            'owner_name' => $details['owner_name'] ?? $provider->owner_name,
                            'email' => $details['email'] ?? $provider->email,
                            'service_area' => $details['service_area'] ?? $provider->service_area,
                            'working_days' => $details['working_days'] ?? $provider->working_days,
                            'working_hours' => $details['working_hours'] ?? $provider->working_hours,
                            'contact_numbers' => $details['contact_numbers'] ?? (!empty($details['contact_number']) ? [$details['contact_number']] : $provider->contact_numbers),
                            'whatsapp_numbers' => $details['whatsapp_numbers'] ?? (!empty($details['whatsapp_number']) ? [$details['whatsapp_number']] : $provider->whatsapp_numbers),
                        ]);
                    }

                    // If locations are nested inside the service details, sync to branches
                    if (!empty($details['locations']) && is_array($details['locations'])) {
                        foreach ($details['locations'] as $idx => $loc) {
                            $branchId = $loc['id'] ?? null;
                            $locQuery = $provider->locations();
                            if ($branchId) {
                                $locQuery->where(function ($q) use ($branchId) {
                                    $q->where('branch_id', $branchId)->orWhere('id', $branchId);
                                });
                            } else {
                                $locQuery->where('address', $loc['address'] ?? '');
                            }

                            $existing = $locQuery->first();
                            $existingLocCount = $provider->locations()->count();
                            if (!$existing && !$branchId && count($details['locations']) === 1 && $existingLocCount > 0) {
                                $existing = $provider->locations()->where('is_primary', true)->first()
                                    ?? $provider->locations()->orderBy('id', 'asc')->first();
                            }

                            $isPrimary = $loc['is_primary'] ?? ($existing ? $existing->is_primary : ($idx === 0 && $existingLocCount === 0));

                            $fallbackBranchName = !empty($loc['name'])
                                ? $loc['name']
                                : ($existing
                                    ? $existing->name
                                    : (!empty($details['business_name'])
                                        ? ($idx === 0 && $existingLocCount === 0 ? $details['business_name'] : ($details['business_name'] . ' Branch ' . ($existingLocCount + $idx + 1)))
                                        : ($provider->business_name
                                            ? ($idx === 0 && $existingLocCount === 0 ? $provider->business_name : ($provider->business_name . ' Branch ' . ($existingLocCount + $idx + 1)))
                                            : ($idx === 0 && $existingLocCount === 0 ? 'Main Branch' : ('Branch ' . ($existingLocCount + $idx + 1)))
                                        )
                                    )
                                );

                            $existingCategories = $existing ? ($existing->enabled_service_category_ids ?? []) : [];
                            $incomingCategories = $loc['available_services'] ?? ($loc['enabled_service_category_ids'] ?? [$details['category_id'] ?? null]);
                            $mergedCategories = array_values(array_unique(array_filter(array_merge($existingCategories, is_array($incomingCategories) ? $incomingCategories : [$incomingCategories]))));

                            $locData = [
                                'name' => $fallbackBranchName,
                                'address' => $loc['address'] ?? ($existing ? $existing->address : ''),
                                'landmark' => $loc['landmark'] ?? ($existing ? $existing->landmark : null),
                                'latitude' => $loc['latitude'] ?? ($existing ? $existing->latitude : null),
                                'longitude' => $loc['longitude'] ?? ($existing ? $existing->longitude : null),
                                'contact_number' => $loc['contact_number'] ?? ($existing ? $existing->contact_number : null),
                                'whatsapp_number' => $loc['whatsapp_number'] ?? ($existing ? $existing->whatsapp_number : null),
                                'working_days' => $loc['working_days'] ?? ($existing ? $existing->working_days : 'Mon-Sun'),
                                'working_hours' => $loc['working_hours'] ?? ($existing ? $existing->working_hours : '09:00 AM - 09:00 PM'),
                                'is_primary' => (bool) $isPrimary,
                                'enabled_service_category_ids' => $mergedCategories,
                                'is_document_verified' => $loc['is_document_verified'] ?? ($existing ? $existing->is_document_verified : false),
                            ];

                            if ($existing) {
                                $existing->update($locData);
                            } else {
                                $locData['provider_id'] = $provider->id;
                                $locData['branch_id'] = $branchId ?: ('branch_' . time() . '_' . rand(100, 999));
                                ProviderLocation::create($locData);
                            }
                        }
                    }
                }
            }

            // Also check top-level single form fields
            if (isset($allData['business_name'])) {
                $provider->update([
                    'business_name' => $allData['business_name'] ?? $provider->business_name,
                    'owner_name' => $allData['owner_name'] ?? $provider->owner_name,
                    'email' => $allData['email'] ?? $provider->email,
                    'service_area' => $allData['service_area'] ?? $provider->service_area,
                    'working_days' => $allData['working_days'] ?? $provider->working_days,
                    'working_hours' => $allData['working_hours'] ?? $provider->working_hours,
                    'contact_numbers' => $allData['contact_numbers'] ?? ($allData['contact_number'] ? [$allData['contact_number']] : $provider->contact_numbers),
                    'whatsapp_numbers' => $allData['whatsapp_numbers'] ?? ($allData['whatsapp_number'] ? [$allData['whatsapp_number']] : $provider->whatsapp_numbers),
                ]);
            }

            $provider->business_details = $storedDetails;
            $provider->save();

            return response()->json([
                'success' => true,
                'message' => 'Business details saved successfully',
                'data' => [
                    'provider' => $provider->fresh(),
                    'branches' => $provider->locations()->get()->map->toFlutterBranchArray()
                ]
            ]);
        });
    }

    public function getServiceCatalog(Request $request)
    {
        $user = $request->user();
        $provider = $user ? $user->provider : null;
        $branchId = $request->query('branch_id');

        // Collect IDs of already added services for this provider (and branch if given)
        $addedServiceIds = [];
        if ($provider) {
            $hasBranchCol = \Illuminate\Support\Facades\Schema::hasColumn('provider_services', 'branch_id');
            $query = $provider->providerServices();
            if ($branchId && $hasBranchCol) {
                // Find matching branch
                $targetBranch = $provider->locations()->where(function ($q) use ($branchId) {
                    $q->where('branch_id', $branchId)->orWhere('id', $branchId);
                })->first();

                $canonicalBranchId = $targetBranch ? ($targetBranch->branch_id ?: ('branch_' . $targetBranch->id)) : $branchId;

                // Match exact branch_id or NULL fallback only if primary branch
                $query->where(function ($q) use ($canonicalBranchId, $targetBranch) {
                    $q->where('branch_id', $canonicalBranchId);
                    if ($targetBranch && $targetBranch->is_primary) {
                        $q->orWhereNull('branch_id');
                    }
                });

                // Also strictly enforce that only categories enabled on this branch count as added
                if ($targetBranch && is_array($targetBranch->enabled_service_category_ids)) {
                    $enabledCats = array_map(fn($c) => str_replace('-', '_', strtolower($c)), $targetBranch->enabled_service_category_ids);
                    $query->whereIn('category_id', $enabledCats);
                }
            }
            $addedServiceIds = $query->pluck('service_id')->filter()->map(fn($id) => (string)$id)->toArray();
        }

        $categories = \App\Models\Category::with(['services' => function ($query) {
            $query->where('status', 1);
        }])->where('status', 1)->get();

        // Transform to match the frontend expected structure
        $catalog = $categories->map(function ($category) use ($addedServiceIds) {
            return [
                'id' => (string) $category->id,
                'name' => $category->name,
                'slug' => $category->slug,
                'services' => $category->services->map(function ($service) use ($category, $addedServiceIds) {
                    $isAdded = in_array((string)$service->id, $addedServiceIds, true);
                    return [
                        'id' => (string) $service->id,
                        'service_id' => $service->id,
                        'title' => $service->name,
                        'description' => $service->description,
                        'icon_svg_path' => $service->image,
                        'category_id' => $category->slug,
                        'is_added' => $isAdded,
                        'status_text' => $isAdded ? 'Already Added' : 'Add Service',
                    ];
                })
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $catalog,
            'added_service_ids' => array_values(array_unique($addedServiceIds)),
        ]);
    }

    public function submitServicesPhotos(Request $request)
    {
        $request->validate([
            'branch_id' => 'nullable|string',
            'category_id' => 'nullable|string',
            'selected_services' => 'nullable|array',
            'selected_services.*.id' => 'nullable',
            'selected_services.*.category_id' => 'nullable|string',
            'main_photos' => 'nullable',
            'work_photos' => 'nullable',
        ]);

        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();

        // Optional branch resolution for contextual keys
        $branchInput = $request->input('branch_id');
        $branch = null;
        if ($branchInput) {
            $branch = $provider->locations()
                ->where(function ($q) use ($branchInput) {
                    $q->where('branch_id', $branchInput)->orWhere('id', $branchInput);
                })
                ->first();
        }

        // Persist services if supplied
        if ($request->has('selected_services') && is_array($request->selected_services)) {
            // Check for category mismatch with database service
            foreach ($request->selected_services as $srv) {
                if (!empty($srv['id']) && !empty($srv['category_id']) && is_numeric($srv['id'])) {
                    $dbService = \App\Models\Service::with('category')->find($srv['id']);
                    if ($dbService && $dbService->category) {
                        $expectedSlug = $dbService->category->slug ?? '';
                        if ($expectedSlug && $srv['category_id'] !== $expectedSlug) {
                            return response()->json([
                                'success' => false,
                                'message' => "Service {$srv['id']} does not belong to category {$srv['category_id']}"
                            ], 422);
                        }
                    }
                }
            }

            $updatedCategoryIds = collect($request->selected_services)
                ->pluck('category_id')
                ->filter()
                ->unique()
                ->toArray();

            $targetBranchId = $branch ? ($branch->branch_id ?: ('branch_' . $branch->id)) : null;

            $desiredTriples = [];
            foreach ($request->selected_services as $srv) {
                if (empty($srv['id']) && empty($srv['title']) && empty($srv['name'])) continue;
                $srvCategoryId = $srv['category_id'] ?? null;
                if (empty($srvCategoryId) && $request->filled('category_id')) {
                    $srvCategoryId = $request->input('category_id');
                }
                if (empty($srvCategoryId)) continue;

                $resolvedServiceId = null;
                $rawId = $srv['id'] ?? null;
                $title = $srv['title'] ?? ($srv['name'] ?? null);

                // 1. Try finding by numeric ID directly
                if (!empty($rawId) && is_numeric($rawId)) {
                    $dbService = \App\Models\Service::find((int) $rawId);
                    if ($dbService) {
                        $resolvedServiceId = $dbService->id;
                    }
                }

                // 2. If not found, try finding or mapping Category model
                $categoryModel = \App\Models\Category::where('slug', $srvCategoryId)
                    ->orWhere('id', is_numeric($srvCategoryId) ? (int)$srvCategoryId : 0)
                    ->first();

                if (!$resolvedServiceId) {
                    $serviceName = !empty($title) ? $title : ucwords(str_replace(['_', '-'], ' ', preg_replace('/^[a-z]+_/', '', (string)$rawId)));
                    if (empty($serviceName)) {
                        $serviceName = (string)$rawId;
                    }
                    $baseSlug = \Illuminate\Support\Str::slug($serviceName ?: (string)$rawId);

                    // 1. First check if a service with exact slug or name already exists in database
                    $existingService = \App\Models\Service::where('slug', $baseSlug)
                        ->orWhere('name', $serviceName)
                        ->first();

                    if ($existingService) {
                        $resolvedServiceId = $existingService->id;
                    } else {
                        // Resolve or create category
                        $catId = $categoryModel ? $categoryModel->id : 1;
                        if (!$categoryModel) {
                            $categoryModel = \App\Models\Category::firstOrCreate(
                                ['slug' => $srvCategoryId],
                                ['name' => ucwords(str_replace(['_', '-'], ' ', $srvCategoryId)), 'status' => 1]
                            );
                            $catId = $categoryModel->id;
                        }

                        // Make slug unique if another service took baseSlug
                        $uniqueSlug = $baseSlug;
                        $counter = 1;
                        while (\App\Models\Service::where('slug', $uniqueSlug)->exists()) {
                            $uniqueSlug = "{$baseSlug}-" . ($srvCategoryId ?: 'cat') . "-{$counter}";
                            $counter++;
                        }

                        try {
                            $newService = \App\Models\Service::create([
                                'category_id' => $catId,
                                'slug' => $uniqueSlug,
                                'name' => $serviceName,
                                'status' => 1,
                            ]);
                            $resolvedServiceId = $newService->id;
                        } catch (\Exception $e) {
                            // If concurrent insert or collision happened, fallback to lookup
                            $fallbackService = \App\Models\Service::where('slug', $baseSlug)
                                ->orWhere('name', $serviceName)
                                ->first();
                            if ($fallbackService) {
                                $resolvedServiceId = $fallbackService->id;
                            } else {
                                throw $e;
                            }
                        }
                    }
                }

                $tripleKey = $srvCategoryId . '|' . $resolvedServiceId . '|' . ($targetBranchId ?? '');
                $desiredTriples[$tripleKey] = [
                    'service_id' => $resolvedServiceId,
                    'category_id' => $srvCategoryId,
                    'branch_id' => $targetBranchId,
                ];

                // Ensure category is present in branch enabled_service_category_ids if targeted
                if ($branch && is_array($branch->enabled_service_category_ids)) {
                    if (!in_array($srvCategoryId, $branch->enabled_service_category_ids)) {
                        $currentCats = $branch->enabled_service_category_ids;
                        $currentCats[] = $srvCategoryId;
                        $branch->update(['enabled_service_category_ids' => array_values(array_unique($currentCats))]);
                    }
                }
            }

            // Synchronize provider_services in-place: keep existing rows intact (preserving IDs), remove deselected ones, insert new ones
            $syncCategories = !empty($updatedCategoryIds)
                ? $updatedCategoryIds
                : ($request->filled('category_id') ? [$request->input('category_id')] : []);

            if (!empty($syncCategories)) {
                $existingQuery = $provider->providerServices()->whereIn('category_id', $syncCategories);
                if ($targetBranchId) {
                    $existingQuery->where(function ($q) use ($targetBranchId) {
                        $q->where('branch_id', $targetBranchId)->orWhereNull('branch_id');
                    });
                }
                $existingRows = $existingQuery->get();

                foreach ($existingRows as $row) {
                    $rowBranch = $row->branch_id ?: $targetBranchId;
                    $rowKey = $row->category_id . '|' . $row->service_id . '|' . ($rowBranch ?? '');
                    if (isset($desiredTriples[$rowKey])) {
                        // Preserve existing ID; backfill branch_id if previously null
                        if ($targetBranchId && empty($row->branch_id)) {
                            $row->update(['branch_id' => $targetBranchId]);
                        }
                        unset($desiredTriples[$rowKey]);
                    } else {
                        $row->delete();
                    }
                }
            }

            foreach ($desiredTriples as $toCreate) {
                $provider->providerServices()->create($toCreate);
            }
        }

        // Helper to normalize storage URLs back to relative storage paths so duplicates are detected consistently
        $normalizePhotoPath = function ($item): string {
            if (!is_string($item)) return '';
            $trimmed = trim($item);
            if ($trimmed === '') return '';
            foreach (['/storage/app/public/', '/public/storage/', '/storage/'] as $marker) {
                $pos = strpos($trimmed, $marker);
                if ($pos !== false && (str_starts_with($trimmed, 'http://') || str_starts_with($trimmed, 'https://'))) {
                    return ltrim(substr($trimmed, $pos + strlen($marker)), '/');
                }
            }
            return $trimmed;
        };

        // Process Main Photos (Accepts multipart files, strings, boolean/URL map)
        $mainPhotosData = $provider->main_photos ?? [];
        $inputMain = $request->file('main_photos') ?? $request->input('main_photos', []);
        if (is_array($inputMain)) {
            foreach ($inputMain as $key => $item) {
                if ($item instanceof \Illuminate\Http\UploadedFile) {
                    if ($item->isValid()) {
                        $mainPhotosData[$key] = $item->store('provider_photos/main', 'public');
                    }
                } elseif (is_string($item) && trim($item) !== '') {
                    $mainPhotosData[$key] = $normalizePhotoPath($item);
                }
            }
        }

        // Process Work Photos (Accepts multipart files array or string list map) without duplicates
        $workPhotosData = $provider->work_photos ?? [];
        $inputWork = $request->file('work_photos') ?? $request->input('work_photos', []);
        if (is_array($inputWork)) {
            foreach ($inputWork as $key => $items) {
                if (!isset($workPhotosData[$key]) || !is_array($workPhotosData[$key])) {
                    $workPhotosData[$key] = [];
                }
                $normalizedExisting = array_map($normalizePhotoPath, $workPhotosData[$key]);
                $seen = array_flip(array_filter($normalizedExisting, fn($v) => $v !== ''));
                $dedupedList = array_values(array_filter($normalizedExisting, fn($v) => $v !== ''));

                $list = is_array($items) ? $items : [$items];
                foreach ($list as $item) {
                    if ($item instanceof \Illuminate\Http\UploadedFile) {
                        if ($item->isValid()) {
                            $stored = $item->store('provider_photos/work', 'public');
                            if (!isset($seen[$stored])) {
                                $seen[$stored] = true;
                                $dedupedList[] = $stored;
                            }
                        }
                    } else {
                        $norm = $normalizePhotoPath($item);
                        if ($norm !== '' && !isset($seen[$norm])) {
                            $seen[$norm] = true;
                            $dedupedList[] = $norm;
                        }
                    }
                }
                $workPhotosData[$key] = $dedupedList;
            }
        }

        $provider->update([
            'main_photos' => $mainPhotosData,
            'work_photos' => $workPhotosData,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Services and photos submitted successfully',
            'data' => $this->formatPhotosData($provider, $branch?->branch_id ?? $branchInput)
        ]);
    }

    /**
     * Retrieve stored photos and services for the provider, optionally filtered by branch.
     */
    public function getServicesPhotos(Request $request)
    {
        $user = $request->user();
        if (!$user || !$user->provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $provider = $user->provider;
        $branchInput = $this->cleanseParam($request->query('branch_id'));

        return response()->json([
            'success' => true,
            'message' => 'Services and photos retrieved successfully',
            'data' => $this->formatPhotosData($provider, $branchInput)
        ]);
    }

    /**
     * Helper to format photos with storage public URLs.
     */
    protected function formatPhotosData(Provider $provider, ?string $branchInput = null): array
    {
        $branchInput = $this->cleanseParam($branchInput);
        $mainPhotos = $provider->main_photos ?? [];
        $workPhotos = $provider->work_photos ?? [];

        // Primary branch ID for fallback association
        $primaryBranch = $provider->locations()->where('is_primary', true)->first()
            ?? $provider->locations()->orderBy('id', 'asc')->first();
        $defaultBranchId = $branchInput ?: ($primaryBranch ? ($primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id)) : null);

        // Build URLs
        $mainWithUrls = [];
        foreach ($mainPhotos as $k => $path) {
            if (is_string($path) && (str_starts_with($path, 'provider_photos/') || str_starts_with($path, 'photos/'))) {
                $mainWithUrls[$k] = [
                    'path' => $path,
                    'url' => $this->resolvePublicStorageUrl($path)
                ];
            } else {
                $mainWithUrls[$k] = [
                    'path' => $path,
                    'url' => is_string($path) && filter_var($path, FILTER_VALIDATE_URL) ? $this->resolvePublicStorageUrl($path) : null
                ];
            }
        }

        $workWithUrls = [];
        foreach ($workPhotos as $k => $list) {
            $items = is_array($list) ? $list : [$list];
            $workWithUrls[$k] = array_map(function ($path) {
                if (is_string($path) && (str_starts_with($path, 'provider_photos/') || str_starts_with($path, 'photos/'))) {
                    return [
                        'path' => $path,
                        'url' => $this->resolvePublicStorageUrl($path)
                    ];
                }
                return [
                    'path' => $path,
                    'url' => is_string($path) && filter_var($path, FILTER_VALIDATE_URL) ? $this->resolvePublicStorageUrl($path) : null
                ];
            }, $items);
        }

        // If branch filter requested, also return branch-specific subsets
        $filteredMain = $mainWithUrls;
        $filteredWork = $workWithUrls;
        if ($branchInput) {
            $prefix = $branchInput . ':';
            $filteredMain = [];
            foreach ($mainWithUrls as $k => $v) {
                if (str_starts_with($k, $prefix) || $k === $branchInput) {
                    $filteredMain[$k] = $v;
                }
            }
            $filteredWork = [];
            foreach ($workWithUrls as $k => $v) {
                if (str_starts_with($k, $prefix) || $k === $branchInput) {
                    $filteredWork[$k] = $v;
                }
            }
        }

        // Retrieve raw provider services relation
        $providerServices = $provider->providerServices()->with(['service.category'])->get();

        // Format services consistently for Flutter (with title, id, category_id, branch_id)
        // Match each service to the branch that actually enables its category
        $allBranches = $provider->locations()->get();
        $testNames = ['rc', 'price', 'tty', 'poiuy', 'fwedw', 'test'];

        $formattedServices = $providerServices->filter(function ($ps) use ($testNames) {
            $srv = $ps->service;
            $rawTitle = strtolower(trim((string)($srv?->name ?? '')));
            return !in_array($rawTitle, $testNames, true);
        })->map(function ($ps) use ($defaultBranchId, $allBranches) {
            $srv = $ps->service;
            $catSlug = $ps->category_id ?: ($srv?->category?->slug ?? '');
            $title = $srv?->name ?? ucwords(str_replace(['_', '-'], ' ', (string)($srv?->slug ?: $catSlug)));

            // Resolve branch whose enabled_service_category_ids includes this service category
            $matchedBranch = $allBranches->first(function ($b) use ($catSlug) {
                $enabled = $b->enabled_service_category_ids;
                if (is_string($enabled)) {
                    $enabled = json_decode($enabled, true);
                }
                return is_array($enabled) && in_array($catSlug, $enabled, true);
            });

            $resolvedBranchId = $ps->branch_id ?: ($matchedBranch
                ? ($matchedBranch->branch_id ?: ('branch_' . $matchedBranch->id))
                : $defaultBranchId);

            return [
                'id' => $srv?->id ?: $ps->id,
                'provider_service_id' => $ps->id,
                'service_id' => $ps->service_id,
                'category_id' => $catSlug,
                'branch_id' => $resolvedBranchId,
                'title' => $title,
                'name' => $title,
                'price' => $ps->price !== null ? (float) $ps->price : null,
                'is_available' => (bool) ($ps->is_active ?? $ps->is_available ?? true),
                'status' => $ps->status ?? 1,
            ];
        })->values();

        // --- Catalog-Free Capability Injection ---
        // For categories that have no catalog items in provider_services, extract configured
        // package/capability tags directly from their dedicated category business tables.
        // This eliminates the need for Flutter to maintain an ad-hoc list of catalog-free categories.
        $existingCatSlugs = $formattedServices->pluck('category_id')
            ->map(fn($c) => str_replace('-', '_', strtolower($c)))
            ->unique()
            ->all();

        $categoryModelMap = \App\Models\Provider::getCategoryModelMap();

        $synth = collect();
        foreach ($categoryModelMap as $catSlug => $modelClass) {
            if (!class_exists($modelClass)) continue;
            // Only inject for categories not already represented by catalog services
            if (in_array($catSlug, $existingCatSlugs, true)) continue;

            $records = $modelClass::where('provider_id', $provider->id)->get();
            if ($records->isEmpty()) continue;

            foreach ($records as $rec) {
                $recBranchId = !empty($rec->branch_id) ? (string)$rec->branch_id : $defaultBranchId;

                // Extract capabilities using authoritative Provider helper
                $capabilities = \App\Models\Provider::extractCapabilities($catSlug, $rec);

                foreach ($capabilities as $idx => $cap) {
                    $synth->push([
                        'id'                  => $catSlug . '_' . ($recBranchId ?? 'default') . '_' . ($idx + 1),
                        'provider_service_id' => null,
                        'service_id'          => null,
                        'category_id'         => $catSlug,
                        'branch_id'           => $recBranchId,
                        'title'               => is_string($cap) ? $cap : json_encode($cap),
                        'name'                => is_string($cap) ? $cap : json_encode($cap),
                        'price'               => null,
                        'is_available'        => true,
                        'status'              => 1,
                        'source'              => 'category_table', // marks this as derived from category table
                    ]);
                }
            }
        }

        if ($synth->isNotEmpty()) {
            $formattedServices = $formattedServices->concat($synth);
        }

        // Branch-specific service filtering:
        // When a specific branch is requested, return only the services belonging to that branch
        // and matching categories enabled on that branch.
        // If no branch is requested, preserve provider-wide aggregation.
        if ($branchInput) {
            $targetBranch = $allBranches->first(function ($b) use ($branchInput) {
                return ($b->branch_id ?: ('branch_' . $b->id)) === $branchInput || (string)$b->id === $branchInput;
            });
            $targetCanonicalId = $targetBranch ? ($targetBranch->branch_id ?: ('branch_' . $targetBranch->id)) : $branchInput;
            $enabledCategories = null;
            if ($targetBranch && is_array($targetBranch->enabled_service_category_ids) && !empty($targetBranch->enabled_service_category_ids)) {
                $enabledCategories = array_map(fn($c) => str_replace('-', '_', strtolower($c)), $targetBranch->enabled_service_category_ids);
            }

            $formattedServices = $formattedServices->filter(function ($s) use ($targetCanonicalId, $branchInput, $enabledCategories) {
                $sBranch = (string)($s['branch_id'] ?? '');
                $matchBranch = ($sBranch === $targetCanonicalId || $sBranch === $branchInput);
                if (!$matchBranch) {
                    return false;
                }
                if ($enabledCategories !== null) {
                    $cat = str_replace('-', '_', strtolower($s['category_id'] ?? ''));
                    return in_array($cat, $enabledCategories, true);
                }
                return true;
            })->values();

            $providerServices = $providerServices->filter(function ($ps) use ($targetCanonicalId, $branchInput, $enabledCategories) {
                $recBranch = !empty($ps->branch_id) ? (string)$ps->branch_id : null;
                if ($recBranch !== null && $recBranch !== $targetCanonicalId && $recBranch !== $branchInput) {
                    return false;
                }
                if ($enabledCategories !== null) {
                    $cat = str_replace('-', '_', strtolower($ps->category_id ?: ($ps->service?->category?->slug ?? '')));
                    return in_array($cat, $enabledCategories, true);
                }
                return true;
            })->values();
        }

        return [
            'provider_id' => $provider->id,
            'branch_id' => $branchInput,
            'main_photos' => $filteredMain,
            'work_photos' => $filteredWork,
            'all_main_photos' => $mainWithUrls,
            'all_work_photos' => $workWithUrls,
            'services' => $formattedServices,
            'raw_services' => $providerServices,
        ];
    }

    /**
     * Normalize staff availability so that all placeholder or legacy branch keys
     * (e.g. 'branch_1', 'branch_2', index numbers) map to actual branch IDs from provider locations.
     */
    protected function normalizeStaffAvailability(Provider $provider, ?array $staffMap): array
    {
        if (empty($staffMap) || !is_array($staffMap)) {
            return [];
        }

        $branches = $provider->locations()->get();
        if ($branches->isEmpty()) {
            return $staffMap;
        }

        // Ordered list with primary branch first, then ascending id
        $sortedBranches = $branches->sortBy([
            ['is_primary', 'desc'],
            ['id', 'asc']
        ])->values();

        $primaryBranch = $sortedBranches->firstWhere('is_primary', true) ?? $sortedBranches->first();
        $primaryBranchId = $primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id);

        $validBranchIds = $branches->map(function ($b) {
            return (string)($b->branch_id ?: ('branch_' . $b->id));
        })->toArray();

        // Also map sequential indices (0 => first branch, 1 => second branch, etc.)
        $indexedBranches = $branches->values();

        foreach ($staffMap as $catKey => &$staffCat) {
            if (!is_array($staffCat)) {
                continue;
            }

            // Find branch that supports this category to use as preferential fallback
            $catSlug = strtolower(trim((string)$catKey));
            $matchingBranch = $branches->first(function ($b) use ($catSlug) {
                $enabled = $b->enabled_service_category_ids;
                if (is_string($enabled)) {
                    $enabled = json_decode($enabled, true);
                }
                return is_array($enabled) && in_array($catSlug, $enabled, true);
            });
            $categoryBranchId = $matchingBranch
                ? ($matchingBranch->branch_id ?: ('branch_' . $matchingBranch->id))
                : $primaryBranchId;

            // Normalize branch_staff_allocation
            if (isset($staffCat['branch_staff_allocation']) && is_array($staffCat['branch_staff_allocation'])) {
                $newAllocation = [];
                foreach ($staffCat['branch_staff_allocation'] as $bKey => $count) {
                    $bKeyStr = (string)$bKey;

                    // If already a valid known branch ID that is not a placeholder 'branch_1', check if branch allows it or match
                    if (in_array($bKeyStr, $validBranchIds, true) && !preg_match('/^branch_\d{1,2}$/', $bKeyStr)) {
                        $targetBranchObj = $branches->first(function ($b) use ($bKeyStr) {
                            return ($b->branch_id ?: ('branch_' . $b->id)) === $bKeyStr;
                        });
                        $enabled = $targetBranchObj?->enabled_service_category_ids;
                        if (is_string($enabled)) $enabled = json_decode($enabled, true);

                        // If branch explicitly enables this category or no matching branch exists, keep it
                        if (is_array($enabled) && in_array($catSlug, $enabled, true)) {
                            $newAllocation[$bKeyStr] = $count;
                            continue;
                        } elseif ($matchingBranch) {
                            // Re-route to the actual branch enabling this category
                            $newAllocation[$categoryBranchId] = $count;
                            continue;
                        } else {
                            $newAllocation[$bKeyStr] = $count;
                            continue;
                        }
                    }

                    $resolvedKey = null;

                    // Match pattern like 'branch_1', 'branch_2'
                    if (preg_match('/^branch_(\d+)$/', $bKeyStr, $matches)) {
                        $idx = (int)$matches[1] - 1;
                        if (isset($indexedBranches[$idx])) {
                            $resolvedKey = $indexedBranches[$idx]->branch_id ?: ('branch_' . $indexedBranches[$idx]->id);
                        }
                    } elseif (is_numeric($bKeyStr)) {
                        $idx = (int)$bKeyStr - 1;
                        if (isset($indexedBranches[$idx])) {
                            $resolvedKey = $indexedBranches[$idx]->branch_id ?: ('branch_' . $indexedBranches[$idx]->id);
                        }
                    }

                    // If not resolved or matched a placeholder ID (e.g. 'branch_1'), fallback to category branch or primary branch
                    if (!$resolvedKey || preg_match('/^branch_\d{1,2}$/', (string)$resolvedKey)) {
                        $resolvedKey = $categoryBranchId;
                    }

                    $newAllocation[$resolvedKey] = $count;
                }
                $staffCat['branch_staff_allocation'] = $newAllocation;
            }

            // Also normalize assigned_staff location_id if present
            if (isset($staffCat['assigned_staff']) && is_array($staffCat['assigned_staff'])) {
                foreach ($staffCat['assigned_staff'] as &$staffMember) {
                    if (is_array($staffMember) && isset($staffMember['location_id'])) {
                        $locId = (string)$staffMember['location_id'];
                        if (preg_match('/^branch_(\d+)$/', $locId, $m)) {
                            $idx = (int)$m[1] - 1;
                            if (isset($indexedBranches[$idx])) {
                                $staffMember['location_id'] = $indexedBranches[$idx]->branch_id ?: ('branch_' . $indexedBranches[$idx]->id);
                            } else {
                                $staffMember['location_id'] = $primaryBranchId;
                            }
                        }
                    }
                }
                unset($staffMember);
            }
        }
        unset($staffCat);

        return $staffMap;
    }

    public function submitStaffAvailability(Request $request)
    {
        $staffMap = $request->has('staff_availability') ? $request->input('staff_availability') : $request->all();
        if (!is_array($staffMap)) $staffMap = [];

        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();
        
        // Normalize placeholder branch keys (e.g. branch_1, branch_2) to actual branch IDs
        $staffMap = $this->normalizeStaffAvailability($provider, $staffMap);

        $existingStaff = $this->normalizeStaffAvailability($provider, $provider->staff_availability ?? []);
        $mergedStaff = array_merge($existingStaff, $staffMap);
        
        $provider->update([
            'staff_availability' => $mergedStaff
        ]);

        // Synchronize branch staff count columns on provider_locations
        if (isset($mergedStaff['workshop']) && is_array($mergedStaff['workshop'])) {
            $wsAlloc = $mergedStaff['workshop']['branch_staff_allocation'] ?? [];
            $primaryCnt = (int)($mergedStaff['workshop']['primary_count'] ?? 0);
            foreach ($provider->locations as $loc) {
                $bId = $loc->branch_id ?: ('branch_' . $loc->id);
                $cnt = isset($wsAlloc[$bId]) ? (int)$wsAlloc[$bId] : (isset($wsAlloc[$loc->id]) ? (int)$wsAlloc[$loc->id] : $primaryCnt);
                if ($cnt > 0) {
                    $loc->update(['mechanic_count' => $cnt]);
                }
            }
        }
        if (isset($mergedStaff['towing']) && is_array($mergedStaff['towing'])) {
            $towAlloc = $mergedStaff['towing']['branch_staff_allocation'] ?? [];
            $primaryCnt = (int)($mergedStaff['towing']['primary_count'] ?? 0);
            foreach ($provider->locations as $loc) {
                $bId = $loc->branch_id ?: ('branch_' . $loc->id);
                $cnt = isset($towAlloc[$bId]) ? (int)$towAlloc[$bId] : (isset($towAlloc[$loc->id]) ? (int)$towAlloc[$loc->id] : $primaryCnt);
                if ($cnt > 0) {
                    $loc->update([
                        'driver_count' => $cnt,
                        'towing_vehicle_count' => $cnt
                    ]);
                }
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Staff and availability submitted successfully',
            'data' => [
                'staff_availability' => $mergedStaff
            ]
        ]);
    }

    public function getStaffAvailability(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();

        $staffAvailability = $this->normalizeStaffAvailability($provider, $provider->staff_availability ?? []);

        return response()->json([
            'success' => true,
            'message' => 'Staff and availability retrieved successfully',
            'data' => [
                'staff_availability' => $staffAvailability
            ]
        ]);
    }

    public function uploadDocuments(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();

        if (!$request->hasFile('documents') && !$request->has('documents_map') && empty($request->all())) {
            return response()->json([
                'success' => false,
                'message' => 'The documents field is required.'
            ], 422);
        }

        $primaryBranch = $provider->locations()->where('is_primary', true)->first()
            ?? $provider->locations()->orderBy('id', 'asc')->first();
        $defaultBranchId = $primaryBranch ? ($primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id)) : null;

        $targetBranchId = $request->input('branch_id');
        if (!$targetBranchId) {
            $targetBranchId = $defaultBranchId;
        }

        // Provider/Proprietor personal KYC document types that must retain branch_id = null
        $ownerKycTypes = [
            'aadhar',
            'aadhar_card',
            'license',
            'driving_license',
            'pan',
            'pan_card',
            'owner_pan',
            'owner_aadhar',
            'experience',
            'experience_certificate',
            'technical',
            'technical_certificate',
            'workshop_proof',
            'workshop_association_proof'
        ];

        $uploadedDocIds = [];

        // 1. Check if multipart files are present
        if ($request->hasFile('documents')) {
            $request->validate([
                'documents' => 'required|array',
                'documents.*' => 'file|mimes:pdf,jpg,jpeg,png|max:5120',
            ]);

            foreach ($request->file('documents') as $type => $file) {
                $path = $file->store('provider_documents', 'public');
                $isOwnerDoc = in_array(strtolower($type), $ownerKycTypes, true);
                $docBranchId = $isOwnerDoc ? null : $targetBranchId;

                $doc = $provider->documents()->firstOrNew([
                    'document_type' => $type,
                    'branch_id' => $docBranchId,
                ]);
                $doc->file_path = $path;
                $doc->original_filename = $file->getClientOriginalName();
                $doc->title = $request->input('title') ?: ($doc->title ?: ucwords(str_replace('_', ' ', $type)));
                if (!$doc->exists || strtoupper((string) $doc->status) === 'REJECTED' || empty($doc->status)) {
                    $doc->status = 'PENDING';
                } elseif (in_array(strtoupper((string) $doc->status), ['APPROVED', 'VERIFIED'], true)) {
                    // Replacing a previously approved document requires re-verification
                    $doc->status = 'PENDING';
                }
                $doc->save();
                $uploadedDocIds[] = $doc->id;
            }
        }

        // 2. Check if JSON structured documents map is explicitly present (from submitDocumentVerification)
        $docsPayload = $request->has('documents_map') ? $request->input('documents_map') : null;
        if (is_array($docsPayload)) {
            foreach ($docsPayload as $catOrBranch => $items) {
                if (is_array($items)) {
                    foreach ($items as $item) {
                        if (is_array($item) && isset($item['id'])) {
                            $docType = $item['id'];
                            $isOwnerDoc = in_array(strtolower($docType), $ownerKycTypes, true);
                            $docBranchId = $isOwnerDoc ? null : ($item['locationId'] ?? ($item['branch_id'] ?? $targetBranchId));

                            $doc = $provider->documents()->firstOrNew([
                                'document_type' => $docType,
                                'branch_id' => $docBranchId,
                            ]);
                            $incomingPath = $item['fileName'] ?? ($item['previewImagePath'] ?? null);
                            $hasExistingRealFile = is_string($doc->file_path)
                                && (str_starts_with($doc->file_path, 'provider_documents/') || str_starts_with($doc->file_path, 'documents/'));

                            if (!$hasExistingRealFile) {
                                $doc->file_path = $incomingPath ?? 'uploaded';
                            }
                            if (!empty($item['fileName'])) {
                                $doc->original_filename = $item['fileName'];
                            } elseif (empty($doc->original_filename)) {
                                $doc->original_filename = $docType . '.png';
                            }
                            $doc->title = $item['title'] ?? ($doc->title ?: ucwords(str_replace('_', ' ', $docType)));
                            if (empty($doc->status)) {
                                $doc->status = 'PENDING';
                            }
                            $doc->save();
                            $uploadedDocIds[] = $doc->id;
                        }
                    }
                }
            }
        }

        $docsQuery = $provider->documents();
        $docsList = (!empty($uploadedDocIds) ? $docsQuery->whereIn('id', $uploadedDocIds)->get() : $docsQuery->get())
            ->map(function ($doc) use ($ownerKycTypes) {
                $cleanBranchId = in_array(strtolower((string)$doc->document_type), $ownerKycTypes, true) ? null : $doc->branch_id;
                return [
                    'id' => $doc->id,
                    'provider_id' => $doc->provider_id,
                    'branch_id' => $cleanBranchId,
                    'document_type' => $doc->document_type,
                    'title' => $doc->title,
                    'file_path' => $doc->file_path,
                    'file_url' => (is_string($doc->file_path) && (str_starts_with($doc->file_path, 'provider_documents/') || str_starts_with($doc->file_path, 'documents/')))
                        ? $this->resolvePublicStorageUrl($doc->file_path)
                        : (is_string($doc->file_path) && filter_var($doc->file_path, FILTER_VALIDATE_URL) ? $this->resolvePublicStorageUrl($doc->file_path) : null),
                    'original_filename' => $doc->original_filename,
                    'status' => $doc->status,
                ];
            })->values();

        return response()->json([
            'success' => true,
            'message' => 'Documents submitted successfully',
            'data' => $docsList
        ]);
    }

    public function completeOnboarding(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();
        
        // Validate required sections
        if (empty($provider->business_types)) {
            return response()->json(['success' => false, 'message' => 'Business types not selected.'], 400);
        }
        if (empty($provider->business_name) || $provider->locations()->count() === 0) {
            return response()->json(['success' => false, 'message' => 'Business details and locations missing.'], 400);
        }

        // Ensure at least one primary branch is designated
        $hasPrimary = $provider->locations()->where('is_primary', true)->exists();
        if (!$hasPrimary && $provider->locations()->count() > 0) {
            $provider->locations()->first()->update(['is_primary' => true]);
        }

        // Preserve APPROVED status when an already-approved provider updates/adds a service; otherwise mark UNDER_REVIEW
        if (strtoupper((string) $provider->status) !== 'APPROVED') {
            $provider->update([
                'status' => 'UNDER_REVIEW',
                'rejection_reason' => null
            ]);
        }

        $freshProvider = $provider->fresh()->load(['locations', 'documents']);

        return response()->json([
            'success' => true,
            'message' => 'Onboarding completed successfully',
            'data' => $this->formatFullOnboardingData($freshProvider)
        ]);
    }

    /**
     * GET endpoint to view full onboarding overview.
     */
    public function getOnboardingComplete(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)
            ->with(['locations', 'documents'])
            ->firstOrFail();

        $branchInput = $this->cleanseParam($request->query('branch_id'));
        $categoryInput = $this->cleanseParam($request->query('category_id'));

        return response()->json([
            'success' => true,
            'message' => 'Onboarding details retrieved successfully',
            'data' => $this->formatFullOnboardingData($provider, $branchInput, $categoryInput)
        ]);
    }

    /**
     * PUT/PATCH endpoint to edit/update onboarding details in one place.
     */
    public function updateOnboardingComplete(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();

        // 1. Update business types if provided (merge with authoritative registrations to avoid wiping existing categories)
        if ($request->has('business_types') && is_array($request->input('business_types'))) {
            $existingTypes = is_array($provider->business_types) ? $provider->business_types : [];
            $authTypes = array_keys($provider->getAuthoritativeCategoryRegistrations());
            $mergedTypes = array_values(array_unique(array_filter(array_merge($existingTypes, $authTypes, $request->input('business_types')))));
            $provider->update([
                'business_types' => $mergedTypes
            ]);
        }

        // 2. Update business details if provided
        if ($request->has('business_details') && is_array($request->input('business_details'))) {
            $existingDetails = $provider->business_details ?? [];
            $mergedDetails = array_merge($existingDetails, $request->input('business_details'));
            $provider->update(['business_details' => $mergedDetails]);

            // Update top-level business fields if present in any of the categories or root
            $rootOrCategory = $request->input('business_details');
            $sample = reset($rootOrCategory);
            $businessName = $request->input('business_name') ?? ($sample['business_name'] ?? null);
            $ownerName = $request->input('owner_name') ?? ($sample['owner_name'] ?? null);
            if ($businessName || $ownerName) {
                $provider->update(array_filter([
                    'business_name' => $businessName,
                    'owner_name' => $ownerName,
                ]));
            }
        } elseif ($request->has('business_name') || $request->has('owner_name')) {
            $provider->update(array_filter([
                'business_name' => $request->input('business_name'),
                'owner_name' => $request->input('owner_name'),
                'email' => $request->input('email'),
                'service_area' => $request->input('service_area'),
                'working_days' => $request->input('working_days'),
                'working_hours' => $request->input('working_hours'),
            ]));
        }

        // 3. Update services if provided
        if ($request->has('selected_services') && is_array($request->input('selected_services'))) {
            $this->submitServicesPhotos($request);
        }

        // 4. Update staff availability/details if provided
        if ($request->has('staff_availability') || $request->has('staff_details')) {
            $staffInput = $request->input('staff_details') ?? $request->input('staff_availability');
            if (is_array($staffInput)) {
                $normalizedInput = $this->normalizeStaffAvailability($provider, $staffInput);
                $existingStaff = $this->normalizeStaffAvailability($provider, $provider->staff_availability ?? []);
                $provider->update([
                    'staff_availability' => array_merge($existingStaff, $normalizedInput)
                ]);
            }
        }

        // Refresh provider with relationships
        $freshProvider = $provider->fresh()->load(['locations', 'documents']);

        return response()->json([
            'success' => true,
            'message' => 'Onboarding details updated successfully',
            'data' => $this->formatFullOnboardingData($freshProvider)
        ]);
    }

    /**
     * Helper to format the comprehensive onboarding data structure.
     */
    protected function formatFullOnboardingData(Provider $provider, ?string $branchInput = null, ?string $categoryInput = null): array
    {
        $branchInput = $this->cleanseParam($branchInput);
        $categoryInput = $this->cleanseParam($categoryInput);

        $photosData = $this->formatPhotosData($provider, $branchInput);
        $services = $photosData['services'] ?? [];
        $mainPhotos = $photosData['main_photos'] ?? [];
        $workPhotos = $photosData['work_photos'] ?? [];

        // If category filter requested, scope services and photos
        if ($categoryInput) {
            $cleanCat = str_replace('-', '_', strtolower($categoryInput));
            $services = collect($services)->filter(function ($s) use ($cleanCat) {
                return str_replace('-', '_', strtolower($s['category_id'] ?? '')) === $cleanCat;
            })->values()->all();

            $mainPhotos = collect($mainPhotos)->filter(function ($v, $k) use ($cleanCat) {
                return str_ends_with($k, ':' . $cleanCat) || $k === $cleanCat;
            })->all();

            $workPhotos = collect($workPhotos)->filter(function ($v, $k) use ($cleanCat) {
                return str_ends_with($k, ':' . $cleanCat) || $k === $cleanCat;
            })->all();
        }

        // Resolve default primary branch id if needed
        $primaryBranch = $provider->locations()->where('is_primary', true)->first()
            ?? $provider->locations()->orderBy('id', 'asc')->first();
        $defaultBranchId = $primaryBranch ? ($primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id)) : null;

        // Normalize staff availability branch keys so all categories consistently return actual branch IDs
        $staffAvailability = $this->normalizeStaffAvailability($provider, $provider->staff_availability ?? []);

        // Deduplicate branches by branch_id and (name + address)
        $rawBranches = $provider->locations()->get();
        $seenBranches = [];
        $branches = $rawBranches->filter(function ($item) use (&$seenBranches) {
            $branchName = (string)($item->name ?: $item->branch_name);
            $canonicalKey = strtolower(trim($branchName)) . '|' . strtolower(trim((string)$item->address));
            $branchIdKey = (string)($item->branch_id ?: ('branch_' . $item->id));
            if (isset($seenBranches[$branchIdKey]) || (!empty($branchName) && isset($seenBranches[$canonicalKey]))) {
                return false;
            }
            $seenBranches[$branchIdKey] = true;
            if (!empty($branchName)) {
                $seenBranches[$canonicalKey] = true;
            }
            return true;
        })->values();

        // If branch filter requested, filter returned branches
        $returnedBranches = $branches;
        if ($branchInput) {
            $matchingBranches = $branches->filter(function ($b) use ($branchInput) {
                return ($b->branch_id ?: ('branch_' . $b->id)) === $branchInput || (string)$b->id === $branchInput;
            })->values();
            if ($matchingBranches->isNotEmpty()) {
                $returnedBranches = $matchingBranches;
            }
        }

        // Also deduplicate branch_staff_allocation per category if any duplicate branch IDs slipped in
        foreach ($staffAvailability as $catK => &$sData) {
            if (is_array($sData) && isset($sData['branch_staff_allocation']) && is_array($sData['branch_staff_allocation'])) {
                $uniqueAlloc = [];
                foreach ($sData['branch_staff_allocation'] as $bId => $cnt) {
                    $uniqueAlloc[(string)$bId] = (int)$cnt;
                }
                $sData['branch_staff_allocation'] = $uniqueAlloc;
            }
        }
        unset($sData);

        // When branch filter is provided, attach branch_staff_count and selected_branch_id
        if ($branchInput) {
            foreach ($staffAvailability as $catK => &$sData) {
                if (is_array($sData)) {
                    $alloc = $sData['branch_staff_allocation'] ?? [];
                    $branchCount = isset($alloc[$branchInput]) ? (int)$alloc[$branchInput] : 0;
                    $sData['branch_staff_count'] = $branchCount;
                    $sData['selected_branch_id'] = $branchInput;
                    $sData['selected_branch_staff_count'] = $branchCount;
                }
            }
            unset($sData);
        }

        // Formatted KYC and physical documents
        $ownerKycTypes = [
            'aadhar', 'aadhar_card', 'license', 'driving_license', 'pan', 'pan_card',
            'owner_pan', 'owner_aadhar', 'experience', 'experience_certificate',
            'technical', 'technical_certificate', 'workshop_proof', 'workshop_association_proof'
        ];
        $formattedDocs = $provider->documents->map(function ($doc) use ($ownerKycTypes) {
            $cleanBranchId = in_array(strtolower((string)$doc->document_type), $ownerKycTypes, true) ? null : $doc->branch_id;

            return [
                'id' => $doc->id,
                'branch_id' => $cleanBranchId, // Enforces null for owner KYC documents
                'document_type' => $doc->document_type,
                'title' => $doc->title,
                'file_path' => $doc->file_path,
                'file_url' => (is_string($doc->file_path) && (str_starts_with($doc->file_path, 'provider_documents/') || str_starts_with($doc->file_path, 'documents/')))
                    ? $this->resolvePublicStorageUrl($doc->file_path)
                    : (is_string($doc->file_path) && filter_var($doc->file_path, FILTER_VALIDATE_URL) ? $this->resolvePublicStorageUrl($doc->file_path) : null),
                'original_filename' => $doc->original_filename,
                'status' => $doc->status,
            ];
        });

        // If branch filter requested, only return provider-level documents and documents matching the requested branch
        if ($branchInput) {
            $formattedDocs = $formattedDocs->filter(function ($doc) use ($branchInput) {
                return $doc['branch_id'] === null || (string)$doc['branch_id'] === $branchInput;
            })->values();
        }

        // Ensure provider nested documents relationship matches top-level documents
        $provider->setRelation('documents', $formattedDocs);
        $provider->setRelation('locations', $branches);

        // Derive genuinely registered categories strictly from category-specific tables & provider_services
        $authoritativeRegistrations = $provider->getAuthoritativeCategoryRegistrations();
        $registeredCategorySlugs = array_keys($authoritativeRegistrations);
        $registeredBusinessTypesObjects = array_values($authoritativeRegistrations);

        // Update provider business_types to only reflect genuinely registered categories
        $provider->business_types = $registeredCategorySlugs;

        // Persist authoritative business types to database to keep providers.business_types synchronized
        if (!empty($registeredCategorySlugs)) {
            $currentDbRaw = $provider->getRawOriginal('business_types');
            $currentDbTypes = is_array($currentDbRaw) 
                ? $currentDbRaw 
                : (json_decode($currentDbRaw ?? '[]', true) ?: []);
            $mergedDbTypes = array_values(array_unique(array_filter(array_merge($currentDbTypes, $registeredCategorySlugs))));
            if ($mergedDbTypes != $currentDbTypes) {
                \Illuminate\Support\Facades\DB::table('providers')
                    ->where('id', $provider->id)
                    ->update(['business_types' => json_encode($mergedDbTypes)]);
            }
        }

        // Structured business details handling
        $businessDetails = $provider->business_details ?? [];
        if ($branchInput) {
            // When a specific branch is requested, map this branch's composite keys to the root category keys
            // so consumers accessing data.business_details.accessories receive this branch's exact configuration.
            foreach ($businessDetails as $key => $val) {
                if (str_starts_with($key, $branchInput . ':')) {
                    $catSlug = explode(':', $key, 2)[1];
                    $businessDetails[$catSlug] = $val;
                }
            }
        }
        if ($categoryInput) {
            $cleanCat = str_replace('-', '_', strtolower($categoryInput));
            $filteredDetails = [];
            foreach ($businessDetails as $k => $val) {
                $itemSlug = $val['category_id'] ?? (str_contains($k, ':') ? explode(':', $k)[1] : $k);
                if (str_replace('-', '_', strtolower($itemSlug)) === $cleanCat) {
                    $filteredDetails[$k] = $val;
                }
            }
            if (!empty($filteredDetails)) {
                $businessDetails = $filteredDetails;
            }
        }

        $customBrands = $provider->user
            ? app(\App\Services\CustomBrandService::class)->getUserCustomBrands($provider->user)
            : [];

        return [
            'provider' => $provider,
            'business_types' => $registeredCategorySlugs,
            'registered_business_types' => $registeredBusinessTypesObjects,
            'submitted_business_types' => $registeredCategorySlugs,
            'branches' => $returnedBranches->map->toFlutterBranchArray(),
            'business_details' => $businessDetails,
            'custom_brands' => $customBrands,
            'services' => $services,
            'main_photos' => $mainPhotos,
            'work_photos' => $workPhotos,
            'all_main_photos' => $photosData['all_main_photos'] ?? [],
            'all_work_photos' => $photosData['all_work_photos'] ?? [],
            'staff_availability' => $staffAvailability,
            'staff_details' => $staffAvailability,
            'staff' => $staffAvailability,
            'documents' => $formattedDocs,
        ];
    }

    protected function resolvePublicStorageUrl(string $path): string
    {
        if (str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return str_replace('/public/storage/', '/storage/app/public/', $path);
        }

        $cleanPath = ltrim($path, '/');
        if (
            app()->environment('production')
            || str_contains((string) config('app.url', ''), 'relaxplzz.com')
            || (request()->header('host') && str_contains((string) request()->header('host'), 'relaxplzz.com'))
        ) {
            return 'https://relaxplzz.com/yatracare/storage/app/public/' . $cleanPath;
        }

        return asset('storage/' . $cleanPath);
    }

    /**
     * Cleanse filter query parameter so literal 'null', 'undefined', 'all' or empty strings
     * evaluate to null.
     */
    protected function cleanseParam($val): ?string
    {
        if ($val === null) {
            return null;
        }
        $str = trim((string)$val);
        $lower = strtolower($str);
        if ($str === '' || $lower === 'null' || $lower === 'undefined' || $lower === 'all') {
            return null;
        }
        return $str;
    }
}
