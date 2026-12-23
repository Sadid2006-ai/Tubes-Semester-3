<?php

namespace Modules\Comment\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\User;

class CommentLike extends Model
{
    protected $fillable = [
        'comment_id',
        'user_id',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function comment()
    {
        return $this->belongsTo(Comment::class);
    }
}