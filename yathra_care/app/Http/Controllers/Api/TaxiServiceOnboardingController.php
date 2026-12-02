<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderTaxiService;
use Illuminate\Support\Facades\Schema;

class TaxiServiceOnboardingController extends Controller
{
    /**
     * Resolve the target branch for the authenticated provider.
     */
        protected function resolveTargetBranch(Provider $provider, ?string $branchInput = null): ?ProviderLocation
    {
        if ($branchInput !== null && $branchInput !== '') {
            $matched = $provider->locations()
                ->where(function ($q) use ($branchInput) {
                    $q->where('branch_id', $branchInput)->orWhere('id', $branchInput);
                })
                ->first();

            if ($matched) {
                return $matched;
            }

            if (in_array(strtolower(trim($branchInput)), ['branch_1', 'branch_0', 'main_branch', 'default'])) {
                return $provider->ensurePrimaryBranch();
            }

            return null;
        }

        return $provider->ensurePrimaryBranch();
    }

    public function submitDetails(Request $request)
    {
        $request->validate([
            'branch_id' => 'nullable|string',
            'business_name' => 'nullable|string',
            'owner_name' => 'nullable|string',
            'email' => 'nullable|email',
            'contact_number' => 'nullable|string',
            'whatsapp_number' => 'nullable|string',
            'contact_numbers' => 'nullable',
            'whatsapp_numbers' => 'nullable',
        ]);

        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();

        // Resolve branch
        $branchInput = $request->input('branch_id')
            ?? $request->input('id')
            ?? ($request->input('locations.0.id') ?? null);

        $branch = $this->resolveTargetBranch($provider, $branchInput);

        if (!$branch) {
            // If the client explicitly requested a branch identifier that does not belong to the provider, reject it
            if ($branchInput !== null && $branchInput !== '') {
                return response()->json([
                    'success' => false,
                    'message' => 'Specified branch not found or unauthorized for this provider.'
                ], 422);
            }

            // Otherwise, auto-provision default primary branch for new provider onboarding if no branches exist
            $branch = $provider->locations()->create([
                'branch_id' => 'branch_1',
                'name' => $provider->business_name ?: 'Main Branch',
                'address' => $request->input('address', 'Main Location'),
                'is_primary' => true,
                'enabled_service_category_ids' => ['taxi_service'],
                'status' => 'ACTIVE',
            ]);
        }

        $canonicalBranchId = $branch->branch_id ?: ('branch_' . $branch->id);

        // Ensure branch enabled_service_category_ids includes taxi_service
        $currentEnabled = $branch->enabled_service_category_ids ?? [];
        if (!in_array('taxi_service', $currentEnabled)) {
            $currentEnabled[] = 'taxi_service';
            $branch->update(['enabled_service_category_ids' => array_values(array_unique($currentEnabled))]);
        }

        $columns = Schema::getColumnListing((new ProviderTaxiService)->getTable());
        $data = $request->only($columns);

        // Normalize contact_numbers
        $contacts = null;
        if ($request->has('contact_numbers')) {
            $rawContacts = $request->input('contact_numbers');
            $contacts = is_array($rawContacts) ? $rawContacts : (json_decode($rawContacts, true) ?: [$rawContacts]);
        } elseif ($request->filled('contact_number')) {
            $contacts = [$request->input('contact_number')];
        }
        if ($contacts !== null) {
            $data['contact_numbers'] = $contacts;
            if (empty($branch->contact_number) || $request->filled('contact_number')) {
                $branch->update(['contact_number' => $contacts[0] ?? $branch->contact_number]);
            }
        }

        // Normalize whatsapp_numbers
        $whatsapps = null;
        if ($request->has('whatsapp_numbers')) {
            $rawWhatsapps = $request->input('whatsapp_numbers');
            $whatsapps = is_array($rawWhatsapps) ? $rawWhatsapps : (json_decode($rawWhatsapps, true) ?: [$rawWhatsapps]);
        } elseif ($request->filled('whatsapp_number')) {
            $whatsapps = [$request->input('whatsapp_number')];
        }
        if ($whatsapps !== null) {
            $data['whatsapp_numbers'] = $whatsapps;
            if (empty($branch->whatsapp_number) || $request->filled('whatsapp_number')) {
                $branch->update(['whatsapp_number' => $whatsapps[0] ?? $branch->whatsapp_number]);
            }
        }

        // Sync common fields to provider if present and provider is empty
        if (isset($data['business_name'])) {
            $provider->update([
                'business_name' => $data['business_name'] ?? $provider->business_name,
                'owner_name' => $data['owner_name'] ?? $provider->owner_name,
                'email' => $data['email'] ?? $provider->email,
            ]);
        }

        // Ensure branch_id is set
        $data['branch_id'] = $canonicalBranchId;

        // Support taxi_fleet_cars / car_fleet_data / fleet_cars mapping to taxi_vehicles
        $fleet = $request->input('taxi_vehicles')
            ?? $request->input('taxi_fleet_cars')
            ?? $request->input('car_fleet_data')
            ?? $request->input('fleet_cars');
        if ($fleet !== null) {
            $data['taxi_vehicles'] = is_array($fleet) ? $fleet : (json_decode($fleet, true) ?: $fleet);
        }

        // Support working_hours syncing to branch
        $workingHoursPassed = null;
        if ($request->filled('working_from') && $request->filled('working_to')) {
            $workingHoursPassed = trim($request->input('working_from')) . ' - ' . trim($request->input('working_to'));
        } elseif ($request->filled('from') && $request->filled('to')) {
            $workingHoursPassed = trim($request->input('from')) . ' - ' . trim($request->input('to'));
        } elseif ($request->has('working_hours')) {
            $whInput = $request->input('working_hours');
            if (is_array($whInput)) {
                if (isset($whInput['open']) && isset($whInput['close'])) {
                    $workingHoursPassed = trim($whInput['open']) . ' - ' . trim($whInput['close']);
                } elseif (isset($whInput['from']) && isset($whInput['to'])) {
                    $workingHoursPassed = trim($whInput['from']) . ' - ' . trim($whInput['to']);
                } elseif (count($whInput) >= 2) {
                    $workingHoursPassed = trim($whInput[0]) . ' - ' . trim($whInput[1]);
                }
            } elseif (is_string($whInput) && trim($whInput) !== '') {
                $workingHoursPassed = trim($whInput);
            }
        }

        if ($workingHoursPassed !== null) {
            $data['working_hours'] = $workingHoursPassed;
            $branch->update(['working_hours' => $workingHoursPassed]);
        }

        // Any non-column attributes passed can be packed into service_data
        $extraData = $request->except(array_merge($columns, ['_token', 'token']));
        if (!empty($extraData)) {
            $existingServiceData = [];
            $existingRecord = ProviderTaxiService::where('provider_id', $provider->id)
                ->where('branch_id', $canonicalBranchId)
                ->first();
            if ($existingRecord && $existingRecord->service_data) {
                $existingServiceData = json_decode($existingRecord->service_data, true) ?: [];
            }
            $data['service_data'] = json_encode(array_merge($existingServiceData, $extraData));
        }

        $record = ProviderTaxiService::updateOrCreate(
            [
                'provider_id' => $provider->id,
                'branch_id' => $canonicalBranchId,
            ],
            $data
        );

        $freshRecord = $record->fresh();
        $serviceData = $freshRecord->service_data ? (json_decode($freshRecord->service_data, true) ?: []) : [];

        $contactNums = is_string($freshRecord->contact_numbers) && json_decode($freshRecord->contact_numbers, true) ? json_decode($freshRecord->contact_numbers, true) : (is_array($freshRecord->contact_numbers) ? $freshRecord->contact_numbers : ($freshRecord->contact_numbers ? [$freshRecord->contact_numbers] : []));
        $whatsappNums = is_string($freshRecord->whatsapp_numbers) && json_decode($freshRecord->whatsapp_numbers, true) ? json_decode($freshRecord->whatsapp_numbers, true) : (is_array($freshRecord->whatsapp_numbers) ? $freshRecord->whatsapp_numbers : ($freshRecord->whatsapp_numbers ? [$freshRecord->whatsapp_numbers] : []));

        $resFleet = $freshRecord->taxi_vehicles ?? ($serviceData['taxi_vehicles'] ?? ($serviceData['taxi_fleet_cars'] ?? null));
        $resFleet = is_string($resFleet) ? (json_decode($resFleet, true) ?: $resFleet) : $resFleet;

        $resCustomers = $request->input('customers_served') ?? ($request->input('customer_served') ?? ($serviceData['customers_served'] ?? ($serviceData['customer_served'] ?? null)));

        $responseData = array_merge(
            $serviceData,
            $freshRecord->toArray(),
            [
                'contact_numbers' => $contactNums,
                'whatsapp_numbers' => $whatsappNums,
                'contact_number' => $contactNums[0] ?? '',
                'whatsapp_number' => $whatsappNums[0] ?? '',
                'branch' => $branch->fresh()->toFlutterBranchArray(),
                'branch_id' => $canonicalBranchId,
            ]
        );

        if ($resFleet !== null) {
            $responseData['taxi_vehicles'] = $resFleet;
            $responseData['taxi_fleet_cars'] = $resFleet;
            $responseData['car_fleet_data'] = $resFleet;
            $responseData['fleet_cars'] = $resFleet;
        }

        if ($resCustomers !== null) {
            $responseData['customers_served'] = (int) $resCustomers;
            $responseData['customer_served'] = (int) $resCustomers;
        }

        return response()->json([
            'success' => true,
            'message' => 'Taxi Service details saved successfully for branch',
            'data' => $responseData
        ]);
    }

