<?php

namespace Modules\Idea\Models;

use App\Models\User;
use Modules\Category\Models\Category;
use Modules\Like\Models\Like;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Idea extends Model
{
    public const STATUSES = [
        'Diajukan',
        'Diproses',
        'Diterima',
        'Realisasi Ide',
        'Selesai',
    ];

    protected $fillable = [
        'user_id',
        'category_id',
        'title',
        'location',
        'summary',
        'image_path',
        'document_path',
        'status',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class, 'category_id');
    }

    public function likes(): HasMany
    {
        return $this->hasMany(Like::class, 'idea_id');
    }

    public function scopeWithLikeInfo(Builder $query, ?User $currentUser = null): Builder
    {
        $query->withCount('likes');

        if ($currentUser) {
            $query->withExists([
                'likes as is_liked' => fn (Builder $q) => $q->where('user_id', $currentUser->id),
            ]);
        }

        return $query;
    }

    /**
     * Pengecekan pemilik & hak akses di satu tempat.
     */
    public function isOwnedBy(?User $user): bool
    {
        return $user !== null && (int) $this->user_id === (int) $user->id;
    }

    public function canEdit(?User $user): bool
    {
        return $this->isOwnedBy($user);
    }

    public function canDelete(?User $user): bool
    {
        if ($user === null) {
            return false;
        }

        return $this->isOwnedBy($user) || $user->role === 'admin';
    }

    public function toApiArray(?User $currentUser = null): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'location' => $this->location,
            'summary' => $this->summary,
            'status' => $this->status,
            'category_id' => $this->category_id,
            'category' => $this->category ? [
                'id' => $this->category->id,
                'name' => $this->category->name,
                'slug' => $this->category->slug,
            ] : null,
            'user_id' => $this->user_id,
            'author' => $this->user ? [
                'id' => $this->user->id,
                'name' => $this->user->name,
            ] : null,
            'image_url' => asset('storage/' . $this->image_path),
            'document_url' => url('/api/ideas/' . $this->id . '/document'),
            'likes_count' => (int) ($this->likes_count ?? 0),
            'is_liked' => (bool) ($this->is_liked ?? false),
            'can_edit' => $this->canEdit($currentUser),
            'can_delete' => $this->canDelete($currentUser),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
