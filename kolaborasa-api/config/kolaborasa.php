<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Mode Uji Akun Lokal (Sementara sebelum modul Auth terpasang)
    |--------------------------------------------------------------------------
    | Hanya aktif jika APP_ENV=local dan DEV_AUTH_BYPASS=true.
    | Set DEV_AUTH_BYPASS=false setelah login Sanctum dari teman selesai.
    */
    'dev_auth_enabled' => (bool) env('DEV_AUTH_BYPASS', false),
];
