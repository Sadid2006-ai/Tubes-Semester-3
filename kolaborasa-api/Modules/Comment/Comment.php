<?php

namespace Modules\Comment\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\User;
use Modules\Comment\Entities\CommentLike;

class Comment extends Model
{
    protected $fillable = [
        'idea_id',
        'user_id',
        'content',
        'rating',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function likes()
    {
        return $this->hasMany(CommentLike::class);
    }
}