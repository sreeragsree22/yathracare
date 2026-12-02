<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Driver extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'user_id',
        'full_name',
        'mobile_number',
        'contact_number',
        'whatsapp_number',
        'email_address',
        'age',
        'gender',
        'address',
        'work_area_name',
        'latitude',
        'longitude',
        'id_number',
        'years_of_experience',
        'availability',
        'languages',
        'brands_experienced',
        'services_offered',
        'vehicle_categories',
        'safe_and_trusted',
        'on_time_service',
        'clean_and_hygiene',
        'about_me',
        'profile_image_path',
        'is_online',
        'status',
        'rejection_reason',
    ];

    protected $casts = [
        'languages' => 'array',
        'brands_experienced' => 'array',
        'services_offered' => 'array',
        'vehicle_categories' => 'array',
        'safe_and_trusted' => 'boolean',
        'on_time_service' => 'boolean',
        'clean_and_hygiene' => 'boolean',
        'is_online' => 'boolean',
        'latitude' => 'float',
        'longitude' => 'float',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
