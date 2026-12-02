<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderBusinessAssignment;
use App\Models\ProviderRating;

class SuperAdminProviderManagementTest extends TestCase
{
    use DatabaseTransactions;

    protected $admin;
    protected $providerUser;
    protected $provider;

    protected function setUp(): void
    {
        parent::setUp();

        // Create Super Admin user
        $this->admin = User::factory()->create([
            'email' => 'admin_' . uniqid() . '@yathracare.com',
            'is_superadmin' => 1,
        ]);

        // Create Provider User & Provider
        $this->providerUser = User::factory()->create([
            'email' => 'prov_' . uniqid() . '@provider.yathracare.com',
            'is_superadmin' => 0,
        ]);

        $this->provider = Provider::create([
            'user_id' => $this->providerUser->id,
            'business_name' => 'Speedy Express Auto',
            'owner_name' => 'Rajesh Sharma',
            'email' => 'speedy@express.com',
            'status' => 'UNDER_REVIEW',
            'contact_numbers' => ['9876543210'],
            'whatsapp_numbers' => ['9876543210'],
            'business_types' => ['workshop'],
        ]);
    }

    public function test_superadmin_web_provider_list_renders_and_filters()
    {
        $response = $this->actingAs($this->admin)->get(route('provider.index'));
        $response->assertStatus(200);
        $response->assertSee('Speedy Express Auto');
        $response->assertSee('Rajesh Sharma');

        // Test Filter by status
        $filterResponse = $this->actingAs($this->admin)->get(route('provider.index', ['status' => 'UNDER_REVIEW']));
        $filterResponse->assertStatus(200);
        $filterResponse->assertSee('Speedy Express Auto');

        // Test Search
        $searchResponse = $this->actingAs($this->admin)->get(route('provider.index', ['search' => 'Speedy']));
        $searchResponse->assertStatus(200);
        $searchResponse->assertSee('Speedy Express Auto');
    }

    public function test_superadmin_api_provider_list_and_details()
    {
        // 1. List API
        $response = $this->actingAs($this->admin, 'sanctum')->getJson('/api/superadmin/providers');
        $response->assertStatus(200);
        $response->assertJsonPath('success', true);

        // 2. Details API
        $details = $this->actingAs($this->admin, 'sanctum')->getJson("/api/superadmin/providers/{$this->provider->id}");
        $details->assertStatus(200);
        $details->assertJsonPath('success', true);
        $details->assertJsonPath('data.provider.business_name', 'Speedy Express Auto');
        $details->assertJsonPath('data.provider.owner_name', 'Rajesh Sharma');
    }

    public function test_superadmin_approve_and_reject_provider()
    {
        // Approve
        $approveResponse = $this->actingAs($this->admin)->post(route('provider.status.update', $this->provider->id), [
            'status' => 'APPROVED',
        ]);
        $approveResponse->assertRedirect();
        $this->assertEquals('APPROVED', $this->provider->fresh()->status);

        // Reject with reason
        $rejectResponse = $this->actingAs($this->admin, 'sanctum')->postJson("/api/superadmin/providers/{$this->provider->id}/status", [
            'status' => 'REJECTED',
            'rejection_reason' => 'Invalid GST certificate uploaded.',
        ]);
        $rejectResponse->assertStatus(200);
        $this->assertEquals('REJECTED', $this->provider->fresh()->status);
        $this->assertEquals('Invalid GST certificate uploaded.', $this->provider->fresh()->rejection_reason);
    }

    public function test_business_assignment_and_enforcement()
    {
        // Super Admin assigns 'workshop' and 'fuel' to provider
        $assignResponse = $this->actingAs($this->admin, 'sanctum')->postJson("/api/superadmin/providers/{$this->provider->id}/assign-business", [
            'business_types' => ['workshop', 'fuel'],
        ]);
        $assignResponse->assertStatus(200);
        $assignResponse->assertJsonPath('success', true);

        $this->assertTrue($this->provider->fresh()->businessAssignments()->where('business_type_slug', 'workshop')->exists());
        $this->assertTrue($this->provider->fresh()->businessAssignments()->where('business_type_slug', 'fuel')->exists());

        // When provider calls getBusinessTypes, only assigned ones are returned
        $typesResponse = $this->actingAs($this->providerUser, 'sanctum')->getJson('/api/onboarding/business-types');
        $typesResponse->assertStatus(200);
        $returnedIds = collect($typesResponse->json('data'))->pluck('id')->toArray();
        $this->assertContains('workshop', $returnedIds);
        $this->assertContains('fuel', $returnedIds);
        $this->assertNotContains('towing', $returnedIds);

        // Provider tries to select unassigned 'towing' -> rejected with 403
        $selectUnassigned = $this->actingAs($this->providerUser, 'sanctum')->postJson('/api/onboarding/select-business-type', [
            'business_types' => ['towing'],
        ]);
        $selectUnassigned->assertStatus(403);

        // Provider submits to authorized business endpoint -> success
        $workshopPayload = [
            'business_name' => 'Speedy Express Auto',
            'owner_name' => 'Rajesh Sharma',
            'locations' => [['address' => '123 MG Road, Kochi']],
            'vehicles_supported' => ['Car'],
        ];
        $submitWorkshop = $this->actingAs($this->providerUser, 'sanctum')->postJson('/api/workshop/business-details', $workshopPayload);
        $submitWorkshop->assertStatus(200);

        // Provider attempts to submit to unauthorized business endpoint (e.g. towing) -> rejected with 403
        $towingPayload = [
            'business_name' => 'Speedy Towing',
            'owner_name' => 'Rajesh Sharma',
            'locations' => [['address' => '123 MG Road, Kochi']],
        ];
        $submitTowing = $this->actingAs($this->providerUser, 'sanctum')->postJson('/api/towing/business-details', $towingPayload);
        $submitTowing->assertStatus(403);
    }

