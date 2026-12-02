<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class AmbulanceController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'ambulance', \App\Models\ProviderAmbulanceService::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'ambulance_types' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderAmbulanceService::class, 'ambulance');
    }
}
