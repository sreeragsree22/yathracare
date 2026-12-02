<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('business_types', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('slug')->unique();
            $table->text('description')->nullable();
            $table->string('icon')->nullable();
            $table->string('image')->nullable();
            $table->integer('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->boolean('supports_multiple_selection')->default(true);
            $table->json('configuration')->nullable();
            $table->timestamps();
        });

        Schema::create('business_type_fields', function (Blueprint $table) {
            $table->id();
            $table->foreignId('business_type_id')->constrained('business_types')->cascadeOnDelete();
            $table->string('field_key');
            $table->string('label');
            $table->string('data_type')->default('string');
            $table->string('input_type')->default('text');
            $table->boolean('is_required')->default(false);
            $table->boolean('is_multiple')->default(false);
            $table->integer('sort_order')->default(0);
            $table->json('validation_rules')->nullable();
            $table->json('options')->nullable();
            $table->timestamps();
            
            $table->unique(['business_type_id', 'field_key']);
        });

        Schema::create('business_field_options', function (Blueprint $table) {
            $table->id();
            $table->foreignId('business_type_field_id')->constrained('business_type_fields')->cascadeOnDelete();
            $table->string('option_key');
            $table->string('label');
            $table->integer('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('provider_businesses', function (Blueprint $table) {
            $table->id();
            $table->foreignId('provider_id')->constrained('providers')->cascadeOnDelete();
            $table->foreignId('business_type_id')->constrained('business_types')->cascadeOnDelete();
            $table->unsignedBigInteger('business_record_id')->nullable();
            $table->boolean('is_primary')->default(false);
            $table->timestamps();
            
            $table->unique(['provider_id', 'business_type_id']);
        });

        $businessTables = [
            'provider_workshops' => [],
            'provider_fuel_businesses' => ['available_fuel_types' => 'json'],
            'provider_taxi_services' => ['taxi_vehicles' => 'json', 'seats_available' => 'integer'],
            'provider_doorstep_services' => [],
            'provider_towing_services' => ['is_licensed' => 'boolean', 'is_insured' => 'boolean', 'has_24x7_live_support' => 'boolean', 'no_hidden_charges' => 'boolean'],
            'provider_service_stations' => [],
            'provider_ev_charging_businesses' => ['amenities' => 'json', 'custom_amenities' => 'json', 'station_highlights' => 'json', 'total_ev_slots' => 'integer', 'available_ev_slots' => 'integer'],
            'provider_vehicle_detailing_businesses' => [],
            'provider_pollution_check_businesses' => [],
            'provider_market_places' => ['popular_vehicles' => 'json'],
            'provider_vehicle_scrap_businesses' => ['is_registered' => 'boolean', 'has_expert_staff' => 'boolean'],
            'provider_ambulance_services' => [],
            'provider_rental_services' => ['rental_car_photo' => 'string', 'available_car_types' => 'json', 'popular_cars' => 'json'],
            'provider_tyre_repair_businesses' => ['supported_tyre_brands' => 'json'],
            'provider_vehicle_care_businesses' => [],
            'provider_parking_businesses' => ['total_slots' => 'integer'],
            'provider_accessories_businesses' => [],
        ];

        foreach ($businessTables as $tableName => $fields) {
            Schema::create($tableName, function (Blueprint $table) use ($fields) {
                $table->id();
                $table->foreignId('provider_id')->constrained('providers')->cascadeOnDelete();
                // Common fields
                $table->string('business_name')->nullable();
                $table->string('owner_name')->nullable();
                $table->string('email')->nullable();
                $table->string('service_area')->nullable();
                $table->json('working_days')->nullable();
                $table->string('working_hours')->nullable();
                $table->json('contact_numbers')->nullable();
                $table->json('whatsapp_numbers')->nullable();
                $table->boolean('is_24x7_available')->default(false);
                
                // Specific fields
                foreach ($fields as $field => $type) {
                    if ($type === 'boolean') {
                        $table->boolean($field)->default(false);
                    } elseif ($type === 'integer') {
                        $table->integer($field)->nullable();
                    } elseif ($type === 'json') {
                        $table->json($field)->nullable();
                    } else {
                        $table->string($field)->nullable();
                    }
                }
                
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        $tables = [
            'provider_accessories_businesses', 'provider_parking_businesses', 'provider_vehicle_care_businesses',
            'provider_tyre_repair_businesses', 'provider_rental_services', 'provider_ambulance_services',
            'provider_vehicle_scrap_businesses', 'provider_market_places', 'provider_pollution_check_businesses',
            'provider_vehicle_detailing_businesses', 'provider_ev_charging_businesses', 'provider_service_stations',
            'provider_towing_services', 'provider_doorstep_services', 'provider_taxi_services',
            'provider_fuel_businesses', 'provider_workshops'
        ];
        
        foreach ($tables as $t) {
            Schema::dropIfExists($t);
        }
        
        Schema::dropIfExists('provider_businesses');
        Schema::dropIfExists('business_field_options');
        Schema::dropIfExists('business_type_fields');
        Schema::dropIfExists('business_types');
    }
};
