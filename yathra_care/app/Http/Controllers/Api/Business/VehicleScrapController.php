<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class VehicleScrapController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'vehicle_scrap', \App\Models\ProviderVehicleScrapBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'government_registered_facility' => 'boolean', 'license_verified' => 'boolean', 'expert_staff_technicians' => 'boolean', 'live_support_24x7' => 'boolean', 'no_hidden_charges_guarantee' => 'boolean', 'scrap_pickup' => 'nullable|boolean', 'is_scrap_pickup' => 'nullable|boolean', 'vehicle_category' => 'nullable', 'vehicle_categories' => 'nullable|array', 'about' => 'nullable|string', 'payment_methods' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderVehicleScrapBusiness::class, 'vehicle_scrap');
    }
}
