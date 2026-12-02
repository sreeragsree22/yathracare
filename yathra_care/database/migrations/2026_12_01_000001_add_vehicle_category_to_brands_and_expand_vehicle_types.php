<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (Schema::hasTable('brands') && !Schema::hasColumn('brands', 'vehicle_category')) {
            Schema::table('brands', function (Blueprint $table) {
                $table->string('vehicle_category', 100)->default('Cars & SUVs')->after('name');
                $table->index('vehicle_category', 'brands_vehicle_category_index');
            });
        }

        if (Schema::hasTable('vehicle_types')) {
            Schema::table('vehicle_types', function (Blueprint $table) {
                $table->string('name', 100)->change();
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasTable('brands') && Schema::hasColumn('brands', 'vehicle_category')) {
            Schema::table('brands', function (Blueprint $table) {
                $table->dropIndex('brands_vehicle_category_index');
                $table->dropColumn('vehicle_category');
            });
        }

        if (Schema::hasTable('vehicle_types')) {
            Schema::table('vehicle_types', function (Blueprint $table) {
                $table->string('name', 30)->change();
            });
        }
    }
};
