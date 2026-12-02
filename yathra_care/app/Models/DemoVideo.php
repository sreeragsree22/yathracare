<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DemoVideo extends Model
{
    use HasFactory;

    protected $table = 'demo_videos';

    protected $fillable = [
        'title',
        'description',
        'video_url',
        'thumbnail_url',
        'duration_seconds',
        'display_order',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'duration_seconds' => 'integer',
        'display_order' => 'integer',
    ];

    public function getFormattedVideoUrlAttribute()
    {
        if (empty($this->video_url)) {
            return '';
        }

        if (str_starts_with($this->video_url, 'http://') || str_starts_with($this->video_url, 'https://')) {
            return $this->video_url;
        }

        return asset($this->video_url);
    }

    public function getFormattedThumbnailUrlAttribute()
    {
        if (empty($this->thumbnail_url)) {
            return asset('superadmin_assets/img/logo-small.png');
        }

        if (str_starts_with($this->thumbnail_url, 'http://') || str_starts_with($this->thumbnail_url, 'https://')) {
            return $this->thumbnail_url;
        }

        return asset($this->thumbnail_url);
    }
}
