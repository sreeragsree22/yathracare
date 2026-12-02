<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('provider_dynamic_entries', function (Blueprint $table) {
            $table->id();
            $table->foreignId('provider_id')->constrained('providers')->cascadeOnDelete();
            $table->foreignId('business_type_id')->constrained('business_types')->cascadeOnDelete();
            $table->foreignId('business_type_field_id')->constrained('business_type_fields')->cascadeOnDelete();
            
            // value_json handles scalar, arrays, and structured objects
            $table->json('value_json')->nullable();
            $table->timestamps();
            
            // Only one entry per provider per field
            $table->unique(['provider_id', 'business_type_field_id'], 'prov_field_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('provider_dynamic_entries');
    }
};
