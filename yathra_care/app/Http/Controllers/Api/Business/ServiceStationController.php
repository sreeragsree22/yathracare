<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class ServiceStationController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'service_station', \App\Models\ProviderServiceStation::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'vehicles_supported' => 'nullable|array', 'brands_supported' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderServiceStation::class, 'service_station');
    }
}
