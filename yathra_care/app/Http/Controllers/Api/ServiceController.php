<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Service;
use Illuminate\Http\Request;

class ServiceController extends Controller
{
    public function getCategories()
    {
        $categories = Category::where('status', 1)->get();
        return response()->json([
            'success' => true,
            'message' => 'Categories fetched successfully',
            'data' => $categories
        ]);
    }

    public function getServicesByCategory(Request $request, $categoryId)
    {
        $user = $request->user();
        $provider = $user ? $user->provider : null;
        $branchId = $request->query('branch_id');

        $addedServiceIds = [];
        if ($provider) {
            $hasBranchCol = \Illuminate\Support\Facades\Schema::hasColumn('provider_services', 'branch_id');
            $query = $provider->providerServices();
            if ($branchId && $hasBranchCol) {
                $targetBranch = $provider->locations()->where(function ($q) use ($branchId) {
                    $q->where('branch_id', $branchId)->orWhere('id', $branchId);
                })->first();

                $canonicalBranchId = $targetBranch ? ($targetBranch->branch_id ?: ('branch_' . $targetBranch->id)) : $branchId;

                $query->where(function ($q) use ($canonicalBranchId, $targetBranch) {
                    $q->where('branch_id', $canonicalBranchId);
                    if ($targetBranch && $targetBranch->is_primary) {
                        $q->orWhereNull('branch_id');
                    }
                });

                if ($targetBranch && is_array($targetBranch->enabled_service_category_ids)) {
                    $enabledCats = array_map(fn($c) => str_replace('-', '_', strtolower($c)), $targetBranch->enabled_service_category_ids);
                    $query->whereIn('category_id', $enabledCats);
                }
            }
            $addedServiceIds = $query->pluck('service_id')->filter()->map(fn($id) => (int)$id)->toArray();
        }

        $services = Service::where('category_id', $categoryId)
            ->where('status', 1)
            ->get()
            ->map(function ($service) use ($addedServiceIds) {
                $isAdded = in_array($service->id, $addedServiceIds, true);
                $arr = $service->toArray();
                $arr['is_added'] = $isAdded;
                $arr['status_text'] = $isAdded ? 'Already Added' : 'Add Service';
                return $arr;
            });
            
        return response()->json([
            'success' => true,
            'message' => 'Services fetched successfully',
            'data' => $services,
            'added_service_ids' => $addedServiceIds,
        ]);
    }
}
