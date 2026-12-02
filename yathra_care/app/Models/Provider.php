<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Provider extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'user_id',
        'business_name',
        'owner_name',
        'email',
        'service_area',
        'working_days',
        'working_hours',
        'contact_numbers',
        'whatsapp_numbers',
        'is_24x7_available',
        'status',
        'rejection_reason',
        'business_types',
        'main_photos',
        'work_photos',
        'staff_availability',
        'business_details',
    ];

    protected $casts = [
        'contact_numbers' => 'array',
        'whatsapp_numbers' => 'array',
        'is_24x7_available' => 'boolean',
        'business_types' => 'array',
        'main_photos' => 'array',
        'work_photos' => 'array',
        'staff_availability' => 'array',
        'business_details' => 'array',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function locations(): HasMany
    {
        return $this->hasMany(ProviderLocation::class);
    }

    /**
     * Ensure the provider has at least one reliable primary branch.
     * Idempotent: If a primary branch already exists, it is returned without duplicate creation.
     */
    public function ensurePrimaryBranch(): ProviderLocation
    {
        $primary = $this->locations()->where('is_primary', true)->first();
        if ($primary) {
            // Synchronize enabled_service_category_ids with business_types if business_types are set
            $enabledCategories = is_array($primary->enabled_service_category_ids) ? $primary->enabled_service_category_ids : [];
            $currentBizTypes = is_array($this->business_types) ? $this->business_types : [];
            $validTypes = array_values(array_filter($currentBizTypes, fn($t) => $t !== 'mechanic' && $t !== 'driver'));
            $merged = array_values(array_unique(array_filter(array_merge($enabledCategories, $validTypes))));
            if ($merged != $enabledCategories) {
                $primary->update(['enabled_service_category_ids' => $merged]);
            }
            return $primary;
        }

        $first = $this->locations()->orderBy('id', 'asc')->first();
        if ($first) {
            $first->update(['is_primary' => true]);
            $enabledCategories = is_array($first->enabled_service_category_ids) ? $first->enabled_service_category_ids : [];
            $currentBizTypes = is_array($this->business_types) ? $this->business_types : [];
            $validTypes = array_values(array_filter($currentBizTypes, fn($t) => $t !== 'mechanic' && $t !== 'driver'));
            $merged = array_values(array_unique(array_filter(array_merge($enabledCategories, $validTypes))));
            if ($merged != $enabledCategories) {
                $first->update(['enabled_service_category_ids' => $merged]);
            }
            return $first;
        }

        // Generate reliable server-generated canonical branch ID
        $branchId = 'branch_' . time() . '_' . rand(100, 999);
        $branchName = $this->business_name && $this->business_name !== 'Pending'
            ? $this->business_name
            : 'Main Branch';

        $phone = null;
        if (!empty($this->contact_numbers) && is_array($this->contact_numbers)) {
            $phone = $this->contact_numbers[0];
        }
        $whatsapp = null;
        if (!empty($this->whatsapp_numbers) && is_array($this->whatsapp_numbers)) {
            $whatsapp = $this->whatsapp_numbers[0];
        }

        $enabledCategories = [];
        if (!empty($this->business_types) && is_array($this->business_types)) {
            $enabledCategories = array_values(array_filter($this->business_types, function ($t) {
                return $t !== 'mechanic' && $t !== 'driver';
            }));
        }

        return $this->locations()->create([
            'branch_id' => $branchId,
            'name' => $branchName,
            'address' => $this->service_area ?: 'Main Branch Address',
            'contact_number' => $phone,
            'whatsapp_number' => $whatsapp,
            'working_days' => $this->working_days ?: 'Mon-Sun',
            'working_hours' => $this->working_hours ?: '09:00 AM - 09:00 PM',
            'is_primary' => true,
            'enabled_service_category_ids' => $enabledCategories,
            'is_document_verified' => false,
            'status' => 'ACTIVE',
        ]);
    }

    public function documents(): HasMany
    {
        return $this->hasMany(ProviderDocument::class);
    }

    public function providerServices(): HasMany
    {
        return $this->hasMany(ProviderService::class);
    }

    public function services(): BelongsToMany
    {
        return $this->belongsToMany(Service::class, 'provider_services', 'provider_id', 'service_id')
                    ->withPivot('category_id', 'is_active')
                    ->withTimestamps();
    }

    public function businessAssignments(): HasMany
    {
        return $this->hasMany(ProviderBusinessAssignment::class);
    }

    public function ratings(): HasMany
    {
        return $this->hasMany(ProviderRating::class);
    }

    /**
     * Map of all 17 supported business categories to their dedicated Eloquent Models.
     */
    public static function getCategoryModelMap(): array
    {
        return [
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
            'vehicle_scrap' => \App\Models\ProviderVehicleScrapBusiness::class,
            'ambulance' => \App\Models\ProviderAmbulanceService::class,
            'rental' => \App\Models\ProviderRentalService::class,
            'tyre_repair' => \App\Models\ProviderTyreRepairBusiness::class,
            'vehicle_care' => \App\Models\ProviderVehicleCareBusiness::class,
            'parking' => \App\Models\ProviderParkingBusiness::class,
            'accessories' => \App\Models\ProviderAccessoriesBusiness::class,
        ];
    }

    /**
     * Get authoritative category registrations strictly derived from category-specific database tables
     * and provider_services records.
     *
     * Never infers registration from branch enablement, photos, or staff alone.
     * Vehicle Care and Vehicle Detailing remain strictly isolated.
     *
     * @return array Array of registered category objects with category_id, is_registered, registration_status, and branch_ids
     */
    public function getAuthoritativeCategoryRegistrations(): array
    {
        $map = self::getCategoryModelMap();
        $registrations = [];

        // Active branches
        $activeBranches = $this->locations()->where(function ($q) {
            $q->whereNull('status')->orWhere('status', 'ACTIVE')->orWhere('status', 'active');
        })->get();

        $activeBranchIds = $activeBranches->map(function ($b) {
            return (string)($b->branch_id ?: ('branch_' . $b->id));
        })->filter()->values()->all();

        $primaryBranch = $activeBranches->firstWhere('is_primary', true) ?? $activeBranches->first();
        $primaryBranchId = $primaryBranch ? (string)($primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id)) : null;

        $providerStatus = strtoupper($this->status ?? 'DRAFT');
        $regStatus = match ($providerStatus) {
            'APPROVED' => 'approved',
            'UNDER_REVIEW' => 'under_review',
            'REJECTED' => 'rejected',
            default => 'draft',
        };

        // Also query provider_services grouped by category
        $providerServices = $this->providerServices()->get();
        $psGrouped = [];
        foreach ($providerServices as $ps) {
            $cat = str_replace('-', '_', strtolower(trim((string)$ps->category_id)));
            if (!empty($cat)) {
                $psBranch = !empty($ps->branch_id) ? (string)$ps->branch_id : $primaryBranchId;
                if ($psBranch && in_array($psBranch, $activeBranchIds, true)) {
                    $psGrouped[$cat][] = $psBranch;
                }
            }
        }

        foreach ($map as $slug => $modelClass) {
            $branchIds = [];

            // 1. Check category-specific table
            if (class_exists($modelClass)) {
                $records = $modelClass::where('provider_id', $this->id)->get();
                foreach ($records as $rec) {
                    $recBranchId = !empty($rec->branch_id) ? (string)$rec->branch_id : $primaryBranchId;
                    if ($recBranchId && in_array($recBranchId, $activeBranchIds, true)) {
                        $branchIds[] = $recBranchId;
                    }
                }
            }

            // 2. Combine with active provider_services branches for this category
            if (!empty($psGrouped[$slug])) {
                $branchIds = array_merge($branchIds, $psGrouped[$slug]);
            }

            $uniqueBranches = array_values(array_unique(array_filter($branchIds)));

            if (!empty($uniqueBranches)) {
                $registrations[$slug] = [
                    'category_id' => $slug,
                    'is_registered' => true,
                    'registration_status' => $regStatus,
                    'branch_ids' => $uniqueBranches,
                ];
            }
        }

        return $registrations;
    }

    public function getAverageRatingAttribute(): ?float
    {
        $avg = $this->ratings()->avg('rating');
        return $avg !== null ? round((float)$avg, 1) : null;
    }

    public function getTotalReviewsAttribute(): int
    {
        return $this->ratings()->count();
    }

    public function getBusinessDetailsAttribute($value)
    {
        $details = json_decode($value, true) ?: [];
        $types = [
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
            'vehicle_scrap' => \App\Models\ProviderVehicleScrapBusiness::class,
            'ambulance' => \App\Models\ProviderAmbulanceService::class,
            'rental' => \App\Models\ProviderRentalService::class,
            'tyre_repair' => \App\Models\ProviderTyreRepairBusiness::class,
            'vehicle_care' => \App\Models\ProviderVehicleCareBusiness::class,
            'parking' => \App\Models\ProviderParkingBusiness::class,
            'accessories' => \App\Models\ProviderAccessoriesBusiness::class,
        ];

        // Primary branch for fallback branch_id assignment
        $primaryBranch = $this->locations()->where('is_primary', true)->first()
            ?? $this->locations()->orderBy('id', 'asc')->first();
        $defaultBranchId = $primaryBranch ? ($primaryBranch->branch_id ?: ('branch_' . $primaryBranch->id)) : null;

        // Normalizer helper for business detail records
        $formatRecord = function ($rec, $slug) use ($defaultBranchId) {
            $row = $rec->toArray();
            $row['category_id'] = $slug;
            if (empty($row['branch_id'])) {
                $row['branch_id'] = $defaultBranchId;
            }

            // Decode service_data into actual JSON array if present
            if (isset($row['service_data']) && is_string($row['service_data'])) {
                $decoded = json_decode($row['service_data'], true);
                $row['service_data'] = is_array($decoded) ? $decoded : [];
            } elseif (!isset($row['service_data']) || !is_array($row['service_data'])) {
                $row['service_data'] = [];
            }

            // Decode working_hours if it is stored as JSON string
            if (isset($row['working_hours']) && is_string($row['working_hours'])) {
                $decodedHours = json_decode($row['working_hours'], true);
                if (is_array($decodedHours)) {
                    $row['working_hours'] = $decodedHours;
                }
            }

            // Standardize contact and whatsapp numbers
            if (isset($row['contact_numbers'])) {
                $row['contact_numbers'] = is_string($row['contact_numbers'])
                    ? (json_decode($row['contact_numbers'], true) ?: [$row['contact_numbers']])
                    : (array)$row['contact_numbers'];
                $row['contact_number'] = $row['contact_numbers'][0] ?? ($row['contact_number'] ?? '');
            } elseif (isset($row['contact_number'])) {
                $row['contact_numbers'] = !empty($row['contact_number']) ? [$row['contact_number']] : [];
            }

            if (isset($row['whatsapp_numbers'])) {
                $row['whatsapp_numbers'] = is_string($row['whatsapp_numbers'])
                    ? (json_decode($row['whatsapp_numbers'], true) ?: [$row['whatsapp_numbers']])
                    : (array)$row['whatsapp_numbers'];
                $row['whatsapp_number'] = $row['whatsapp_numbers'][0] ?? ($row['whatsapp_number'] ?? '');
            } elseif (isset($row['whatsapp_number'])) {
                $row['whatsapp_numbers'] = !empty($row['whatsapp_number']) ? [$row['whatsapp_number']] : [];
            }

            // Standardize customers_served
            $resolvedCustomers = $row['customers_served'] ?? ($row['customer_served'] ?? ($row['service_data']['customers_served'] ?? ($row['service_data']['customer_served'] ?? null)));
            if ($resolvedCustomers !== null) {
                $row['customers_served'] = (int)$resolvedCustomers;
                unset($row['customer_served']);
                if (isset($row['service_data']['customer_served'])) {
                    unset($row['service_data']['customer_served']);
                    $row['service_data']['customers_served'] = (int)$resolvedCustomers;
                }
            }

            // Standardize fuel_types and available_fuel_types
            $rawFuel = $row['available_fuel_types'] ?? ($row['fuel_types'] ?? ($row['service_data']['available_fuel_types'] ?? ($row['service_data']['fuel_types'] ?? null)));
            if ($rawFuel !== null) {
                $fuelArr = is_string($rawFuel) ? (json_decode($rawFuel, true) ?: [$rawFuel]) : (array)$rawFuel;
                $dedupedFuel = array_values(array_unique(array_filter($fuelArr)));
                $row['available_fuel_types'] = $dedupedFuel;
                $row['fuel_types'] = $dedupedFuel;
            }

            return $row;
        };

        foreach ($types as $slug => $modelClass) {
            if (class_exists($modelClass)) {
                $records = $modelClass::where('provider_id', $this->id)->get();
                if ($records->isNotEmpty()) {
                    if ($records->count() === 1) {
                        // Single branch record
                        $rec = $records->first();
                        $formattedRec = $formatRecord($rec, $slug);
                        $details[$slug] = array_merge($details[$slug] ?? [], $formattedRec);
                        $canonicalBranch = $rec->branch_id ?: $defaultBranchId;
                        if ($canonicalBranch) {
                            $details[$canonicalBranch . ':' . $slug] = $formattedRec;
                        }
                    } else {
                        // Multiple branch records
                        $primaryRecord = $records->firstWhere('branch_id', '!=', null) ?? $records->first();
                        $formattedPrimary = $formatRecord($primaryRecord, $slug);
                        $details[$slug] = array_merge($details[$slug] ?? [], $formattedPrimary);

                        foreach ($records as $rec) {
                            $canonicalBranch = $rec->branch_id ?: $defaultBranchId;
                            if ($canonicalBranch) {
                                $compositeKey = $canonicalBranch . ':' . $slug;
                                $details[$compositeKey] = $formatRecord($rec, $slug);
                            }
                        }
                    }
                    
                    // Retrieve any dynamic entries explicitly saved to this generic slug type
                    $businessType = \Illuminate\Support\Facades\DB::table('business_types')
                        ->where('slug', $slug)
                        ->first();
                        
                    if ($businessType) {
                        $dynamicEntries = \Illuminate\Support\Facades\DB::table('provider_dynamic_entries')
                            ->join('business_type_fields', 'business_type_fields.id', '=', 'provider_dynamic_entries.business_type_field_id')
                            ->where('provider_dynamic_entries.provider_id', $this->id)
                            ->where('provider_dynamic_entries.business_type_id', $businessType->id)
                            ->select('business_type_fields.field_key', 'provider_dynamic_entries.value_json')
                            ->get();

                        foreach ($dynamicEntries as $entry) {
                            $details[$slug][$entry->field_key] = json_decode($entry->value_json, true);
                        }
                    }
                }
            }
        }

        // Also normalize any raw stored keys in $details that came directly from json column (e.g. 'branch_1:workshop')
        foreach ($details as $k => &$item) {
            if (is_array($item)) {
                $itemSlug = $item['category_id'] ?? (str_contains($k, ':') ? explode(':', $k)[1] : $k);
                $item['category_id'] = $itemSlug;
                if (empty($item['branch_id'])) {
                    $item['branch_id'] = str_contains($k, ':') ? explode(':', $k)[0] : $defaultBranchId;
                }
                if (!isset($item['service_data']) || !is_array($item['service_data'])) {
                    $item['service_data'] = isset($item['service_data']) && is_string($item['service_data'])
                        ? (json_decode($item['service_data'], true) ?: [])
                        : [];
                }
                // If this is a composite key like 'branch_1:workshop', ensure the category slug 'workshop' is also available
                if (str_contains($k, ':')) {
                    $parts = explode(':', $k, 2);
                    $categorySlug = $parts[1];
                    if (!isset($details[$categorySlug])) {
                        $details[$categorySlug] = $item;
                    }
                }
            }
        }
        unset($item);

        return $details;
    }

    /**
     * Unified capability & package extractor for all 17 service categories.
     * Extracts configured packages, vehicle types, brand lists, station highlights,
     * or intelligent fallback capabilities from category model records or business_details arrays.
     */
    public static function extractCapabilities(string $catSlug, $data): array
    {
        $cleanSlug = str_replace('-', '_', strtolower($catSlug));

        if (is_object($data)) {
            $data = method_exists($data, 'toArray') ? $data->toArray() : (array)$data;
        }
        if (!is_array($data)) {
            $data = [];
        }

        $serviceData = [];
        if (isset($data['service_data'])) {
            $rawSd = $data['service_data'];
            $serviceData = is_string($rawSd) ? (json_decode($rawSd, true) ?: []) : (is_array($rawSd) ? $rawSd : []);
        }

        $capabilityKeyMap = [
            'vehicle_detailing' => ['packages', 'detailing_packages', 'services_offered', 'vehicles_supported'],
            'towing'            => ['towing_types', 'services_offered', 'vehicle_types_towed'],
            'fuel'              => ['available_fuel_types', 'fuel_types'],
            'ev_charging'       => ['charging_types', 'connector_types'],
            'pollution_check'   => ['test_types', 'vehicle_types'],
            'tyre_repair'       => ['supported_tyre_brands', 'tyre_brands', 'services_offered', 'vehicles_supported'],
            'ambulance'         => ['ambulance_types', 'services_offered'],
            'doorstep_service'  => ['services_offered', 'vehicle_types', 'vehicles_supported'],
            'service_station'   => ['services_offered', 'vehicles_supported', 'brands_supported'],
            'rental'            => ['available_car_types', 'available_bike_types', 'popular_cars', 'brands_supported'],
            'taxi_service'      => ['vehicle_types', 'taxi_types', 'services_offered'],
            'vehicle_care'      => ['services_offered', 'vehicles_serviced', 'vehicles_supported'],
            'parking'           => ['parking_types', 'amenities'],
            'accessories'       => ['categories', 'product_types', 'brands_supported', 'vehicles_supported'],
            'market_place'      => ['listing_types', 'services_offered'],
            'vehicle_scrap'     => ['services_offered', 'accepted_vehicle_types'],
            'workshop'          => ['vehicles_supported', 'brands_supported', 'services_offered'],
        ];

        $keys = $capabilityKeyMap[$cleanSlug] ?? ['services_offered', 'vehicles_supported'];
        $caps = [];

        // 1. Direct key lookups from service_data and top-level fields
        foreach ($keys as $k) {
            $val = $serviceData[$k] ?? ($data[$k] ?? null);
            if (!empty($val)) {
                $arr = is_array($val) ? $val : (is_string($val) ? (json_decode($val, true) ?: [$val]) : [$val]);
                foreach ($arr as $item) {
                    if (is_scalar($item) && !is_bool($item)) {
                        $caps[] = (string)$item;
                    }
                }
            }
        }

        // 2. Category-specific intelligent feature detection from boolean/flag columns
        if ($cleanSlug === 'towing') {
            if (!empty($serviceData['live_support_24x7']) || !empty($data['has_24x7_live_support'])) {
                $caps[] = '24x7 Live Towing Support';
            }
            if (!empty($serviceData['fully_insured_transit_service']) || !empty($data['is_insured'])) {
                $caps[] = 'Fully Insured Transit';
            }
            if (!empty($serviceData['valid_commercial_towing_license']) || !empty($data['is_licensed'])) {
                $caps[] = 'Licensed Commercial Towing';
            }
            if (!empty($serviceData['no_hidden_charges_guarantee']) || !empty($data['no_hidden_charges'])) {
                $caps[] = 'No Hidden Charges Guarantee';
            }
        } elseif ($cleanSlug === 'vehicle_scrap') {
            if (!empty($serviceData['government_registered_facility']) || !empty($data['is_registered'])) {
                $caps[] = 'Government Registered Facility';
            }
            if (!empty($serviceData['license_verified'])) {
                $caps[] = 'Verified Scrapping License';
            }
            if (!empty($serviceData['expert_staff_technicians']) || !empty($data['has_expert_staff'])) {
                $caps[] = 'Expert Staff Technicians';
            }
            if (!empty($serviceData['live_support_24x7'])) {
                $caps[] = '24x7 Support & Pickup';
            }
        } elseif ($cleanSlug === 'ev_charging') {
            $slots = $serviceData['available_ev_slots'] ?? ($data['available_ev_slots'] ?? ($data['total_ev_slots'] ?? null));
            if ($slots && is_numeric($slots)) {
                $caps[] = "{$slots} EV Charging Slots";
            }
        }

        $caps = array_values(array_unique(array_filter(array_map('trim', $caps))));

        // 3. Fallback defaults if still empty (so offered_services is NEVER empty for a registered category!)
        if (empty($caps)) {
            $fallbacks = [
                'vehicle_detailing' => ['Full Body Wash & Polish', 'Interior Detailing'],
                'towing'            => ['24x7 Towing & Roadside Assistance'],
                'fuel'              => ['Fuel Supply & Delivery'],
                'ev_charging'       => ['Fast EV Charging Station'],
                'pollution_check'   => ['Pollution Testing & Emission Certificate'],
                'tyre_repair'       => ['Tyre Puncture Repair & Replacement'],
                'ambulance'         => ['24x7 Emergency Ambulance Service'],
                'doorstep_service'  => ['Doorstep Vehicle Inspection & Service'],
                'service_station'   => ['General Service & Water Wash'],
                'rental'            => ['Self-Drive & Chauffeur Rental'],
                'taxi_service'      => ['Point-to-Point & Outstation Taxi'],
                'vehicle_care'      => ['Periodic Maintenance & Service'],
                'parking'           => ['Secure Vehicle Parking'],
                'accessories'       => ['Car & Bike Accessories & Parts'],
                'market_place'      => ['Pre-Owned Vehicle Marketplace'],
                'vehicle_scrap'     => ['Vehicle Scrap & Eco Disposal'],
                'workshop'          => ['Mechanical & Electrical Repair'],
            ];
            $caps = $fallbacks[$cleanSlug] ?? [ucwords(str_replace('_', ' ', $cleanSlug)) . ' Service'];
        }

        return $caps;
    }

}
