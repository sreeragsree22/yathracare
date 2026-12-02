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
        Schema::create('provider_business_assignments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('provider_id')->constrained('providers')->onDelete('cascade');
            $table->string('business_type_slug');
            $table->string('assigned_by')->nullable()->comment('superadmin user id or email');
            $table->timestamps();

            $table->unique(['provider_id', 'business_type_slug'], 'pba_provider_business_unique');
        });

        Schema::create('provider_ratings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('provider_id')->constrained('providers')->onDelete('cascade');
            $table->foreignId('customer_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('customer_name')->nullable();
            $table->string('booking_reference')->nullable();
            $table->unsignedTinyInteger('rating')->comment('Rating from 1 to 10');
            $table->text('review_text')->nullable();
            $table->timestamps();

            $table->index(['provider_id', 'rating']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('provider_ratings');
        Schema::dropIfExists('provider_business_assignments');
    }
};
