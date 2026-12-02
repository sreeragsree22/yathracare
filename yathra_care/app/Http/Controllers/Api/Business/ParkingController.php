<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class ParkingController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'parking', \App\Models\ProviderParkingBusiness::class, [
            'business_name' => 'required|string',
            'locations' => 'required|array',
            'total_parking_slots' => 'nullable|integer',
            'total_slots' => 'nullable|integer',
            'available_parking_slots' => 'nullable|integer',
            'available_slots' => 'nullable|integer',
            'vehicles_supported' => 'nullable|array',
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderParkingBusiness::class, 'parking');
    }
}
