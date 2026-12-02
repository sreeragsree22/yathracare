<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class WorkshopController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'workshop', \App\Models\ProviderWorkshop::class, [
            'business_name' => 'required|string', 'owner_name' => 'required|string', 'locations' => 'required|array', 'service_radius' => 'nullable|string', 'vehicles_supported' => 'nullable|array', 'brands_supported' => 'nullable|array', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer', 'customers_served' => 'nullable|integer', 'payment_methods' => 'nullable|array', 'working_days' => 'nullable|string', 'working_hours' => 'nullable|array', 'contact_number' => 'nullable|string', 'whatsapp_number' => 'nullable|string', 'email' => 'nullable|email'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderWorkshop::class, 'workshop');
    }
}
