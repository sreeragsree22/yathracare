<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderFuelBusiness;
use App\Models\ProviderTaxiService;
use App\Models\ProviderWorkshop;

class ContactNumberAndBranchIntegrityTest extends TestCase
{
    use DatabaseTransactions;

    protected $userA;
    protected $providerA;
    protected $userB;
    protected $providerB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->userA = User::factory()->create(['email' => 'provider_a_' . uniqid() . '@test.com']);
        $this->providerA = Provider::create([
            'user_id' => $this->userA->id,
            'business_name' => 'Speedy Corp',
            'owner_name' => 'John A',
            'email' => 'speedy_corp@test.com',
            'status' => 'APPROVED',
            'business_types' => ['workshop', 'fuel', 'taxi_service', 'towing', 'ambulance'],
        ]);

        $this->userB = User::factory()->create(['email' => 'provider_b_' . uniqid() . '@test.com']);
        $this->providerB = Provider::create([
            'user_id' => $this->userB->id,
            'business_name' => 'Apex Corp',
            'owner_name' => 'Jane B',
            'email' => 'apex_corp@test.com',
            'status' => 'APPROVED',
            'business_types' => ['fuel'],
        ]);
    }

    /**
     * Test 1: Single branch provider has only 1 branch; no phantom sub-branches appear.
     */
    public function test_single_branch_provider_returns_only_main_branch()
    {
        // Provider creates primary branch
        $resCreate = $this->actingAs($this->userA, 'sanctum')->postJson('/api/provider/branches', [
            'id' => 'branch_main_01',
            'name' => 'Main Headquarter Branch',
            'address' => '100 Marine Drive, Kochi',
            'contact_number' => '9876543210',
            'whatsapp_number' => '9876543210',
        ]);
        $resCreate->assertStatus(201);
        $resCreate->assertJsonPath('data.is_primary', true);

        // GET /api/provider/branches
        $resList = $this->actingAs($this->userA, 'sanctum')->getJson('/api/provider/branches');
        $resList->assertStatus(200);
        $resList->assertJsonCount(1, 'data');
        $this->assertEquals('branch_main_01', $resList->json('data.0.id'));
        $this->assertTrue($resList->json('data.0.is_primary'));

        // Saving service data using BaseBusinessController must NOT create unexpected sub-branch
        $resFuelSave = $this->actingAs($this->userA, 'sanctum')->postJson('/api/fuel/business-details', [
            'business_name' => 'Speedy Fuel Station',
            'contact_number' => '9876543210',
            'whatsapp_number' => '9876543211',
            'locations' => [
                ['address' => '100 Marine Drive, Kochi'] // Single location without id
            ]
        ]);
        $resFuelSave->assertStatus(200);

        // Verify count of branches is still exactly 1
        $this->assertEquals(1, $this->providerA->locations()->count());
        $resListAfter = $this->actingAs($this->userA, 'sanctum')->getJson('/api/provider/branches');
        $resListAfter->assertJsonCount(1, 'data');
    }

    /**
     * Test 2: Contact number and WhatsApp number persistence and retrieval across Fuel, Taxi, Workshop.
     */
    public function test_contact_and_whatsapp_numbers_persist_and_retrieve_in_all_endpoints()
    {
        // Create Main branch
        $branch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_hq',
            'name' => 'HQ Branch',
            'address' => 'HQ Address',
            'is_primary' => true,
        ]);

        // A. Test Fuel via /api/onboarding/fuel (dedicated onboarding route)
        $fuelPost = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_hq',
            'business_name' => 'Express Fuel',
            'contact_number' => '9988776655',
            'whatsapp_number' => '9988776656',
        ]);
        $fuelPost->assertStatus(200);
        $fuelPost->assertJsonPath('data.contact_number', '9988776655');
        $fuelPost->assertJsonPath('data.whatsapp_number', '9988776656');
        $fuelPost->assertJsonPath('data.contact_numbers.0', '9988776655');
        $fuelPost->assertJsonPath('data.whatsapp_numbers.0', '9988776656');

        // Verify in DB
        $fuelDb = ProviderFuelBusiness::where('provider_id', $this->providerA->id)->where('branch_id', 'branch_hq')->first();
        $this->assertNotNull($fuelDb);
        $this->assertContains('9988776655', (array)$fuelDb->contact_numbers);
        $this->assertContains('9988776656', (array)$fuelDb->whatsapp_numbers);

        // GET /api/onboarding/fuel
        $fuelGet = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_hq');
        $fuelGet->assertStatus(200);
        $fuelGet->assertJsonPath('data.contact_number', '9988776655');
        $fuelGet->assertJsonPath('data.whatsapp_number', '9988776656');

        // B. Test Taxi via /api/taxi-service/business-details (BaseBusinessController route)
        $taxiPost = $this->actingAs($this->userA, 'sanctum')->postJson('/api/taxi-service/business-details', [
            'branch_id' => 'branch_hq',
            'business_name' => 'City Taxi Fleet',
            'contact_number' => '9123456780',
            'whatsapp_number' => '9123456781',
            'vehicle_types' => ['Sedan', 'SUV'],
        ]);
        $taxiPost->assertStatus(200);
        $taxiPost->assertJsonPath('data.contact_number', '9123456780');
        $taxiPost->assertJsonPath('data.whatsapp_number', '9123456781');
        $taxiPost->assertJsonPath('data.contact_numbers.0', '9123456780');
        $taxiPost->assertJsonPath('data.whatsapp_numbers.0', '9123456781');

        // GET /api/taxi-service/business-details
        $taxiGet = $this->actingAs($this->userA, 'sanctum')->getJson('/api/taxi-service/business-details?branch_id=branch_hq');
        $taxiGet->assertStatus(200);
        $taxiGet->assertJsonPath('data.contact_number', '9123456780');
        $taxiGet->assertJsonPath('data.whatsapp_number', '9123456781');

        // C. Test Workshop via /api/onboarding/workshop
        $wsPost = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/workshop', [
            'branch_id' => 'branch_hq',
            'business_name' => 'Master Workshop',
            'contact_number' => '9777888999',
            'whatsapp_number' => '9777888000',
        ]);
        $wsPost->assertStatus(200);
        $wsPost->assertJsonPath('data.contact_number', '9777888999');
        $wsPost->assertJsonPath('data.whatsapp_number', '9777888000');

        $wsGet = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/workshop?branch_id=branch_hq');
        $wsGet->assertStatus(200);
        $wsGet->assertJsonPath('data.contact_number', '9777888999');
        $wsGet->assertJsonPath('data.whatsapp_number', '9777888000');
    }

    /**
     * Test 3: Multiple branches maintain isolated contact and WhatsApp numbers.
     * Saving/updating one branch never overwrites another branch's data.
     */
    public function test_main_and_sub_branch_isolation_and_no_accidental_overwrite()
    {
        // 1. Create Main Branch
        $mainBranch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_main',
            'name' => 'Main Branch',
            'address' => 'Kochi Central',
            'is_primary' => true,
        ]);

        // 2. Create Sub-Branch
        $subBranch = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_sub_01',
            'name' => 'Calicut Sub-Branch',
            'address' => 'Calicut Bypass',
            'is_primary' => false,
        ]);

        // 3. Save Fuel details for Main Branch
        $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_main',
            'business_name' => 'Main Branch Fuel',
            'contact_number' => '1111111111',
            'whatsapp_number' => '2222222222',
        ])->assertStatus(200);

        // 4. Save Fuel details for Sub-Branch
        $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_sub_01',
            'business_name' => 'Sub Branch Fuel',
            'contact_number' => '3333333333',
            'whatsapp_number' => '4444444444',
        ])->assertStatus(200);

        // 5. Verify Main Branch data is intact
        $getMain = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_main');
        $getMain->assertStatus(200);
        $getMain->assertJsonPath('data.business_name', 'Main Branch Fuel');
        $getMain->assertJsonPath('data.contact_number', '1111111111');
        $getMain->assertJsonPath('data.whatsapp_number', '2222222222');

        // 6. Verify Sub-Branch data is intact
        $getSub = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_sub_01');
        $getSub->assertStatus(200);
        $getSub->assertJsonPath('data.business_name', 'Sub Branch Fuel');
        $getSub->assertJsonPath('data.contact_number', '3333333333');
        $getSub->assertJsonPath('data.whatsapp_number', '4444444444');

        // 7. Partial update on Main Branch does NOT erase contact number or affect sub-branch
        $updateMain = $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_main',
            'business_name' => 'Main Branch Fuel Renamed',
            // contact_number omitted
        ]);
        $updateMain->assertStatus(200);

        $getMainAfter = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_main');
        $getMainAfter->assertJsonPath('data.business_name', 'Main Branch Fuel Renamed');
        $getMainAfter->assertJsonPath('data.contact_number', '1111111111');

        $getSubAfter = $this->actingAs($this->userA, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_sub_01');
        $getSubAfter->assertJsonPath('data.business_name', 'Sub Branch Fuel');
        $getSubAfter->assertJsonPath('data.contact_number', '3333333333');
    }

    /**
     * Test 4: Provider Isolation: Provider B cannot access or modify Provider A's branches or service data.
     */
    public function test_cross_provider_branch_and_service_isolation()
    {
        $branchA = ProviderLocation::create([
            'provider_id' => $this->providerA->id,
            'branch_id' => 'branch_private_a',
            'name' => 'Private Branch A',
            'address' => 'Private Address',
            'is_primary' => true,
        ]);

        $this->actingAs($this->userA, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_private_a',
            'business_name' => 'Provider A Secret Fuel',
            'contact_number' => '9999999999',
            'whatsapp_number' => '8888888888',
        ])->assertStatus(200);

        // Provider B attempts to GET Provider A's branch
        $resForeignBranchGet = $this->actingAs($this->userB, 'sanctum')->getJson('/api/provider/branches/branch_private_a');
        $resForeignBranchGet->assertStatus(404);

        // Provider B attempts to GET Provider A's service data
        $resForeignServiceGet = $this->actingAs($this->userB, 'sanctum')->getJson('/api/onboarding/fuel?branch_id=branch_private_a');
        $resForeignServiceGet->assertStatus(422);

        // Provider B attempts to POST service details using Provider A's branch
        $resForeignServicePost = $this->actingAs($this->userB, 'sanctum')->postJson('/api/onboarding/fuel', [
            'branch_id' => 'branch_private_a',
            'business_name' => 'Hacked Fuel',
        ]);
        $resForeignServicePost->assertStatus(422);
    }
}