    public function test_customer_rating_submission_and_scale_validation()
    {
        $customer = User::factory()->create();

        // 1. Submit rating below 1 -> rejected 422
        $invalidLow = $this->actingAs($customer, 'sanctum')->postJson("/api/providers/{$this->provider->id}/reviews", [
            'rating' => 0,
            'review_text' => 'Terrible',
        ]);
        $invalidLow->assertStatus(422);

        // 2. Submit rating above 10 -> rejected 422
        $invalidHigh = $this->actingAs($customer, 'sanctum')->postJson("/api/providers/{$this->provider->id}/reviews", [
            'rating' => 11,
            'review_text' => 'Too high',
        ]);
        $invalidHigh->assertStatus(422);

        // 3. Submit valid rating of 8
        $valid1 = $this->actingAs($customer, 'sanctum')->postJson("/api/providers/{$this->provider->id}/reviews", [
            'rating' => 8,
            'review_text' => 'Good service, quick turnaround.',
            'booking_reference' => 'BK-1001',
        ]);
        $valid1->assertStatus(201);
        $valid1->assertJsonPath('data.rating', 8);

        // 4. Submit duplicate review for same booking_reference -> rejected
        $dup = $this->actingAs($customer, 'sanctum')->postJson("/api/providers/{$this->provider->id}/reviews", [
            'rating' => 10,
            'booking_reference' => 'BK-1001',
        ]);
        $dup->assertStatus(422);

        // 5. Submit second rating of 10 for another booking
        $valid2 = $this->actingAs($customer, 'sanctum')->postJson("/api/providers/{$this->provider->id}/reviews", [
            'rating' => 10,
            'review_text' => 'Outstanding craftsmanship!',
            'booking_reference' => 'BK-1002',
        ]);
        $valid2->assertStatus(201);

        // 6. Verify average rating calculation: (8 + 10) / 2 = 9.0
        $this->assertEquals(9.0, $this->provider->fresh()->average_rating);
        $this->assertEquals(2, $this->provider->fresh()->total_reviews);

        // 7. Verify reviews retrieval API
        $reviewsList = $this->getJson("/api/providers/{$this->provider->id}/reviews");
        $reviewsList->assertStatus(200);
        $this->assertEquals(9.0, (float)$reviewsList->json('data.average_rating'));
        $reviewsList->assertJsonPath('data.total_reviews', 2);
    }

    public function test_superadmin_dashboard_metrics()
    {
        // Web Dashboard
        $webResp = $this->actingAs($this->admin)->get(route('dashboard'));
        $webResp->assertStatus(200);
        $webResp->assertSee('Yathra Care Platform Overview');
        $webResp->assertSee('Total Providers');

        // API Dashboard
        $apiResp = $this->actingAs($this->admin, 'sanctum')->getJson('/api/superadmin/dashboard');
        $apiResp->assertStatus(200);
        $apiResp->assertJsonPath('success', true);
        $this->assertArrayHasKey('total_providers', $apiResp->json('data'));
        $this->assertArrayHasKey('providers_by_business_type', $apiResp->json('data'));
    }

    public function test_non_admin_cannot_access_superadmin_routes()
    {
        // Provider tries to access SuperAdmin API
        $unauth = $this->actingAs($this->providerUser, 'sanctum')->getJson('/api/superadmin/providers');
        $unauth->assertStatus(403);

        // Provider tries to access SuperAdmin Web -> redirected to login
        $unauthWeb = $this->actingAs($this->providerUser)->get(route('provider.index'));
        $unauthWeb->assertRedirect(route('login'));
    }

