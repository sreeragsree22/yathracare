<?php
namespace App\Http\Controllers\Api\Business;

use Illuminate\Http\Request;

class RentalController extends BaseBusinessController
{
    public function submitBusinessDetails(Request $request)
    {
        return $this->handleBusinessDetails($request, 'rental', \App\Models\ProviderRentalService::class, [
            'business_name' => 'required|string',
            'locations' => 'required|array',
            'brands_supported' => 'nullable|array',
            'car_rental' => 'nullable|array',
            'bike_rental' => 'nullable|array',
            'car_rental.available_car_types' => 'nullable|array',
            'car_rental.popular_rental_cars' => 'nullable|array',
            'car_rental.why_choose_us' => 'nullable|array',
            'car_rental.doorstep_car_delivery_available' => 'nullable|boolean',
            'bike_rental.available_bike_types' => 'nullable|array',
            'bike_rental.popular_rental_bikes' => 'nullable|array',
            'bike_rental.why_choose_us' => 'nullable|array',
            'bike_rental.doorstep_bike_delivery_available' => 'nullable|boolean',
            'car_rental_config' => 'nullable|array',
            'bike_rental_config' => 'nullable|array',
            'available_car_types' => 'nullable|array',
            'popular_cars' => 'nullable|array',
            'popular_rental_cars' => 'nullable|array',
            'available_bike_types' => 'nullable|array',
            'popular_bikes' => 'nullable|array',
            'popular_rental_bikes' => 'nullable|array',
            'why_choose_us' => 'nullable|array',
            'car_why_choose_us' => 'nullable|array',
            'bike_why_choose_us' => 'nullable|array',
            'doorstep_car_delivery_available' => 'nullable|boolean',
            'doorstep_bike_delivery_available' => 'nullable|boolean',
            'car_doorstep_delivery' => 'nullable|boolean',
            'bike_doorstep_delivery' => 'nullable|boolean',
            'doorstep_delivery' => 'nullable|boolean',
            'about' => 'nullable|string',
            'languages_known' => 'nullable|array'
        ]);
    }

    public function getBusinessDetails(Request $request)
    {
        return $this->getBusinessDetailsData($request, \App\Models\ProviderRentalService::class, 'rental');
    }
}
