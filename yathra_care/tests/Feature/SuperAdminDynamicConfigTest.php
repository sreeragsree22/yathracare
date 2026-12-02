<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

class SuperAdminDynamicConfigTest extends TestCase
{
    use RefreshDatabase;

    public function test_superadmin_can_manage_dynamic_business_catalog()
    {
        Storage::fake('public');

        // Create Super Admin User (Assuming role 1 or admin flag)
        $admin = User::factory()->create(['is_superadmin' => true]); // Adjust role if needed

        // 1. Create Business Type
        $response = $this->actingAs($admin)->postJson('/api/superadmin/dynamic-business/types', [
            'name' => 'Custom API Business',
            'slug' => 'custom_api_business',
            'is_active' => true,
            'supports_multiple_selection' => true,
            'icon' => UploadedFile::fake()->image('icon.png'),
        ]);

        $response->assertStatus(200);
        $typeId = $response->json('data.id');
        $this->assertNotNull($typeId);

        // 2. Create Field
        $fieldResponse = $this->actingAs($admin)->postJson('/api/superadmin/dynamic-business/types/' . $typeId . '/fields', [
            'field_key' => 'custom_field',
            'label' => 'Custom Label',
            'data_type' => 'string',
            'input_type' => 'text',
        ]);

        $fieldResponse->assertStatus(200);
        $fieldId = $fieldResponse->json('data.id');
        $this->assertNotNull($fieldId);

        // 3. Create Option
        $optionResponse = $this->actingAs($admin)->postJson('/api/superadmin/dynamic-business/fields/' . $fieldId . '/options', [
            'option_key' => 'opt_1',
            'label' => 'Option 1',
        ]);

        $optionResponse->assertStatus(200);

        // 4. List Types
        $listResponse = $this->actingAs($admin)->getJson('/api/superadmin/dynamic-business/types');
        $listResponse->assertStatus(200);
        $listResponse->assertJsonFragment(['slug' => 'custom_api_business']);
    }
}
