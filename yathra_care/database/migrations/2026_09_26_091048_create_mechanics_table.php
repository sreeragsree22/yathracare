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
        Schema::create('mechanics', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('full_name');
            $table->string('mobile_number');
            $table->string('email_address')->nullable();
            $table->string('gender')->nullable();
            $table->text('address')->nullable();
            $table->string('id_number')->nullable();
            $table->json('languages')->nullable();
            $table->boolean('owns_vehicle')->default(false);
            $table->text('about_me')->nullable();
            $table->string('profile_image')->nullable();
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
        Schema::dropIfExists('mechanics');
    }
};
