<?php

namespace Modules\Like\Controllers;

use App\Http\Controllers\Controller;
use Modules\Idea\Models\Idea;
use Modules\Like\Models\Like;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LikeController extends Controller
{
    public function store(Request $request, int $id): JsonResponse
    {
        $idea = Idea::find($id);
        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        $userId = (int) $request->user()->id;

        try {
            Like::firstOrCreate([
                'user_id' => $userId,
                'idea_id' => $idea->id,
            ]);
        } catch (QueryException $e) {
            // Abaikan error unique constraint jika ada permintaan ganda bersamaan
            if ($e->getCode() !== '23000') {
                throw $e;
            }
        }

        return response()->json([
            'message' => 'Ide disukai.',
            'data' => [
                'idea_id' => $idea->id,
                'likes_count' => $idea->likes()->count(),
                'is_liked' => true,
            ],
        ]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $idea = Idea::find($id);
        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        Like::query()
            ->where('user_id', (int) $request->user()->id)
            ->where('idea_id', $idea->id)
            ->delete();

        return response()->json([
            'message' => 'Like dibatalkan.',
            'data' => [
                'idea_id' => $idea->id,
                'likes_count' => $idea->likes()->count(),
                'is_liked' => false,
            ],
        ]);
    }
}
