<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\ProviderLocation;

$branches = ProviderLocation::all();
echo "Total branches: " . $branches->count() . PHP_EOL;
$allEnabled = [];
foreach ($branches as $b) {
    $enabled = $b->enabled_service_category_ids;
    if (is_string($enabled)) $enabled = json_decode($enabled, true);
    if (is_array($enabled)) {
        foreach ($enabled as $c) {
            $allEnabled[$c] = ($allEnabled[$c] ?? 0) + 1;
        }
    }
}
echo "All enabled categories across all branches: " . json_encode($allEnabled, JSON_PRETTY_PRINT) . PHP_EOL;
