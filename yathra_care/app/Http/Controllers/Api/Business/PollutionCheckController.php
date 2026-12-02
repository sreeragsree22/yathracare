<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class PollutionCheckController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'pollution_check', \App\Models\ProviderPollutionCheckBusiness::class, [
            'business_name' => 'required|string', 'locations' => 'required|array', 'languages_known' => 'nullable|array', 'about' => 'nullable|string', 'years_of_experience' => 'nullable|integer'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderPollutionCheckBusiness::class, 'pollution_check');
    }
}
