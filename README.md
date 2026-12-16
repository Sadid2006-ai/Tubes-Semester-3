# Kolaborasa — Panduan Proyek untuk Tim

Proyek tugas besar **Kolaborasa** terdiri dari dua aplikasi di folder ini:
- `kolaborasa-api` — Backend REST API (Laravel 12 + Sanctum, arsitektur HMVC di `Modules/`)
- `kolaborasa-react` — Frontend SPA (React + Vite, `react-router-dom`, `axios`, `lucide-react`)

---

## 1. Cara Menjalankan Proyek

### Prasyarat
- PHP 8.2+ & Composer
- MySQL (database `kolaborasa_pabw` sudah tersedia dengan migration & seeder)
- Node.js 18+ & npm
- Pastikan di `php.ini` batas upload cukup untuk gambar (maks 2 MB) + PDF (maks 5 MB):
  ```ini
  upload_max_filesize = 40M
  post_max_size = 40M
  ```

### Menjalankan Backend (`kolaborasa-api`)
```powershell
cd kolaborasa-api
composer install
php artisan storage:link
php artisan serve
```
Server API berjalan di `http://127.0.0.1:8000`.

> Catatan: Jangan jalankan `migrate:fresh`, `migrate:refresh`, atau `db:wipe` agar data yang sudah ada di database `kolaborasa_pabw` tidak hilang.

### Menjalankan Frontend (`kolaborasa-react`)
```powershell
cd kolaborasa-react
npm install
npm run dev
```
Aplikasi React berjalan di `http://localhost:5173`.

---

## 2. Daftar Endpoint API & Contoh Respons

Base URL: `http://127.0.0.1:8000/api`  
Header wajib: `Accept: application/json`  
Untuk endpoint yang butuh login (`api.auth`), kirim `Authorization: Bearer <token>` (atau `X-Dev-User-Id: 1` / `2` saat mode uji aktif).

### A. Health & User
| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| `GET` | `/api/health` | Publik | Cek koneksi API & database |
| `GET` | `/api/user` | Wajib | Data user yang sedang login |
| `GET` | `/api/dev/accounts` | Lokal + Bypass | Daftar akun uji (`warga` & `admin`) |

### B. Kategori (`Modules/Category`)
| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| `GET` | `/api/categories` | Publik | Daftar semua kategori |

Contoh respons `GET /api/categories`:
```json
{
  "data": [
    { "id": 1, "name": "Lingkungan", "slug": "lingkungan" },
    { "id": 2, "name": "Transportasi", "slug": "transportasi" }
  ]
}
```

### C. Ide (`Modules/Idea`)
| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| `GET` | `/api/ideas` | Publik* | List ide dengan paginasi (`?location=&category_id=&search=&per_page=9&page=1`) |
| `GET` | `/api/ideas/latest` | Publik* | Ide terbaru (`?limit=6`) |
| `GET` | `/api/ideas/{id}` | Publik* | Detail satu ide |
| `GET` | `/api/ideas/{id}/document` | Publik | Stream/unduh PDF ide (`?download=1` untuk download) |
| `POST` | `/api/ideas` | Wajib | Tambah ide baru (`multipart/form-data`) |
| `POST` | `/api/ideas/{id}` | Pemilik | Edit ide (`multipart/form-data` + `_method=PUT`) |
| `PUT/PATCH` | `/api/ideas/{id}` | Pemilik | Edit ide tanpa upload file |
| `DELETE` | `/api/ideas/{id}` | Pemilik / Admin | Hapus ide |

*\*Jika user mengirim token/header login, field `is_liked`, `can_edit`, dan `can_delete` otomatis menyesuaikan akun tersebut.*

Contoh respons `GET /api/ideas/1` (sama dengan tiap item di `GET /api/ideas` dan `GET /api/ideas/latest`):
```json
{
  "data": {
    "id": 1,
    "title": "Drone Pintar untuk Pemantauan Kota",
    "location": "Bandung",
    "summary": "Ringkasan ide...",
    "status": "Diajukan",
    "category_id": 1,
    "category": {
      "id": 1,
      "name": "Lingkungan",
      "slug": "lingkungan"
    },
    "user_id": 1,
    "author": {
      "id": 1,
      "name": "Warga Kolaborasa"
    },
    "image_url": "http://127.0.0.1:8000/storage/ideas/images/contoh.jpg",
    "document_url": "http://127.0.0.1:8000/api/ideas/1/document",
    "likes_count": 5,
    "is_liked": true,
    "can_edit": true,
    "can_delete": true,
    "created_at": "2026-12-16T10:00:00.000000Z",
    "updated_at": "2026-12-16T10:00:00.000000Z"
  }
}
```

> **Catatan Edit dengan Upload File:** PHP tidak mem-parsing `multipart/form-data` pada request `PUT` murni. Saat mengedit ide yang menyertakan file gambar/PDF baru, kirim request `POST /api/ideas/{id}` dengan field `_method=PUT` (sudah diterapkan di `IdeaFormPage.jsx`).

### D. Like (`Modules/Like`)
| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| `POST` | `/api/ideas/{id}/like` | Wajib | Suka ide (1 user maks 1 like per ide) |
| `DELETE` | `/api/ideas/{id}/like` | Wajib | Batal suka ide |

