<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        $tables = [
            'provider_workshops',
            'provider_fuel_businesses',
            'provider_taxi_services',
            'provider_doorstep_services',
            'provider_towing_services',
            'provider_service_stations',
            'provider_ev_charging_businesses',
            'provider_vehicle_detailing_businesses',
            'provider_pollution_check_businesses',
            'provider_market_places',
            'provider_vehicle_scrap_businesses',
            'provider_ambulance_services',
            'provider_rental_services',
            'provider_tyre_repair_businesses',
            'provider_vehicle_care_businesses',
            'provider_parking_businesses',
            'provider_accessories_businesses',
        ];

        foreach ($tables as $table) {
            if (Schema::hasTable($table)) {
                Schema::table($table, function (Blueprint $tableBlueprint) use ($table) {
                    if (!Schema::hasColumn($table, 'branch_id')) {
                        $tableBlueprint->string('branch_id')->nullable()->after('provider_id')->index();
                    }
                });
            }
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        $tables = [
            'provider_workshops',
            'provider_fuel_businesses',
            'provider_taxi_services',
            'provider_doorstep_services',
            'provider_towing_services',
            'provider_service_stations',
            'provider_ev_charging_businesses',
            'provider_vehicle_detailing_businesses',
            'provider_pollution_check_businesses',
            'provider_market_places',
            'provider_vehicle_scrap_businesses',
            'provider_ambulance_services',
            'provider_rental_services',
            'provider_tyre_repair_businesses',
            'provider_vehicle_care_businesses',
            'provider_parking_businesses',
            'provider_accessories_businesses',
        ];

        foreach ($tables as $table) {
            if (Schema::hasTable($table) && Schema::hasColumn($table, 'branch_id')) {
                Schema::table($table, function (Blueprint $tableBlueprint) {
                    $tableBlueprint->dropColumn('branch_id');
                });
            }
        }
    }
};
