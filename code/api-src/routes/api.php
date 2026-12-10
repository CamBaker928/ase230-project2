<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PlayerController;
use App\Http\Controllers\Api\CardController;
use Illuminate\Support\Facades\Route;

// Public routes
Route::post('/login', [AuthController::class, 'login']);

Route::get('/players', [PlayerController::class, 'index']);
Route::get('/players/{player}', [PlayerController::class, 'show']);
Route::post('/players', [PlayerController::class, 'store']);
Route::put('/players/{player}', [PlayerController::class, 'update']);

Route::get('/cards', [CardController::class, 'index']);
Route::get('/cards/{card}', [CardController::class, 'show']);
Route::post('/cards', [CardController::class, 'store']);
Route::put('/cards/{card}', [CardController::class, 'update']);

// Protected routes require a valid Bearer token
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::delete('/players/{player}', [PlayerController::class, 'destroy']);
    Route::delete('/cards/{card}', [CardController::class, 'destroy']);
});