Contoh respons `POST /api/ideas/1/like`:
```json
{
  "message": "Ide disukai.",
  "data": {
    "idea_id": 1,
    "likes_count": 6,
    "is_liked": true
  }
}
```

---

## 3. Struktur Tabel Database (`kolaborasa_pabw`)

1. **`users`** (ditambah kolom `role`)
   - `id` (bigint PK)
   - `name`, `email` (unique), `password`
   - `role` — `enum('user', 'admin')`, default `'user'`
   - `created_at`, `updated_at`

2. **`categories`**
   - `id` (bigint PK)
   - `name` (string, unique)
   - `slug` (string, unique)
   - `created_at`, `updated_at`

3. **`ideas`**
   - `id` (bigint PK)
   - `user_id` (FK -> `users.id`, cascade delete)
   - `category_id` (FK -> `categories.id`, restrict delete)
   - `title` (string)
   - `location` (string)
   - `summary` (text)
   - `image_path` (string, path di disk `public`)
   - `document_path` (string, path PDF di disk `public`)
   - `status` — `enum('Diajukan', 'Diproses', 'Diterima', 'Realisasi Ide', 'Selesai')`, default `'Diajukan'`
   - `created_at`, `updated_at`

4. **`likes`**
   - `id` (bigint PK)
   - `user_id` (FK -> `users.id`, cascade delete)
   - `idea_id` (FK -> `ideas.id`, cascade delete)
   - Unique index: `('user_id', 'idea_id')`
   - `created_at`, `updated_at`

---

## 4. Cara Menyambungkan Halaman Bagian Teman

Di `kolaborasa-react/src/App.jsx`, rute berikut saat ini masih memakai `PlaceholderPage`:
- `/login` — Halaman Login
- `/register` — Halaman Register
- `/dashboard` — Dashboard Admin (ubah status ide & kelola kategori)
- `/profile` — Profile Pengguna
- `/ide/:id/komentar` — Halaman Komentar Ide

Langkah menyambungkan:
1. Buat komponen halaman masing-masing di `kolaborasa-react/src/pages/`.
2. Ganti `<PlaceholderPage ... />` di `kolaborasa-react/src/App.jsx` dengan komponen halaman asli. Untuk halaman yang butuh login (seperti `/dashboard` dan `/profile`), bungkus dengan `<ProtectedRoute>`.
3. Untuk Login & Register dengan Sanctum:
   - Simpan token hasil login ke `localStorage.setItem('token', token)`.
   - Simpan object user (`{ id, name, email, role }`) ke `localStorage.setItem('kolaborasa_user', JSON.stringify(user))` lalu panggil `setUser(user)` dari `useAuth()` (`src/utils/auth.jsx`).
   - Axios instance di `src/services/api.js` otomatis memasang header `Authorization: Bearer <token>` jika `token` ada di `localStorage`.
4. Di halaman Dashboard Admin, untuk mengubah status ide menjadi salah satu dari `Diajukan`, `Diproses`, `Diterima`, `Realisasi Ide`, atau `Selesai`, tambahkan endpoint khusus admin (misal `PATCH /api/admin/ideas/{id}/status`) yang mengecek `$request->user()->role === 'admin'`.

---

## 5. Cara Menambah Endpoint Kelola Kategori (Admin)

Modul kategori sudah ada di `kolaborasa-api/Modules/Category/`:
1. Buka `Modules/Category/routes.php`, tambahkan route yang dilindungi middleware `api.auth` (dan pengecekan role `admin`):
   ```php
   Route::middleware('api.auth')->group(function () {
       Route::post('/categories', [CategoryController::class, 'store']);
       Route::put('/categories/{id}', [CategoryController::class, 'update'])->whereNumber('id');
       Route::delete('/categories/{id}', [CategoryController::class, 'destroy'])->whereNumber('id');
   });
   ```
2. Tambahkan method `store`, `update`, dan `destroy` di `Modules/Category/Controllers/CategoryController.php`.
   - Pastikan mengecek `if ($request->user()->role !== 'admin') abort(403, 'Hanya admin.');`
   - Validasi `name` (`required|string|max:100|unique:categories,name,...`) dan buat `slug` otomatis dengan `Str::slug($validated['name'])`.
   - Saat `destroy`, tangani kasus kategori masih dipakai oleh `ideas` (karena FK `restrictOnDelete`).

---

## 6. Cara Mematikan Akun Uji Lokal (`DEV_AUTH_BYPASS`)

Mode akun uji lokal (`X-Dev-User-Id` dan tombol *Mode Uji* di pojok kanan bawah) hanya untuk pengembangan sebelum fitur Login Sanctum selesai.

Setelah modul Login & Register siap:
1. Di `kolaborasa-api/.env`, ubah:
   ```env
   DEV_AUTH_BYPASS=false
   ```
   (Opsional) Hapus blok `GET /api/dev/accounts` di `kolaborasa-api/routes/api.php`.
2. Di `kolaborasa-react/src/components/Layout.jsx`, hapus pemanggilan `<DevAccountSwitcher />` agar widget pengalih akun tidak tampil lagi di UI.
3. Hapus data `dev_user_id` dari `localStorage` jika masih tersisa di browser.
