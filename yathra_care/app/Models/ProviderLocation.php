<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ProviderLocation extends Model
{
    use HasFactory;

    protected $fillable = [
        'provider_id',
        'branch_id',
        'category_id',
        'name',
        'address',
        'landmark',
        'latitude',
        'longitude',
        'contact_number',
        'whatsapp_number',
        'working_days',
        'working_hours',
        'is_primary',
        'enabled_service_category_ids',
        'is_document_verified',
        'status',
        'mechanic_count',
        'towing_vehicle_count',
        'driver_count',
        'fuel_van_count',
    ];

    protected $casts = [
        'is_primary' => 'boolean',
        'is_document_verified' => 'boolean',
        'enabled_service_category_ids' => 'array',
        'latitude' => 'float',
        'longitude' => 'float',
    ];

    public function provider(): BelongsTo
    {
        return $this->belongsTo(Provider::class);
    }

    /**
     * Format location to match Flutter BranchModel JSON structure.
     */
    public function toFlutterBranchArray(): array
    {
        return [
            'id' => $this->branch_id ?: ('branch_' . $this->id),
            'name' => $this->name ?: 'Main Branch',
            'address' => $this->address ?: '',
            'landmark' => $this->landmark ?: '',
            'latitude' => $this->latitude ? (float) $this->latitude : null,
            'longitude' => $this->longitude ? (float) $this->longitude : null,
            'contact_number' => $this->contact_number ?: '',
            'whatsapp_number' => $this->whatsapp_number ?: '',
            'working_days' => $this->working_days ?: 'Mon-Sun',
            'working_hours' => $this->working_hours ?: '09:00 AM - 09:00 PM',
            'is_primary' => (bool) $this->is_primary,
            'enabled_service_category_ids' => $this->enabled_service_category_ids ?: [],
            'is_document_verified' => (bool) $this->is_document_verified,
            'status' => $this->status ?: 'ACTIVE',
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
