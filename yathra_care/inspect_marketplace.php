<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use App\Models\ProviderMarketPlace;

$model = new ProviderMarketPlace();
echo 'Table: ' . $model->getTable() . PHP_EOL;
$cols = DB::getSchemaBuilder()->getColumnListing($model->getTable());
echo 'Columns: ' . implode(', ', $cols) . PHP_EOL;

$rows = DB::table($model->getTable())->get();
echo 'Total rows: ' . $rows->count() . PHP_EOL;
foreach ($rows as $r) {
    echo json_encode($r, JSON_PRETTY_PRINT) . PHP_EOL;
}
