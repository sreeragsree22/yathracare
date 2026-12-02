<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class FuelController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'fuel', \App\Models\ProviderFuelBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'fuel_types' => 'nullable|array', 'station_amenities' => 'nullable|array', 'station_highlights' => 'nullable|array', 'pre_order_fuel_available' => 'boolean', 'payment_methods' => 'nullable|array', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderFuelBusiness::class, 'fuel');
    }
}
