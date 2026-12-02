<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\Category;

class BusinessCategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = [
            ['slug' => 'workshop', 'name' => 'Workshop'],
            ['slug' => 'fuel', 'name' => 'Fuel'],
            ['slug' => 'taxi_service', 'name' => 'Taxi Service'],
            ['slug' => 'doorstep_service', 'name' => 'Doorstep Service'],
            ['slug' => 'towing', 'name' => 'Towing'],
            ['slug' => 'service_station', 'name' => 'Service Station'],
            ['slug' => 'ev_charging', 'name' => 'EV Charging Station'],
            ['slug' => 'vehicle_detailing', 'name' => 'Vehicle Detailing'],
            ['slug' => 'pollution_check', 'name' => 'Pollution Check'],
            ['slug' => 'market_place', 'name' => 'Market Place'],
            ['slug' => 'vehicle_scrap', 'name' => 'Vehicle Scrap'],
            ['slug' => 'ambulance', 'name' => 'Ambulance'],
            ['slug' => 'rental', 'name' => 'Rental'],
            ['slug' => 'tyre_repair', 'name' => 'Tyre Repair'],
            ['slug' => 'vehicle_care', 'name' => 'Vehicle Care'],
            ['slug' => 'parking', 'name' => 'Parking'],
            ['slug' => 'accessories', 'name' => 'Accessories'],
        ];

        foreach ($categories as $cat) {
            Category::firstOrCreate(
                ['slug' => $cat['slug']],
                [
                    'name' => $cat['name'],
                    'status' => 1,
                    'description' => $cat['name'] . ' Services'
                ]
            );
        }
    }
}
