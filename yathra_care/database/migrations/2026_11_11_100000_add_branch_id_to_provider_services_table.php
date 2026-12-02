<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('provider_services') && !Schema::hasColumn('provider_services', 'branch_id')) {
            Schema::table('provider_services', function (Blueprint $table) {
                $table->string('branch_id')->nullable()->after('provider_id')->index();
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('provider_services') && Schema::hasColumn('provider_services', 'branch_id')) {
            Schema::table('provider_services', function (Blueprint $table) {
                $table->dropColumn('branch_id');
            });
        }
    }
};

