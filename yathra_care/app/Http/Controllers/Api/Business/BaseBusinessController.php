<?php

namespace App\Http\Controllers\Api\Business;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Provider;
use App\Models\ProviderLocation;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class BaseBusinessController extends Controller
{
    /**
     * Resolve the target branch for the authenticated provider.
     */
    protected function resolveTargetBranch(Provider $provider, ?string $branchInput = null): ?ProviderLocation
    {
        $branchInput = $this->cleanseParam($branchInput);

        // 1. If explicit valid branchInput provided and it matches an actual branch, return it
        if ($branchInput !== null && $branchInput !== '') {
            $matched = $provider->locations()
                ->where(function ($q) use ($branchInput) {
                    $q->where('branch_id', $branchInput)->orWhere('id', $branchInput);
                })
                ->first();

            if ($matched) {
                return $matched;
            }

            // 2. If client passed Flutter's local placeholder 'branch_1', resolve to the provider's actual primary branch
            if (in_array(strtolower(trim($branchInput)), ['branch_1', 'branch_0', 'main_branch', 'default'])) {
                return $provider->ensurePrimaryBranch();
            }

            // If an explicit non-placeholder branch ID was given but doesn't exist for this provider, return null (unauthorized/not found)
            return null;
        }

        // 3. Fallback to primary branch, ensuring one exists reliably
        return $provider->ensurePrimaryBranch();
    }

    protected function handleBusinessDetails(Request $request, $slug, $modelClass, array $validationRules)
    {
        $commonRules = [
            'branch_id' => 'nullable|string',
            'id' => 'nullable|string',
            'business_name' => 'nullable|string',
            'owner_name' => 'nullable|string',
            'email' => 'nullable|email',
            'service_area' => 'nullable|string',
            'service_radius' => 'nullable|string',
            'vehicles_supported' => 'nullable|array',
            'vehicles_serviced' => 'nullable|array',
            'brands_supported' => 'nullable|array',
            'brands_supported.*' => 'string|max:80',
            'brands' => 'nullable|array',
            'brands.*' => 'string|max:80',
            'supported_tyre_brands' => 'nullable|array',
            'supported_tyre_brands.*' => 'string|max:80',
            'custom_brands' => 'nullable|array',
            'custom_brands.*.name' => 'required_with:custom_brands|string|max:80',
            'custom_brands.*.vehicle_category' => 'nullable|string|max:100',
            'vehicle_category' => 'nullable|string|max:100',
            'working_days' => 'nullable',
            'working_hours' => 'nullable',
            'working_from' => 'nullable|string',
            'working_to' => 'nullable|string',
            'from' => 'nullable|string',
            'to' => 'nullable|string',
            'contact_number' => 'nullable|string',
            'whatsapp_number' => 'nullable|string',
            'contact_numbers' => 'nullable',
            'whatsapp_numbers' => 'nullable',
            'is_24x7_available' => 'nullable|boolean',
            'about' => 'nullable|string',
            'years_of_experience' => 'nullable|integer',
            'customers_served' => 'nullable|integer',
            'customer_served' => 'nullable|integer',
            'payment_methods' => 'nullable|array',
            'languages_known' => 'nullable|array',
            'languages' => 'nullable|array',
            'taxi_vehicles' => 'nullable|array',
            'taxi_fleet_cars' => 'nullable|array',
            'car_fleet_data' => 'nullable|array',
            'fleet_cars' => 'nullable|array',
            'locations' => 'nullable|array',
            'landmark' => 'nullable|string',
            'landmarks' => 'nullable|string',
            'address' => 'nullable|string',
            'amenities' => 'nullable|array',
            'custom_amenities' => 'nullable|array',
            'station_highlights' => 'nullable|array',
            'custom_station_highlights' => 'nullable|array',
            'total_ev_slots' => 'nullable|integer',
            'available_ev_slots' => 'nullable|integer',
            'total_slots' => 'nullable|integer',
            'total_parking_slots' => 'nullable|integer',
            'available_slots' => 'nullable|integer',
            'available_parking_slots' => 'nullable|integer',
        ];

        $user = $request->user();
        if (!$user) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        // Merge common rules with service-specific validation rules
        $validationRules = array_merge($commonRules, $validationRules);

        // If request has branch_id, or if locations are already stored on the provider, locations array is optional
        if (isset($validationRules['locations'])) {
            $validationRules['locations'] = 'nullable|array';
            $validationRules['branch_id'] = 'nullable|string';
        }

        // Allow partial updates on existing records without requiring business_name/owner_name to be re-sent every time
        if ($modelClass::where('provider_id', $provider->id)->exists()) {
            if (isset($validationRules['business_name'])) {
                $validationRules['business_name'] = 'sometimes|required|string';
            }
            if (isset($validationRules['owner_name'])) {
                $validationRules['owner_name'] = 'sometimes|nullable|string';
            }
        }

        $validated = $request->validate($validationRules);

        $assignedSlugs = $provider->businessAssignments()->pluck('business_type_slug')->map(function ($s) {
            return str_replace('-', '_', $s);
        })->toArray();

        $currentNormalizedSlug = str_replace('-', '_', $slug);
        if (!empty($assignedSlugs) && !in_array($currentNormalizedSlug, $assignedSlugs)) {
            return response()->json([
                'success' => false,
                'message' => "Unauthorized access. The service '{$slug}' is not assigned to your provider profile."
            ], 403);
        }

        return DB::transaction(function () use ($provider, $validated, $modelClass, $slug, $request) {
            // Check if explicit branch identifier passed in root request
            $branchInput = $request->input('branch_id')
                ?? $request->input('id')
                ?? ($request->input('locations.0.id') ?? null);

            // Resolve passed working hours (supporting working_from / working_to, from / to, open / close, array, or string)
            $workingHoursPassed = null;
            if (!empty($validated['working_from']) && !empty($validated['working_to'])) {
                $workingHoursPassed = trim($validated['working_from']) . ' - ' . trim($validated['working_to']);
            } elseif (!empty($validated['from']) && !empty($validated['to'])) {
                $workingHoursPassed = trim($validated['from']) . ' - ' . trim($validated['to']);
            } elseif (isset($validated['working_hours'])) {
                if (is_array($validated['working_hours'])) {
                    if (isset($validated['working_hours']['open']) && isset($validated['working_hours']['close'])) {
                        $workingHoursPassed = trim($validated['working_hours']['open']) . ' - ' . trim($validated['working_hours']['close']);
                    } elseif (isset($validated['working_hours']['from']) && isset($validated['working_hours']['to'])) {
                        $workingHoursPassed = trim($validated['working_hours']['from']) . ' - ' . trim($validated['working_hours']['to']);
                    } elseif (count($validated['working_hours']) >= 2) {
                        $workingHoursPassed = trim($validated['working_hours'][0]) . ' - ' . trim($validated['working_hours'][1]);
                    }
                } elseif (is_string($validated['working_hours']) && trim($validated['working_hours']) !== '') {
                    $workingHoursPassed = trim($validated['working_hours']);
                }
            }

            // Normalize customers_served / customer_served
            $customersServed = null;
            if (isset($validated['customers_served']) && $validated['customers_served'] !== null && $validated['customers_served'] !== '') {
                $customersServed = (int) $validated['customers_served'];
            } elseif (isset($validated['customer_served']) && $validated['customer_served'] !== null && $validated['customer_served'] !== '') {
                $customersServed = (int) $validated['customer_served'];
            }

            if ($customersServed !== null) {
                $validated['customers_served'] = $customersServed;
                $validated['customer_served'] = $customersServed;
            }

            // Normalize taxi fleet vehicles
            $taxiVehicles = null;
            if (isset($validated['taxi_vehicles']) && is_array($validated['taxi_vehicles'])) {
                $taxiVehicles = $validated['taxi_vehicles'];
            } elseif (isset($validated['taxi_fleet_cars']) && is_array($validated['taxi_fleet_cars'])) {
                $taxiVehicles = $validated['taxi_fleet_cars'];
            } elseif (isset($validated['car_fleet_data']) && is_array($validated['car_fleet_data'])) {
                $taxiVehicles = $validated['car_fleet_data'];
            } elseif (isset($validated['fleet_cars']) && is_array($validated['fleet_cars'])) {
                $taxiVehicles = $validated['fleet_cars'];
            }

            if ($taxiVehicles !== null) {
                $validated['taxi_vehicles'] = $taxiVehicles;
                $validated['taxi_fleet_cars'] = $taxiVehicles;
                $validated['car_fleet_data'] = $taxiVehicles;
                $validated['fleet_cars'] = $taxiVehicles;
            }

            // Resolve root or location landmark / address
            $rootLandmark = $request->input('landmark') ?? $request->input('landmarks') ?? $request->input('locations.0.landmark') ?? $request->input('locations.0.landmarks');
            $rootAddress = $request->input('address') ?? $request->input('locations.0.address');

            $passedBranchIds = [];
            if ($branchInput !== null && $branchInput !== '') {
                $passedBranchIds[] = (string) $branchInput;
            }

            // Handle legacy locations array if present (e.g., creating/updating branch details if provided)
            if (isset($validated['locations']) && is_array($validated['locations'])) {
                $existingLocationsCount = $provider->locations()->count();
                foreach ($validated['locations'] as $index => $loc) {
                    $locBranchId = $loc['id'] ?? null;
                    $locQuery = $provider->locations();
                    if ($locBranchId) {
                        $locQuery->where(function ($q) use ($locBranchId) {
                            $q->where('branch_id', $locBranchId)->orWhere('id', $locBranchId);
                        });
                    } elseif (!empty($loc['address'])) {
                        $locQuery->where('address', $loc['address']);
                    }

                    $existingLoc = $locQuery->first();
                    $isPlaceholderId = $locBranchId && in_array(strtolower(trim((string) $locBranchId)), ['branch_1', 'branch_0', 'main_branch', 'default'], true);
                    // If no branch was matched by ID or address, and either no branch ID or a placeholder ID was submitted with an existing primary branch,
                    // update that primary branch rather than inventing an unexpected duplicate branch.
                    if (!$existingLoc && (!$locBranchId || $isPlaceholderId) && count($validated['locations']) === 1 && $existingLocationsCount > 0) {
                        $existingLoc = $provider->locations()->where('is_primary', true)->first()
                            ?? $provider->locations()->orderBy('id', 'asc')->first();
                    }

                    $isPrimary = $loc['is_primary'] ?? ($existingLoc ? $existingLoc->is_primary : ($index === 0 && $existingLocationsCount === 0));
                    $existingEnabled = $existingLoc ? ($existingLoc->enabled_service_category_ids ?? []) : [];
                    $incomingEnabled = $loc['available_services'] ?? ($loc['enabled_service_category_ids'] ?? [$slug]);
                    $enabledServices = array_values(array_unique(array_filter(array_merge(
                        is_array($existingEnabled) ? $existingEnabled : [$existingEnabled],
                        is_array($incomingEnabled) ? $incomingEnabled : [$incomingEnabled]
                    ))));

                    $branchWorkingHours = $loc['working_hours'] ?? ($workingHoursPassed ?: ($existingLoc ? $existingLoc->working_hours : '09:00 AM - 09:00 PM'));

                    $locLandmark = $loc['landmark'] ?? ($loc['landmarks'] ?? ($rootLandmark ?? ($existingLoc ? $existingLoc->landmark : null)));
                    $locAddress = $loc['address'] ?? ($rootAddress ?? ($existingLoc ? $existingLoc->address : ''));

                    $fallbackBranchName = !empty($loc['name'])
                        ? $loc['name']
                        : ($existingLoc
                            ? $existingLoc->name
                            : (!empty($validated['business_name'])
                                ? ($index === 0 && $existingLocationsCount === 0 ? $validated['business_name'] : ($validated['business_name'] . ' Branch ' . ($existingLocationsCount + $index + 1)))
                                : ($provider->business_name
                                    ? ($index === 0 && $existingLocationsCount === 0 ? $provider->business_name : ($provider->business_name . ' Branch ' . ($existingLocationsCount + $index + 1)))
                                    : ($index === 0 && $existingLocationsCount === 0 ? 'Main Branch' : ('Branch ' . ($existingLocationsCount + $index + 1)))
                                )
                            )
                        );

                    $locData = [
                        'name' => $fallbackBranchName,
                        'address' => $locAddress,
                        'landmark' => $locLandmark,
                        'latitude' => $loc['latitude'] ?? ($existingLoc ? $existingLoc->latitude : null),
                        'longitude' => $loc['longitude'] ?? ($existingLoc ? $existingLoc->longitude : null),
                        'contact_number' => $loc['contact_number'] ?? ($existingLoc ? $existingLoc->contact_number : null),
                        'whatsapp_number' => $loc['whatsapp_number'] ?? ($existingLoc ? $existingLoc->whatsapp_number : null),
                        'working_days' => $loc['working_days'] ?? ($existingLoc ? $existingLoc->working_days : 'Mon-Sun'),
                        'working_hours' => $branchWorkingHours,
                        'is_primary' => (bool) $isPrimary,
                        'enabled_service_category_ids' => $enabledServices,
                        'is_document_verified' => $loc['is_document_verified'] ?? ($existingLoc ? $existingLoc->is_document_verified : false),
                    ];

                    if ($existingLoc) {
                        $existingLoc->update($locData);
                        $passedBranchIds[] = (string) ($existingLoc->branch_id ?: ('branch_' . $existingLoc->id));
                        if (!$branchInput) {
                            $branchInput = $existingLoc->branch_id ?: ('branch_' . $existingLoc->id);
                        }
                    } else {
                        $locData['provider_id'] = $provider->id;
                        $generatedBranchId = $locBranchId ?: ('branch_' . time() . '_' . rand(100, 999));
                        $locData['branch_id'] = $generatedBranchId;
                        $createdLoc = ProviderLocation::create($locData);
                        $passedBranchIds[] = (string) $createdLoc->branch_id;
                        if (!$branchInput) {
                            $branchInput = $createdLoc->branch_id;
                        }
                    }
                }
                unset($validated['locations']);
            }

            // Resolve target branch
            $branch = $this->resolveTargetBranch($provider, $branchInput);
            if (!$branch) {
                return response()->json([
                    'success' => false,
                    'message' => 'No branch found. Please create a branch before adding service details.'
                ], 422);
            }

            $canonicalBranchId = $branch->branch_id ?: ('branch_' . $branch->id);

            // Sync working_hours to target branch if passed
            if ($workingHoursPassed !== null) {
                $branch->update(['working_hours' => $workingHoursPassed]);
            }

            // Sync landmark / address to target branch if passed at root
            if ($rootLandmark !== null) {
                $branch->update(['landmark' => $rootLandmark]);
            }
            if (!empty($rootAddress)) {
                $branch->update(['address' => $rootAddress]);
            }

            // Ensure branch enabled_service_category_ids includes this service slug
            $currentEnabled = $branch->enabled_service_category_ids ?? [];
            if (!in_array($slug, $currentEnabled)) {
                $currentEnabled[] = $slug;
                $branch->update(['enabled_service_category_ids' => array_values(array_unique($currentEnabled))]);
            }

            $commonFields = ['business_name', 'owner_name', 'email', 'service_area', 'working_days', 'working_hours', 'contact_number', 'whatsapp_number', 'contact_numbers', 'whatsapp_numbers'];
            $modelData = [
                'provider_id' => $provider->id,
                'branch_id' => $canonicalBranchId,
            ];

            // Normalize contact_numbers
            $contacts = null;
            if (isset($validated['contact_numbers'])) {
                $contacts = is_array($validated['contact_numbers']) ? $validated['contact_numbers'] : (json_decode($validated['contact_numbers'], true) ?: [$validated['contact_numbers']]);
            } elseif (isset($validated['contact_number']) && $validated['contact_number'] !== null && $validated['contact_number'] !== '') {
                $contacts = [$validated['contact_number']];
            }

            // Normalize whatsapp_numbers
            $whatsapps = null;
            if (isset($validated['whatsapp_numbers'])) {
                $whatsapps = is_array($validated['whatsapp_numbers']) ? $validated['whatsapp_numbers'] : (json_decode($validated['whatsapp_numbers'], true) ?: [$validated['whatsapp_numbers']]);
            } elseif (isset($validated['whatsapp_number']) && $validated['whatsapp_number'] !== null && $validated['whatsapp_number'] !== '') {
                $whatsapps = [$validated['whatsapp_number']];
            }

            if ($contacts !== null) {
                $modelData['contact_numbers'] = $contacts;
                // Also update the target branch contact number if empty or updated
                if (empty($branch->contact_number) || isset($validated['contact_number'])) {
                    $branch->update(['contact_number' => $contacts[0] ?? $branch->contact_number]);
                }
            }

            if ($whatsapps !== null) {
                $modelData['whatsapp_numbers'] = $whatsapps;
                // Also update the target branch whatsapp number if empty or updated
                if (empty($branch->whatsapp_number) || isset($validated['whatsapp_number'])) {
                    $branch->update(['whatsapp_number' => $whatsapps[0] ?? $branch->whatsapp_number]);
                }
            }

            unset($validated['contact_number'], $validated['whatsapp_number'], $validated['contact_numbers'], $validated['whatsapp_numbers']);

            // If working_hours was passed or derived, assign to model
            if ($workingHoursPassed !== null) {
                $modelData['working_hours'] = $workingHoursPassed;
                unset($validated['working_hours'], $validated['working_from'], $validated['working_to'], $validated['from'], $validated['to']);
            }

            // Normalize service_area / service_radius
            if (isset($validated['service_radius']) && !isset($validated['service_area'])) {
                $validated['service_area'] = $validated['service_radius'];
            } elseif (isset($validated['service_area']) && !isset($validated['service_radius'])) {
                $validated['service_radius'] = $validated['service_area'];
            }

            // Deduplicate array helper
            $dedupArray = function ($val) {
                if ($val === null) return null;
                $arr = is_string($val) ? json_decode($val, true) : $val;
                if (!is_array($arr)) return $arr;
                return array_values(array_unique(array_filter($arr, function ($item) {
                    return $item !== null && $item !== '';
                })));
            };

            // Normalize vehicles_supported / vehicles_serviced
            $allVehicles = null;
            if (isset($validated['vehicles_supported']) && isset($validated['vehicles_serviced'])) {
                $allVehicles = array_merge((array)$validated['vehicles_supported'], (array)$validated['vehicles_serviced']);
            } elseif (isset($validated['vehicles_supported'])) {
                $allVehicles = (array)$validated['vehicles_supported'];
            } elseif (isset($validated['vehicles_serviced'])) {
                $allVehicles = (array)$validated['vehicles_serviced'];
            }
            if ($allVehicles !== null) {
                $deduped = $dedupArray($allVehicles);
                $validated['vehicles_supported'] = $deduped;
                $validated['vehicles_serviced'] = $deduped;
            }

            // Normalize & sync brands_supported / brands / supported_tyre_brands / custom_brands
            $customBrandService = app(\App\Services\CustomBrandService::class);
            $fallbackBrandCategory = $validated['vehicle_category']
                ?? ($validated['vehicles_supported'][0]
                    ?? ($validated['vehicles_serviced'][0] ?? null));
            $customBrandsInput = $validated['custom_brands'] ?? null;
            unset($validated['custom_brands'], $validated['vehicle_category']);

            $allBrands = null;
            if (isset($validated['brands_supported']) && isset($validated['brands'])) {
                $allBrands = array_merge((array)$validated['brands_supported'], (array)$validated['brands']);
            } elseif (isset($validated['brands_supported'])) {
                $allBrands = (array)$validated['brands_supported'];
            } elseif (isset($validated['brands'])) {
                $allBrands = (array)$validated['brands'];
            }

            if (isset($validated['supported_tyre_brands'])) {
                $tyreMerged = $customBrandService->syncBrandsFromProviderSave(
                    $request->user(),
                    (array) $validated['supported_tyre_brands'],
                    is_array($customBrandsInput) ? $customBrandsInput : null,
                    $fallbackBrandCategory
                );
                $validated['supported_tyre_brands'] = $tyreMerged;
                $validated['brands_supported'] = $tyreMerged;
                $customBrandsInput = null; // Already synced
            } elseif ($allBrands !== null || is_array($customBrandsInput)) {
                $synced = $customBrandService->syncBrandsFromProviderSave(
                    $request->user(),
                    $allBrands ?? [],
                    is_array($customBrandsInput) ? $customBrandsInput : null,
                    $fallbackBrandCategory
                );
                if ($allBrands !== null) {
                    $validated['brands_supported'] = $synced;
                    $validated['brands'] = $synced;
                }
            }

            // Normalize languages_known / languages
            $allLangs = null;
            if (isset($validated['languages_known']) && isset($validated['languages'])) {
                $allLangs = array_merge((array)$validated['languages_known'], (array)$validated['languages']);
            } elseif (isset($validated['languages_known'])) {
                $allLangs = (array)$validated['languages_known'];
            } elseif (isset($validated['languages'])) {
                $allLangs = (array)$validated['languages'];
            }
            if ($allLangs !== null) {
                $deduped = $dedupArray($allLangs);
                $validated['languages_known'] = $deduped;
                $validated['languages'] = $deduped;
            }

            // Normalize amenities & station_highlights
            if (isset($validated['amenities'])) {
                $validated['amenities'] = $dedupArray($validated['amenities']);
            }
            if (isset($validated['station_highlights'])) {
                $validated['station_highlights'] = $dedupArray($validated['station_highlights']);
            }

            // Bi-directional sync for fuel_types and available_fuel_types
            if (isset($validated['fuel_types']) && !isset($validated['available_fuel_types'])) {
                $validated['available_fuel_types'] = $dedupArray($validated['fuel_types']);
            } elseif (isset($validated['available_fuel_types']) && !isset($validated['fuel_types'])) {
                $validated['fuel_types'] = $dedupArray($validated['available_fuel_types']);
            }

            // Normalize customer_served / customers_served
            if (isset($validated['customer_served']) && !isset($validated['customers_served'])) {
                $validated['customers_served'] = (int) $validated['customer_served'];
            } elseif (isset($validated['customers_served'])) {
                $validated['customers_served'] = (int) $validated['customers_served'];
            }
            unset($validated['customer_served']);

            foreach (['business_name', 'owner_name', 'email', 'service_area', 'working_days', 'working_hours'] as $field) {
                if (isset($validated[$field])) {
                    $modelData[$field] = is_array($validated[$field]) ? json_encode($validated[$field]) : $validated[$field];
                    unset($validated[$field]);
                }
            }

            // Bi-directional sync for slot fields
            if (isset($validated['total_parking_slots']) && !isset($validated['total_slots'])) {
                $validated['total_slots'] = (int) $validated['total_parking_slots'];
            } elseif (isset($validated['total_slots']) && !isset($validated['total_parking_slots'])) {
                $validated['total_parking_slots'] = (int) $validated['total_slots'];
            }

            if (isset($validated['available_parking_slots']) && !isset($validated['available_slots'])) {
                $validated['available_slots'] = (int) $validated['available_parking_slots'];
            } elseif (isset($validated['available_slots']) && !isset($validated['available_parking_slots'])) {
                $validated['available_parking_slots'] = (int) $validated['available_slots'];
            }

            if (isset($validated['total_ev_slots']) && !isset($validated['total_slots'])) {
                $validated['total_slots'] = (int) $validated['total_ev_slots'];
            }
            if (isset($validated['available_ev_slots']) && !isset($validated['available_slots'])) {
                $validated['available_slots'] = (int) $validated['available_ev_slots'];
            }

            $modelTable = (new $modelClass)->getTable();
            // If table has specific columns (e.g., amenities, station_highlights, total_ev_slots, available_ev_slots, total_slots, taxi_vehicles, available_fuel_types), save to model
            foreach (['amenities', 'custom_amenities', 'station_highlights', 'custom_station_highlights', 'total_ev_slots', 'available_ev_slots', 'total_slots', 'available_fuel_types'] as $customField) {
                if (isset($validated[$customField]) && Schema::hasColumn($modelTable, $customField)) {
                    $val = $validated[$customField];
                    $modelData[$customField] = is_array($val) ? json_encode($val) : $val;
                }
            }

            // If table has taxi_vehicles column, store it directly in table as well
            if ($taxiVehicles !== null && Schema::hasColumn($modelTable, 'taxi_vehicles')) {
                $modelData['taxi_vehicles'] = is_array($taxiVehicles) ? json_encode($taxiVehicles) : $taxiVehicles;
            }

            // Clean redundant alias keys before saving to service_data (Option A: canonical keys only)
            // Note: vehicle_care specifically uses vehicles_serviced in its schema/contract
            if ($slug !== 'vehicle_care') {
                unset($validated['vehicles_serviced']);
            }
            unset($validated['brands'], $validated['languages'], $validated['service_area']);
            // Clean service_data of branch_id / id keys if they leaked in
            unset($validated['branch_id'], $validated['id']);

            // Merge incoming service_data into existing service_data so partial updates preserve omitted fields
            $existingRecord = $modelClass::where('provider_id', $provider->id)
                ->where('branch_id', $canonicalBranchId)
                ->first();
            $existingServiceData = [];
            if ($existingRecord && $existingRecord->service_data) {
                $decodedExisting = is_array($existingRecord->service_data)
                    ? $existingRecord->service_data
                    : json_decode($existingRecord->service_data, true);
                if (is_array($decodedExisting)) {
                    $existingServiceData = $decodedExisting;
                }
            }
            $incomingServiceData = array_filter($validated, fn($v) => $v !== null);
            $modelData['service_data'] = json_encode(array_merge($existingServiceData, $incomingServiceData));

            // Update or create the record for this specific (provider_id, branch_id)
            $record = $modelClass::updateOrCreate(
                [
                    'provider_id' => $provider->id,
                    'branch_id' => $canonicalBranchId,
                ],
                $modelData
            );

            // If specific branch(es) or locations were passed in request, only return those branches in locations/branches
            $passedBranchIds = array_values(array_unique(array_filter($passedBranchIds)));
            $branchQuery = ProviderLocation::where('provider_id', $provider->id)->orderBy('is_primary', 'desc');
            if (!empty($passedBranchIds)) {
                $branchQuery->where(function ($q) use ($passedBranchIds) {
                    $q->whereIn('branch_id', $passedBranchIds)
                      ->orWhereIn('id', $passedBranchIds);
                });
            } else {
                // If only 1 target branch was resolved and no multi-locations array passed, only return this branch
                $branchQuery->where('id', $branch->id);
            }
            $branches = $branchQuery->get()->map->toFlutterBranchArray()->toArray();
            $freshRecord = $record->fresh();
            $serviceData = $freshRecord->service_data ? json_decode($freshRecord->service_data, true) : [];

            $contactNums = is_string($freshRecord->contact_numbers) && json_decode($freshRecord->contact_numbers, true) ? json_decode($freshRecord->contact_numbers, true) : (is_array($freshRecord->contact_numbers) ? $freshRecord->contact_numbers : ($freshRecord->contact_numbers ? [$freshRecord->contact_numbers] : []));
            $whatsappNums = is_string($freshRecord->whatsapp_numbers) && json_decode($freshRecord->whatsapp_numbers, true) ? json_decode($freshRecord->whatsapp_numbers, true) : (is_array($freshRecord->whatsapp_numbers) ? $freshRecord->whatsapp_numbers : ($freshRecord->whatsapp_numbers ? [$freshRecord->whatsapp_numbers] : []));

            $formattedWorkingHours = $freshRecord->working_hours
                ? (is_array(json_decode($freshRecord->working_hours, true)) ? json_decode($freshRecord->working_hours, true) : $freshRecord->working_hours)
                : ($branch->fresh()->working_hours ?: null);

            $savedData = [
                'id' => $freshRecord->id,
                'provider_id' => $freshRecord->provider_id,
                'branch_id' => $freshRecord->branch_id,
                'branch' => $branch->fresh()->toFlutterBranchArray(),
                'business_name' => $freshRecord->business_name,
                'owner_name' => $freshRecord->owner_name,
                'email' => $freshRecord->email,
                'working_days' => $freshRecord->working_days,
                'working_hours' => $formattedWorkingHours,
                'contact_number' => $contactNums[0] ?? '',
                'whatsapp_number' => $whatsappNums[0] ?? '',
                'contact_numbers' => $contactNums,
                'whatsapp_numbers' => $whatsappNums,
                'landmark' => $branch->fresh()->landmark ?: null,
                'address' => $branch->fresh()->address ?: null,
                'locations' => $branches,
                'branches' => $branches,
            ];

            if (is_array($serviceData)) {
                $savedData = array_merge($savedData, $serviceData);
            }

            // Expose customers_served in top-level savedData
            $resolvedCustomers = $customersServed ?? ($serviceData['customers_served'] ?? ($serviceData['customer_served'] ?? ($freshRecord->customers_served ?? null)));
            if ($resolvedCustomers !== null) {
                $savedData['customers_served'] = (int) $resolvedCustomers;
                unset($savedData['customer_served']);
            }

            // Expose taxi vehicles in top-level savedData
            $resolvedTaxiVehicles = $taxiVehicles ?? ($serviceData['taxi_vehicles'] ?? ($serviceData['taxi_fleet_cars'] ?? ($freshRecord->taxi_vehicles ?? null)));
            if ($resolvedTaxiVehicles !== null) {
                $savedData['taxi_vehicles'] = is_string($resolvedTaxiVehicles) ? (json_decode($resolvedTaxiVehicles, true) ?: $resolvedTaxiVehicles) : $resolvedTaxiVehicles;
                unset($savedData['taxi_fleet_cars'], $savedData['car_fleet_data'], $savedData['fleet_cars']);
            }

            // Canonical: service_radius (omit duplicate service_area)
            $resolvedArea = $freshRecord->service_area ?? ($serviceData['service_radius'] ?? ($serviceData['service_area'] ?? null));
            if ($resolvedArea !== null) {
                $savedData['service_radius'] = $resolvedArea;
                unset($savedData['service_area']);
            }

            // Canonical: brands_supported (omit duplicate brands) & expose provider custom_brands with category metadata
            $resolvedBrands = $serviceData['brands_supported'] ?? ($serviceData['brands'] ?? null);
            if ($resolvedBrands !== null) {
                $rawBrands = is_string($resolvedBrands) ? (json_decode($resolvedBrands, true) ?: [$resolvedBrands]) : (array) $resolvedBrands;
                $savedData['brands_supported'] = array_values(array_unique(array_filter($rawBrands)));
                unset($savedData['brands']);
            }
            if (!in_array($slug, ['ambulance', 'parking', 'doorstep_service', 'pollution_check', 'ev_charging', 'fuel'])) {
                $savedData['custom_brands'] = $customBrandService->getUserCustomBrands($request->user());
            }

            // Canonical: vehicles_supported (omit duplicate vehicles_serviced except for vehicle_care which uses vehicles_serviced)
            $resolvedVehicles = $serviceData['vehicles_supported'] ?? ($serviceData['vehicles_serviced'] ?? null);
            if ($resolvedVehicles !== null) {
                $rawVehicles = is_string($resolvedVehicles) ? (json_decode($resolvedVehicles, true) ?: [$resolvedVehicles]) : (array) $resolvedVehicles;
                $dedupedVehicles = array_values(array_unique(array_filter($rawVehicles)));
                $savedData['vehicles_supported'] = $dedupedVehicles;
                if ($slug === 'vehicle_care' || isset($serviceData['vehicles_serviced'])) {
                    $savedData['vehicles_serviced'] = $dedupedVehicles;
                } else {
                    unset($savedData['vehicles_serviced']);
                }
            }

            // Canonical: languages_known (omit duplicate languages)
            $resolvedLanguages = $serviceData['languages_known'] ?? ($serviceData['languages'] ?? null);
            if ($resolvedLanguages !== null) {
                $rawLangs = is_string($resolvedLanguages) ? (json_decode($resolvedLanguages, true) ?: [$resolvedLanguages]) : (array) $resolvedLanguages;
                $savedData['languages_known'] = array_values(array_unique(array_filter($rawLangs)));
                unset($savedData['languages']);
            }

            // Expose amenities, station highlights and EV slots if defined on record
            foreach (['amenities', 'custom_amenities', 'station_highlights', 'custom_station_highlights', 'total_ev_slots', 'available_ev_slots'] as $customField) {
                if (isset($freshRecord->{$customField}) && $freshRecord->{$customField} !== null) {
                    $savedData[$customField] = is_string($freshRecord->{$customField})
                        ? (json_decode($freshRecord->{$customField}, true) ?: $freshRecord->{$customField})
                        : $freshRecord->{$customField};
                }
            }

            // Rental: Structure car_rental & bike_rental objects with canonical fields
            if ($slug === 'rental' || $modelClass === \App\Models\ProviderRentalService::class) {
                $rawCar = $serviceData['car_rental'] ?? ($serviceData['car_rental_config'] ?? []);
                if (is_string($rawCar)) { $rawCar = json_decode($rawCar, true) ?: []; }
                $carAvailableTypes = $rawCar['available_car_types'] ?? ($serviceData['available_car_types'] ?? []);
                $carPopular = $rawCar['popular_rental_cars'] ?? ($rawCar['popular_cars'] ?? ($serviceData['popular_rental_cars'] ?? ($serviceData['popular_cars'] ?? [])));
                $carWhyChoose = $rawCar['why_choose_us'] ?? ($serviceData['car_why_choose_us'] ?? ($serviceData['why_choose_us'] ?? []));
                $carDoorstep = $rawCar['doorstep_car_delivery_available'] ?? ($serviceData['doorstep_car_delivery_available'] ?? ($serviceData['car_doorstep_delivery'] ?? ($serviceData['doorstep_delivery'] ?? false)));

                $savedData['car_rental'] = [
                    'available_car_types' => is_array($carAvailableTypes) ? array_values(array_unique(array_filter($carAvailableTypes))) : (array) $carAvailableTypes,
                    'popular_rental_cars' => is_array($carPopular) ? array_values($carPopular) : (array) $carPopular,
                    'why_choose_us' => is_array($carWhyChoose) ? array_values(array_unique(array_filter($carWhyChoose))) : (array) $carWhyChoose,
                    'doorstep_car_delivery_available' => (bool) $carDoorstep,
                ];

                $rawBike = $serviceData['bike_rental'] ?? ($serviceData['bike_rental_config'] ?? []);
                if (is_string($rawBike)) { $rawBike = json_decode($rawBike, true) ?: []; }
                $bikeAvailableTypes = $rawBike['available_bike_types'] ?? ($serviceData['available_bike_types'] ?? []);
                $bikePopular = $rawBike['popular_rental_bikes'] ?? ($rawBike['popular_bikes'] ?? ($serviceData['popular_rental_bikes'] ?? ($serviceData['popular_bikes'] ?? [])));
                $bikeWhyChoose = $rawBike['why_choose_us'] ?? ($serviceData['bike_why_choose_us'] ?? ($serviceData['why_choose_us'] ?? []));
                $bikeDoorstep = $rawBike['doorstep_bike_delivery_available'] ?? ($serviceData['doorstep_bike_delivery_available'] ?? ($serviceData['bike_doorstep_delivery'] ?? ($serviceData['doorstep_delivery'] ?? false)));

                $savedData['bike_rental'] = [
                    'available_bike_types' => is_array($bikeAvailableTypes) ? array_values(array_unique(array_filter($bikeAvailableTypes))) : (array) $bikeAvailableTypes,
                    'popular_rental_bikes' => is_array($bikePopular) ? array_values($bikePopular) : (array) $bikePopular,
                    'why_choose_us' => is_array($bikeWhyChoose) ? array_values(array_unique(array_filter($bikeWhyChoose))) : (array) $bikeWhyChoose,
                    'doorstep_bike_delivery_available' => (bool) $bikeDoorstep,
                ];
            }

            // Only filter nulls, preserving false and 0
            $savedData = array_filter($savedData, function ($val) {
                return $val !== null;
            });

            // Sync business name, owner name and email to provider profile if not yet set or pending
            if (!empty($freshRecord->business_name) && ($provider->business_name === 'Pending' || empty($provider->business_name) || $branch->is_primary)) {
                $provider->update([
                    'business_name' => $freshRecord->business_name,
                    'owner_name' => $freshRecord->owner_name ?? $provider->owner_name,
                    'email' => $freshRecord->email ?? $provider->email,
                ]);
            }

            // Sync business_types on provider
            $existingTypes = is_array($provider->business_types) ? $provider->business_types : [];
            if (!in_array($slug, $existingTypes)) {
                $existingTypes[] = $slug;
                $provider->update(['business_types' => array_values(array_unique(array_filter($existingTypes)))]);
            }

            return response()->json([
                'success' => true,
                'message' => 'Business details saved successfully',
                'data' => $savedData
            ]);
        });
    }

    protected function getBusinessDetailsData(Request $request, $modelClass, ?string $slug = null)
    {
        $user = $request->user();
        if (!$user || !$user->provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $provider = $user->provider;
        $branchInput = $request->query('branch_id') ?? $request->query('id');

        $branch = $this->resolveTargetBranch($provider, $branchInput);
        if (!$branch) {
            if ($branchInput !== null && $branchInput !== '') {
                return response()->json([
                    'success' => false,
                    'message' => 'Specified branch not found or unauthorized for this provider.',
                    'data' => null
                ], 422);
            }
            return response()->json(['success' => false, 'message' => 'No branch found for provider', 'data' => null], 404);
        }

        $canonicalBranchId = $branch->branch_id ?: ('branch_' . $branch->id);

        // Check if category is enabled for this branch
        $enabledCategories = is_array($branch->enabled_service_category_ids) ? $branch->enabled_service_category_ids : [];
        $isCategoryEnabled = true;
        if ($slug !== null && !empty($enabledCategories)) {
            $normalizedSlug = str_replace('-', '_', $slug);
            $normalizedEnabled = array_map(fn($c) => str_replace('-', '_', $c), $enabledCategories);
            $isCategoryEnabled = in_array($normalizedSlug, $normalizedEnabled);
        }

        // If category is NOT enabled for this specific branch, return a clear unenabled empty state
        if (!$isCategoryEnabled) {
            return response()->json([
                'success' => true,
                'message' => ucfirst(str_replace('_', ' ', $slug ?: 'Service')) . ' is not enabled for this branch.',
                'data' => [
                    'id' => null,
                    'provider_id' => $provider->id,
                    'branch_id' => $canonicalBranchId,
                    'is_enabled' => false,
                    'is_configured' => false,
                    'branch' => $branch->toFlutterBranchArray(),
                    'locations' => [$branch->toFlutterBranchArray()],
                    'branches' => [$branch->toFlutterBranchArray()],
                    'custom_brands' => !in_array($slug, ['ambulance', 'parking', 'doorstep_service', 'pollution_check', 'ev_charging', 'fuel'])
                        ? app(\App\Services\CustomBrandService::class)->getUserCustomBrands($user)
                        : [],
                ]
            ], 200);
        }

        // Find record for this provider and branch
        $record = $modelClass::where('provider_id', $provider->id)
            ->where(function ($q) use ($canonicalBranchId, $branch) {
                $q->where('branch_id', $canonicalBranchId)
                  ->orWhere('branch_id', (string) $branch->id)
                  ->orWhere('branch_id', $branch->branch_id);
            })
            ->first();

        // Fallback for legacy single-record setups where branch_id was null
        if (!$record) {
            $record = $modelClass::where('provider_id', $provider->id)
                ->whereNull('branch_id')
                ->first();
        }

        if (!$record) {
            return response()->json([
                'success' => true,
                'message' => 'No saved business details found for this branch yet. Ready for configuration.',
                'data' => [
                    'id' => null,
                    'provider_id' => $provider->id,
                    'branch_id' => $canonicalBranchId,
                    'is_enabled' => true,
                    'is_configured' => false,
                    'branch' => $branch->toFlutterBranchArray(),
                    'business_name' => $provider->business_name !== 'Pending' ? $provider->business_name : '',
                    'owner_name' => $provider->owner_name !== 'Pending' ? $provider->owner_name : '',
                    'email' => $provider->email ?: '',
                    'is_24x7_available' => (bool)($branch->is_24x7_available ?? ($provider->is_24x7_available ?? false)),
                    'service_area' => $provider->service_area ?: '',
                    'service_radius' => $provider->service_area ?: '10km',
                    'working_days' => $branch->working_days ?: 'Mon-Sun',
                    'working_hours' => $branch->working_hours ?: '09:00 AM - 09:00 PM',
                    'contact_number' => $branch->contact_number ?: ($provider->contact_numbers[0] ?? ''),
                    'whatsapp_number' => $branch->whatsapp_number ?: ($provider->whatsapp_numbers[0] ?? ''),
                    'contact_numbers' => $branch->contact_number ? [$branch->contact_number] : ($provider->contact_numbers ?: []),
                    'whatsapp_numbers' => $branch->whatsapp_number ? [$branch->whatsapp_number] : ($provider->whatsapp_numbers ?: []),
                    'landmark' => $branch->landmark ?: null,
                    'address' => $branch->address ?: null,
                    'locations' => [$branch->toFlutterBranchArray()],
                    'branches' => [$branch->toFlutterBranchArray()],
                    'custom_brands' => !in_array($slug, ['ambulance', 'parking', 'doorstep_service', 'pollution_check', 'ev_charging', 'fuel'])
                        ? app(\App\Services\CustomBrandService::class)->getUserCustomBrands($user)
                        : [],
                ]
            ], 200);
        }

        $branchQuery = ProviderLocation::where('provider_id', $provider->id)->orderBy('is_primary', 'desc');
        if ($branchInput !== null && $branchInput !== '') {
            $branchQuery->where(function ($q) use ($branchInput, $branch) {
                $q->where('branch_id', $branchInput)
                  ->orWhere('id', $branchInput)
                  ->orWhere('id', $branch->id);
            });
        }
        $branches = $branchQuery->get()->map->toFlutterBranchArray()->toArray();
        $serviceData = $record->service_data ? json_decode($record->service_data, true) : [];

        $contactNums = is_string($record->contact_numbers) && json_decode($record->contact_numbers, true) ? json_decode($record->contact_numbers, true) : (is_array($record->contact_numbers) ? $record->contact_numbers : ($record->contact_numbers ? [$record->contact_numbers] : []));
        $whatsappNums = is_string($record->whatsapp_numbers) && json_decode($record->whatsapp_numbers, true) ? json_decode($record->whatsapp_numbers, true) : (is_array($record->whatsapp_numbers) ? $record->whatsapp_numbers : ($record->whatsapp_numbers ? [$record->whatsapp_numbers] : []));

        $data = [
            'id' => $record->id,
            'provider_id' => $record->provider_id,
            'branch_id' => $canonicalBranchId,
            'branch' => $branch->toFlutterBranchArray(),
            'business_name' => $record->business_name,
            'owner_name' => $record->owner_name,
            'email' => $record->email,
            'is_24x7_available' => (bool)($record->is_24x7_available ?? ($branch->is_24x7_available ?? ($provider->is_24x7_available ?? false))),
            'service_area' => $record->service_area,
            'working_days' => $record->working_days,
            'working_hours' => $record->working_hours ? (is_array(json_decode($record->working_hours, true)) ? json_decode($record->working_hours, true) : $record->working_hours) : null,
            'contact_number' => $contactNums[0] ?? '',
            'whatsapp_number' => $whatsappNums[0] ?? '',
            'contact_numbers' => $contactNums,
            'whatsapp_numbers' => $whatsappNums,
            'landmark' => $record->landmark ?? ($branch->landmark ?: null),
            'address' => $record->address ?? ($branch->address ?: null),
            'locations' => $branches,
            'branches' => $branches,
        ];

        // Merge common data with service-specific data
        if (is_array($serviceData)) {
            $data = array_merge($data, $serviceData);
        }

        // Expose customers_served in top-level data
        $resolvedCustomers = $serviceData['customers_served'] ?? ($serviceData['customer_served'] ?? ($record->customers_served ?? null));
        if ($resolvedCustomers !== null) {
            $data['customers_served'] = (int) $resolvedCustomers;
            unset($data['customer_served']);
        }

        // Expose taxi vehicles in top-level data
        $resolvedTaxiVehicles = $serviceData['taxi_vehicles'] ?? ($serviceData['taxi_fleet_cars'] ?? ($record->taxi_vehicles ?? null));
        if ($resolvedTaxiVehicles !== null) {
            $data['taxi_vehicles'] = is_string($resolvedTaxiVehicles) ? (json_decode($resolvedTaxiVehicles, true) ?: $resolvedTaxiVehicles) : $resolvedTaxiVehicles;
            unset($data['taxi_fleet_cars'], $data['car_fleet_data'], $data['fleet_cars']);
        }

        // Canonical: service_radius & service_area
        // Note: Parking does not have service_radius per specification, but Ambulance DOES have service_radius
        if ($slug !== 'parking') {
            $resolvedArea = $record->service_area ?? ($serviceData['service_radius'] ?? ($serviceData['service_area'] ?? null));
            if ($resolvedArea !== null) {
                $data['service_radius'] = $resolvedArea;
                $data['service_area'] = $resolvedArea;
            }
        } else {
            unset($data['service_radius'], $data['service_area']);
        }

        // Canonical: brands_supported (omit duplicate brands)
        // Note: Ambulance, Parking, Doorstep, Pollution Check, EV Charging, Fuel do not have brands_supported per specification
        if (!in_array($slug, ['ambulance', 'parking', 'doorstep_service', 'pollution_check', 'ev_charging', 'fuel'])) {
            $resolvedBrands = $serviceData['brands_supported'] ?? ($serviceData['brands'] ?? null);
            if ($resolvedBrands !== null) {
                $rawBrands = is_string($resolvedBrands) ? (json_decode($resolvedBrands, true) ?: [$resolvedBrands]) : (array) $resolvedBrands;
                $data['brands_supported'] = array_values(array_unique(array_filter($rawBrands)));
                unset($data['brands']);
            }
            $data['custom_brands'] = app(\App\Services\CustomBrandService::class)->getUserCustomBrands($user);
        } else {
            unset($data['brands_supported'], $data['brands'], $data['custom_brands']);
        }

        // Canonical: vehicles_supported / vehicles_serviced
        // Categories with vehicles_serviced per spec: vehicle_care, parking, accessories
        // Categories with vehicles_supported per spec: workshop, taxi_service, doorstep_service, towing, service_station, vehicle_detailing
        if (!in_array($slug, ['ambulance', 'fuel', 'pollution_check', 'ev_charging'])) {
            $resolvedVehicles = $serviceData['vehicles_supported'] ?? ($serviceData['vehicles_serviced'] ?? null);
            if ($resolvedVehicles !== null) {
                $rawVehicles = is_string($resolvedVehicles) ? (json_decode($resolvedVehicles, true) ?: [$resolvedVehicles]) : (array) $resolvedVehicles;
                $dedupedVehicles = array_values(array_unique(array_filter($rawVehicles)));
                if (in_array($slug, ['vehicle_care', 'parking', 'accessories'])) {
                    $data['vehicles_serviced'] = $dedupedVehicles;
                    if ($slug !== 'accessories') {
                        unset($data['vehicles_supported']);
                    } else {
                        // Accessories accepts both vehicles_serviced & vehicles_supported
                        $data['vehicles_supported'] = $dedupedVehicles;
                    }
                } else {
                    $data['vehicles_supported'] = $dedupedVehicles;
                    unset($data['vehicles_serviced']);
                }
            }
        } else {
            unset($data['vehicles_supported'], $data['vehicles_serviced']);
        }

        // Canonical: languages_known (omit duplicate languages)
        // Categories with languages: vehicle_detailing, pollution_check, market_place, tyre_repair, vehicle_care
        if (in_array($slug, ['vehicle_detailing', 'pollution_check', 'market_place', 'tyre_repair', 'vehicle_care'])) {
            $resolvedLanguages = $serviceData['languages_known'] ?? ($serviceData['languages'] ?? null);
            if ($resolvedLanguages !== null) {
                $rawLangs = is_string($resolvedLanguages) ? (json_decode($resolvedLanguages, true) ?: [$resolvedLanguages]) : (array) $resolvedLanguages;
                $data['languages_known'] = array_values(array_unique(array_filter($rawLangs)));
                unset($data['languages']);
            }
        } else {
            unset($data['languages_known'], $data['languages']);
        }

        // About & Years of Experience filtering
        if (in_array($slug, ['ambulance', 'parking'])) {
            if (empty($data['about'])) unset($data['about']);
            if (empty($data['years_of_experience'])) unset($data['years_of_experience']);
        }

        // Ambulance-specific: ambulance_types, services_offered, facilities & operational features
        if ($slug === 'ambulance') {
            $ambTypes = $record->ambulance_types ?? ($serviceData['ambulance_types'] ?? ($serviceData['services_offered'] ?? null));
            if ($ambTypes !== null) {
                $rawAmb = is_string($ambTypes) ? (json_decode($ambTypes, true) ?: [$ambTypes]) : (array)$ambTypes;
                $data['ambulance_types'] = array_values(array_unique(array_filter($rawAmb)));
                $data['services_offered'] = $data['ambulance_types'];
            } else {
                $ambQuery = $provider->providerServices()->where('category_id', 'ambulance');
                if ($canonicalBranchId) {
                    $ambBranchServices = (clone $ambQuery)->where('branch_id', $canonicalBranchId)->with('service')->get()->pluck('service.name')->filter()->values()->all();
                } else {
                    $ambBranchServices = [];
                }
                if (empty($ambBranchServices)) {
                    $ambBranchServices = $ambQuery->with('service')->get()->pluck('service.name')->filter()->values()->all();
                }

                if (!empty($ambBranchServices)) {
                    $data['ambulance_types'] = array_values(array_unique($ambBranchServices));
                    $data['services_offered'] = $data['ambulance_types'];
                } else {
                    $extracted = \App\Models\Provider::extractCapabilities('ambulance', $record);
                    $data['ambulance_types'] = $extracted;
                    $data['services_offered'] = $extracted;
                }
            }

            if (isset($serviceData['facilities'])) {
                $data['facilities'] = is_array($serviceData['facilities']) ? $serviceData['facilities'] : (array)$serviceData['facilities'];
            }
            if (isset($serviceData['emergency_services'])) {
                $data['emergency_services'] = $serviceData['emergency_services'];
            }
            if (isset($serviceData['oxygen_supported'])) {
                $data['oxygen_supported'] = (bool)$serviceData['oxygen_supported'];
            }
            if (isset($serviceData['icu_available'])) {
                $data['icu_available'] = (bool)$serviceData['icu_available'];
            }
            if (isset($serviceData['ventilator_available'])) {
                $data['ventilator_available'] = (bool)$serviceData['ventilator_available'];
            }
            if (isset($serviceData['live_support_24x7'])) {
                $data['live_support_24x7'] = (bool)$serviceData['live_support_24x7'];
            }
        }

        // Parking-specific: total_parking_slots and total_slots
        if ($slug === 'parking') {
            $slots = $record->total_slots ?? ($serviceData['total_parking_slots'] ?? ($serviceData['total_slots'] ?? null));
            if ($slots !== null) {
                $data['total_parking_slots'] = (int) $slots;
                $data['total_slots'] = (int) $slots;
            }
            $avail = $serviceData['available_parking_slots'] ?? ($serviceData['available_slots'] ?? null);
            if ($avail !== null) {
                $data['available_parking_slots'] = (int) $avail;
                $data['available_slots'] = (int) $avail;
            }
        }

        // EV Charging-specific: total_ev_slots and available_ev_slots
        if ($slug === 'ev_charging') {
            $availEv = $record->available_ev_slots ?? ($serviceData['available_ev_slots'] ?? ($serviceData['available_slots'] ?? null));
            $totalEv = $record->total_ev_slots ?? ($serviceData['total_ev_slots'] ?? ($serviceData['total_slots'] ?? null));
            if ($availEv !== null) {
                $data['available_ev_slots'] = (int) $availEv;
                $data['available_slots'] = (int) $availEv;
            }
            if ($totalEv !== null) {
                $data['total_ev_slots'] = (int) $totalEv;
                $data['total_slots'] = (int) $totalEv;
            }
        }

        // Towing-specific: licence, transit, 24x7 support, no hidden charges, payment methods
        if ($slug === 'towing') {
            $data['commercial_towing_licence'] = (bool)($serviceData['commercial_towing_licence'] ?? ($serviceData['valid_commercial_towing_licence'] ?? true));
            $data['fully_insured_transit'] = (bool)($serviceData['fully_insured_transit'] ?? ($serviceData['fully_insured_transit_service'] ?? true));
            $data['live_support_24x7'] = (bool)($serviceData['live_support_24x7'] ?? ($serviceData['live_support_and_dispatch'] ?? true));
            $data['no_hidden_charges'] = (bool)($serviceData['no_hidden_charges'] ?? ($serviceData['no_hidden_charges_guarantee'] ?? true));
            if (isset($serviceData['payment_methods'])) {
                $data['payment_methods'] = is_array($serviceData['payment_methods']) ? $serviceData['payment_methods'] : (array)$serviceData['payment_methods'];
            }
        }

        // Vehicle Scrap-specific: govt registered, licence verified, expert staff, 24x7, no hidden charges, payment methods
        if ($slug === 'vehicle_scrap') {
            $data['govt_registered_facility'] = (bool)($serviceData['govt_registered_facility'] ?? ($serviceData['government_registered_facility'] ?? true));
            $data['licence_verified'] = (bool)($serviceData['licence_verified'] ?? true);
            $data['expert_staff_technicians'] = (bool)($serviceData['expert_staff_technicians'] ?? true);
            $data['live_support_24x7'] = (bool)($serviceData['live_support_24x7'] ?? true);
            $data['no_hidden_charges'] = (bool)($serviceData['no_hidden_charges'] ?? ($serviceData['no_hidden_charges_guarantee'] ?? true));
            if (isset($serviceData['payment_methods'])) {
                $data['payment_methods'] = is_array($serviceData['payment_methods']) ? $serviceData['payment_methods'] : (array)$serviceData['payment_methods'];
            }
        }

        // Tyre Repair-specific: supported_tyre_brands & jobs_completed
        if ($slug === 'tyre_repair') {
            $tyreBrands = $serviceData['supported_tyre_brands'] ?? ($serviceData['brands_supported'] ?? ($serviceData['brands'] ?? null));
            if ($tyreBrands !== null) {
                $rawTyre = is_string($tyreBrands) ? (json_decode($tyreBrands, true) ?: [$tyreBrands]) : (array)$tyreBrands;
                $data['supported_tyre_brands'] = array_values(array_unique(array_filter($rawTyre)));
                $data['brands_supported'] = $data['supported_tyre_brands'];
            }
            $jobs = $serviceData['jobs_completed'] ?? ($serviceData['customers_served'] ?? ($serviceData['customer_served'] ?? null));
            if ($jobs !== null) {
                $data['jobs_completed'] = (int)$jobs;
                $data['customers_served'] = (int)$jobs;
            }
        }

        // Vehicle Marketplace-specific: popular_vehicles, available_vehicle_types, why_choose_us, home_delivery
        if ($slug === 'market_place') {
            if (isset($serviceData['popular_vehicles'])) {
                $data['popular_vehicles'] = (array)$serviceData['popular_vehicles'];
            }
            if (isset($serviceData['available_vehicle_types'])) {
                $data['available_vehicle_types'] = (array)$serviceData['available_vehicle_types'];
            }
            if (isset($serviceData['why_choose_us'])) {
                $data['why_choose_us'] = (array)$serviceData['why_choose_us'];
            }
            $delivery = $serviceData['home_delivery_available'] ?? ($serviceData['vehicle_home_delivery_available'] ?? null);
            if ($delivery !== null) {
                $data['home_delivery_available'] = (bool)$delivery;
            }
        }

        // Fuel-specific: pre_order_fuel_available
        if ($slug === 'fuel') {
            $preOrder = $serviceData['pre_order_fuel_available'] ?? ($record->pre_order_fuel_available ?? null);
            if ($preOrder !== null) {
                $data['pre_order_fuel_available'] = (bool)$preOrder;
            }
        }

        // Fuel: Expose available_fuel_types & fuel_types consistently
        if ($modelClass === \App\Models\ProviderFuelBusiness::class || isset($data['available_fuel_types']) || isset($data['fuel_types'])) {
            $rawFuelTypes = $record->available_fuel_types ?? ($serviceData['available_fuel_types'] ?? ($serviceData['fuel_types'] ?? null));
            if ($rawFuelTypes !== null) {
                $fuelArray = is_string($rawFuelTypes) ? (json_decode($rawFuelTypes, true) ?: [$rawFuelTypes]) : (array) $rawFuelTypes;
                $dedupedFuel = array_values(array_unique(array_filter($fuelArray)));
                $data['available_fuel_types'] = $dedupedFuel;
                $data['fuel_types'] = $dedupedFuel;
            }
        }

        // Expose amenities, station highlights and EV slots if defined on record
        foreach (['amenities', 'custom_amenities', 'station_highlights', 'custom_station_highlights', 'total_ev_slots', 'available_ev_slots'] as $customField) {
            if (isset($record->{$customField}) && $record->{$customField} !== null) {
                $data[$customField] = is_string($record->{$customField})
                    ? (json_decode($record->{$customField}, true) ?: $record->{$customField})
                    : $record->{$customField};
            }
        }

        // Rental: Structure car_rental & bike_rental objects with canonical fields
        if ($modelClass === \App\Models\ProviderRentalService::class) {
            $rawCar = $serviceData['car_rental'] ?? ($serviceData['car_rental_config'] ?? []);
            if (is_string($rawCar)) { $rawCar = json_decode($rawCar, true) ?: []; }
            $carAvailableTypes = $rawCar['available_car_types'] ?? ($serviceData['available_car_types'] ?? []);
            $carPopular = $rawCar['popular_rental_cars'] ?? ($rawCar['popular_cars'] ?? ($serviceData['popular_rental_cars'] ?? ($serviceData['popular_cars'] ?? [])));
            $carWhyChoose = $rawCar['why_choose_us'] ?? ($serviceData['car_why_choose_us'] ?? ($serviceData['why_choose_us'] ?? []));
            $carDoorstep = $rawCar['doorstep_car_delivery_available'] ?? ($serviceData['doorstep_car_delivery_available'] ?? ($serviceData['car_doorstep_delivery'] ?? ($serviceData['doorstep_delivery'] ?? false)));

            $data['car_rental'] = [
                'available_car_types' => is_array($carAvailableTypes) ? array_values(array_unique(array_filter($carAvailableTypes))) : (array) $carAvailableTypes,
                'popular_rental_cars' => is_array($carPopular) ? array_values($carPopular) : (array) $carPopular,
                'why_choose_us' => is_array($carWhyChoose) ? array_values(array_unique(array_filter($carWhyChoose))) : (array) $carWhyChoose,
                'doorstep_car_delivery_available' => (bool) $carDoorstep,
            ];

            $rawBike = $serviceData['bike_rental'] ?? ($serviceData['bike_rental_config'] ?? []);
            if (is_string($rawBike)) { $rawBike = json_decode($rawBike, true) ?: []; }
            $bikeAvailableTypes = $rawBike['available_bike_types'] ?? ($serviceData['available_bike_types'] ?? []);
            $bikePopular = $rawBike['popular_rental_bikes'] ?? ($rawBike['popular_bikes'] ?? ($serviceData['popular_rental_bikes'] ?? ($serviceData['popular_bikes'] ?? [])));
            $bikeWhyChoose = $rawBike['why_choose_us'] ?? ($serviceData['bike_why_choose_us'] ?? ($serviceData['why_choose_us'] ?? []));
            $bikeDoorstep = $rawBike['doorstep_bike_delivery_available'] ?? ($serviceData['doorstep_bike_delivery_available'] ?? ($serviceData['bike_doorstep_delivery'] ?? ($serviceData['doorstep_delivery'] ?? false)));

            $data['bike_rental'] = [
                'available_bike_types' => is_array($bikeAvailableTypes) ? array_values(array_unique(array_filter($bikeAvailableTypes))) : (array) $bikeAvailableTypes,
                'popular_rental_bikes' => is_array($bikePopular) ? array_values($bikePopular) : (array) $bikePopular,
                'why_choose_us' => is_array($bikeWhyChoose) ? array_values(array_unique(array_filter($bikeWhyChoose))) : (array) $bikeWhyChoose,
                'doorstep_bike_delivery_available' => (bool) $bikeDoorstep,
            ];
        }

        $data = array_filter($data, function ($val) {
            return $val !== null;
        });

        return response()->json([
            'success' => true,
            'message' => 'Business details fetched successfully',
            'data' => $data
        ]);
    }

    public function submitServicesPhotos(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->submitServicesPhotos($request);
    }

    public function getServicesPhotos(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->getServicesPhotos($request);
    }

    public function submitStaffAvailability(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->submitStaffAvailability($request);
    }

    public function getStaffAvailability(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->getStaffAvailability($request);
    }

    public function uploadDocuments(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->uploadDocuments($request);
    }

    public function completeOnboarding(Request $request)
    {
        return app(\App\Http\Controllers\Api\ProviderOnboardingController::class)->completeOnboarding($request);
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
