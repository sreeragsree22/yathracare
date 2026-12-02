<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ProviderBusinessAssignment extends Model
{
    use HasFactory;

    protected $table = 'provider_business_assignments';

    protected $fillable = [
        'provider_id',
        'business_type_slug',
        'assigned_by',
    ];

    public function provider(): BelongsTo
    {
        return $this->belongsTo(Provider::class);
    }
}
