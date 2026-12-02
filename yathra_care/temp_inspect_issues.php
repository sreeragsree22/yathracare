<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

echo "=== TAXI SERVICES ===\n";
echo "Columns: " . json_encode(Schema::getColumnListing('provider_taxi_services')) . "\n";
$taxis = DB::table('provider_taxi_services')->get();
echo "Count: " . count($taxis) . "\n";
foreach ($taxis as $t) {
    echo json_encode($t, JSON_PRETTY_PRINT) . "\n";
}

echo "\n=== EV CHARGING ===\n";
echo "Columns: " . json_encode(Schema::getColumnListing('provider_ev_charging_businesses')) . "\n";
$evs = DB::table('provider_ev_charging_businesses')->get();
echo "Count: " . count($evs) . "\n";
foreach ($evs as $e) {
    echo json_encode($e, JSON_PRETTY_PRINT) . "\n";
}

echo "\n=== RENTAL SERVICES ===\n";
echo "Columns: " . json_encode(Schema::getColumnListing('provider_rental_services')) . "\n";
$rentals = DB::table('provider_rental_services')->get();
echo "Count: " . count($rentals) . "\n";
foreach ($rentals as $r) {
    echo json_encode($r, JSON_PRETTY_PRINT) . "\n";
}
