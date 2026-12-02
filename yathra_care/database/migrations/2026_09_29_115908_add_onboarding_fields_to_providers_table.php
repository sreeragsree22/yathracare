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
        Schema::table('providers', function (Blueprint $table) {
            $table->json('business_types')->nullable()->after('business_name');
            $table->json('main_photos')->nullable();
            $table->json('work_photos')->nullable();
            $table->json('staff_availability')->nullable();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('providers', function (Blueprint $table) {
            $table->dropColumn(['business_types', 'main_photos', 'work_photos', 'staff_availability']);
        });
    }
};
