<?php

use Illuminate\Support\Facades\Route;
use Modules\Dashboard\Controllers\DashboardController;

Route::middleware('api.auth')->group(function () {
    Route::get('/dashboard', [DashboardController::class, 'index']);
});
