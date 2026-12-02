<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use Illuminate\Support\Facades\Schema;

class OnboardingIntegrationTest extends TestCase
{
    use DatabaseTransactions;
    
    // The exact 57 keys sent by Flutter's ServiceBusinessDetailsModel for the 17 businesses
    private $flutterPayload = [
            'category_id' => 'test-category',
            'category_title' => 'Test Category',
            'business_name' => 'Global Business Name',
            'owner_name' => 'Global Owner Name',
            'address' => '123 Main St',
            'locations' => [['lat' => 0.0, 'lng' => 0.0]],
            'service_area' => 'Global Area',
            'working_days' => ['Mon', 'Tue'],
            'working_hours' => '9-5',
            'contact_numbers' => ['1234567890'],
            'whatsapp_numbers' => ['1234567890'],
            'email' => 'test@test.com',
            'brands' => ['Toyota'],
            'popular_vehicles' => [],
            'about' => 'Test About',
            'years_of_experience' => 5,
            'payment_methods' => ['Cash'],
            'customers_served' => 10,
            'languages' => ['English'],
            'jobs_completed' => 20,
            'supported_tyre_brands' => ['MRF'],
            'amenities' => ['Wifi'],
            'custom_amenities' => [],
            'station_highlights' => ['Fast'],
            'custom_station_highlights' => [],
            'total_ev_slots' => 10,
            'available_ev_slots' => 5,
            'is_licensed' => true,
            'is_insured' => true,
            'has_24x7_live_support' => true,
            'no_hidden_charges' => true,
            'is_registered' => true,
            'has_expert_staff' => true,
            'total_slots' => 10,
            'rental_car_photo' => null,
            'rental_bike_photo' => null,
            'available_vehicle_types' => ['Car'],
            'why_choose' => ['Cheap'],
            'custom_why_choose' => [],
            'delivery_available' => true,
            'available_car_types' => ['Sedan'],
            'available_bike_types' => ['Scooter'],
            'popular_cars' => [],
            'popular_bikes' => [],
            'car_why_choose' => [],
            'bike_why_choose' => [],
            'car_delivery_available' => true,
            'bike_delivery_available' => true,
            'supported_vehicle_types' => ['Car'],
            'available_fuel_types' => ['Petrol'],
            'reorder_fuel_available' => true,
            'taxi_vehicles' => [],
            'seats_available' => 4,
            'is_manually_edited' => false,
            'prefilled_from_category_title' => 'Test',
            'vehicles_supported' => ['Car', 'Bike'],
            'brands_supported' => ['Honda'],
            'unrelated_garbage_field' => 'Discard'
        ];

    // The dedicated payload used by Driver and Mechanic flows
    private $individualPayload = [
        'full_name' => 'Individual User',
        'mobile_number' => '9876543210',
        'email_address' => 'individual@test.com',
        'gender' => 'Male',
        'address' => '456 Side St',
        'id_number' => 'ID123456',
        'languages' => ['English', 'Malayalam'],
        'owns_vehicle' => true,
        'about_me' => 'I am an expert.',
        'years_of_experience' => 5
    ];

