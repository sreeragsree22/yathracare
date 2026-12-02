<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ProviderLocation;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BranchController extends Controller
{
    /**
     * Get all branches for the authenticated provider.
     */
    public function index(Request $request)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        // Ensure provider has at least one reliable primary branch
        $provider->ensurePrimaryBranch();

        $branches = $provider->locations()->orderBy('is_primary', 'desc')->orderBy('id', 'asc')->get();

        return response()->json([
            'success' => true,
            'message' => 'Branches retrieved successfully',
            'data' => $branches->map->toFlutterBranchArray()
        ]);
    }

    /**
     * Create a new branch for the authenticated provider.
     * Enforces primary branch rules: First branch created is automatically primary.
     */
    public function store(Request $request)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $validated = $request->validate([
            'id' => 'nullable|string',
            'name' => 'nullable|string|max:255',
            'address' => 'required|string|max:500',
            'landmark' => 'nullable|string|max:255',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'contact_number' => 'nullable|string|max:20',
            'whatsapp_number' => 'nullable|string|max:20',
            'working_days' => 'nullable|string|max:100',
            'working_hours' => 'nullable|string|max:100',
            'is_primary' => 'nullable|boolean',
            'enabled_service_category_ids' => 'nullable|array',
            'enabled_service_category_ids.*' => 'string',
        ]);

        return DB::transaction(function () use ($provider, $validated) {
            $existingCount = $provider->locations()->count();
            
            // First branch is always primary. If is_primary is requested true, make it primary.
            $isPrimary = $existingCount === 0 ? true : ($validated['is_primary'] ?? false);

            if ($isPrimary && $existingCount > 0) {
                // Remove primary from all other branches
                $provider->locations()->update(['is_primary' => false]);
            }

            $branchId = !empty($validated['id']) ? $validated['id'] : ('branch_' . (time()) . '_' . rand(100, 999));

            // If an explicit branch ID already exists for this provider, update it in place instead of creating a duplicate
            if (!empty($validated['id'])) {
                $existingBranch = $provider->locations()
                    ->where(function ($q) use ($validated) {
                        $q->where('branch_id', $validated['id'])->orWhere('id', $validated['id']);
                    })
                    ->first();
                if ($existingBranch) {
                    $existingCats = is_array($existingBranch->enabled_service_category_ids)
                        ? $existingBranch->enabled_service_category_ids
                        : [];
                    $incomingCats = $validated['enabled_service_category_ids'] ?? [];
                    $mergedCats = array_values(array_unique(array_filter(array_merge($existingCats, $incomingCats))));

                    $existingBranch->update([
                        'name' => !empty($validated['name']) ? $validated['name'] : $existingBranch->name,
                        'address' => $validated['address'] ?? $existingBranch->address,
                        'landmark' => $validated['landmark'] ?? $existingBranch->landmark,
                        'latitude' => $validated['latitude'] ?? $existingBranch->latitude,
                        'longitude' => $validated['longitude'] ?? $existingBranch->longitude,
                        'contact_number' => $validated['contact_number'] ?? $existingBranch->contact_number,
                        'whatsapp_number' => $validated['whatsapp_number'] ?? $existingBranch->whatsapp_number,
                        'working_days' => $validated['working_days'] ?? $existingBranch->working_days,
                        'working_hours' => $validated['working_hours'] ?? $existingBranch->working_hours,
                        'is_primary' => $validated['is_primary'] ?? $existingBranch->is_primary,
                        'enabled_service_category_ids' => $mergedCats,
                    ]);

                    return response()->json([
                        'success' => true,
                        'message' => 'Branch updated successfully',
                        'data' => $existingBranch->fresh()->toFlutterBranchArray()
                    ], 200);
                }
            }

            // Default enabled services if none provided
            $enabledCategories = $validated['enabled_service_category_ids'] ?? [];
            if (empty($enabledCategories) && !empty($provider->business_types)) {
                $enabledCategories = array_values(array_filter($provider->business_types, function ($t) {
                    return $t !== 'mechanic' && $t !== 'driver';
                }));
            }

            $branchName = !empty($validated['name'])
                ? $validated['name']
                : ($provider->business_name
                    ? ($existingCount === 0 ? $provider->business_name : ($provider->business_name . ' Branch ' . ($existingCount + 1)))
                    : ($existingCount === 0 ? 'Main Branch' : ('Branch ' . ($existingCount + 1)))
                );

            $branch = $provider->locations()->create([
                'branch_id' => $branchId,
                'name' => $branchName,
                'address' => $validated['address'],
                'landmark' => $validated['landmark'] ?? null,
                'latitude' => $validated['latitude'] ?? null,
                'longitude' => $validated['longitude'] ?? null,
                'contact_number' => $validated['contact_number'] ?? ($provider->contact_numbers[0] ?? null),
                'whatsapp_number' => $validated['whatsapp_number'] ?? ($provider->whatsapp_numbers[0] ?? null),
                'working_days' => $validated['working_days'] ?? ($provider->working_days ?: 'Mon-Sun'),
                'working_hours' => $validated['working_hours'] ?? ($provider->working_hours ?: '09:00 AM - 09:00 PM'),
                'is_primary' => $isPrimary,
                'enabled_service_category_ids' => $enabledCategories,
                'is_document_verified' => false,
                'status' => 'ACTIVE',
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Branch created successfully',
                'data' => $branch->toFlutterBranchArray()
            ], 201);
        });
    }

    /**
     * Retrieve a specific branch.
     */
    public function show(Request $request, $id)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branch = $provider->locations()
            ->where(function ($q) use ($id) {
                $q->where('id', $id)->orWhere('branch_id', $id);
            })
            ->first();

        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found or unauthorized'], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Branch retrieved successfully',
            'data' => $branch->toFlutterBranchArray()
        ]);
    }

    /**
     * Update branch details.
     */
    public function update(Request $request, $id)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branch = $provider->locations()
            ->where(function ($q) use ($id) {
                $q->where('id', $id)->orWhere('branch_id', $id);
            })
            ->first();

        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found or unauthorized'], 404);
        }

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'address' => 'sometimes|required|string|max:500',
            'landmark' => 'nullable|string|max:255',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'contact_number' => 'nullable|string|max:20',
            'whatsapp_number' => 'nullable|string|max:20',
            'working_days' => 'nullable|string|max:100',
            'working_hours' => 'nullable|string|max:100',
            'is_primary' => 'nullable|boolean',
            'enabled_service_category_ids' => 'nullable|array',
            'enabled_service_category_ids.*' => 'string',
            'is_document_verified' => 'nullable|boolean',
            'status' => 'nullable|string|in:ACTIVE,INACTIVE',
        ]);

        return DB::transaction(function () use ($provider, $branch, $validated) {
            if (isset($validated['is_primary']) && $validated['is_primary']) {
                $provider->locations()->where('id', '!=', $branch->id)->update(['is_primary' => false]);
            }

            $branch->update($validated);

            return response()->json([
                'success' => true,
                'message' => 'Branch updated successfully',
                'data' => $branch->fresh()->toFlutterBranchArray()
            ]);
        });
    }

    /**
     * Set a specific branch as primary.
     */
    public function setPrimary(Request $request, $id)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branch = $provider->locations()
            ->where(function ($q) use ($id) {
                $q->where('id', $id)->orWhere('branch_id', $id);
            })
            ->first();

        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found or unauthorized'], 404);
        }

        DB::transaction(function () use ($provider, $branch) {
            $provider->locations()->update(['is_primary' => false]);
            $branch->update(['is_primary' => true]);
        });

        return response()->json([
            'success' => true,
            'message' => 'Primary branch updated successfully',
            'data' => $branch->fresh()->toFlutterBranchArray()
        ]);
    }

    /**
     * Delete or deactivate a branch.
     * Prevents leaving provider without any branches or without a primary branch.
     */
    public function destroy(Request $request, $id)
    {
        $provider = $request->user()->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branch = $provider->locations()
            ->where(function ($q) use ($id) {
                $q->where('id', $id)->orWhere('branch_id', $id);
            })
            ->first();

        if (!$branch) {
            return response()->json(['success' => false, 'message' => 'Branch not found or unauthorized'], 404);
        }

        $totalBranches = $provider->locations()->count();
        if ($totalBranches <= 1) {
            return response()->json([
                'success' => false,
                'message' => 'Cannot delete the only branch. Providers must have at least one branch.'
            ], 422);
        }

        DB::transaction(function () use ($provider, $branch) {
            $wasPrimary = (bool) $branch->is_primary;
            $branch->delete();

            if ($wasPrimary) {
                $newPrimary = $provider->locations()->orderBy('id', 'asc')->first();
                if ($newPrimary) {
                    $newPrimary->update(['is_primary' => true]);
                }
            }
        });

        return response()->json([
            'success' => true,
            'message' => 'Branch deleted successfully',
            'data' => [
                'remaining_branches' => $provider->locations()->orderBy('is_primary', 'desc')->get()->map->toFlutterBranchArray()
            ]
        ]);
    }
}
