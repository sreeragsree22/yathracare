<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\CustomBrandService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProviderCustomBrandController extends Controller
{
    public function __construct(protected CustomBrandService $customBrandService)
    {
    }

    /**
     * GET /api/provider/vehicle-brands/custom
     * List custom brands belonging to the authenticated provider/user.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $category = $request->query('vehicle_category');
        $includeRejected = $request->boolean('include_rejected', false);

        $customBrands = $this->customBrandService->getUserCustomBrands(
            $user,
            is_string($category) ? $category : null,
            $includeRejected
        );

        return response()->json([
            'success' => true,
            'message' => 'Custom brands retrieved successfully.',
            'data' => $customBrands,
        ]);
    }

    /**
     * POST /api/provider/vehicle-brands/custom
     * Create a provider custom brand associated with a vehicle_category,
     * with duplicate and spelling-variation detection against official catalog brands.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:80',
            'vehicle_category' => 'required|string|max:100',
            'force_create' => 'nullable|boolean',
        ]);

        $user = $request->user();
        $result = $this->customBrandService->createOrResolveCustomBrand(
            $user,
            $validated['name'],
            $validated['vehicle_category'],
            $request->boolean('force_create', false)
        );

        return response()->json($result['payload'], $result['status_code']);
    }

    /**
     * GET /api/provider/vehicle-brands/catalog
     * Category-wise catalog returning official catalog brands (source='catalog', is_custom=false)
     * merged with the authenticated provider's custom brands (source='custom', is_custom=true).
     */
    public function catalog(Request $request): JsonResponse
    {
        $user = $request->user();
        $category = $request->query('vehicle_category');

        $catalogData = $this->customBrandService->getMergedCatalogForUser(
            $user,
            is_string($category) ? $category : null
        );

        return response()->json([
            'success' => true,
            'message' => 'Provider brand catalog retrieved successfully.',
            'data' => $catalogData,
        ]);
    }
}
