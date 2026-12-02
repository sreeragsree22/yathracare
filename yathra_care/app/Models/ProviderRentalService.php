<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ProviderRentalService extends Model
{
    use HasFactory;

    protected $guarded = [];

    protected $casts = [
        'available_car_types' => 'array',
        'popular_cars' => 'array',
    ];

    protected array $casts_common = [
        'working_days' => 'array',
        'contact_numbers' => 'array',
        'whatsapp_numbers' => 'array',
        'is_24x7_available' => 'boolean',
    ];

    public function getCasts()
    {
        return array_merge(parent::getCasts(), $this->casts_common, $this->casts);
    }
}
