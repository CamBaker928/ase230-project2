<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Do not overwrite the table if it already exists
        if (Schema::hasTable('players')) {
            return;
        }

        Schema::create('players', function (Blueprint $table) {
            $table->increments('id');
            $table->string('name', 100);
            $table->string('sport', 50);
            $table->string('team', 100);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('players');
    }
};
