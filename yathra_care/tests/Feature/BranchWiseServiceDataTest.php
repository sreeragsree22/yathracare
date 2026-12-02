<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderWorkshop;
use App\Models\ProviderFuelBusiness;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

class BranchWiseServiceDataTest extends TestCase
{
    use DatabaseTransactions;

    protected $userA;
    protected $providerA;
    protected $userB;
    protected $providerB;

    protected function setUp(): void
    {
        parent::setUp();

        // Provider A
        $this->userA = User::factory()->create([
            'email' => 'provider_a_' . uniqid() . '@test.com',
            'is_superadmin' => 0,
        ]);
        $this->providerA = Provider::create([
            'user_id' => $this->userA->id,
            'business_name' => 'Speedy Motors',
            'owner_name' => 'John Doe',
            'email' => 'speedy@test.com',
            'status' => 'APPROVED',
            'contact_numbers' => ['9876543210'],
            'whatsapp_numbers' => ['9876543210'],
            'business_types' => ['workshop', 'fuel'],
        ]);

        // Provider B
        $this->userB = User::factory()->create([
            'email' => 'provider_b_' . uniqid() . '@test.com',
            'is_superadmin' => 0,
        ]);
        $this->providerB = Provider::create([
            'user_id' => $this->userB->id,
            'business_name' => 'Apex Motors',
            'owner_name' => 'Jane Smith',
            'email' => 'apex@test.com',
            'status' => 'APPROVED',
            'contact_numbers' => ['9876543211'],
            'whatsapp_numbers' => ['9876543211'],
            'business_types' => ['workshop'],
        ]);
    }

