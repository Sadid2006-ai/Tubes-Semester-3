<?php

use Modules\Idea\Controllers\IdeaController;
use Illuminate\Support\Facades\Route;

Route::get('/ideas', [IdeaController::class, 'index']);
Route::get('/ideas/latest', [IdeaController::class, 'latest']);
Route::get('/ideas/{id}', [IdeaController::class, 'show'])->whereNumber('id');
Route::get('/ideas/{id}/document', [IdeaController::class, 'document'])->whereNumber('id');

Route::middleware('api.auth')->group(function () {
    Route::post('/ideas', [IdeaController::class, 'store']);
    Route::patch('/ideas/{id}/status', [IdeaController::class, 'updateStatus'])->whereNumber('id');
    Route::put('/ideas/{id}', [IdeaController::class, 'update'])->whereNumber('id');
    Route::patch('/ideas/{id}', [IdeaController::class, 'update'])->whereNumber('id');
    Route::delete('/ideas/{id}', [IdeaController::class, 'destroy'])->whereNumber('id');
});
