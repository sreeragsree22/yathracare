<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BannerAd extends Model
{
    use HasFactory;

    protected $table = 'banner_ads';

    protected $fillable = [
        'title',
        'subtitle',
        'image_url',
        'action_type',
        'target_category',
        'target_url',
        'display_order',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'display_order' => 'integer',
    ];

    public function getFormattedImageUrlAttribute()
    {
        if (empty($this->image_url)) {
            return asset('superadmin_assets/img/logo-small.png');
        }

        if (str_starts_with($this->image_url, 'http://') || str_starts_with($this->image_url, 'https://')) {
            return $this->image_url;
        }

        return asset($this->image_url);
    }
}
