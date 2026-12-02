<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Mechanic extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'user_id',
        'full_name',
        'mobile_number',
        'contact_number',
        'whatsapp_number',
        'email_address',
        'gender',
        'address',
        'work_area_name',
        'latitude',
        'longitude',
        'id_type',
        'id_number',
        'languages',
        'owns_vehicle',
        'about_me',
        'specialization_data',
        'profile_image_path',
        'profile_image',
        'is_online',
        'status',
        'rejection_reason',
    ];

    protected $casts = [
        'languages' => 'array',
        'specialization_data' => 'array',
        'owns_vehicle' => 'boolean',
        'is_online' => 'boolean',
        'latitude' => 'float',
        'longitude' => 'float',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
