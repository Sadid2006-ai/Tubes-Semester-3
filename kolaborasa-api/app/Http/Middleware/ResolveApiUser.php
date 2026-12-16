<?php

namespace App\Http\Middleware;

use App\Models\User;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

class ResolveApiUser
{
    /**
     * Resolusi pengguna API di satu tempat:
     * 1) Prioritaskan token Bearer Sanctum.
     * 2) Jika tidak ada token & sedang mode lokal (DEV_AUTH_BYPASS=true),
     *    baca header X-Dev-User-Id untuk akun uji sementara.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = Auth::guard('sanctum')->user();

        if (! $user && app()->environment('local') && config('kolaborasa.dev_auth_enabled')) {
            $devUserId = $request->header('X-Dev-User-Id');
            if (is_numeric($devUserId) && (int) $devUserId > 0) {
                $user = User::find((int) $devUserId);
            }
        }

        if ($user) {
            Auth::setUser($user);
            $request->setUserResolver(fn () => $user);
        }

        return $next($request);
    }
}
