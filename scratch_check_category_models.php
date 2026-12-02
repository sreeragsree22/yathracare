<?php
require_once __DIR__ . '/yathra_care/vendor/autoload.php';
$app = require_once __DIR__ . '/yathra_care/bootstrap/app.php';
$kernel = $app->make('Illuminate\Contracts\Console\Kernel');
$kernel->bootstrap();

use Illuminate\Support\Facades\Schema;

$models = [
    'workshop' => \App\Models\ProviderWorkshop::class,
    'fuel' => \App\Models\ProviderFuelBusiness::class,
    'taxi_service' => \App\Models\ProviderTaxiService::class,
    'doorstep_service' => \App\Models\ProviderDoorstepService::class,
    'towing' => \App\Models\ProviderTowingService::class,
    'service_station' => \App\Models\ProviderServiceStation::class,
    'ev_charging' => \App\Models\ProviderEvChargingBusiness::class,
    'vehicle_detailing' => \App\Models\ProviderVehicleDetailingBusiness::class,
    'pollution_check' => \App\Models\ProviderPollutionCheckBusiness::class,
    'market_place' => \App\Models\ProviderMarketPlace::class,
    'vehicle_scrap' => \App\Models\ProviderVehicleScrapBusiness::class,
    'ambulance' => \App\Models\ProviderAmbulanceService::class,
    'rental' => \App\Models\ProviderRentalService::class,
    'tyre_repair' => \App\Models\ProviderTyreRepairBusiness::class,
    'vehicle_care' => \App\Models\ProviderVehicleCareBusiness::class,
    'parking' => \App\Models\ProviderParkingBusiness::class,
    'accessories' => \App\Models\ProviderAccessoriesBusiness::class,
];

foreach ($models as $cat => $class) {
    $inst = new $class;
    $table = $inst->getTable();
    $count = $class::count();
    $cols = Schema::getColumnListing($table);
    $hasBranchId = in_array('branch_id', $cols) ? 'YES' : 'NO';
    $hasProviderId = in_array('provider_id', $cols) ? 'YES' : 'NO';
    $hasStatus = in_array('status', $cols) ? 'YES' : 'NO';
    echo sprintf("%-20s | Table: %-32s | Count: %-3d | provider_id: %s | branch_id: %s | status: %s\n", 
        $cat, $table, $count, $hasProviderId, $hasBranchId, $hasStatus);
}
