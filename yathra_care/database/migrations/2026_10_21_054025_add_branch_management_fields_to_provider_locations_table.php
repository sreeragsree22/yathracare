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
        Schema::table('provider_locations', function (Blueprint $table) {
            $table->string('branch_id')->nullable()->index()->after('id');
            $table->string('landmark')->nullable()->after('address');
            $table->string('contact_number')->nullable()->after('longitude');
            $table->string('whatsapp_number')->nullable()->after('contact_number');
            $table->string('working_days')->nullable()->default('Mon-Sun')->after('whatsapp_number');
            $table->string('working_hours')->nullable()->default('09:00 AM - 09:00 PM')->after('working_days');
            $table->json('enabled_service_category_ids')->nullable()->after('is_primary');
            $table->boolean('is_document_verified')->default(false)->after('enabled_service_category_ids');
            $table->string('status')->default('ACTIVE')->after('is_document_verified');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('provider_locations', function (Blueprint $table) {
            $table->dropColumn([
                'branch_id',
                'landmark',
                'contact_number',
                'whatsapp_number',
                'working_days',
                'working_hours',
                'enabled_service_category_ids',
                'is_document_verified',
                'status',
            ]);
        });
    }
};
