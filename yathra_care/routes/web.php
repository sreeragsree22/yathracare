<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\SuperAdmin\AuthController;
use App\Http\Controllers\SuperAdmin\DashboardController;
use App\Http\Controllers\SuperAdmin\CategoryController;
use App\Http\Controllers\SuperAdmin\BrandController;
use App\Http\Controllers\SuperAdmin\VehicleTypeController;
use App\Http\Controllers\SuperAdmin\ServiceController;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "web" middleware group. Make something great!
|
*/


Route::get('/', function () {
    return view('welcome');
});

Route::get('/', [AuthController::class, 'login'])->name('login');
Route::post('/superadmin/login', [AuthController::class, 'postLogin'])->name('login.post');

Route::get('/superadmin/register', [AuthController::class, 'register'])->name('register');
Route::post('/superadmin/register', [AuthController::class, 'postRegister']);

Route::get('/captcha', [AuthController::class, 'getCaptcha'])->name('captcha');
Route::post('/superadmin/logout', [AuthController::class, 'logout'])->name('logout');

Route::middleware(['auth', \App\Http\Middleware\CheckSuperAdmin::class])->prefix('superadmin')->group(function () {
    Route::get('/dashboard', [DashboardController::class, 'dashboard'])->name('dashboard');
    Route::get('/layout', [DashboardController::class, 'superadmin_layout'])->name('superadmin_layout');

    // Brand Routes
    Route::get('/brand', [BrandController::class, 'brand'])->name('brand.index');
    Route::post('/brand/store', [BrandController::class, 'brandStore'])->name('brand.store');
    Route::get('/brand/{id}/edit', [BrandController::class, 'brandEdit'])->name('brand.edit');
    Route::post('/brand/{id}/update', [BrandController::class, 'brandUpdate'])->name('brand.update');
    Route::post('/brand/{id}/delete', [BrandController::class, 'brandDelete'])->name('brand.delete');

    // Category Routes
    Route::get('/category', [CategoryController::class, 'category'])->name('category.index');
    Route::post('/category/store', [CategoryController::class, 'categoryStore'])->name('category.store');
    Route::get('/category/{id}/edit', [CategoryController::class, 'categoryEdit'])->name('category.edit');
    Route::post('/category/{id}/update', [CategoryController::class, 'categoryUpdate'])->name('category.update');
    Route::post('/category/{id}/delete', [CategoryController::class, 'categoryDelete'])->name('category.delete');

    // Subcategory Routes
    Route::get('/subcategory', [CategoryController::class, 'subcategory'])->name('subcategory.index');
    Route::post('/subcategory/store', [CategoryController::class, 'subcategoryStore'])->name('subcategory.store');
    Route::get('/subcategory/{id}/edit', [CategoryController::class, 'subcategoryEdit'])->name('subcategory.edit');
    Route::post('/subcategory/{id}/update', [CategoryController::class, 'subcategoryUpdate'])->name('subcategory.update');
    Route::post('/subcategory/{id}/delete', [CategoryController::class, 'subcategoryDelete'])->name('subcategory.delete');

    // Vehicle Type Routes
    Route::get('/vehicle-type', [VehicleTypeController::class, 'vehicleType'])->name('vehicle-type.index');
    Route::post('/vehicle-type/store', [VehicleTypeController::class, 'vehicleTypeStore'])->name('vehicle-type.store');
    Route::get('/vehicle-type/{id}/edit', [VehicleTypeController::class, 'vehicleTypeEdit'])->name('vehicle-type.edit');
    Route::post('/vehicle-type/{id}/update', [VehicleTypeController::class, 'vehicleTypeUpdate'])->name('vehicle-type.update');
    Route::post('/vehicle-type/{id}/delete', [VehicleTypeController::class, 'vehicleTypeDelete'])->name('vehicle-type.delete');

    // Service Routes
    Route::get('/service', [\App\Http\Controllers\SuperAdmin\ServiceController::class, 'service'])->name('service.index');
    Route::post('/service/store', [\App\Http\Controllers\SuperAdmin\ServiceController::class, 'serviceStore'])->name('service.store');
    Route::get('/service/{id}/edit', [\App\Http\Controllers\SuperAdmin\ServiceController::class, 'serviceEdit'])->name('service.edit');
    Route::post('/service/{id}/update', [\App\Http\Controllers\SuperAdmin\ServiceController::class, 'serviceUpdate'])->name('service.update');
    Route::post('/service/{id}/delete', [\App\Http\Controllers\SuperAdmin\ServiceController::class, 'serviceDelete'])->name('service.delete');

    // Promotional Slider Banners & Ads Routes (Super Admin)
    Route::get('/banner', [\App\Http\Controllers\SuperAdmin\BannerAdController::class, 'index'])->name('banner.index');
    Route::post('/banner/store', [\App\Http\Controllers\SuperAdmin\BannerAdController::class, 'store'])->name('banner.store');
    Route::get('/banner/{id}/edit', [\App\Http\Controllers\SuperAdmin\BannerAdController::class, 'edit'])->name('banner.edit');
    Route::post('/banner/{id}/update', [\App\Http\Controllers\SuperAdmin\BannerAdController::class, 'update'])->name('banner.update');
    Route::post('/banner/{id}/delete', [\App\Http\Controllers\SuperAdmin\BannerAdController::class, 'destroy'])->name('banner.delete');

    // Demo Videos Routes (Super Admin)
    Route::get('/demo-video', [\App\Http\Controllers\SuperAdmin\DemoVideoController::class, 'index'])->name('demo-video.index');
    Route::post('/demo-video/store', [\App\Http\Controllers\SuperAdmin\DemoVideoController::class, 'store'])->name('demo-video.store');
    Route::get('/demo-video/{id}/edit', [\App\Http\Controllers\SuperAdmin\DemoVideoController::class, 'edit'])->name('demo-video.edit');
    Route::post('/demo-video/{id}/update', [\App\Http\Controllers\SuperAdmin\DemoVideoController::class, 'update'])->name('demo-video.update');
    Route::post('/demo-video/{id}/delete', [\App\Http\Controllers\SuperAdmin\DemoVideoController::class, 'destroy'])->name('demo-video.delete');

    // Provider Management Routes
    Route::get('/provider', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'index'])->name('provider.index');
    Route::post('/provider/store', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'store'])->name('provider.store');
    Route::get('/provider/pending', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'pending'])->name('provider.pending');
    Route::get('/provider/media', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'serveMedia'])->name('provider.media');
    Route::get('/provider/{id}', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'show'])->name('provider.show');
    Route::post('/provider/{id}/status', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'updateStatus'])->name('provider.status.update');
    Route::post('/provider/{id}/assign-business', [\App\Http\Controllers\SuperAdmin\ProviderController::class, 'assignBusinessTypes'])->name('provider.assign.business');

    // Mechanic Management Routes
    Route::get('/mechanic', [\App\Http\Controllers\SuperAdmin\MechanicController::class, 'index'])->name('mechanic.index');
    Route::get('/mechanic/{id}', [\App\Http\Controllers\SuperAdmin\MechanicController::class, 'show'])->name('mechanic.show');
    Route::post('/mechanic/{id}/status', [\App\Http\Controllers\SuperAdmin\MechanicController::class, 'updateStatus'])->name('mechanic.status.update');
});

/*
|--------------------------------------------------------------------------
| Public Storage Fallback Route for LiteSpeed / Shared Hosting
|--------------------------------------------------------------------------
| Serves uploaded storage files reliably across symlinked and non-symlinked
| environments (e.g. /public/storage/..., /storage/..., /storage/app/public/...)
*/
Route::get('/storage/{filepath}', function ($filepath) {
    // Prevent directory traversal attacks
    if (str_contains($filepath, '..')) {
        abort(403);
    }

    $possiblePaths = [
        storage_path('app/public/' . $filepath),
        storage_path('app/' . $filepath),
        public_path('storage/' . $filepath),
    ];

    foreach ($possiblePaths as $path) {
        if (file_exists($path) && is_file($path)) {
            $mimeType = mime_content_type($path) ?: 'application/octet-stream';
            return response()->file($path, [
                'Content-Type' => $mimeType,
                'Cache-Control' => 'public, max-age=604800',
                'Access-Control-Allow-Origin' => '*',
            ]);
        }
    }

    abort(404, 'File not found on storage.');
})->where('filepath', '.*');

