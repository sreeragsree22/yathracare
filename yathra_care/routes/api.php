<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProviderAuthController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

// Public Vehicle Brands Catalog (Category-wise for Provider & User apps)
Route::get('/vehicle-brands/catalog', [\App\Http\Controllers\Api\UserApiController::class, 'getVehicleBrandCatalog']);

// OTP Authentication Routes
Route::post('/auth/send-otp', [ProviderAuthController::class, 'sendOtp']);
Route::post('/auth/verify-otp', [ProviderAuthController::class, 'verifyOtp']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/provider/auth/logout', [ProviderAuthController::class, 'logout']);
    Route::get('/provider/profile', [ProviderAuthController::class, 'profile']);
    Route::get('/provider/status', [ProviderAuthController::class, 'status']);
    
    // Provider Dashboard Routes
    Route::get('/provider/dashboard', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'index']);
    Route::get('/provider/dashboard/services', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'services']);
    Route::delete('/provider/dashboard/services/{id}', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'destroyService']);
    Route::delete('/provider/services/{id}', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'destroyService']);
    Route::get('/provider/dashboard/branches', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'branches']);
    Route::get('/provider/dashboard/rewards', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'rewards']);
    Route::get('/provider/dashboard/reviews', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'reviews']);
    Route::post('/provider/dashboard/reviews/{id}/reply', [\App\Http\Controllers\Api\ProviderDashboardController::class, 'replyReview']);

    // Services
    Route::get('/services/categories', [\App\Http\Controllers\Api\ServiceController::class, 'getCategories']);
    Route::get('/services/category/{categoryId}', [\App\Http\Controllers\Api\ServiceController::class, 'getServicesByCategory']);

    // Provider Custom Vehicle Brands & Authenticated Category Catalog
    Route::prefix('provider/vehicle-brands')->group(function () {
        Route::get('/catalog', [\App\Http\Controllers\Api\ProviderCustomBrandController::class, 'catalog']);
        Route::get('/custom', [\App\Http\Controllers\Api\ProviderCustomBrandController::class, 'index']);
        Route::post('/custom', [\App\Http\Controllers\Api\ProviderCustomBrandController::class, 'store']);
    });

    // Legacy fallback (removed)
    Route::post('/provider/onboarding/mechanic', [\App\Http\Controllers\Api\MechanicOnboardingController::class, 'submitDetails']);

    // Driver Endpoints
    Route::get('/driver/dashboard', [\App\Http\Controllers\Api\DriverController::class, 'dashboard'])
        ->middleware(\App\Http\Middleware\CheckProviderApproval::class);
    Route::get('/driver/profile', [\App\Http\Controllers\Api\DriverController::class, 'profile']);
    Route::post('/driver/profile', [\App\Http\Controllers\Api\DriverController::class, 'updateProfile']);
    Route::post('/driver/status', [\App\Http\Controllers\Api\DriverController::class, 'updateStatus'])
        ->middleware(\App\Http\Middleware\CheckProviderApproval::class);

    // Mechanic Endpoints
    Route::get('/mechanic/dashboard', [\App\Http\Controllers\Api\MechanicController::class, 'dashboard'])
        ->middleware(\App\Http\Middleware\CheckProviderApproval::class);
    Route::get('/mechanic/profile', [\App\Http\Controllers\Api\MechanicController::class, 'profile']);
    Route::post('/mechanic/profile', [\App\Http\Controllers\Api\MechanicController::class, 'updateProfile']);
    Route::post('/mechanic/specialization', [\App\Http\Controllers\Api\MechanicController::class, 'updateSpecialization']);
    Route::post('/mechanic/status', [\App\Http\Controllers\Api\MechanicController::class, 'updateStatus'])
        ->middleware(\App\Http\Middleware\CheckProviderApproval::class);
    
    // Onboarding Endpoints (New Flutter Flow)
    Route::get('/onboarding/business-types', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'getBusinessTypes']);
    Route::post('/onboarding/select-business-type', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'selectBusinessType']);
    Route::post('/onboarding/business-details', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'submitBusinessDetails']);
    Route::get('/onboarding/service-catalog', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'getServiceCatalog']);
    Route::post('/onboarding/services-photos', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'submitServicesPhotos']);
    Route::post('/onboarding/staff-availability', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'submitStaffAvailability']);
    Route::get('/onboarding/staff-availability', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'getStaffAvailability']);
    Route::post('/onboarding/documents', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'uploadDocuments']);
    Route::get('/onboarding/complete', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'getOnboardingComplete']);
    Route::post('/onboarding/complete', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'completeOnboarding']);
    Route::put('/onboarding/complete', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'updateOnboardingComplete']);
    Route::patch('/onboarding/complete', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'updateOnboardingComplete']);

    // Branch Management Routes
    Route::prefix('provider/branches')->group(function () {
        Route::get('/', [\App\Http\Controllers\Api\BranchController::class, 'index']);
        Route::post('/', [\App\Http\Controllers\Api\BranchController::class, 'store']);
        Route::get('/{id}', [\App\Http\Controllers\Api\BranchController::class, 'show']);
        Route::put('/{id}', [\App\Http\Controllers\Api\BranchController::class, 'update']);
        Route::post('/{id}', [\App\Http\Controllers\Api\BranchController::class, 'update']);
        Route::post('/{id}/primary', [\App\Http\Controllers\Api\BranchController::class, 'setPrimary']);
        Route::delete('/{id}', [\App\Http\Controllers\Api\BranchController::class, 'destroy']);
    });

        Route::post('/onboarding/workshop', [\App\Http\Controllers\Api\WorkshopOnboardingController::class, 'submitDetails']);
        Route::get('/onboarding/workshop', [\App\Http\Controllers\Api\WorkshopOnboardingController::class, 'show']);
    Route::post('/onboarding/fuel', [\App\Http\Controllers\Api\FuelOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/fuel', [\App\Http\Controllers\Api\FuelOnboardingController::class, 'show']);
    Route::post('/onboarding/taxi-service', [\App\Http\Controllers\Api\TaxiServiceOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/taxi-service', [\App\Http\Controllers\Api\TaxiServiceOnboardingController::class, 'show']);
    Route::post('/onboarding/doorstep-service', [\App\Http\Controllers\Api\DoorstepServiceOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/doorstep-service', [\App\Http\Controllers\Api\DoorstepServiceOnboardingController::class, 'show']);
    Route::post('/onboarding/towing', [\App\Http\Controllers\Api\TowingOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/towing', [\App\Http\Controllers\Api\TowingOnboardingController::class, 'show']);
    Route::post('/onboarding/service-station', [\App\Http\Controllers\Api\ServiceStationOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/service-station', [\App\Http\Controllers\Api\ServiceStationOnboardingController::class, 'show']);
    Route::post('/onboarding/ev-charging', [\App\Http\Controllers\Api\EvChargingOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/ev-charging', [\App\Http\Controllers\Api\EvChargingOnboardingController::class, 'show']);
    Route::post('/onboarding/vehicle-detailing', [\App\Http\Controllers\Api\VehicleDetailingOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/vehicle-detailing', [\App\Http\Controllers\Api\VehicleDetailingOnboardingController::class, 'show']);
    Route::post('/onboarding/pollution-check', [\App\Http\Controllers\Api\PollutionCheckOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/pollution-check', [\App\Http\Controllers\Api\PollutionCheckOnboardingController::class, 'show']);
    Route::post('/onboarding/market-place', [\App\Http\Controllers\Api\MarketPlaceOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/market-place', [\App\Http\Controllers\Api\MarketPlaceOnboardingController::class, 'show']);
    Route::post('/onboarding/vehicle-scrap', [\App\Http\Controllers\Api\VehicleScrapOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/vehicle-scrap', [\App\Http\Controllers\Api\VehicleScrapOnboardingController::class, 'show']);
    Route::post('/onboarding/ambulance', [\App\Http\Controllers\Api\AmbulanceOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/ambulance', [\App\Http\Controllers\Api\AmbulanceOnboardingController::class, 'show']);
    Route::post('/onboarding/rental', [\App\Http\Controllers\Api\RentalOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/rental', [\App\Http\Controllers\Api\RentalOnboardingController::class, 'show']);
    Route::post('/onboarding/tyre-repair', [\App\Http\Controllers\Api\TyreRepairOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/tyre-repair', [\App\Http\Controllers\Api\TyreRepairOnboardingController::class, 'show']);
    Route::post('/onboarding/vehicle-care', [\App\Http\Controllers\Api\VehicleCareOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/vehicle-care', [\App\Http\Controllers\Api\VehicleCareOnboardingController::class, 'show']);
    Route::post('/onboarding/parking', [\App\Http\Controllers\Api\ParkingOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/parking', [\App\Http\Controllers\Api\ParkingOnboardingController::class, 'show']);
    Route::post('/onboarding/accessories', [\App\Http\Controllers\Api\AccessoriesOnboardingController::class, 'submitDetails']);
    Route::get('/onboarding/accessories', [\App\Http\Controllers\Api\AccessoriesOnboardingController::class, 'show']);

    Route::get('/onboarding/services-photos', [\App\Http\Controllers\Api\ProviderOnboardingController::class, 'getServicesPhotos']);

    // Business Specific Endpoints
    Route::prefix('workshop')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\WorkshopController::class, 'completeOnboarding']);
    });
    Route::prefix('fuel')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\FuelController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\FuelController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\FuelController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\FuelController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\FuelController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\FuelController::class, 'completeOnboarding']);
    });
    Route::prefix('taxi-service')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\TaxiServiceController::class, 'completeOnboarding']);
    });
    Route::prefix('doorstep-service')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\DoorstepServiceController::class, 'completeOnboarding']);
    });
    Route::prefix('towing')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\TowingController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\TowingController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\TowingController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\TowingController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\TowingController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\TowingController::class, 'completeOnboarding']);
    });
    Route::prefix('service-station')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\ServiceStationController::class, 'completeOnboarding']);
    });
    Route::prefix('ev-charging')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\EvChargingController::class, 'completeOnboarding']);
    });
    Route::prefix('vehicle-detailing')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\VehicleDetailingController::class, 'completeOnboarding']);
    });
    Route::prefix('pollution-check')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\PollutionCheckController::class, 'completeOnboarding']);
    });
    Route::prefix('market-place')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\MarketPlaceController::class, 'completeOnboarding']);
    });
    Route::prefix('vehicle-scrap')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\VehicleScrapController::class, 'completeOnboarding']);
    });
    Route::prefix('ambulance')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\AmbulanceController::class, 'completeOnboarding']);
    });
    Route::prefix('rental')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\RentalController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\RentalController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\RentalController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\RentalController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\RentalController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\RentalController::class, 'completeOnboarding']);
    });
    Route::prefix('tyre-repair')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\TyreRepairController::class, 'completeOnboarding']);
    });
    Route::prefix('vehicle-care')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\VehicleCareController::class, 'completeOnboarding']);
    });
    Route::prefix('parking')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\ParkingController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\ParkingController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\ParkingController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\ParkingController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\ParkingController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\ParkingController::class, 'completeOnboarding']);
    });
    Route::prefix('accessories')->group(function () {
        Route::get('/business-details', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'getBusinessDetails']);
        Route::post('/business-details', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'submitBusinessDetails']);
        Route::post('/services-photos', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'submitServicesPhotos']);
        Route::post('/staff-availability', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'submitStaffAvailability']);
        Route::post('/documents', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'uploadDocuments']);
        Route::post('/complete', [\App\Http\Controllers\Api\Business\AccessoriesController::class, 'completeOnboarding']);
    });

});

