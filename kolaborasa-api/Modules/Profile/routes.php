<?php

use Illuminate\Support\Facades\Route;
use Modules\Profile\Controllers\ProfileController;

Route::middleware('api.auth')->group(function () {
    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'update']);
});
