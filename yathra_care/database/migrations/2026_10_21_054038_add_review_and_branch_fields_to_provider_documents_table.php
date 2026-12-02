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
        Schema::table('provider_documents', function (Blueprint $table) {
            $table->string('branch_id')->nullable()->index()->after('provider_id');
            $table->string('title')->nullable()->after('document_type');
            $table->string('document_number')->nullable()->after('title');
            $table->date('expiry_date')->nullable()->after('document_number');
            $table->string('reviewed_by')->nullable()->after('rejection_reason');
            $table->timestamp('verified_at')->nullable()->after('reviewed_by');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('provider_documents', function (Blueprint $table) {
            $table->dropColumn([
                'branch_id',
                'title',
                'document_number',
                'expiry_date',
                'reviewed_by',
                'verified_at',
            ]);
        });
    }
};
