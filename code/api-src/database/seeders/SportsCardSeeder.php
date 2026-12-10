<?php

namespace Database\Seeders;

use App\Models\Player;
use App\Models\Card;
use Illuminate\Database\Seeder;

class SportsCardSeeder extends Seeder
{
    public function run(): void
    {
        // Create a sample player if one does not exist
        $player = Player::firstOrCreate([
            'name' => 'Michael Jordan',
            'sport' => 'Basketball',
            'team' => 'Chicago Bulls',
        ]);

        // Create a sample card for the player
        Card::firstOrCreate([
            'player_id' => $player->id,
            'brand' => 'Topps',
            'year' => 1998,
            'card_number' => 'SB6',
        ], [
            'card_condition' => 'Good',
        ]);

        echo "Sample players and cards ready.\n";
    }
}