    /**
     * Test 1 & 2: Provider creates multiple branches via Branch APIs.
     */
    public function test_provider_can_create_multiple_branches()
    {
        // Create Primary Branch
        $response1 = $this->actingAs($this->userA, 'sanctum')->postJson('/api/provider/branches', [
            'id' => 'branch_kochi_01',
            'name' => 'Kochi Central Branch',
            'address' => 'MG Road, Kochi',
            'landmark' => 'Metro Pillar 120',
            'contact_number' => '9876543210',
            'enabled_service_category_ids' => ['workshop'],
        ]);

        $response1->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => 'branch_kochi_01',
                    'name' => 'Kochi Central Branch',
                    'is_primary' => true,
                ]
            ]);

        // Create Second Branch
        $response2 = $this->actingAs($this->userA, 'sanctum')->postJson('/api/provider/branches', [
            'id' => 'branch_calicut_02',
            'name' => 'Calicut Beach Branch',
            'address' => 'Beach Road, Calicut',
            'landmark' => 'Opposite Light House',
            'contact_number' => '9876543219',
            'enabled_service_category_ids' => ['workshop', 'fuel'],
        ]);

        $response2->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => 'branch_calicut_02',
                    'name' => 'Calicut Beach Branch',
                    'is_primary' => false,
                ]
            ]);

        // Verify listing
        $listResponse = $this->actingAs($this->userA, 'sanctum')->getJson('/api/provider/branches');
        $listResponse->assertStatus(200);
        $this->assertCount(2, $listResponse->json('data'));
    }

    /**
     * Test 3, 4, 5, 6, 7:
     * - The same service (Workshop) is saved for Branch A and Branch B independently.
     * - Updating Branch A leaves Branch B unchanged.
     * - Resubmitting updates existing record without duplicates.
     * - Retrieval returns the correct branch-specific fields.
     */
    public function test_branch_wise_service_saving_retrieval_and_isolation()
    {
        // 1. Create 2 branches for Provider A
        $branchA = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_kochi',
            'name' => 'Kochi Branch',
            'address' => 'Kochi City',
            'is_primary' => true,
            'enabled_service_category_ids' => ['workshop'],
        ]);

        $branchB = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_calicut',
            'name' => 'Calicut Branch',
            'address' => 'Calicut Bypass',
            'is_primary' => false,
            'enabled_service_category_ids' => ['workshop'],
        ]);

        // 2. Save Workshop for Branch A
        $saveResponseA = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_kochi',
            'business_name' => 'Kochi Super Workshop',
            'owner_name' => 'John Doe',
            'service_area' => '25 km radius',
            'years_of_experience' => 10,
            'customers_served' => 1500,
        ]);

        $saveResponseA->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_kochi',
                    'business_name' => 'Kochi Super Workshop',
                    'service_area' => '25 km radius',
                ]
            ]);

        // 3. Save Workshop for Branch B
        $saveResponseB = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_calicut',
            'business_name' => 'Calicut Heavy Workshop',
            'owner_name' => 'John Doe',
            'service_area' => '50 km radius',
            'years_of_experience' => 5,
            'customers_served' => 450,
        ]);

        $saveResponseB->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_calicut',
                    'business_name' => 'Calicut Heavy Workshop',
                    'service_area' => '50 km radius',
                ]
            ]);

        // Verify in database: Exactly 2 workshop records exist for this provider
        $this->assertEquals(2, ProviderWorkshop::where('provider_id', $this->providerA->id)->count());

        // 4. Retrieve Branch A details specifically
        $getBranchA = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_kochi');
        $getBranchA->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_kochi',
                    'business_name' => 'Kochi Super Workshop',
                    'service_area' => '25 km radius',
                ]
            ]);

        // 5. Retrieve Branch B details specifically
        $getBranchB = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_calicut');
        $getBranchB->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_calicut',
                    'business_name' => 'Calicut Heavy Workshop',
                    'service_area' => '50 km radius',
                ]
            ]);

        // 6. Update Branch A and confirm Branch B remains UNCHANGED
        $updateResponseA = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_kochi',
            'business_name' => 'Kochi Super Workshop Updated',
            'service_area' => '30 km radius',
        ]);
        $updateResponseA->assertStatus(200);

        // Verify count didn't increase (no duplicate created)
        $this->assertEquals(2, ProviderWorkshop::where('provider_id', $this->providerA->id)->count());

        // Verify Branch B still has original data
        $getBranchBAgain = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_calicut');
        $getBranchBAgain->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_calicut',
                    'business_name' => 'Calicut Heavy Workshop',
                    'service_area' => '50 km radius',
                ]
            ]);

        // Verify Branch A has updated data
        $getBranchAAgain = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_kochi');
        $getBranchAAgain->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_kochi',
                    'business_name' => 'Kochi Super Workshop Updated',
                    'service_area' => '30 km radius',
                ]
            ]);
    }

    /**
     * Test 8: Cross-provider branch access is rejected.
     */
    public function test_cross_provider_branch_access_is_rejected()
    {
        // Provider A owns Branch A
        $branchA = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_isolated_a',
            'name' => 'Isolated Branch A',
            'address' => 'Isolated Place',
            'is_primary' => true,
        ]);

        // Provider B tries to view or update Provider A's branch
        $responseShow = $this->actingAs($this->userB, 'sanctum')->getJson('/api/provider/branches/branch_isolated_a');
        $responseShow->assertStatus(404);

        $responseUpdate = $this->actingAs($this->userB, 'sanctum')->postJson('/api/provider/branches/branch_isolated_a', [
            'name' => 'Hacked Branch Name'
        ]);
        $responseUpdate->assertStatus(404);

        // Provider B tries to save service details against Provider A's branch
        $responseService = $this->actingAs($this->userB, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_isolated_a',
            'business_name' => 'Unauthorized Workshop Details'
        ]);
        $responseService->assertStatus(422); // Rejects because branch does not belong to Provider B
    }

    /**
     * Test 9: Photos upload and retrieval per branch / service.
     */
    public function test_service_photos_upload_and_retrieval_with_branch()
    {
        Storage::fake('public');

        $file1 = UploadedFile::fake()->image('workshop_main.jpg');
        $file2 = UploadedFile::fake()->image('workshop_work_1.jpg');

        $response = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/services-photos', [
            'branch_id' => 'branch_kochi',
            'main_photos' => [
                'branch_kochi:workshop' => $file1,
            ],
            'work_photos' => [
                'branch_kochi:workshop' => [$file2],
            ],
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'provider_id' => $this->providerA->id,
                ]
            ]);

        // Retrieve photos filtered by branch
        $getResponse = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/services-photos?branch_id=branch_kochi');
        $getResponse->assertStatus(200);

        $data = $getResponse->json('data');
        $this->assertArrayHasKey('branch_kochi:workshop', $data['main_photos']);
        $this->assertNotNull($data['main_photos']['branch_kochi:workshop']['url']);
        $this->assertArrayHasKey('branch_kochi:workshop', $data['work_photos']);
        $this->assertNotEmpty($data['work_photos']['branch_kochi:workshop'][0]['url']);
    }

    /**
     * Test 10: Fallback to primary branch when branch_id is omitted.
     */
    public function test_primary_branch_fallback_when_branch_id_omitted()
    {
        $primaryBranch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_primary_001',
            'name' => 'Primary Test Branch',
            'address' => 'Primary Address',
            'is_primary' => true,
            'enabled_service_category_ids' => ['workshop'],
        ]);

        $response = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'business_name' => 'Primary Workshop Without Branch ID',
            'service_area' => 'City Limits',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_primary_001',
                    'business_name' => 'Primary Workshop Without Branch ID',
                ]
            ]);

        // GET without branch_id also resolves to primary branch
        $getResponse = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop');
        $getResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_primary_001',
                    'business_name' => 'Primary Workshop Without Branch ID',
                ]
            ]);
    }

    /**
     * Test 11: Rejection of invalid or foreign branch IDs.
     */
    public function test_rejection_of_invalid_and_foreign_branch_identifiers()
    {
        // Branch belonging to Provider B
        $branchB = ProviderLocation::create([
            'provider_id' => $this->providerB->id,
            'branch_id' => 'branch_apex_01',
            'name' => 'Apex Branch',
            'address' => 'Apex Rd',
            'is_primary' => true,
        ]);

        // 1. Foreign branch ID from Provider A -> Must be rejected with 422
        $foreignResponse = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_apex_01',
            'business_name' => 'Intruder Workshop',
        ]);
        $foreignResponse->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Specified branch not found or unauthorized for this provider.',
            ]);

        // 2. Non-existent branch ID -> Must be rejected with 422
        $invalidResponse = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'non_existent_branch_99999',
            'business_name' => 'Fake Branch Workshop',
        ]);
        $invalidResponse->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Specified branch not found or unauthorized for this provider.',
            ]);

        // 3. GET with foreign branch ID -> Must be rejected with 422
        $getForeignResponse = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_apex_01');
        $getForeignResponse->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Specified branch not found or unauthorized for this provider.',
            ]);
    }

    /**
     * Test 12: Database uniqueness enforcement and duplicate prevention.
     */
    public function test_database_uniqueness_and_duplicate_prevention()
    {
        $branch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_uniq_01',
            'name' => 'Unique Branch',
            'address' => 'Unique Rd',
            'is_primary' => true,
        ]);

        // Post twice to ensure updateOrCreate idempotently updates and does not create duplicate rows
        $res1 = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_uniq_01',
            'business_name' => 'First Submission',
            'service_area' => 'Initial Area',
        ]);
        $res1->assertStatus(200);

        $res2 = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_uniq_01',
            'business_name' => 'Updated Submission',
            'service_area' => 'Updated Area',
        ]);
        $res2->assertStatus(200);

        // Verify exactly 1 record exists in provider_workshops for this provider and branch
        $count = ProviderWorkshop::where('provider_id', $this->providerA->id)
            ->where('branch_id', 'branch_uniq_01')
            ->count();
        $this->assertEquals(1, $count);

        // Verify that direct duplicate raw insert at the database layer is rejected by the unique constraint
        $duplicateExceptionCaught = false;
        try {
            \Illuminate\Support\Facades\DB::table('provider_workshops')->insert([
                'provider_id' => $this->providerA->id,
                'branch_id' => 'branch_uniq_01',
                'business_name' => 'Direct DB duplicate insert',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        } catch (\Illuminate\Database\QueryException $e) {
            $duplicateExceptionCaught = true;
        }
        $this->assertTrue($duplicateExceptionCaught, 'Database unique constraint must reject duplicate provider_id + branch_id row.');
    }

    /**
     * Test 13: Auto-provisioning default branch when no branch exists at all.
     */
    public function test_fallback_when_no_branch_exists()
    {
        // Provider B has no branches created yet
        $this->assertEquals(0, ProviderLocation::where('provider_id', $this->providerB->id)->count());

        $response = $this->actingAs($this->userB, 'sanctum')->postJson('/api/onboarding/workshop', [
            'business_name' => 'Apex First Auto Provisioned Workshop',
            'service_area' => 'Metro',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'branch_id' => 'branch_1',
                    'business_name' => 'Apex First Auto Provisioned Workshop',
                ]
            ]);

        // Confirm branch was auto-provisioned
        $this->assertDatabaseHas('provider_locations', [
            'provider_id' => $this->providerB->id,
            'branch_id' => 'branch_1',
            'is_primary' => 1,
        ]);
    }

    /**
     * Test 14: Driver profile workflow verification (Individual worker profile, not branch-constrained).
     */
    public function test_driver_profile_workflow()
    {
        $driverUser = User::factory()->create([
            'email' => 'driver_' . uniqid() . '@test.com',
        ]);

        $response = $this->actingAs($driverUser, 'sanctum')->postJson('/api/driver/profile', [
            'full_name' => 'Rajesh Driver',
            'mobile_number' => '9895012345',
            'experience_years' => 5,
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'full_name' => 'Rajesh Driver',
                    'mobile_number' => '9895012345',
                ]
            ]);

        $getProfile = $this->actingAs($driverUser, 'sanctum')->getJson('/api/driver/profile');
        $getProfile->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'full_name' => 'Rajesh Driver',
                ]
            ]);
    }

    /**
     * Test 15: Mechanic profile workflow verification (Individual worker profile, not branch-constrained).
     */
    public function test_mechanic_profile_workflow()
    {
        $mechanicUser = User::factory()->create([
            'email' => 'mechanic_' . uniqid() . '@test.com',
        ]);

        $response = $this->actingAs($mechanicUser, 'sanctum')->postJson('/api/mechanic/profile', [
            'full_name' => 'Manoj Mechanic',
            'mobile_number' => '9895054321',
            'specialization' => ['Brakes', 'Engine Tuning'],
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'full_name' => 'Manoj Mechanic',
                    'mobile_number' => '9895054321',
                ]
            ]);

        $getProfile = $this->actingAs($mechanicUser, 'sanctum')->getJson('/api/mechanic/profile');
        $getProfile->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'full_name' => 'Manoj Mechanic',
                ]
            ]);
    }

    /**
     * Test 16: Verify customers_served/customer_served returned across services,
     * taxi fleet cars with image_path returned, and working_from / working_to reflected correctly.
     */
    public function test_customers_served_taxi_fleet_and_working_time_range()
    {
        $branch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_taxi_main',
            'name' => 'Taxi Main Hub',
            'address' => 'Airport Road, Kochi',
            'is_primary' => true,
            'enabled_service_category_ids' => ['taxi_service', 'workshop'],
        ]);

        // 1. Submit taxi service with working_from / working_to, customer_served, and taxi_vehicles with image_path
        $fleetPayload = [
            [
                'id' => 'taxi_101',
                'model_name' => 'Toyota Innova Crysta',
                'car_number' => 'KL-07-CD-1234',
                'vehicle_type' => 'SUV',
                'seating_capacity' => 7,
                'color' => 'White',
                'is_available' => true,
                'image_path' => '/storage/taxis/innova.png',
            ],
            [
                'id' => 'taxi_102',
                'model_name' => 'Maruti Dzire',
                'car_number' => 'KL-07-AB-5678',
                'vehicle_type' => 'Sedan',
                'seating_capacity' => 4,
                'color' => 'Silver',
                'is_available' => true,
                'image_path' => '/storage/taxis/dzire.png',
            ],
        ];

        $postRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/taxi-service/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'Speedy Cabs',
            'customer_served' => 1250,
            'working_from' => '07:30 AM',
            'working_to' => '11:00 PM',
            'taxi_vehicles' => $fleetPayload,
        ]);

        $postRes->assertStatus(200);
        $postRes->assertJsonPath('data.customers_served', 1250);
        $postRes->assertJsonPath('data.working_hours', '07:30 AM - 11:00 PM');
        $postRes->assertJsonPath('data.branch.working_hours', '07:30 AM - 11:00 PM');
        $postRes->assertJsonPath('data.taxi_vehicles.0.model_name', 'Toyota Innova Crysta');
        $postRes->assertJsonPath('data.taxi_vehicles.0.image_path', '/storage/taxis/innova.png');

        // 2. Fetch business details for taxi-service and verify persistence
        $getRes = $this->actingAs($this->userA, 'sanctum')->getJson('/api/taxi-service/business-details?branch_id=branch_taxi_main');
        $getRes->assertStatus(200);
        $getRes->assertJsonPath('data.customers_served', 1250);
        $getRes->assertJsonPath('data.working_hours', '07:30 AM - 11:00 PM');
        $getRes->assertJsonPath('data.branch.working_hours', '07:30 AM - 11:00 PM');
        $getRes->assertJsonPath('data.taxi_vehicles.0.image_path', '/storage/taxis/innova.png');

        // 3. Test passing working_hours as array ['08:00 AM', '10:00 PM'] on workshop
        $workshopRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/workshop/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'Speedy Garage',
            'owner_name' => 'John Doe',
            'customers_served' => 880,
            'working_hours' => ['08:00 AM', '10:00 PM'],
        ]);

        $workshopRes->assertStatus(200);
        $workshopRes->assertJsonPath('data.customers_served', 880);
        $workshopRes->assertJsonPath('data.working_hours', '08:00 AM - 10:00 PM');
        $workshopRes->assertJsonPath('data.branch.working_hours', '08:00 AM - 10:00 PM');

        // 4. Test Doorstep Service with service_radius, brands_supported, vehicles_supported
        $doorstepRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/doorstep-service/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'GAYAA GATA',
            'owner_name' => 'John Davis',
            'service_radius' => '10km',
            'vehicles_supported' => ['Four Wheeler / Car'],
            'brands_supported' => ['Maruti Suzuki', 'Hyundai'],
            'about' => 'Doorstep automobile service',
            'years_of_experience' => 5,
        ]);

        $doorstepRes->assertStatus(200);
        $doorstepRes->assertJsonPath('data.service_radius', '10km');
        $doorstepRes->assertJsonPath('data.brands_supported.0', 'Maruti Suzuki');
        $doorstepRes->assertJsonPath('data.vehicles_supported.0', 'Four Wheeler / Car');

        $getDoorstep = $this->actingAs($this->userA, 'sanctum')->getJson('/api/doorstep-service/business-details?branch_id=branch_taxi_main');
        $getDoorstep->assertStatus(200);
        $getDoorstep->assertJsonPath('data.service_radius', '10km');
        $getDoorstep->assertJsonPath('data.brands_supported.0', 'Maruti Suzuki');
        $getDoorstep->assertJsonPath('data.vehicles_supported.0', 'Four Wheeler / Car');

        // 5. Test Vehicle Detailing Deduplication (canonical brands_supported, languages_known)
        $detailingRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/vehicle-detailing/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'Apex Detailing Hub',
            'brands_supported' => ['BMW', 'Audi', 'BMW', 'Audi', 'Mercedes'],
            'languages_known' => ['English', 'Malayalam', 'English'],
            'languages' => ['English', 'Hindi', 'Malayalam'],
            'landmark' => 'Near Metro Station Pillar 45',
        ]);

        $detailingRes->assertStatus(200);
        $this->assertEquals(['BMW', 'Audi', 'Mercedes'], $detailingRes->json('data.brands_supported'));
        $this->assertNull($detailingRes->json('data.brands'));
        $this->assertEquals(['English', 'Malayalam', 'Hindi'], $detailingRes->json('data.languages_known'));
        $this->assertNull($detailingRes->json('data.languages'));
        $this->assertEquals('Near Metro Station Pillar 45', $detailingRes->json('data.landmark'));
        $this->assertEquals('Near Metro Station Pillar 45', $detailingRes->json('data.branch.landmark'));

        $getDetailing = $this->actingAs($this->userA, 'sanctum')->getJson('/api/vehicle-detailing/business-details?branch_id=branch_taxi_main');
        $getDetailing->assertStatus(200);
        $this->assertEquals(['BMW', 'Audi', 'Mercedes'], $getDetailing->json('data.brands_supported'));
        $this->assertNull($getDetailing->json('data.brands'));
        $this->assertEquals(['English', 'Malayalam', 'Hindi'], $getDetailing->json('data.languages_known'));
        $this->assertNull($getDetailing->json('data.languages'));
        $this->assertEquals('Near Metro Station Pillar 45', $getDetailing->json('data.landmark'));

        // 6. Test EV Charging amenities and station_highlights response
        $evRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/ev-charging/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'Volt EV Charging Station',
            'amenities' => ['Restroom', 'Cafe', 'WiFi'],
            'station_highlights' => ['Fast Charging (DC)', '24/7 Access'],
            'total_ev_slots' => 10,
            'available_ev_slots' => 6,
            'landmarks' => 'Opposite Lulu Mall Gate 2',
        ]);

        $evRes->assertStatus(200);
        $this->assertEquals(['Restroom', 'Cafe', 'WiFi'], $evRes->json('data.amenities'));
        $this->assertEquals(['Fast Charging (DC)', '24/7 Access'], $evRes->json('data.station_highlights'));
        $this->assertEquals(10, $evRes->json('data.total_ev_slots'));
        $this->assertEquals(6, $evRes->json('data.available_ev_slots'));
        $this->assertEquals('Opposite Lulu Mall Gate 2', $evRes->json('data.landmark'));
        $this->assertEquals('Opposite Lulu Mall Gate 2', $evRes->json('data.branch.landmark'));

        $getEv = $this->actingAs($this->userA, 'sanctum')->getJson('/api/ev-charging/business-details?branch_id=branch_taxi_main');
        $getEv->assertStatus(200);
        $this->assertEquals(['Restroom', 'Cafe', 'WiFi'], $getEv->json('data.amenities'));
        $this->assertEquals(['Fast Charging (DC)', '24/7 Access'], $getEv->json('data.station_highlights'));
        $this->assertEquals(10, $getEv->json('data.total_ev_slots'));
        $this->assertEquals(6, $getEv->json('data.available_ev_slots'));
        $this->assertEquals('Opposite Lulu Mall Gate 2', $getEv->json('data.landmark'));
        $this->assertCount(1, $getEv->json('data.locations'));
        $this->assertCount(1, $getEv->json('data.branches'));
        $this->assertEquals('branch_taxi_main', $getEv->json('data.locations.0.id'));

        // 7. Test Rental car_rental and bike_rental response fields
        $rentalRes = $this->actingAs($this->userA, 'sanctum')->postJson('/api/rental/business-details', [
            'branch_id' => 'branch_taxi_main',
            'business_name' => 'ABC Rental Motors',
            'car_rental' => [
                'available_car_types' => ['Hatchback', 'Sedan', 'SUV'],
                'popular_rental_cars' => ['Swift', 'Creta'],
                'why_choose_us' => ['Clean & Sanitized Cars', '24x7 Roadside Assistance'],
                'doorstep_car_delivery_available' => true,
            ],
            'bike_rental' => [
                'available_bike_types' => ['Scooter', 'Cruiser'],
                'popular_rental_bikes' => ['Activa', 'Hunter 350'],
                'why_choose_us' => ['Complimentary Helmets', 'Well Serviced Bikes'],
                'doorstep_bike_delivery_available' => true,
            ],
        ]);

        $rentalRes->assertStatus(200);
        $this->assertEquals(['Hatchback', 'Sedan', 'SUV'], $rentalRes->json('data.car_rental.available_car_types'));
        $this->assertEquals(['Swift', 'Creta'], $rentalRes->json('data.car_rental.popular_rental_cars'));
        $this->assertEquals(['Clean & Sanitized Cars', '24x7 Roadside Assistance'], $rentalRes->json('data.car_rental.why_choose_us'));
        $this->assertTrue($rentalRes->json('data.car_rental.doorstep_car_delivery_available'));

        $this->assertEquals(['Scooter', 'Cruiser'], $rentalRes->json('data.bike_rental.available_bike_types'));
        $this->assertEquals(['Activa', 'Hunter 350'], $rentalRes->json('data.bike_rental.popular_rental_bikes'));
        $this->assertEquals(['Complimentary Helmets', 'Well Serviced Bikes'], $rentalRes->json('data.bike_rental.why_choose_us'));
        $this->assertTrue($rentalRes->json('data.bike_rental.doorstep_bike_delivery_available'));

        $getRental = $this->actingAs($this->userA, 'sanctum')->getJson('/api/rental/business-details?branch_id=branch_taxi_main');
        $getRental->assertStatus(200);
        $this->assertEquals(['Hatchback', 'Sedan', 'SUV'], $getRental->json('data.car_rental.available_car_types'));
        $this->assertEquals(['Swift', 'Creta'], $getRental->json('data.car_rental.popular_rental_cars'));
        $this->assertEquals(['Clean & Sanitized Cars', '24x7 Roadside Assistance'], $getRental->json('data.car_rental.why_choose_us'));
        $this->assertTrue($getRental->json('data.car_rental.doorstep_car_delivery_available'));

        $this->assertEquals(['Scooter', 'Cruiser'], $getRental->json('data.bike_rental.available_bike_types'));
        $this->assertEquals(['Activa', 'Hunter 350'], $getRental->json('data.bike_rental.popular_rental_bikes'));
        $this->assertEquals(['Complimentary Helmets', 'Well Serviced Bikes'], $getRental->json('data.bike_rental.why_choose_us'));
        $this->assertTrue($getRental->json('data.bike_rental.doorstep_bike_delivery_available'));
    }
}
