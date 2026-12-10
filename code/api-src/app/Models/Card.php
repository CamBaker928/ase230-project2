<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Card extends Model
{
    // The cards table does not have timestamps
    public $timestamps = false;

    protected $fillable = [
        'player_id', 'brand', 'year',
        'card_number', 'card_condition'
    ];

    protected $casts = [
        'player_id' => 'integer',
        'year' => 'integer',
    ];
}
