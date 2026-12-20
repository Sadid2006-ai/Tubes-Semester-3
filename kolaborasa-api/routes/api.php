<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CommentController;

Route::get('/health', function () {
    DB::connection()->getPdo();

    return response()->json([
        'status' => 'ok',
        'app' => config('app.name'),
        'database' => DB::connection()->getDatabaseName(),
    ]);
});
// API Komentar
Route::get('/komentar/ide/{ideaId}', [CommentController::class, 'index']);

Route::post('/komentar', [CommentController::class, 'store']);

Route::post('/komentar/{commentId}/like', [CommentController::class, 'like']);

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('api.auth');

// Endpoint sementara khusus lokal untuk mengambil daftar akun uji (hapus setelah Auth selesai)
if (app()->environment('local') && config('kolaborasa.dev_auth_enabled')) {
    Route::get('/dev/accounts', function () {
        return response()->json([
            'data' => \App\Models\User::query()
                ->select(['id', 'name', 'email', 'role'])
                ->whereIn('email', ['warga@kolaborasa.test', 'admin@kolaborasa.test'])
                ->get(),
        ]);
    });
}

// Muat otomatis route dari setiap modul HMVC di Modules/*/routes.php
foreach (glob(base_path('Modules/*/routes.php')) as $moduleRouteFile) {
    require $moduleRouteFile;
}
