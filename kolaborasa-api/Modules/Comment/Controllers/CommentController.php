<?php

namespace Modules\Comment\Controllers;

use Modules\Comment\Models\Comment;
use Modules\Comment\Models\CommentLike;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;

class CommentController extends Controller
{
    // Mengambil komentar berdasarkan ide
    public function index($ideaId)
    {
        $comments = Comment::with('user')
            ->withCount('likes')
            ->where('idea_id', $ideaId)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $comments
        ]);
    }

    // Menambahkan komentar
    public function store(Request $request)
    {
        $validated = $request->validate([
            'idea_id' => 'required|exists:ideas,id',
            'user_id' => 'required|exists:users,id',
            'content' => 'required|string',
            'rating' => 'nullable|integer|min:1|max:5',
        ]);

        $comment = Comment::create([
            'idea_id' => $validated['idea_id'],
            'user_id' => $validated['user_id'],
            'content' => $validated['content'],
            'rating' => $validated['rating'] ?? 5,
        ]);

        $comment->load('user');

        return response()->json([
            'success' => true,
            'message' => 'Komentar berhasil ditambahkan.',
            'data' => $comment
        ], 201);
    }

    // Memberikan atau membatalkan like
    public function like(Request $request, $commentId)
    {
        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
        ]);

        $comment = Comment::findOrFail($commentId);

        $like = CommentLike::where('comment_id', $commentId)
            ->where('user_id', $validated['user_id'])
            ->first();

        if ($like) {
            $like->delete();
            $liked = false;
            $message = 'Like berhasil dibatalkan.';
        } else {
            CommentLike::create([
                'comment_id' => $commentId,
                'user_id' => $validated['user_id'],
            ]);

            $liked = true;
            $message = 'Komentar berhasil disukai.';
        }

        $jumlahLike = CommentLike::where('comment_id', $commentId)->count();

        return response()->json([
            'success' => true,
            'message' => $message,
            'liked' => $liked,
            'jumlah_like' => $jumlahLike,
        ]);
    }
}
