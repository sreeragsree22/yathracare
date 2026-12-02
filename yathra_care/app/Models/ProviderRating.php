<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ProviderRating extends Model
{
    use HasFactory;

    protected $table = 'provider_ratings';

    protected $fillable = [
        'provider_id',
        'branch_id',
        'category_id',
        'customer_id',
        'customer_name',
        'booking_reference',
        'rating',
        'review_text',
        'reply',
    ];

    protected $casts = [
        'rating' => 'integer',
    ];

    public function provider(): BelongsTo
    {
        return $this->belongsTo(Provider::class);
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'customer_id');
    }
}
