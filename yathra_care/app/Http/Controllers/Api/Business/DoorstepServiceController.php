<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class DoorstepServiceController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'doorstep_service', \App\Models\ProviderDoorstepService::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'vehicles_supported' => 'nullable|array', 'years_of_experience' => 'required|integer'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderDoorstepService::class, 'doorstep_service');
    }
}
