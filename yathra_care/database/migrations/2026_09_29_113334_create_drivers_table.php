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
        Schema::create('drivers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('full_name');
            $table->string('mobile_number');
            $table->string('email_address')->nullable();
            $table->string('gender')->nullable();
            $table->text('address')->nullable();
            $table->string('id_number')->nullable();
            $table->string('years_of_experience')->nullable();
            $table->string('availability')->nullable();
            $table->json('languages')->nullable();
            $table->json('brands_experienced')->nullable();
            $table->text('about_me')->nullable();
            $table->string('profile_image_path')->nullable();
            $table->boolean('is_online')->default(false);
            $table->enum('status', ['DRAFT', 'UNDER_REVIEW', 'APPROVED', 'REJECTED', 'SUSPENDED'])->default('DRAFT');
            $table->text('rejection_reason')->nullable();
            $table->timestamps();
            $table->softDeletes();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('drivers');
    }
};
