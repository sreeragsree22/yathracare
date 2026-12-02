<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class VehicleCareController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'vehicle_care', \App\Models\ProviderVehicleCareBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'vehicles_serviced' => 'nullable|array', 'brands_supported' => 'nullable|array', 'live_cctv_support' => 'nullable|boolean', 'is_live_cctv_support' => 'nullable|boolean', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer', 'languages_known' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderVehicleCareBusiness::class, 'vehicle_care');
    }
}
