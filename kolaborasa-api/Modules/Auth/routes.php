<?php

use Modules\Auth\Controllers\AuthController;
use Illuminate\Support\Facades\Route;

// Throttle membatasi percobaan brute-force (10 request / menit per IP)
Route::middleware('throttle:10,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
});

Route::post('/logout', [AuthController::class, 'logout'])->middleware('api.auth');
