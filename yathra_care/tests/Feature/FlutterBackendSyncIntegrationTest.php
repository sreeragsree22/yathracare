<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderDocument;
use App\Models\Service;
use App\Models\Category;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

class FlutterBackendSyncIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    protected $user;
    protected $provider;
    protected $adminUser;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create([
            'email' => 'provider_' . uniqid() . '@test.com',
            'is_superadmin' => 0,
        ]);

        $this->provider = Provider::create([
            'user_id' => $this->user->id,
            'business_name' => 'Speedy Motors',
            'owner_name' => 'John Doe',
            'email' => 'speedy@test.com',
            'status' => 'DRAFT',
            'contact_numbers' => ['9876543210'],
            'whatsapp_numbers' => ['9876543210'],
            'business_types' => ['workshop', 'towing'],
        ]);

        $this->adminUser = User::factory()->create([
            'email' => 'admin_' . uniqid() . '@test.com',
            'is_superadmin' => 1,
        ]);
    }

    /**
     * Phase 3 & 4: Branch Management & Primary Branch Initialization
     */
    public function test_branch_management_and_primary_initialization()
    {
        // 1. Create First Branch -> Must automatically be initialized as primary
        $branch1Payload = [
            'id' => 'branch_1',
            'name' => 'Main Branch Kochi',
            'address' => '123 MG Road, Kochi',
            'landmark' => 'Near Metro Station',
            'latitude' => 9.9816,
            'longitude' => 76.2999,
            'contact_number' => '9876543210',
            'whatsapp_number' => '9876543210',
            'working_days' => 'Mon-Sun',
            'working_hours' => '09:00 AM - 09:00 PM',
            'enabled_service_category_ids' => ['workshop', 'towing'],
        ];

        $res1 = $this->actingAs($this->user)->postJson('/api/provider/branches', $branch1Payload);
        $res1->assertStatus(201);
        $res1->assertJsonPath('success', true);
        $res1->assertJsonPath('data.is_primary', true);
        $res1->assertJsonPath('data.name', 'Main Branch Kochi');
        $res1->assertJsonPath('data.id', 'branch_1');

        $b1Db = ProviderLocation::where('provider_id', $this->provider->id)->where('branch_id', 'branch_1')->first();
        $this->assertNotNull($b1Db);
        $this->assertTrue((bool)$b1Db->is_primary);

        // 2. Create Second Branch -> By default is_primary should be false
        $branch2Payload = [
            'id' => 'branch_2',
            'name' => 'Kollam Branch',
            'address' => 'Beach Road, Kollam',
            'landmark' => 'Lighthouse',
            'latitude' => 8.8932,
            'longitude' => 76.6141,
            'contact_number' => '9123456789',
            'whatsapp_number' => '9123456789',
            'working_days' => 'Mon-Sat',
            'working_hours' => '08:00 AM - 06:00 PM',
            'enabled_service_category_ids' => ['workshop'],
        ];

        $res2 = $this->actingAs($this->user)->postJson('/api/provider/branches', $branch2Payload);
        $res2->assertStatus(201);
        $res2->assertJsonPath('data.is_primary', false);
        $res2->assertJsonPath('data.name', 'Kollam Branch');

        // Verify Branch 1 remains primary
        $b1Db->refresh();
        $this->assertTrue((bool)$b1Db->is_primary);

        // 3. Switch Primary to Branch 2
        $resPrimary = $this->actingAs($this->user)->postJson('/api/provider/branches/branch_2/primary');
        $resPrimary->assertStatus(200);
        $resPrimary->assertJsonPath('data.is_primary', true);

        $b1Db->refresh();
        $b2Db = ProviderLocation::where('provider_id', $this->provider->id)->where('branch_id', 'branch_2')->first();
        $this->assertFalse((bool)$b1Db->is_primary);
        $this->assertTrue((bool)$b2Db->is_primary);

        // 4. Retrieve All Branches
        $resList = $this->actingAs($this->user)->getJson('/api/provider/branches');
        $resList->assertStatus(200);
        $resList->assertJsonCount(2, 'data');

        // 5. Update Branch details
        $resUpdate = $this->actingAs($this->user)->putJson('/api/provider/branches/branch_2', [
            'name' => 'Kollam Super Branch',
            'address' => 'Updated Beach Road, Kollam',
        ]);
        $resUpdate->assertStatus(200);
        $resUpdate->assertJsonPath('data.name', 'Kollam Super Branch');

        // 6. Provider Isolation: Another provider cannot access or mutate branch_2
        $otherUser = User::factory()->create();
        $otherProvider = Provider::create([
            'user_id' => $otherUser->id,
            'business_name' => 'Other Motors',
            'owner_name' => 'Other',
            'status' => 'DRAFT',
        ]);

        $resUnauthorizedGet = $this->actingAs($otherUser)->getJson('/api/provider/branches/branch_2');
        $resUnauthorizedGet->assertStatus(404);

        $resUnauthorizedUpdate = $this->actingAs($otherUser)->putJson('/api/provider/branches/branch_2', [
            'name' => 'Hacked Branch',
            'address' => 'Hacked St',
        ]);
        $resUnauthorizedUpdate->assertStatus(404);

        // 7. Delete Primary Branch -> Safeguard automatically reassigns remaining branch as primary
        $resDelete = $this->actingAs($this->user)->deleteJson('/api/provider/branches/branch_2');
        $resDelete->assertStatus(200);

        $b1Db->refresh();
        $this->assertTrue((bool)$b1Db->is_primary, 'Deleting the primary branch must automatically reassign the primary flag to the remaining branch.');

        // 8. Cannot delete the only remaining branch
        $resDeleteLast = $this->actingAs($this->user)->deleteJson('/api/provider/branches/branch_1');
        $resDeleteLast->assertStatus(422);
    }

    /**
     * Phase 5: Business Details & Services Across Multiple Branches
     */
    public function test_business_details_and_service_catalog_submission()
    {
        // Category and services setup
        $cat = Category::firstOrCreate(['slug' => 'workshop'], ['name' => 'Workshop', 'status' => 1]);
        $srv1 = Service::create(['name' => 'Engine Repair', 'slug' => 'engine-repair', 'category_id' => $cat->id, 'status' => 1]);
        $srv2 = Service::create(['name' => 'Brake Service', 'slug' => 'brake-service', 'category_id' => $cat->id, 'status' => 1]);

        // Submit services catalog item selection
        $resSrv = $this->actingAs($this->user)->postJson('/api/onboarding/services-photos', [
            'selected_services' => [
                ['id' => (string)$srv1->id, 'category_id' => 'workshop'],
                ['id' => (string)$srv2->id, 'category_id' => 'workshop'],
            ],
            'main_photos' => ['branch_1:workshop' => true],
            'work_photos' => ['branch_1:workshop' => ['Photo 1', 'Photo 2']],
        ]);
        $resSrv->assertStatus(200);
        $resSrv->assertJsonPath('success', true);

        // Verify provider services stored
        $this->assertEquals(2, $this->provider->providerServices()->count());

        // Submit detailed per-service business details model
        $detailsPayload = [
            'branch_1:workshop' => [
                'category_id' => 'workshop',
                'category_title' => 'Workshop',
                'business_name' => 'Speedy Motors Kochi',
                'owner_name' => 'John Doe',
                'address' => '123 MG Road, Kochi',
                'working_days' => 'Mon-Sun',
                'working_hours' => '09:00 AM - 09:00 PM',
                'brands' => ['Maruti', 'Hyundai', 'Tata'],
                'years_of_experience' => 10,
                'payment_methods' => ['Cash', 'UPI', 'Card'],
            ],
        ];

        $resDetails = $this->actingAs($this->user)->postJson('/api/onboarding/business-details', $detailsPayload);
        if ($resDetails->status() !== 200) {
            dump($resDetails->json());
        }
        $resDetails->assertStatus(200);
        $resDetails->assertJsonPath('success', true);

        $this->provider->refresh();
        $this->assertEquals('Speedy Motors Kochi', $this->provider->business_name);
        $this->assertNotNull($this->provider->business_details);

        // Verify standardization in business_details
        $bd = $this->provider->business_details;
        $this->assertArrayHasKey('workshop', $bd);
        $this->assertEquals('workshop', $bd['workshop']['category_id']);
        $this->assertNotNull($bd['workshop']['branch_id']);
        $this->assertIsArray($bd['workshop']['service_data']);
    }

    /**
     * Phase 6: Photos (Multipart & Structure Preservation)
     */
    public function test_photo_upload_and_preservation()
    {
        Storage::fake('public');

        $mainPhoto = UploadedFile::fake()->image('workshop_main.jpg', 600, 600);
        $workPhoto1 = UploadedFile::fake()->image('work1.jpg', 600, 600);
        $workPhoto2 = UploadedFile::fake()->image('work2.jpg', 600, 600);

        $response = $this->actingAs($this->user)->postJson('/api/onboarding/services-photos', [
            'main_photos' => [
                'workshop' => 'https://example.com/photos/main.jpg',
            ],
            'work_photos' => [
                'workshop' => ['https://example.com/photos/work1.jpg', 'https://example.com/photos/work2.jpg'],
            ],
        ]);

        $response->assertStatus(200);
        $response->assertJsonPath('success', true);

        $this->provider->refresh();
        $this->assertNotEmpty($this->provider->main_photos['workshop']);
        $this->assertCount(2, $this->provider->work_photos['workshop']);

        // Subsequent update preserves existing photos
        $response2 = $this->actingAs($this->user)->post('/api/onboarding/services-photos', [
            'main_photos' => [
                'towing' => true,
            ]
        ]);
        $response2->assertStatus(200);

        $this->provider->refresh();
        $this->assertNotEmpty($this->provider->main_photos['workshop']);
        $this->assertEquals(true, $this->provider->main_photos['towing']);
    }

    /**
     * Phase 7: Staff Availability
     */
    public function test_staff_availability_persistence_and_update()
    {
        $staffPayload = [
            'workshop' => [
                'category_id' => 'workshop',
                'category_title' => 'Workshop',
                'primary_role' => 'Mechanics',
                'secondary_role' => 'Supervisors',
                'primary_count' => 5,
                'secondary_count' => 2,
                'is_24x7_available' => true,
                'assigned_staff' => [
                    [
                        'id' => 'staff_1',
                        'name' => 'Rahul Sharma',
                        'role' => 'Chief Mechanic',
                        'phone' => '9876543210',
                        'is_available' => true,
                        'location_id' => 'branch_1',
                        'location_name' => 'Main Branch',
                    ]
                ],
                'branch_staff_allocation' => [
                    'branch_1' => 5,
                    'branch_2' => 3,
                ],
            ],
        ];

        $response = $this->actingAs($this->user)->postJson('/api/onboarding/staff-availability', $staffPayload);
        $response->assertStatus(200);
        $response->assertJsonPath('success', true);

        $this->provider->refresh();
        $this->assertNotNull($this->provider->staff_availability);
        $this->assertEquals(5, $this->provider->staff_availability['workshop']['primary_count']);
        $this->assertEquals(5, $this->provider->staff_availability['workshop']['branch_staff_allocation']['branch_1']);

        // Verify GET /api/onboarding/complete returns normalized staff allocation
        $resComplete = $this->actingAs($this->user)->getJson('/api/onboarding/complete');
        $resComplete->assertStatus(200);
        $resComplete->assertJsonPath('success', true);
        $staffComplete = $resComplete->json('data.staff_availability');
        $this->assertArrayHasKey('workshop', $staffComplete);
        $this->assertArrayHasKey('branch_staff_allocation', $staffComplete['workshop']);
    }

    /**
     * Phase 8: Document Verification Lifecycle & Super Admin Approvals
     */
    public function test_document_verification_lifecycle_and_security()
    {
        Storage::fake('public');

        $docFile = UploadedFile::fake()->create('aadhar_card.pdf', 500, 'application/pdf');

        // 1. Provider uploads document
        $resUpload = $this->actingAs($this->user)->post('/api/onboarding/documents', [
            'documents' => [
                'aadhar' => $docFile,
            ],
            'branch_id' => 'branch_1',
        ]);
        $resUpload->assertStatus(200);
        $resUpload->assertJsonPath('success', true);

        $doc = ProviderDocument::where('provider_id', $this->provider->id)->where('document_type', 'aadhar')->first();
        $this->assertNotNull($doc);
        $this->assertEquals('PENDING', $doc->status);

        // 2. Regular provider cannot mark document as verified directly
        $resUnauthorizedVerify = $this->actingAs($this->user)->postJson("/api/superadmin/documents/{$doc->id}/verify", [
            'status' => 'APPROVED',
        ]);
        $resUnauthorizedVerify->assertStatus(403);

        // 3. Super Admin approves document
        $resAdminApprove = $this->actingAs($this->adminUser)->postJson("/api/superadmin/documents/{$doc->id}/verify", [
            'status' => 'APPROVED',
        ]);
        $resAdminApprove->assertStatus(200);
        $resAdminApprove->assertJsonPath('data.status', 'APPROVED');

        $doc->refresh();
        $this->assertEquals('APPROVED', $doc->status);
        $this->assertNotNull($doc->verified_at);

        // 4. Super Admin rejection with reason
        $resAdminReject = $this->actingAs($this->adminUser)->postJson("/api/superadmin/documents/{$doc->id}/verify", [
            'status' => 'REJECTED',
            'rejection_reason' => 'Photo is blurry and unreadable.',
        ]);
        $resAdminReject->assertStatus(200);
        $resAdminReject->assertJsonPath('data.status', 'REJECTED');
        $resAdminReject->assertJsonPath('data.rejection_reason', 'Photo is blurry and unreadable.');

        $doc->refresh();
        $this->assertEquals('REJECTED', $doc->status);
        $this->assertEquals('Photo is blurry and unreadable.', $doc->rejection_reason);
    }

    /**
     * Phase 10: Provider Profile Returns All New Branch Data
     */
    public function test_provider_profile_returns_branches_and_primary_branch()
    {
        $this->provider->locations()->create([
            'branch_id' => 'branch_1',
            'name' => 'HQ Kochi',
            'address' => '123 MG Road',
            'is_primary' => true,
            'contact_number' => '9876543210',
            'working_days' => 'Mon-Sun',
            'working_hours' => '09:00 AM - 09:00 PM',
        ]);

        $resProfile = $this->actingAs($this->user)->getJson('/api/provider/profile');
        $resProfile->assertStatus(200);
        $resProfile->assertJsonPath('success', true);
        $resProfile->assertJsonPath('data.branches.0.id', 'branch_1');
        $resProfile->assertJsonPath('data.branches.0.name', 'HQ Kochi');
        $resProfile->assertJsonPath('data.primary_branch.id', 'branch_1');
    }

    /**
     * Requirement 7: Comprehensive Multi-Branch with Different Services, Documents, Staff, and Retry
     */
    public function test_comprehensive_multi_branch_onboarding_lifecycle_and_idempotency()
    {
        Storage::fake('public');

        // 1. Create two distinct branches with actual backend-generated branch IDs
        $branchAId = 'branch_' . time() . '_101';
        $branchBId = 'branch_' . time() . '_202';

        $branchA = $this->provider->locations()->create([
            'branch_id' => $branchAId,
            'name' => 'Branch A - Workshop & Fuel',
            'address' => '101 Highway, Kochi',
            'is_primary' => true,
            'enabled_service_category_ids' => ['workshop', 'fuel'],
            'contact_number' => '9876500001',
            'whatsapp_number' => '9876500001',
            'working_days' => 'Mon-Sat',
            'working_hours' => '08:00 AM - 08:00 PM',
            'status' => 'ACTIVE',
        ]);

        $branchB = $this->provider->locations()->create([
            'branch_id' => $branchBId,
            'name' => 'Branch B - Towing & Accessories',
            'address' => '202 Coastal Road, Calicut',
            'is_primary' => false,
            'enabled_service_category_ids' => ['towing', 'accessories'],
            'contact_number' => '9876500002',
            'whatsapp_number' => '9876500002',
            'working_days' => 'Mon-Sun',
            'working_hours' => '24 Hours',
            'status' => 'ACTIVE',
        ]);

        // 2. Submit staff availability with real IDs and retry
        $staffPayload = [
            'workshop' => [
                'category_id' => 'workshop',
                'primary_count' => 3,
                'secondary_count' => 1,
                'branch_staff_allocation' => [
                    $branchAId => 3,
                ],
                'assigned_staff' => [
                    [
                        'id' => 'staff_w1',
                        'name' => 'John Mechanic',
                        'role' => 'Lead Technician',
                        'location_id' => $branchAId,
                    ]
                ],
            ],
            'towing' => [
                'category_id' => 'towing',
                'primary_count' => 2,
                'secondary_count' => 1,
                'branch_staff_allocation' => [
                    $branchBId => 2,
                ],
                'assigned_staff' => [
                    [
                        'id' => 'staff_t1',
                        'name' => 'Driver Dave',
                        'role' => 'Towing Driver',
                        'location_id' => $branchBId,
                    ]
                ],
            ]
        ];

        $resStaff1 = $this->actingAs($this->user)->postJson('/api/onboarding/staff-availability', $staffPayload);
        $resStaff1->assertStatus(200);

        // Retry same staff submission -> must not duplicate or corrupt
        $resStaff2 = $this->actingAs($this->user)->postJson('/api/onboarding/staff-availability', $staffPayload);
        $resStaff2->assertStatus(200);
        $this->assertEquals(3, $resStaff2->json("data.staff_availability.workshop.branch_staff_allocation.{$branchAId}"));
        $this->assertEquals(2, $resStaff2->json("data.staff_availability.towing.branch_staff_allocation.{$branchBId}"));

        // 3. Upload documents for both branches
        $docA = UploadedFile::fake()->create('branch_a_license.pdf', 300, 'application/pdf');
        $docB = UploadedFile::fake()->create('branch_b_license.pdf', 300, 'application/pdf');

        $resDocA = $this->actingAs($this->user)->post('/api/onboarding/documents', [
            'documents' => ['trade_license' => $docA],
            'branch_id' => $branchAId,
        ]);
        $resDocA->assertStatus(200);

        $resDocB = $this->actingAs($this->user)->post('/api/onboarding/documents', [
            'documents' => ['trade_license' => $docB],
            'branch_id' => $branchBId,
        ]);
        $resDocB->assertStatus(200);

        // Verify both documents exist without overwriting each other
        $this->assertEquals(1, ProviderDocument::where('provider_id', $this->provider->id)->where('branch_id', $branchAId)->count());
        $this->assertEquals(1, ProviderDocument::where('provider_id', $this->provider->id)->where('branch_id', $branchBId)->count());

        // 4. Retrieve complete onboarding overview
        $resGetComplete = $this->actingAs($this->user)->getJson('/api/onboarding/complete');
        $resGetComplete->assertStatus(200);
        $data = $resGetComplete->json('data');

        // Check branches
        $this->assertCount(2, $data['branches']);
        $branchIdsReturned = collect($data['branches'])->pluck('id')->toArray();
        $this->assertContains($branchAId, $branchIdsReturned);
        $this->assertContains($branchBId, $branchIdsReturned);

        // Check staff availability contains real branch IDs
        $this->assertEquals(3, $data['staff_availability']['workshop']['branch_staff_allocation'][$branchAId]);
        $this->assertEquals(2, $data['staff_availability']['towing']['branch_staff_allocation'][$branchBId]);

        // 5. Finalize onboarding via POST /api/onboarding/complete
        $resFinalize1 = $this->actingAs($this->user)->postJson('/api/onboarding/complete');
        $resFinalize1->assertStatus(200);
        $resFinalize1->assertJsonPath('success', true);

        $this->provider->refresh();
        $this->assertEquals('UNDER_REVIEW', $this->provider->status);

        // Retry finalize -> idempotent, status remains UNDER_REVIEW
        $resFinalize2 = $this->actingAs($this->user)->postJson('/api/onboarding/complete');
        $resFinalize2->assertStatus(200);
        $this->provider->refresh();
        $this->assertEquals('UNDER_REVIEW', $this->provider->status);
    }
}