    public function test_superadmin_can_add_provider_via_web_and_provider_can_login_with_otp()
    {
        $testMobile = '9876500001';

        // 1. Super Admin posts to web provider.store
        $storeResponse = $this->actingAs($this->admin)->post(route('provider.store'), [
            'mobile' => $testMobile,
            'owner_name' => 'Kishore Das',
            'business_name' => 'Kishore Multi Auto Care',
            'email' => 'kishore@autocare.com',
            'status' => 'UNDER_REVIEW',
            'address' => '456 Marine Drive, Kochi',
            'business_types' => ['workshop', 'fuel'],
        ]);

        $storeResponse->assertRedirect(route('provider.index'));
        $storeResponse->assertSessionHas('success');

        // 2. Verify User and Provider created in DB
        $user = User::where('email', $testMobile . '@provider.yathracare.com')->first();
        $this->assertNotNull($user);
        $this->assertEquals('Kishore Das', $user->name);

        $provider = Provider::where('user_id', $user->id)->first();
        $this->assertNotNull($provider);
        $this->assertEquals('Kishore Multi Auto Care', $provider->business_name);
        $this->assertEquals('UNDER_REVIEW', $provider->status);
        $this->assertContains($testMobile, $provider->contact_numbers);

        // 3. Verify Business Assignments persisted
        $assigned = $provider->businessAssignments()->pluck('business_type_slug')->toArray();
        $this->assertContains('workshop', $assigned);
        $this->assertContains('fuel', $assigned);
        $this->assertNotContains('ambulance', $assigned);

        // 4. Verify primary branch created
        $primaryLocation = $provider->locations()->where('is_primary', true)->first();
        $this->assertNotNull($primaryLocation);
        $this->assertEquals('456 Marine Drive, Kochi', $primaryLocation->address);

        // 5. Provider requests OTP via login API
        $otpResponse = $this->postJson('/api/auth/send-otp', [
            'mobile' => $testMobile,
        ]);
        $otpResponse->assertStatus(200);

        $otpRecord = \App\Models\ProviderOtp::where('mobile', $testMobile)->first();
        $this->assertNotNull($otpRecord);

        // 6. Provider verifies OTP
        $verifyResponse = $this->postJson('/api/auth/verify-otp', [
            'mobile' => $testMobile,
            'otp' => $otpRecord->otp,
        ]);
        $verifyResponse->assertStatus(200);
        $verifyResponse->assertJsonPath('success', true);
        $token = $verifyResponse->json('token');
        $this->assertNotEmpty($token);
        $this->assertEquals($provider->id, $verifyResponse->json('provider.id'));

        // 7. Authenticated Provider fetches business types -> ONLY assigned 'workshop' and 'fuel' returned!
        $typesResponse = $this->actingAs($user, 'sanctum')
            ->getJson('/api/onboarding/business-types');
        $typesResponse->assertStatus(200);
        $typesData = $typesResponse->json('data');
        $returnedSlugs = collect($typesData)->pluck('id')->toArray();
        $this->assertContains('workshop', $returnedSlugs);
        $this->assertContains('fuel', $returnedSlugs);
        $this->assertNotContains('ambulance', $returnedSlugs);
        $this->assertNotContains('towing', $returnedSlugs);
    }

    public function test_superadmin_can_add_provider_via_api_and_prevent_duplicate_accounts()
    {
        $testMobile = '9876500002';

        // 1. Create provider via API
        $apiResponse = $this->actingAs($this->admin, 'sanctum')->postJson('/api/superadmin/providers', [
            'mobile' => $testMobile,
            'owner_name' => 'Anil Verma',
            'business_name' => 'Verma Towing Services',
            'business_types' => ['towing'],
            'address' => '789 Highway Bypass, Thrissur',
        ]);

        $apiResponse->assertStatus(201);
        $apiResponse->assertJsonPath('success', true);
        $apiResponse->assertJsonPath('data.mobile', $testMobile);

        $user = User::where('email', $testMobile . '@provider.yathracare.com')->first();
        $this->assertNotNull($user);
        $provider = Provider::where('user_id', $user->id)->first();
        $this->assertNotNull($provider);

        // 2. Add provider again with same mobile number -> does NOT create duplicate user or provider record
        $duplicateResponse = $this->actingAs($this->admin, 'sanctum')->postJson('/api/superadmin/providers', [
            'mobile' => $testMobile,
            'owner_name' => 'Anil Verma Updated',
            'business_name' => 'Verma Towing & Workshop',
            'business_types' => ['towing', 'workshop'],
        ]);

        $duplicateResponse->assertStatus(201);

        // Confirm only 1 User and 1 Provider exist with this email/user_id
        $this->assertEquals(1, User::where('email', $testMobile . '@provider.yathracare.com')->count());
        $this->assertEquals(1, Provider::where('user_id', $user->id)->count());

        // Assignments were updated safely
        $updatedAssigned = $provider->fresh()->businessAssignments()->pluck('business_type_slug')->toArray();
        $this->assertContains('towing', $updatedAssigned);
        $this->assertContains('workshop', $updatedAssigned);
    }

    public function test_non_admin_cannot_add_provider()
    {
        // Unauthenticated user
        $unauth = $this->post(route('provider.store'), ['mobile' => '9876500003']);
        $unauth->assertRedirect(route('login'));

        // Normal provider user trying to call Super Admin API
        $provForbidden = $this->actingAs($this->providerUser, 'sanctum')->postJson('/api/superadmin/providers', [
            'mobile' => '9876500003',
        ]);
        $provForbidden->assertStatus(403);
    }
}
