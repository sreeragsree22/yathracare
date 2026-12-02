<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\ProviderLocation;

$branches = ProviderLocation::where('status', 'ACTIVE')->get();
echo "Active branches: " . $branches->count() . PHP_EOL;
foreach ($branches as $b) {
    $enabled = $b->enabled_service_category_ids;
    if (is_string($enabled)) $enabled = json_decode($enabled, true);
    if (is_array($enabled)) {
        if (in_array('market_place', $enabled) || in_array('marketplace', $enabled)) {
            echo "Branch {$b->branch_id} (ID {$b->id}, Provider {$b->provider_id}): " . json_encode($enabled) . PHP_EOL;
        }
    }
}
