<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ProviderServiceStation extends Model
{
    use HasFactory;

    protected $guarded = [];

    protected array $casts_common = [
        'working_days' => 'array',
        'contact_numbers' => 'array',
        'whatsapp_numbers' => 'array',
        'is_24x7_available' => 'boolean',
        'vehicles_supported' => 'array',
        'brands_supported' => 'array',
    ];

    public function getCasts()
    {
        return array_merge(parent::getCasts(), $this->casts_common);
    }
}
