<?php

use Modules\Like\Controllers\LikeController;
use Illuminate\Support\Facades\Route;

Route::middleware('api.auth')->group(function () {
    Route::post('/ideas/{id}/like', [LikeController::class, 'store'])->whereNumber('id');
    Route::delete('/ideas/{id}/like', [LikeController::class, 'destroy'])->whereNumber('id');
});