// Customer Review & Rating Routes
Route::get('/providers/{providerId}/reviews', [\App\Http\Controllers\Api\CustomerReviewController::class, 'index']);
Route::post('/providers/{providerId}/reviews', [\App\Http\Controllers\Api\CustomerReviewController::class, 'store']);

// User App Dedicated Endpoints
Route::prefix('user')->group(function () {
    Route::post('/auth/send-otp', [\App\Http\Controllers\Api\UserApiController::class, 'sendOtp']);
    Route::post('/auth/verify-otp', [\App\Http\Controllers\Api\UserApiController::class, 'verifyOtp']);

    // Public Foundations & Discovery
    Route::get('/banners', [\App\Http\Controllers\Api\UserApiController::class, 'getBanners']);
    Route::get('/brands', [\App\Http\Controllers\Api\UserApiController::class, 'getBrands']);
    Route::get('/brands/{brand_slug}/service-centres', [\App\Http\Controllers\Api\UserApiController::class, 'getBrandServiceCentres']);
    Route::get('/demo-videos', [\App\Http\Controllers\Api\UserApiController::class, 'getDemoVideos']);
    Route::get('/help-centre', [\App\Http\Controllers\Api\UserApiController::class, 'getHelpCentre']);
    Route::get('/faq', [\App\Http\Controllers\Api\UserApiController::class, 'getHelpCentre']);
    Route::get('/support', [\App\Http\Controllers\Api\UserApiController::class, 'getHelpCentre']);

    Route::get('/services/categories', [\App\Http\Controllers\Api\UserApiController::class, 'getCategories']);
    Route::get('/services/{category}/list', [\App\Http\Controllers\Api\UserApiController::class, 'listServices']);
    Route::get('/services/{category}/details/{branchId}', [\App\Http\Controllers\Api\UserApiController::class, 'getServiceDetails']);
    Route::get('/branches/{branchId}/reviews', [\App\Http\Controllers\Api\UserApiController::class, 'getBranchReviews']);

    // Dedicated Mechanics & Drivers Discovery for User App
    Route::get('/mechanics/list', [\App\Http\Controllers\Api\UserApiController::class, 'listMechanics']);
    Route::get('/mechanics/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'getMechanicDetails']);
    Route::get('/drivers/list', [\App\Http\Controllers\Api\UserApiController::class, 'listDrivers']);
    Route::get('/drivers/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'getDriverDetails']);

    // Authenticated User Endpoints
    Route::middleware('auth:sanctum')->group(function () {
        // User Profile Management
        Route::get('/profile', [\App\Http\Controllers\Api\UserApiController::class, 'getProfile']);
        Route::post('/profile', [\App\Http\Controllers\Api\UserApiController::class, 'updateProfile']);

        // Saved Addresses Management
        Route::get('/addresses', [\App\Http\Controllers\Api\UserApiController::class, 'listAddresses']);
        Route::post('/addresses', [\App\Http\Controllers\Api\UserApiController::class, 'storeAddress']);
        Route::put('/addresses/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'updateAddress']);
        Route::delete('/addresses/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'destroyAddress']);

        // User Garage & Vehicles Management
        Route::get('/vehicles', [\App\Http\Controllers\Api\UserApiController::class, 'listVehicles']);
        Route::post('/vehicles', [\App\Http\Controllers\Api\UserApiController::class, 'storeVehicle']);
        Route::put('/vehicles/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'updateVehicle']);
        Route::delete('/vehicles/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'destroyVehicle']);

        // Vehicle Document Vault
        Route::get('/vehicles/{vehicleId}/documents', [\App\Http\Controllers\Api\UserApiController::class, 'listVehicleDocuments']);
        Route::post('/vehicles/{vehicleId}/documents', [\App\Http\Controllers\Api\UserApiController::class, 'storeVehicleDocument']);
        Route::delete('/documents/{documentId}', [\App\Http\Controllers\Api\UserApiController::class, 'destroyVehicleDocument']);

        // Notifications Management
        Route::get('/notifications', [\App\Http\Controllers\Api\UserApiController::class, 'listNotifications']);
        Route::post('/notifications/read-all', [\App\Http\Controllers\Api\UserApiController::class, 'markAllNotificationsAsRead']);
        Route::post('/notifications/{id}/read', [\App\Http\Controllers\Api\UserApiController::class, 'markNotificationAsRead']);

        // Reviews & Favorites
        Route::get('/reviews', [\App\Http\Controllers\Api\UserApiController::class, 'getUserReviews']);
        Route::post('/branches/{branchId}/reviews', [\App\Http\Controllers\Api\UserApiController::class, 'submitBranchReview']);
        Route::get('/favorites', [\App\Http\Controllers\Api\UserApiController::class, 'getFavorites']);
        Route::post('/favorites/toggle', [\App\Http\Controllers\Api\UserApiController::class, 'toggleFavorite']);

        // Emergency Contacts Management & SOS Emergency Trigger
        Route::get('/emergency-contacts', [\App\Http\Controllers\Api\UserApiController::class, 'listEmergencyContacts']);
        Route::post('/emergency-contacts', [\App\Http\Controllers\Api\UserApiController::class, 'storeEmergencyContact']);
        Route::put('/emergency-contacts/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'updateEmergencyContact']);
        Route::delete('/emergency-contacts/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'destroyEmergencyContact']);
        Route::post('/sos/trigger', [\App\Http\Controllers\Api\UserApiController::class, 'triggerSos']);
        Route::get('/sos/helplines', [\App\Http\Controllers\Api\UserApiController::class, 'getEmergencyServices']);

        // User Recently Viewed Services & History
        Route::get('/recently-viewed', [\App\Http\Controllers\Api\UserApiController::class, 'getRecentlyViewed']);
        Route::post('/recently-viewed', [\App\Http\Controllers\Api\UserApiController::class, 'recordRecentlyViewed']);
        Route::delete('/recently-viewed', [\App\Http\Controllers\Api\UserApiController::class, 'clearRecentlyViewed']);

        // Notification & Communication Preferences
        Route::get('/preferences/notifications', [\App\Http\Controllers\Api\UserApiController::class, 'getNotificationPreferences']);
        Route::post('/preferences/notifications', [\App\Http\Controllers\Api\UserApiController::class, 'updateNotificationPreferences']);
        Route::put('/preferences/notifications', [\App\Http\Controllers\Api\UserApiController::class, 'updateNotificationPreferences']);

        // Service Booking & Activity History
        Route::get('/service-history', [\App\Http\Controllers\Api\UserApiController::class, 'listServiceHistory']);
        Route::get('/service-history/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'getServiceHistoryDetails']);
        Route::get('/bookings', [\App\Http\Controllers\Api\UserApiController::class, 'listServiceHistory']);
        Route::get('/bookings/{id}', [\App\Http\Controllers\Api\UserApiController::class, 'getServiceHistoryDetails']);

        // User Session & Account Termination
        Route::post('/auth/logout', [\App\Http\Controllers\Api\UserApiController::class, 'logout']);
        Route::delete('/account', [\App\Http\Controllers\Api\UserApiController::class, 'deleteAccount']);
        Route::post('/account/delete', [\App\Http\Controllers\Api\UserApiController::class, 'deleteAccount']);
    });
});

// Super Admin APIs for Provider Management, Approval & Business Assignment Flow
Route::middleware(['auth:sanctum', \App\Http\Middleware\CheckSuperAdmin::class])->prefix('superadmin')->group(function () {
    Route::get('/dashboard', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'dashboardMetrics']);
    Route::get('/providers', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'index']);
    Route::post('/providers', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'storeProvider']);
    Route::get('/providers/pending', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'pendingProviders']);
    Route::get('/providers/{id}', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'providerDetails']);
    Route::post('/providers/{id}/status', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'updateProviderStatus']);
    Route::post('/providers/{id}/assign-business', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'assignBusinessTypes']);
    Route::post('/documents/{documentId}/verify', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'verifyDocument']);

    // Promotional Slider Banners & Ads Management (Super Admin API)
    Route::get('/banners', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'listBanners']);
    Route::post('/banners', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'storeBanner']);
    Route::post('/banners/{id}', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'updateBanner']);
    Route::delete('/banners/{id}', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'destroyBanner']);

    // Demo Videos Management (Super Admin API)
    Route::get('/demo-videos', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'listDemoVideos']);
    Route::post('/demo-videos', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'storeDemoVideo']);
    Route::post('/demo-videos/{id}', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'updateDemoVideo']);
    Route::delete('/demo-videos/{id}', [\App\Http\Controllers\Api\SuperAdminApiController::class, 'destroyDemoVideo']);

    // Dynamic Business Architecture Admin Routes
    Route::prefix('dynamic-business')->group(function () {
        Route::get('types', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'indexTypes']);
        Route::post('types', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'storeType']);
        Route::post('types/{id}', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'updateType']);
        
        Route::get('types/{typeId}/fields', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'indexFields']);
        Route::post('types/{typeId}/fields', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'storeField']);
        
        Route::get('fields/{fieldId}/options', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'indexOptions']);
        Route::post('fields/{fieldId}/options', [\App\Http\Controllers\Api\SuperAdmin\DynamicBusinessCatalogController::class, 'storeOption']);
    });
});
