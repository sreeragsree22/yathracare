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
        Schema::table('mechanics', function (Blueprint $table) {
            $table->string('contact_number')->nullable()->after('mobile_number');
            $table->string('whatsapp_number')->nullable()->after('contact_number');
            $table->string('work_area_name')->nullable()->after('address');
            $table->decimal('latitude', 10, 8)->nullable()->after('work_area_name');
            $table->decimal('longitude', 11, 8)->nullable()->after('latitude');
            $table->json('specialization_data')->nullable()->after('about_me');
        });

        Schema::table('drivers', function (Blueprint $table) {
            $table->string('contact_number')->nullable()->after('mobile_number');
            $table->string('whatsapp_number')->nullable()->after('contact_number');
            $table->string('age')->nullable()->after('email_address');
            $table->string('work_area_name')->nullable()->after('address');
            $table->decimal('latitude', 10, 8)->nullable()->after('work_area_name');
            $table->decimal('longitude', 11, 8)->nullable()->after('latitude');
            $table->json('services_offered')->nullable()->after('brands_experienced');
            $table->json('vehicle_categories')->nullable()->after('services_offered');
            $table->boolean('safe_and_trusted')->default(true)->after('vehicle_categories');
            $table->boolean('on_time_service')->default(true)->after('safe_and_trusted');
            $table->boolean('clean_and_hygiene')->default(true)->after('on_time_service');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('mechanics', function (Blueprint $table) {
            $table->dropColumn([
                'contact_number',
                'whatsapp_number',
                'work_area_name',
                'latitude',
                'longitude',
                'specialization_data',
            ]);
        });

        Schema::table('drivers', function (Blueprint $table) {
            $table->dropColumn([
                'contact_number',
                'whatsapp_number',
                'age',
                'work_area_name',
                'latitude',
                'longitude',
                'services_offered',
                'vehicle_categories',
                'safe_and_trusted',
                'on_time_service',
                'clean_and_hygiene',
            ]);
        });
    }
};
