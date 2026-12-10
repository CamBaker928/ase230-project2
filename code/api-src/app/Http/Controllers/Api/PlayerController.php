<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Player;
use App\Models\Card;
use Illuminate\Http\Request;

class PlayerController extends Controller
{
    // GET /api/players
    public function index()
    {
        $players = Player::all();

        return response()->json([
            'success' => true,
            'message' => 'Players retrieved successfully',
            'data' => $players,
            'total' => $players->count(),
        ]);
    }

    // GET /api/players/{player}
    public function show(Player $player)
    {
        return response()->json([
            'success' => true,
            'message' => 'Player retrieved successfully',
            'data' => $player,
        ]);
    }

    // POST /api/players
    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:100',
            'sport' => 'required|string|max:50',
            'team' => 'required|string|max:100',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Player created successfully',
            'data' => Player::create($validated),
        ], 201);
    }

    // PUT /api/players/{player}
    public function update(Request $request, Player $player)
    {
        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:100',
            'sport' => 'sometimes|required|string|max:50',
            'team' => 'sometimes|required|string|max:100',
        ]);

        $player->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Player updated successfully',
            'data' => $player->fresh(),
        ]);
    }

    // DELETE /api/players/{player} (protected)
    public function destroy(Player $player)
    {
        // Do not delete a player who still has cards
        if (Card::where('player_id', $player->id)->exists()) {
            return response()->json([
                'message' => 'Player still has cards',
            ], 409);
        }

        $player->delete();

        return response()->json([
            'success' => true,
            'message' => 'Player deleted successfully',
        ]);
    }
}
