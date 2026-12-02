<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;

class AllServicesIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
        $this->provider = Provider::create([
            'user_id' => $this->user->id,
            'business_name' => 'Test Business',
            'owner_name' => 'Test Owner',
            'status' => 'DRAFT'
        ]);
    }

    public function test_workshop_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'ABC Motors',
  'service_radius' => '10km',
  'vehicles_supported' => 
  array (
    0 => 'Bike',
    1 => 'Car',
  ),
  'brands_supported' => 
  array (
    0 => 'Maruti',
  ),
  'about' => 'Good',
  'years_of_experience' => 5,
  'customers_served' => 250,
  'payment_methods' => 
  array (
    0 => 'Cash',
    1 => 'UPI',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/workshop/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_workshops')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals('10km', $serviceData['service_radius']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/workshop/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.service_radius', '10km');
        $getResponse->assertJsonPath('data.service_radius', '10km');
        $this->assertEquals(['Bike', 'Car'], $serviceData['vehicles_supported']);
    }

    public function test_fuel_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'ABC Fuel',
  'fuel_types' => 
  array (
    0 => 'Petrol',
  ),
  'station_amenities' => 
  array (
    0 => 'Restroom',
  ),
  'station_highlights' => 
  array (
    0 => '24x7',
  ),
  'pre_order_fuel_available' => true,
);
        $response = $this->actingAs($this->user)->postJson('/api/fuel/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_fuel_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Petrol'], $serviceData['fuel_types']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/fuel/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.fuel_types', ['Petrol']);
        $getResponse->assertJsonPath('data.fuel_types', ['Petrol']);
    }

    public function test_taxi_service_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Taxi',
  'vehicle_types' => 
  array (
    0 => 'Sedan',
  ),
  'taxi_fleet_cars' => 
  array (
    0 => 
    array (
      'model' => 'Swift',
    ),
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/taxi-service/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_taxi_services')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Sedan'], $serviceData['vehicle_types']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/taxi-service/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.vehicle_types', ['Sedan']);
        $getResponse->assertJsonPath('data.vehicle_types', ['Sedan']);
    }

    public function test_doorstep_service_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Doorstep',
  'vehicles_supported' => 
  array (
    0 => 'Bike',
  ),
  'years_of_experience' => 3,
);
        $response = $this->actingAs($this->user)->postJson('/api/doorstep-service/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_doorstep_services')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Bike'], $serviceData['vehicles_supported']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/doorstep-service/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.vehicles_supported', ['Bike']);
        $getResponse->assertJsonPath('data.vehicles_supported', ['Bike']);
    }

    public function test_towing_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Tow',
  'valid_commercial_towing_license' => true,
  'fully_insured_transit_service' => true,
  'live_support_24x7' => true,
  'no_hidden_charges_guarantee' => true,
);
        $response = $this->actingAs($this->user)->postJson('/api/towing/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_towing_services')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertTrue($serviceData['live_support_24x7']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/towing/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.live_support_24x7', true);
        $getResponse->assertJsonPath('data.live_support_24x7', true);
    }

    public function test_service_station_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Station',
  'vehicles_supported' => 
  array (
    0 => 'Bike',
  ),
  'brands_supported' => 
  array (
    0 => 'Maruti',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/service-station/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_service_stations')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Bike'], $serviceData['vehicles_supported']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/service-station/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.vehicles_supported', ['Bike']);
        $getResponse->assertJsonPath('data.vehicles_supported', ['Bike']);
    }

    public function test_ev_charging_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'EV',
  'available_ev_slots' => 5,
);
        $response = $this->actingAs($this->user)->postJson('/api/ev-charging/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_ev_charging_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(5, $serviceData['available_ev_slots']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/ev-charging/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.available_ev_slots', 5);
        $getResponse->assertJsonPath('data.available_ev_slots', 5);
    }

    public function test_vehicle_detailing_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Detailing',
  'languages_known' => 
  array (
    0 => 'English',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/vehicle-detailing/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_vehicle_detailing_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['English'], $serviceData['languages_known']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/vehicle-detailing/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.languages_known', ['English']);
        $getResponse->assertJsonPath('data.languages_known', ['English']);
    }

    public function test_pollution_check_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Pollution',
  'languages_known' => 
  array (
    0 => 'English',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/pollution-check/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_pollution_check_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['English'], $serviceData['languages_known']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/pollution-check/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.languages_known', ['English']);
        $getResponse->assertJsonPath('data.languages_known', ['English']);
    }

    public function test_market_place_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Market',
  'popular_vehicles' => 
  array (
    0 => 
    array (
      'name' => 'Swift',
    ),
  ),
  'available_vehicle_types' => 
  array (
    0 => 'Car',
  ),
  'why_choose_us' => 
  array (
    0 => 'Good',
  ),
  'vehicle_home_delivery_available' => true,
);
        $response = $this->actingAs($this->user)->postJson('/api/market-place/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_market_places')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertTrue($serviceData['vehicle_home_delivery_available']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/market-place/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.vehicle_home_delivery_available', true);
        $getResponse->assertJsonPath('data.vehicle_home_delivery_available', true);
    }

    public function test_vehicle_scrap_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Scrap',
  'government_registered_facility' => true,
  'license_verified' => true,
  'expert_staff_technicians' => true,
);
        $response = $this->actingAs($this->user)->postJson('/api/vehicle-scrap/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_vehicle_scrap_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertTrue($serviceData['license_verified']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/vehicle-scrap/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.license_verified', true);
        $getResponse->assertJsonPath('data.license_verified', true);
    }

    public function test_ambulance_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Ambulance',
  'ambulance_types' => 
  array (
    0 => 'ICU',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/ambulance/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_ambulance_services')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['ICU'], $serviceData['ambulance_types']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/ambulance/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.ambulance_types', ['ICU']);
        $getResponse->assertJsonPath('data.ambulance_types', ['ICU']);
    }

    public function test_rental_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Rental',
  'brands_supported' => 
  array (
    0 => 'Maruti',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/rental/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_rental_services')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Maruti'], $serviceData['brands_supported']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/rental/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.brands_supported', ['Maruti']);
        $getResponse->assertJsonPath('data.brands_supported', ['Maruti']);
    }

    public function test_tyre_repair_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Tyre',
  'supported_tyre_brands' => 
  array (
    0 => 'MRF',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/tyre-repair/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_tyre_repair_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['MRF'], $serviceData['supported_tyre_brands']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/tyre-repair/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.supported_tyre_brands', ['MRF']);
        $getResponse->assertJsonPath('data.supported_tyre_brands', ['MRF']);
    }

    public function test_vehicle_care_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Care',
  'vehicles_serviced' => 
  array (
    0 => 'Car',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/vehicle-care/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_vehicle_care_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Car'], $serviceData['vehicles_serviced']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/vehicle-care/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.vehicles_serviced', ['Car']);
        $getResponse->assertJsonPath('data.vehicles_serviced', ['Car']);
    }

    public function test_parking_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Parking',
  'total_parking_slots' => 50,
);
        $response = $this->actingAs($this->user)->postJson('/api/parking/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_parking_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(50, $serviceData['total_parking_slots']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/parking/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.total_parking_slots', 50);
        $getResponse->assertJsonPath('data.total_parking_slots', 50);
    }

    public function test_accessories_endpoint_persists_all_fields()
    {
        $payload = array (
  'owner_name' => 'John',
  'contact_number' => '1234567890',
  'email' => 'test@test.com',
  'locations' => 
  array (
    0 => 
    array (
      'address' => '123',
    ),
  ),
  'working_days' => 'Mon',
  'working_hours' => 
  array (
    0 => '09:00',
    1 => '18:00',
  ),
  'business_name' => 'Acc',
  'brands_supported' => 
  array (
    0 => 'Maruti',
  ),
);
        $response = $this->actingAs($this->user)->postJson('/api/accessories/business-details', $payload);
        if ($response->status() !== 200) { dump($response->json()); } $response->assertStatus(200);
        $record = \Illuminate\Support\Facades\DB::table('provider_accessories_businesses')->where('provider_id', $this->provider->id)->first();
        $serviceData = json_decode($record->service_data, true);
        $this->assertEquals(['Maruti'], $serviceData['brands_supported']);
        $response->assertJsonPath('data.business_name', $payload['business_name']);
        $getResponse = $this->actingAs($this->user)->getJson('/api/accessories/business-details');
        $getResponse->assertStatus(200);
        $getResponse->assertJsonPath('data.business_name', $payload['business_name']);
        $response->assertJsonPath('data.brands_supported', ['Maruti']);
        $getResponse->assertJsonPath('data.brands_supported', ['Maruti']);
    }
}