    public function show(Request $request)
    {
        $provider = Provider::where('user_id', $request->user()->id)->firstOrFail();
        $branchInput = $request->query('branch_id') ?? $request->query('id');

        $branch = $this->resolveTargetBranch($provider, $branchInput);

        if (!$branch) {
            return response()->json([
                'success' => false,
                'message' => 'No branch found for provider.',
                'data' => null
            ], 404);
        }

        $canonicalBranchId = $branch->branch_id ?: ('branch_' . $branch->id);

        $record = ProviderTaxiService::where('provider_id', $provider->id)
            ->where(function ($q) use ($canonicalBranchId, $branch) {
                $q->where('branch_id', $canonicalBranchId)
                  ->orWhere('branch_id', (string) $branch->id)
                  ->orWhere('branch_id', $branch->branch_id);
            })
            ->first();

        // Fallback for legacy record
        if (!$record) {
            $record = ProviderTaxiService::where('provider_id', $provider->id)
                ->whereNull('branch_id')
                ->first();
        }

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Taxi Service details not found for this branch',
                'data' => null
            ], 404);
        }

        $serviceData = $record->service_data ? (json_decode($record->service_data, true) ?: []) : [];
        $contactNums = is_string($record->contact_numbers) && json_decode($record->contact_numbers, true) ? json_decode($record->contact_numbers, true) : (is_array($record->contact_numbers) ? $record->contact_numbers : ($record->contact_numbers ? [$record->contact_numbers] : []));
        $whatsappNums = is_string($record->whatsapp_numbers) && json_decode($record->whatsapp_numbers, true) ? json_decode($record->whatsapp_numbers, true) : (is_array($record->whatsapp_numbers) ? $record->whatsapp_numbers : ($record->whatsapp_numbers ? [$record->whatsapp_numbers] : []));

        $resFleet = $record->taxi_vehicles ?? ($serviceData['taxi_vehicles'] ?? ($serviceData['taxi_fleet_cars'] ?? null));
        $resFleet = is_string($resFleet) ? (json_decode($resFleet, true) ?: $resFleet) : $resFleet;

        $resCustomers = $serviceData['customers_served'] ?? ($serviceData['customer_served'] ?? null);

        $responseData = array_merge(
            $serviceData,
            $record->toArray(),
            [
                'contact_numbers' => $contactNums,
                'whatsapp_numbers' => $whatsappNums,
                'contact_number' => $contactNums[0] ?? '',
                'whatsapp_number' => $whatsappNums[0] ?? '',
                'branch' => $branch->toFlutterBranchArray(),
                'branch_id' => $canonicalBranchId,
            ]
        );

        if ($resFleet !== null) {
            $responseData['taxi_vehicles'] = $resFleet;
            $responseData['taxi_fleet_cars'] = $resFleet;
            $responseData['car_fleet_data'] = $resFleet;
            $responseData['fleet_cars'] = $resFleet;
        }

        if ($resCustomers !== null) {
            $responseData['customers_served'] = (int) $resCustomers;
            $responseData['customer_served'] = (int) $resCustomers;
        }

        return response()->json([
            'success' => true,
            'message' => 'Taxi Service details retrieved successfully',
            'data' => $responseData
        ]);
    }
}
