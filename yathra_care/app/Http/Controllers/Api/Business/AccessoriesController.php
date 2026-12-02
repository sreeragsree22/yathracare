<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class AccessoriesController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'accessories', \App\Models\ProviderAccessoriesBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'brands_supported' => 'nullable|array', 'service_radius' => 'nullable|string', 'vehicles_supported' => 'nullable|array', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderAccessoriesBusiness::class, 'accessories');
    }
}
