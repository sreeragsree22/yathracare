<?php

namespace Tests\Feature;

use App\Models\Provider;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class EavComprehensiveTest extends TestCase
{
    use RefreshDatabase;

    public function test_all_data_types_multiselect_and_provider_isolation()
    {
        // Provider 1
        $user1 = User::factory()->create();
        $provider1 = Provider::create(['user_id' => $user1->id, 'status' => 'DRAFT', 'business_name' => 'Pending 1', 'owner_name' => 'Owner 1']);
        
        // Provider 2
        $user2 = User::factory()->create();
        $provider2 = Provider::create(['user_id' => $user2->id, 'status' => 'DRAFT', 'business_name' => 'Pending 2', 'owner_name' => 'Owner 2']);

        // Create a new dynamic field configuration for a business type
        $typeId = DB::table('business_types')->insertGetId([
            'name' => 'Custom Category',
            'slug' => 'fuel', // Use an existing supported slug to test merge
            'is_active' => true,
        ]);

        // String Field
        DB::table('business_type_fields')->insert([
            'business_type_id' => $typeId,
            'field_key' => 'dyn_str',
            'label' => 'String',
            'data_type' => 'string'
        ]);

        // Integer Field
        DB::table('business_type_fields')->insert([
            'business_type_id' => $typeId,
            'field_key' => 'dyn_int',
            'label' => 'Int',
            'data_type' => 'integer'
        ]);
        
        // Boolean Field
        DB::table('business_type_fields')->insert([
            'business_type_id' => $typeId,
            'field_key' => 'dyn_bool',
            'label' => 'Bool',
            'data_type' => 'boolean'
        ]);
        
        // Multiselect Array Field
        $fieldId = DB::table('business_type_fields')->insertGetId([
            'business_type_id' => $typeId,
            'field_key' => 'dyn_multi',
            'label' => 'Multi',
            'data_type' => 'array',
            'input_type' => 'multiselect',
            'is_multiple' => true
        ]);
        
        DB::table('business_field_options')->insert([
            ['business_type_field_id' => $fieldId, 'option_key' => 'opt1', 'label' => 'O 1'],
            ['business_type_field_id' => $fieldId, 'option_key' => 'opt2', 'label' => 'O 2']
        ]);

        // Provider 1 saves
        $payload1 = [
            'fuel' => [
                'business_name' => 'Legacy Fuel 1',
                'dyn_str' => 'Hello',
                'dyn_int' => 42,
                'dyn_bool' => true,
                'dyn_multi' => ['opt1', 'opt2']
            ]
        ];
        $this->actingAs($user1)->postJson('/api/onboarding/business-details', $payload1)->assertStatus(200);

        // Provider 2 saves
        $payload2 = [
            'fuel' => [
                'business_name' => 'Legacy Fuel 2',
                'dyn_str' => 'World',
                'dyn_int' => 99,
                'dyn_bool' => false,
                'dyn_multi' => ['opt2']
            ]
        ];
        $this->actingAs($user2)->postJson('/api/onboarding/business-details', $payload2)->assertStatus(200);

        // Validate Provider 1
        $r1 = $this->actingAs($user1)->getJson('/api/provider/profile');
        $d1 = $r1->json()['data']['user']['provider']['business_details']['fuel'];
        
        $this->assertEquals('Hello', $d1['dyn_str']);
        $this->assertEquals(42, $d1['dyn_int']);
        $this->assertEquals(true, $d1['dyn_bool']);
        $this->assertEquals(['opt1', 'opt2'], $d1['dyn_multi']);
        $this->assertEquals('Legacy Fuel 1', $d1['business_name']); // Existing field retained

        // Validate Provider 2 (Isolation)
        $r2 = $this->actingAs($user2)->getJson('/api/provider/profile');
        $d2 = $r2->json()['data']['user']['provider']['business_details']['fuel'];
        
        $this->assertEquals('World', $d2['dyn_str']);
        $this->assertEquals(99, $d2['dyn_int']);
        $this->assertEquals(false, $d2['dyn_bool']);
        $this->assertEquals(['opt2'], $d2['dyn_multi']);
        $this->assertEquals('Legacy Fuel 2', $d2['business_name']);
        
        // Update Provider 1 to test uniqueness constraint doesn't throw (updateOrCreate)
        $payload1_update = [
            'fuel' => [
                'dyn_str' => 'Hello Update'
            ]
        ];
        $this->actingAs($user1)->postJson('/api/onboarding/business-details', $payload1_update)->assertStatus(200);
        
        $r1b = $this->actingAs($user1)->getJson('/api/provider/profile');
        $d1b = $r1b->json()['data']['user']['provider']['business_details']['fuel'];
        $this->assertEquals('Hello Update', $d1b['dyn_str']);
    }
}
