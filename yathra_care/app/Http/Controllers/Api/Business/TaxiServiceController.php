<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class TaxiServiceController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'taxi_service', \App\Models\ProviderTaxiService::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'vehicle_types' => 'nullable|array', 'taxi_fleet_cars' => 'nullable|array', 'taxi_vehicles' => 'nullable|array', 'fleet_cars' => 'nullable|array', 'payment_methods' => 'nullable|array', 'about' => 'nullable|string', 'brands_supported' => 'nullable|array', 'car_fleet_data' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderTaxiService::class, 'taxi_service');
    }
}
