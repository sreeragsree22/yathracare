<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class MarketPlaceController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'market_place', \App\Models\ProviderMarketPlace::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'popular_vehicles' => 'nullable|array', 'available_vehicle_types' => 'nullable|array', 'why_choose_us' => 'nullable|array', 'vehicle_home_delivery_available' => 'boolean', 'brands_supported' => 'nullable|array', 'about' => 'nullable|string', 'languages_known' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderMarketPlace::class, 'market_place');
    }
}
