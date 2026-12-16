<?php

namespace Database\Seeders;

use Modules\Category\Models\Category;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            'Transportasi',
            'Lingkungan',
            'Pengelolaan Sampah',
            'Pelayanan Publik',
            'Teknologi',
            'Kesehatan',
            'Pendidikan',
        ];

        foreach ($categories as $name) {
            Category::updateOrCreate(
                ['slug' => Str::slug($name)],
                ['name' => $name]
            );
        }
    }
}
