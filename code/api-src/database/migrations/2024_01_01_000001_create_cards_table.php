<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Do not overwrite the table if it already exists
        if (Schema::hasTable('cards')) {
            return;
        }

        Schema::create('cards', function (Blueprint $table) {
            $table->increments('id');
            $table->unsignedInteger('player_id');
            $table->string('brand', 50);
            $table->unsignedSmallInteger('year');
            $table->string('card_number', 30);
            $table->string('card_condition', 50);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('cards');
    }
};
