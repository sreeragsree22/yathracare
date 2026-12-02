<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class VehicleDetailingController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'vehicle_detailing', \App\Models\ProviderVehicleDetailingBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'languages_known' => 'nullable|array', 'service_radius' => 'nullable|string', 'vehicles_supported' => 'nullable|array', 'brands_supported' => 'nullable|array', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderVehicleDetailingBusiness::class, 'vehicle_detailing');
    }
}
