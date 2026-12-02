<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class TyreRepairController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'tyre_repair', \App\Models\ProviderTyreRepairBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'supported_tyre_brands' => 'nullable|array', 'service_radius' => 'nullable|string', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer', 'jobs_completed' => 'nullable|integer', 'languages_known' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderTyreRepairBusiness::class, 'tyre_repair');
    }
}
