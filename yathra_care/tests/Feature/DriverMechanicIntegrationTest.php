<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;
use App\Models\User;
use App\Models\Driver;
use App\Models\Mechanic;

class DriverMechanicIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
    }

    public function test_driver_profile_updates_successfully()
    {
        $payload = [
            'full_name' => 'Arun Kumar',
            'mobile_number' => '9887534574',
            'contact_number' => '9887534574',
            'whatsapp_number' => '9887534599',
            'email_address' => 'arunkumar@gmail.com',
            'age' => '30',
            'gender' => 'Male',
            'address' => '123, MG Road',
            'work_area_name' => 'Kochi Central',
            'latitude' => 9.9312328,
            'longitude' => 76.2673041,
            'id_number' => '1234 5678 9012',
            'years_of_experience' => '5-10 years',
            'availability' => 'Full time',
            'languages' => ['English', 'Malayalam'],
            'brands_experienced' => ['Maruti Suzuki', 'Hyundai'],
            'services_offered' => ['Local Rides', 'Airport Drop'],
            'vehicle_categories' => ['Sedan', 'SUV'],
            'safe_and_trusted' => true,
            'on_time_service' => true,
            'clean_and_hygiene' => true,
            'about_me' => 'Professional driver',
            'profile_image_path' => 'assets/images/driver.png'
        ];

        $response = $this->actingAs($this->user)->postJson('/api/driver/profile', $payload);
        $response->assertStatus(200);
        $response->assertJson(['success' => true]);
        $response->assertJsonPath('data.whatsapp_number', '9887534599');
        $response->assertJsonPath('data.work_area_name', 'Kochi Central');

        $this->assertDatabaseHas('drivers', [
            'user_id' => $this->user->id,
            'full_name' => 'Arun Kumar',
            'mobile_number' => '9887534574',
            'contact_number' => '9887534574',
            'whatsapp_number' => '9887534599',
            'email_address' => 'arunkumar@gmail.com',
            'age' => '30',
            'gender' => 'Male',
            'work_area_name' => 'Kochi Central',
            'id_number' => '1234 5678 9012',
            'years_of_experience' => '5-10 years',
            'availability' => 'Full time',
            'about_me' => 'Professional driver',
            'profile_image_path' => 'assets/images/driver.png'
        ]);

        $driver = Driver::where('user_id', $this->user->id)->first();
        $this->assertEquals(['English', 'Malayalam'], $driver->languages);
        $this->assertEquals(['Maruti Suzuki', 'Hyundai'], $driver->brands_experienced);
        $this->assertEquals(['Local Rides', 'Airport Drop'], $driver->services_offered);
        $this->assertEqualsWithDelta(9.9312328, $driver->latitude, 0.0001);
    }

    public function test_mechanic_profile_updates_successfully()
    {
        $payload = [
            'full_name' => 'Asif',
            'mobile_number' => '9876543211',
            'contact_number' => '9876543211',
            'whatsapp_number' => '9876543211',
            'email_address' => 'asif@example.com',
            'gender' => 'Male',
            'address' => '123, MG Road, Kochi, Kerala-682016',
            'work_area_name' => 'Kochi, Kerala',
            'latitude' => 9.9816,
            'longitude' => 76.2999,
            'id_type' => 'Aadhaar Card',
            'id_number' => '1234 5678 9012',
            'languages' => ['English', 'Malayalam', 'Hindi'],
            'owns_vehicle' => true,
            'about_me' => 'Experienced auto mechanic with 7+ years of experience in engine diagnostics and roadside repair.',
            'profile_image_path' => 'uploads/mechanics/asif_photo.jpg',
            'specialization_data' => [
                'primary_specializations' => ['Car Mechanic', 'Car AC Repair'],
                'years_of_experience' => '5-10 Yrs'
            ]
        ];

        $response = $this->actingAs($this->user)->postJson('/api/mechanic/profile', $payload);
        $response->assertStatus(200);
        $response->assertJson(['success' => true]);
        $response->assertJsonPath('data.whatsapp_number', '9876543211');
        $response->assertJsonPath('data.work_area_name', 'Kochi, Kerala');
        $response->assertJsonPath('data.latitude', 9.9816);
        $response->assertJsonPath('data.longitude', 76.2999);

        $this->assertDatabaseHas('mechanics', [
            'user_id' => $this->user->id,
            'full_name' => 'Asif',
            'mobile_number' => '9876543211',
            'whatsapp_number' => '9876543211',
            'work_area_name' => 'Kochi, Kerala',
            'email_address' => 'asif@example.com',
            'id_type' => 'Aadhaar Card',
            'id_number' => '1234 5678 9012',
            'owns_vehicle' => 1,
            'about_me' => 'Experienced auto mechanic with 7+ years of experience in engine diagnostics and roadside repair.',
            'profile_image_path' => 'uploads/mechanics/asif_photo.jpg'
        ]);

        $mechanic = Mechanic::where('user_id', $this->user->id)->first();
        $this->assertEquals(['English', 'Malayalam', 'Hindi'], $mechanic->languages);
        $this->assertEqualsWithDelta(9.9816, $mechanic->latitude, 0.0001);
        $this->assertEquals(['Car Mechanic', 'Car AC Repair'], $mechanic->specialization_data['primary_specializations']);
    }
}
