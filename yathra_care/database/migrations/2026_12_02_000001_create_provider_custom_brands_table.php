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
        if (!Schema::hasTable('provider_custom_brands')) {
            Schema::create('provider_custom_brands', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('provider_id')->nullable()->constrained('providers')->nullOnDelete();
                $table->string('name', 80);
                $table->string('normalized_name', 100)->index('pcb_normalized_name_idx');
                $table->string('vehicle_category', 100)->default('Cars & SUVs')->index('pcb_vehicle_category_idx');
                $table->string('status', 20)->default('pending')->index('pcb_status_idx');
                $table->foreignId('promoted_brand_id')->nullable()->constrained('brands')->nullOnDelete();
                $table->timestamps();

                $table->unique(['user_id', 'vehicle_category', 'normalized_name'], 'pcb_user_cat_norm_unique');
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('provider_custom_brands');
    }
};
