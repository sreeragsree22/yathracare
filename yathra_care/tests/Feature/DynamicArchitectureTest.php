<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;

class DynamicArchitectureTest extends TestCase
{

    public function test_workshop_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['workshop' => ['business_name'=> 'Test Workshop']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('workshop', $details);
    }

    public function test_fuel_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['fuel' => ['business_name'=> 'Test Fuel', 'available_fuel_types'=> ['Petrol', 'Diesel']]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('fuel', $details);
    }

    public function test_taxi_service_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['taxi_service' => ['taxi_vehicles'=> ['Sedan'], 'seats_available'=> 4]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('taxi_service', $details);
    }

    public function test_doorstep_service_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['doorstep_service' => ['business_name'=> 'Test Doorstep']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('doorstep_service', $details);
    }

    public function test_towing_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['towing' => ['is_licensed'=> true]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('towing', $details);
    }

    public function test_service_station_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = [
            'service_station' => [
                'business_name' => 'Test Station',
                'vehicles_supported' => ['Car', 'Bike'],
                'brands_supported' => ['Honda', 'Toyota']
            ]
        ];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('service_station', $details);
        $this->assertEquals(['Car', 'Bike'], $details['service_station']['vehicles_supported']);
        $this->assertEquals(['Honda', 'Toyota'], $details['service_station']['brands_supported']);
    }

    public function test_ev_charging_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['ev_charging' => ['amenities'=> ['WiFi'], 'total_ev_slots'=> 5]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('ev_charging', $details);
    }

    public function test_vehicle_detailing_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['vehicle_detailing' => ['business_name'=> 'Test Detailing']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('vehicle_detailing', $details);
    }

    public function test_pollution_check_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['pollution_check' => ['business_name'=> 'Test Pollution']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('pollution_check', $details);
    }

    public function test_market_place_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['market_place' => ['popular_vehicles'=> ['Car A']]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('market_place', $details);
    }

    public function test_vehicle_scrap_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['vehicle_scrap' => ['is_registered'=> true]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('vehicle_scrap', $details);
    }

    public function test_ambulance_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['ambulance' => ['business_name'=> 'Test Ambulance']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('ambulance', $details);
    }

    public function test_rental_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['rental' => ['popular_cars'=> ['Car B']]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('rental', $details);
    }

    public function test_tyre_repair_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['tyre_repair' => ['supported_tyre_brands'=> ['Brand X']]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('tyre_repair', $details);
    }

    public function test_vehicle_care_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['vehicle_care' => ['business_name'=> 'Test Vehicle Care']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('vehicle_care', $details);
    }

    public function test_parking_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['parking' => ['total_slots'=> 100]];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('parking', $details);
    }

    public function test_accessories_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $payload = ['accessories' => ['business_name'=> 'Test Accessories']];
        $response = $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload);
        $response->assertStatus(200);

        $responseGet = $this->actingAs($user)->getJson('/api/provider/profile');
        $responseGet->assertStatus(200);

        $json = $responseGet->json();
        $details = $json['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('accessories', $details);
    }

    public function test_provider_isolation()
    {
        $user1 = User::factory()->create();
        $provider1 = Provider::create(['user_id' => $user1->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);
        
        $user2 = User::factory()->create();
        $provider2 = Provider::create(['user_id' => $user2->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);

        $this->actingAs($user1)->postJson('/api/onboarding/business-details', ['workshop' => ['business_name' => 'P1 Workshop']]);
        $this->actingAs($user2)->postJson('/api/onboarding/business-details', ['fuel' => ['business_name' => 'P2 Fuel']]);

        $r1 = $this->actingAs($user1)->getJson('/api/provider/profile');
        $d1 = $r1->json()['data']['user']['provider']['business_details'];
        $this->assertArrayHasKey('workshop', $d1);
        $this->assertArrayNotHasKey('fuel', $d1);

        $r2 = $this->actingAs($user2)->getJson('/api/provider/profile');
        $d2 = $r2->json()['data']['user']['provider']['business_details'];
        $this->assertArrayHasKey('fuel', $d2);
        $this->assertArrayNotHasKey('workshop', $d2);
    }

    public function test_dynamic_eav_field_storage_and_retrieval()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'status' => 'DRAFT', 'business_name' => 'Pending', 'owner_name' => 'Pending']);

        // Create or get dynamic field configuration for workshop via DB
        $existing = \Illuminate\Support\Facades\DB::table('business_types')->where('slug', 'workshop')->first();
        if ($existing) {
            $typeId = $existing->id;
        } else {
            $typeId = \Illuminate\Support\Facades\DB::table('business_types')->insertGetId([
                'name' => 'Workshop',
                'slug' => 'workshop',
                'is_active' => true,
            ]);
        }

        \Illuminate\Support\Facades\DB::table('business_type_fields')->insert([
            'business_type_id' => $typeId,
            'field_key' => 'new_dynamic_magic_field',
            'label' => 'Magic Field',
            'data_type' => 'string',
            'input_type' => 'text'
        ]);

        $payload = ['workshop' => ['business_name' => 'W1', 'new_dynamic_magic_field' => 'Abracadabra']];
        $this->actingAs($user)->postJson('/api/onboarding/business-details', $payload)->assertStatus(200);

        $r = $this->actingAs($user)->getJson('/api/provider/profile');
        $r->assertStatus(200);
        $d = $r->json()['data']['user']['provider']['business_details'];
        
        $this->assertArrayHasKey('workshop', $d);
        $this->assertArrayHasKey('new_dynamic_magic_field', $d['workshop']);
        $this->assertEquals('Abracadabra', $d['workshop']['new_dynamic_magic_field']);
    }
}