    public function test_all_17_endpoints_persistence()
    {
        $business_types = [
            "workshop" => \App\Models\ProviderWorkshop::class,
            "fuel" => \App\Models\ProviderFuelBusiness::class,
            "taxi-service" => \App\Models\ProviderTaxiService::class,
            "doorstep-service" => \App\Models\ProviderDoorstepService::class,
            "towing" => \App\Models\ProviderTowingService::class,
            "service-station" => \App\Models\ProviderServiceStation::class,
            "ev-charging" => \App\Models\ProviderEvChargingBusiness::class,
            "vehicle-detailing" => \App\Models\ProviderVehicleDetailingBusiness::class,
            "pollution-check" => \App\Models\ProviderPollutionCheckBusiness::class,
            "market-place" => \App\Models\ProviderMarketPlace::class,
            "vehicle-scrap" => \App\Models\ProviderVehicleScrapBusiness::class,
            "ambulance" => \App\Models\ProviderAmbulanceService::class,
            "rental" => \App\Models\ProviderRentalService::class,
            "tyre-repair" => \App\Models\ProviderTyreRepairBusiness::class,
            "vehicle-care" => \App\Models\ProviderVehicleCareBusiness::class,
            "parking" => \App\Models\ProviderParkingBusiness::class,
            "accessories" => \App\Models\ProviderAccessoriesBusiness::class,
        ];

        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'business_name' => 'Original Name', 'owner_name' => 'Original Owner']);

        foreach ($business_types as $slug => $modelClass) {
            $response = $this->actingAs($user)->postJson("/api/onboarding/{$slug}", $this->flutterPayload);
            $response->assertStatus(200);
            
            $persistedModel = $modelClass::where('provider_id', $provider->id)->first();
            $this->assertNotNull($persistedModel, "Model $modelClass was not persisted for $slug");

            $table = (new $modelClass)->getTable();
            $columns = Schema::getColumnListing($table);
            
            foreach ($columns as $col) {
                if (in_array($col, ['id', 'provider_id', 'created_at', 'updated_at'])) continue;
                
                if (array_key_exists($col, $this->flutterPayload)) {
                    $val = $persistedModel->{$col};
                    
                    if (is_array($this->flutterPayload[$col])) {
                        $this->assertIsArray($val);
                        $this->assertEquals($this->flutterPayload[$col], $val);
                    } elseif (is_bool($this->flutterPayload[$col])) {
                        $this->assertEquals((bool)$this->flutterPayload[$col], (bool)$val);
                    } else {
                        $this->assertEquals($this->flutterPayload[$col], $val);
                    }
                }
            }
        }
    }

    public function test_driver_endpoint()
    {
        $user = User::factory()->create();
        
        $response = $this->actingAs($user)->postJson("/api/driver/profile", $this->individualPayload);
        $response->assertStatus(200);
        
        $persisted = \App\Models\Driver::where('user_id', $user->id)->first();
        $this->assertNotNull($persisted);
        $this->assertEquals('Individual User', $persisted->full_name);
        $this->assertEquals('9876543210', $persisted->mobile_number);
    }

    public function test_mechanic_endpoint()
    {
        $user = User::factory()->create();
        
        $response = $this->actingAs($user)->postJson("/api/provider/onboarding/mechanic", $this->individualPayload);
        $response->assertStatus(200);
        
        $persisted = \App\Models\Mechanic::where('user_id', $user->id)->first();
        $this->assertNotNull($persisted);
        $this->assertEquals('Individual User', $persisted->full_name);
        $this->assertEquals(true, $persisted->owns_vehicle);
    }
    
    public function test_unauthorized_rejection()
    {
        $response = $this->postJson("/api/onboarding/workshop", ['business_name' => 'Test']);
        $response->assertStatus(401);
    }
    
    public function test_cross_provider_isolation()
    {
        $user1 = User::factory()->create();
        $provider1 = Provider::create(['user_id' => $user1->id, 'business_name' => 'User1', 'owner_name' => 'Test']);
        
        $user2 = User::factory()->create();
        $provider2 = Provider::create(['user_id' => $user2->id, 'business_name' => 'User2', 'owner_name' => 'Test2']);
        
        $payload = ['business_name' => 'HackedName', 'owner_name' => 'Hacked'];
        
        $response = $this->actingAs($user1)->postJson("/api/onboarding/workshop", $payload);
        $response->assertStatus(200);
        
        $this->assertDatabaseHas('provider_workshops', ['provider_id' => $provider1->id, 'business_name' => 'HackedName']);
        $this->assertDatabaseMissing('provider_workshops', ['provider_id' => $provider2->id]);
        
        $this->assertDatabaseHas('providers', ['id' => $provider2->id, 'business_name' => 'User2']);
    }

    public function test_upload_documents()
    {
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'business_name' => 'Doc Test', 'owner_name' => 'Doc Owner']);

        \Illuminate\Support\Facades\Storage::fake('public');

        $file1 = \Illuminate\Http\Testing\File::image('aadhar.jpg');
        $file2 = \Illuminate\Http\Testing\File::create('license.pdf', 100);

        $response = $this->actingAs($user)->postJson('/api/onboarding/documents', [
            'documents' => [
                'aadhar' => $file1,
                'license' => $file2
            ]
        ]);

        $response->assertStatus(200);
        $response->assertJson(['success' => true]);

        $this->assertDatabaseHas('provider_documents', [
            'provider_id' => $provider->id,
            'document_type' => 'aadhar',
            'original_filename' => 'aadhar.jpg'
        ]);
        
        $this->assertDatabaseHas('provider_documents', [
            'provider_id' => $provider->id,
            'document_type' => 'license',
            'original_filename' => 'license.pdf'
        ]);
    }

    public function test_submit_services_photos()
    {
        $this->withoutExceptionHandling();
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'business_name' => 'Photo Test', 'owner_name' => 'Photo Owner']);

        $category = \App\Models\Category::create(['name' => 'Workshop', 'slug' => 'workshop', 'status' => 1]);
        $service = \App\Models\Service::create(['category_id' => $category->id, 'name' => 'AC Repair', 'slug' => 'ac-repair', 'status' => 1]);

        \Illuminate\Support\Facades\Storage::fake('public');
        $mainPhoto = \Illuminate\Http\Testing\File::image('main.jpg');
        $workPhoto = \Illuminate\Http\Testing\File::image('work.jpg');

        $response = $this->actingAs($user)->postJson('/api/onboarding/services-photos', [
            'selected_services' => [
                [
                    'id' => $service->id,
                    'category_id' => 'workshop'
                ]
            ],
            'main_photos' => [
                'workshop' => $mainPhoto
            ],
            'work_photos' => [
                'workshop' => [
                    $workPhoto
                ]
            ]
        ]);

        $response->assertStatus(200);
        $response->assertJson(['success' => true]);

        $provider->refresh();
        
        $this->assertNotNull($provider->main_photos['workshop']);
        $this->assertNotEmpty($provider->work_photos['workshop']);
        $this->assertDatabaseHas('provider_services', [
            'provider_id' => $provider->id,
            'service_id' => $service->id,
            'category_id' => 'workshop'
        ]);
    }

    public function test_submit_services_photos_mismatched_category()
    {
        $this->withoutExceptionHandling();
        $user = User::factory()->create();
        $provider = Provider::create(['user_id' => $user->id, 'business_name' => 'Mismatch Test', 'owner_name' => 'Owner']);

        $category = \App\Models\Category::create(['name' => 'Workshop', 'slug' => 'workshop', 'status' => 1]);
        $service = \App\Models\Service::create(['category_id' => $category->id, 'name' => 'AC Repair', 'slug' => 'ac-repair', 'status' => 1]);

        try {
            $response = $this->actingAs($user)->postJson('/api/onboarding/services-photos', [
                'selected_services' => [
                    [
                        'id' => $service->id,
                        'category_id' => 'fuel' // intentionally mismatched
                    ]
                ]
            ]);
            // Shouldn't reach here if withoutExceptionHandling throws ValidationException, 
            // but the controller explicitly returns 422 for this logic!
            $response->assertStatus(422);
            $response->assertJson(['success' => false]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            $this->fail("Should not throw ValidationException, it is handled explicitly");
        }
    }

    public function test_upload_documents_missing_files_validation()
    {
        $user = User::factory()->create();
        Provider::create(['user_id' => $user->id, 'business_name' => 'Validation Test', 'owner_name' => 'Owner']);

        $response = $this->actingAs($user)->postJson('/api/onboarding/documents', [
            // Intentionally omit 'documents' array
        ]);

        $response->assertStatus(422); // Validation error
    }
}
