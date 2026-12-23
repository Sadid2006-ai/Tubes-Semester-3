<?php

use Illuminate\Support\Facades\Route;
use Modules\Comment\Controllers\CommentController;

Route::get('/komentar/ide/{ideaId}', [CommentController::class, 'index']);

Route::middleware('api.auth')->group(function () {
    Route::post('/komentar', [CommentController::class, 'store']);
    Route::post('/komentar/{commentId}/like', [CommentController::class, 'like']);
});
