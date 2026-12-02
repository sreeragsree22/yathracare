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
        if (Schema::hasTable('provider_ratings')) {
            Schema::table('provider_ratings', function (Blueprint $table) {
                if (!Schema::hasColumn('provider_ratings', 'branch_id')) {
                    $table->string('branch_id')->nullable()->after('provider_id')->index();
                }
                if (!Schema::hasColumn('provider_ratings', 'category_id')) {
                    $table->string('category_id')->nullable()->after('branch_id')->index();
                }
            });
        }

        if (!Schema::hasTable('user_favorites')) {
            Schema::create('user_favorites', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('user_id')->index();
                $table->string('branch_id')->index();
                $table->string('category_id')->index();
                $table->timestamps();

                $table->unique(['user_id', 'branch_id', 'category_id']);
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasTable('provider_ratings')) {
            Schema::table('provider_ratings', function (Blueprint $table) {
                if (Schema::hasColumn('provider_ratings', 'category_id')) {
                    $table->dropColumn('category_id');
                }
                if (Schema::hasColumn('provider_ratings', 'branch_id')) {
                    $table->dropColumn('branch_id');
                }
            });
        }

        Schema::dropIfExists('user_favorites');
    }
};

