<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Card;
use Illuminate\Http\Request;

class CardController extends Controller
{
    // GET /api/cards
    public function index()
    {
        $cards = Card::all();

        return response()->json([
            'success' => true,
            'message' => 'Cards retrieved successfully',
            'data' => $cards,
            'total' => $cards->count(),
        ]);
    }

    // GET /api/cards/{card}
    public function show(Card $card)
    {
        return response()->json([
            'success' => true,
            'message' => 'Card retrieved successfully',
            'data' => $card,
        ]);
    }

    // POST /api/cards
    public function store(Request $request)
    {
        $validated = $request->validate([
            'player_id' => 'required|integer|exists:players,id',
            'brand' => 'required|string|max:50',
            'year' => 'required|integer|min:1800|max:' . (date('Y') + 1),
            'card_number' => 'required|string|max:30',
            'card_condition' => 'required|string|max:50',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Card created successfully',
            'data' => Card::create($validated),
        ], 201);
    }

    // PUT /api/cards/{card}
    public function update(Request $request, Card $card)
    {
        $validated = $request->validate([
            'player_id' => 'sometimes|required|integer|exists:players,id',
            'brand' => 'sometimes|required|string|max:50',
            'year' => 'sometimes|required|integer|min:1800|max:' . (date('Y') + 1),
            'card_number' => 'sometimes|required|string|max:30',
            'card_condition' => 'sometimes|required|string|max:50',
        ]);

        $card->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Card updated successfully',
            'data' => $card->fresh(),
        ]);
    }

    // DELETE /api/cards/{card} (protected)
    public function destroy(Card $card)
    {
        $card->delete();

        return response()->json([
            'success' => true,
            'message' => 'Card deleted successfully',
        ]);
    }
}
