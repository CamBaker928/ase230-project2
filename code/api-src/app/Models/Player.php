<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Player extends Model
{
    // The players table does not have timestamps
    public $timestamps = false;

    protected $fillable = ['name', 'sport', 'team'];
}
