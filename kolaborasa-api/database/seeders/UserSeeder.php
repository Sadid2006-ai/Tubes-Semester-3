<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Akun uji sementara untuk lingkungan lokal (hapus/ganti setelah modul auth selesai).
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'warga@kolaborasa.test'],
            [
                'name' => 'Warga Uji',
                'password' => Hash::make('password'),
                'role' => 'user',
            ]
        );

        User::updateOrCreate(
            ['email' => 'admin@kolaborasa.test'],
            [
                'name' => 'Admin Uji',
                'password' => Hash::make('password'),
                'role' => 'admin',
            ]
        );
    }
}
