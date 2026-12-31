<?php

namespace Modules\Dashboard\Controllers;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Modules\Idea\Models\Idea;

class DashboardController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        if ($user->role !== 'admin') {
            return response()->json(['message' => 'Hanya admin yang dapat mengakses dashboard.'], 403);
        }

        // Hitung semua status ide dalam 1 query agar efisien & mudah dijelaskan
        $statusCounts = Idea::query()
            ->selectRaw("
                COUNT(*) AS total,
                SUM(CASE WHEN status = 'Diajukan' THEN 1 ELSE 0 END) AS diajukan,
                SUM(CASE WHEN status = 'Diproses' THEN 1 ELSE 0 END) AS diproses,
                SUM(CASE WHEN status = 'Diterima' THEN 1 ELSE 0 END) AS diterima,
                SUM(CASE WHEN status = 'Realisasi Ide' THEN 1 ELSE 0 END) AS realisasi_ide,
                SUM(CASE WHEN status = 'Selesai' THEN 1 ELSE 0 END) AS selesai
            ")
            ->first();

        $myIdeasCount = Idea::query()
            ->where('user_id', $user->id)
            ->count();

        $recentIdeas = Idea::query()
            ->with(['user:id,name', 'category:id,name,slug'])
            ->withLikeInfo($user)
            ->latest()
            ->get()
            ->map(fn(Idea $idea) => $idea->toApiArray($user))
            ->values();

        $myRecentIdeas = Idea::query()
            ->where('user_id', $user->id)
            ->with(['user:id,name', 'category:id,name,slug'])
            ->withLikeInfo($user)
            ->latest()
            ->take(5)
            ->get()
            ->map(fn(Idea $idea) => $idea->toApiArray($user))
            ->values();

        return response()->json([
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
            'summary' => [
                'total' => (int) ($statusCounts->total ?? 0),
                'diajukan' => (int) ($statusCounts->diajukan ?? 0),
                'diproses' => (int) ($statusCounts->diproses ?? 0),
                'diterima' => (int) ($statusCounts->diterima ?? 0),
                'realisasi_ide' => (int) ($statusCounts->realisasi_ide ?? 0),
                'selesai' => (int) ($statusCounts->selesai ?? 0),
                'my_ideas_count' => $myIdeasCount,
            ],
            'recent_ideas' => $recentIdeas,
            'my_recent_ideas' => $myRecentIdeas,
        ]);
    }
}
