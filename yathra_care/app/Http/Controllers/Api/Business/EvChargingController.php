<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class EvChargingController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'ev_charging', \App\Models\ProviderEvChargingBusiness::class, [
            'business_name' => 'required|string',
            'locations' => 'required|array',
            'available_ev_slots' => 'nullable|integer',
            'total_ev_slots' => 'nullable|integer',
            'available_slots' => 'nullable|integer',
            'total_slots' => 'nullable|integer',
            'amenities' => 'nullable|array',
            'station_highlights' => 'nullable|array',
            'custom_amenities' => 'nullable|array',
            'custom_station_highlights' => 'nullable|array',
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderEvChargingBusiness::class, 'ev_charging');
    }
}
