<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class TowingController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'towing', \App\Models\ProviderTowingService::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'valid_commercial_towing_license' => 'boolean', 'fully_insured_transit_service' => 'boolean', 'live_support_24x7' => 'boolean', 'no_hidden_charges_guarantee' => 'boolean', 'payment_methods' => 'nullable|array', 'vehicles_supported' => 'nullable|array', 'service_area' => 'nullable|string'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderTowingService::class, 'towing');
    }
}
