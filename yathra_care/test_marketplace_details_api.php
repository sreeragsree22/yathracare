<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Http\Request;
use App\Http\Controllers\Api\UserApiController;

$controller = app(UserApiController::class);

echo "=== GET /api/user/services/market_place/details/branch_1792744686_333 ===" . PHP_EOL;
$request = Request::create('/api/user/services/market_place/details/branch_1792744686_333', 'GET');
$response = $controller->getServiceDetails($request, 'market_place', 'branch_1792744686_333');
echo "Status: " . $response->getStatusCode() . PHP_EOL;
$content = json_decode($response->getContent(), true);
echo json_encode($content, JSON_PRETTY_PRINT) . PHP_EOL;

echo PHP_EOL . "=== GET /api/user/services/marketplace/details/branch_1792744686_333 ===" . PHP_EOL;
$request2 = Request::create('/api/user/services/marketplace/details/branch_1792744686_333', 'GET');
$response2 = $controller->getServiceDetails($request2, 'marketplace', 'branch_1792744686_333');
echo "Status: " . $response2->getStatusCode() . PHP_EOL;
$content2 = json_decode($response2->getContent(), true);
echo json_encode($content2, JSON_PRETTY_PRINT) . PHP_EOL;
