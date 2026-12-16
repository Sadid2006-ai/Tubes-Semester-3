<?php

namespace Modules\Category\Models;

use Modules\Idea\Models\Idea;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Category extends Model
{
    protected $fillable = [
        'name',
        'slug',
    ];

    public function ideas(): HasMany
    {
        return $this->hasMany(Idea::class, 'category_id');
    }
}
