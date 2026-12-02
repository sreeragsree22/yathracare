<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('provider_service_stations', function (Blueprint $table) {
            $table->json('vehicles_supported')->nullable();
            $table->json('brands_supported')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('provider_service_stations', function (Blueprint $table) {
            $table->dropColumn(['vehicles_supported', 'brands_supported']);
        });
    }
};
