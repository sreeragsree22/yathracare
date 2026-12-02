<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Provider;
use App\Models\ProviderLocation;

class ProviderDashboardApiTest extends TestCase
{
    use DatabaseTransactions;

    protected $user;
    protected $provider;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create([
            'email' => 'test_provider_' . uniqid() . '@yathracare.com',
            'is_superadmin' => 0,
        ]);

        $this->provider = Provider::create([
            'user_id' => $this->user->id,
            'business_name' => 'Speedy Auto Hub',
            'owner_name' => 'Alex Thomas',
            'email' => 'provider@yathracare.com',
            'status' => 'APPROVED',
            'business_types' => ['workshop', 'towing'],
            'contact_numbers' => ['7559811652'],
            'whatsapp_numbers' => ['7559811652'],
        ]);

        ProviderLocation::create([
            'provider_id' => $this->provider->id,
            'branch_id' => 'branch_1',
            'name' => 'Main Branch',
            'address' => '123, MG Road, Kochi, Kerala- 682016',
            'landmark' => 'Near Metro Station',
            'contact_number' => '7559811652',
            'whatsapp_number' => '7559811652',
            'working_days' => 'Mon-Sun',
            'working_hours' => '09:00 AM - 06:00 PM',
            'is_primary' => true,
            'status' => 'ACTIVE',
        ]);
    }

    public function test_get_dashboard_returns_full_structure_and_dynamic_greeting()
    {
        $response = $this->actingAs($this->user)->getJson('/api/provider/dashboard');

        $response->assertStatus(200);
        $response->assertJsonPath('success', true);
        $response->assertJsonPath('data.selected_service_name', 'Speedy Auto Hub');
        $response->assertJsonPath('data.greeting.title', 'Hello, Speedy Auto Hub');
        $response->assertJsonPath('data.metrics.total_services', 2);
        $response->assertJsonPath('data.metrics.active_services', 2);
        $response->assertJsonPath('data.metrics.pending_approval', 0);
        $response->assertJsonPath('data.branches_summary.total_branches', 1);
        $response->assertJsonPath('data.branches_summary.items.0.name', 'Main Branch');
        $response->assertJsonPath('data.service_rewards.target_rating', 4.8);
        $response->assertJsonPath('data.service_rewards.monthly_reward', 2000);
        $response->assertJsonPath('data.service_rewards.yearly_reward', 10000);
        $response->assertJsonStructure([
            'success',
            'message',
            'data' => [
                'provider_info',
                'greeting',
                'metrics',
                'service_rewards',
                'approval_alert',
                'services_summary',
                'branches_summary',
                'navigation_meta',
            ]
        ]);
    }

    public function test_get_dashboard_with_custom_service_name_query()
    {
        $response = $this->actingAs($this->user)->getJson('/api/provider/dashboard?service_name=Wheel+Alignment+Specialist');

        $response->assertStatus(200);
        $response->assertJsonPath('data.selected_service_name', 'Wheel Alignment Specialist');
        $response->assertJsonPath('data.greeting.title', 'Hello, Wheel Alignment Specialist');
    }

    public function test_get_dashboard_services_filter()
    {
        $resAll = $this->actingAs($this->user)->getJson('/api/provider/dashboard/services?status=active');
        $resAll->assertStatus(200);
        $resAll->assertJsonPath('success', true);
        $resAll->assertJsonPath('data.total', 2);

        $resBranches = $this->actingAs($this->user)->getJson('/api/provider/dashboard/branches');
        $resBranches->assertStatus(200);
        $resBranches->assertJsonPath('success', true);
        $resBranches->assertJsonPath('data.total_branches', 1);
    }
}
