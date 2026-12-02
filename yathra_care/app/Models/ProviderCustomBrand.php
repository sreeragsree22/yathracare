<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class ProviderCustomBrand extends Model
{
    use HasFactory;

    public const STATUS_PENDING = 'pending';
    public const STATUS_APPROVED = 'approved';
    public const STATUS_REJECTED = 'rejected';

    protected $table = 'provider_custom_brands';

    protected $fillable = [
        'user_id',
        'provider_id',
        'name',
        'normalized_name',
        'vehicle_category',
        'status',
        'promoted_brand_id',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function provider(): BelongsTo
    {
        return $this->belongsTo(Provider::class);
    }

    public function promotedBrand(): BelongsTo
    {
        return $this->belongsTo(Brand::class, 'promoted_brand_id');
    }

    /**
     * Format custom brand record consistently for API responses.
     */
    public function toCatalogItemArray(): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'normalized_name' => $this->normalized_name,
            'slug' => Str::slug($this->name),
            'vehicle_category' => $this->vehicle_category ?: 'Cars & SUVs',
            'logo_url' => '',
            'source' => 'custom',
            'is_custom' => true,
            'status' => $this->status ?: self::STATUS_PENDING,
            'approval_status' => $this->status ?: self::STATUS_PENDING,
            'promoted_brand_id' => $this->promoted_brand_id,
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
