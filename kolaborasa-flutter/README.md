# Kolaborasa Flutter

Frontend mobile/web Flutter untuk platform **Kolaborasa** (berbagi ide dan inovasi Smart City). Aplikasi ini terhubung ke REST API Laravel (`kolaborasa-api`) yang sama dengan versi web React (`kolaborasa-react`).

## Fitur yang Tersedia
- **Home**: Hero dengan kartu pencarian melayang (Location, Kategori, Total Ide), banner *Inovasi Terbaru*, dan carousel *Ide Terbaru* dengan tombol & jumlah like.
- **List Ide**: Pencarian berdasarkan lokasi & kategori, grid responsif (2 kolom di HP, 3 kolom di tablet), infinite scroll, pull-to-refresh, state loading/kosong/error, serta tombol tambah ide (`+`).
- **Detail Ide**: Gambar rasio `16:10`, badge status & kategori, lokasi, tanggal, penulis, ringkasan, lihat/unduh dokumen PDF (`url_launcher`), like/unlike (optimistic update), tombol komentar (ke placeholder), edit (`can_edit`), dan hapus dengan dialog konfirmasi (`can_delete`).
- **Form Tambah & Edit Ide**: Satu layar form untuk tambah dan edit (judul, kategori, lokasi, ringkasan, pratinjau gambar JPG/PNG maks 2 MB, dokumen PDF maks 5 MB), validasi lokal, serta tampilan error `422` dari backend di bawah tiap input. Saat edit, file gambar/PDF lama tetap dipakai jika tidak diganti.
- **Kerangka Aplikasi & Navigasi**: Bottom navigation dinamis (`Home`, `Ide`, `Profile` untuk Tamu/Warga; ditambah `Dashboard` untuk Admin), `AppFooter`, serta halaman placeholder untuk modul tim lainnya (Login, Register, Dashboard, Profil, Komentar).

---

## Cara Menjalankan

### 1. Prasyarat
- Flutter `3.47.5` / Dart `3.13.4` (atau kompatibel)
- Backend `kolaborasa-api` sudah berjalan (default di `http://127.0.0.1:8000`)

### 2. Instalasi Dependensi
```powershell
flutter pub get
```

### 3. Menjalankan di Chrome (Flutter Web)
Gunakan port `5174` agar sesuai dengan konfigurasi CORS (`FRONTEND_URL`) di `kolaborasa-api/.env`:
```powershell
flutter run -d chrome --web-port=5174
```

### 4. Akun Uji Debug
Pada mode debug, aplikasi menyediakan pengalih akun di bagian atas layar yang mengirim header `X-Dev-User-Id`:
- **Tamu**: tanpa header (mode publik/tamu)
- **Warga** (`X-Dev-User-Id: 1`)
- **Admin** (`X-Dev-User-Id: 2`)

---

## Mengganti Alamat API (`API_URL`)

Alamat dasar API dikonfigurasi di `lib/core/api_config.dart` melalui `String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:8000/api')`. Fungsi `ApiConfig.resolveMediaUrl(...)` juga otomatis menyesuaikan host URL gambar dan dokumen PDF agar mengikuti host `API_URL`.

- **Web / Desktop (default):**
  ```powershell
  flutter run -d chrome --web-port=5174
  ```
- **Emulator Android (`10.0.2.2`):**
  ```powershell
  flutter run --dart-define=API_URL=http://10.0.2.2:8000/api
  ```
- **HP Asli (satu jaringan Wi-Fi dengan laptop):**
  1. Jalankan backend Laravel agar bisa diakses dari jaringan lokal:
     ```powershell
     php artisan serve --host=0.0.0.0 --port=8000
     ```
  2. Jalankan Flutter dengan IP lokal laptop (contoh `192.168.1.10`):
     ```powershell
     flutter run --dart-define=API_URL=http://192.168.1.10:8000/api
     ```

---

## Daftar Endpoint API yang Dipakai

| Fitur | Method & Endpoint | Keterangan |
| :--- | :--- | :--- |
| Daftar Kategori | `GET /api/categories` | Mengambil daftar kategori (`id`, `name`, `slug`) |
| Daftar Ide & Filter | `GET /api/ideas` | Query: `page`, `per_page`, `location`, `category_id`, `search`; mengembalikan `data` & `meta.total` |
| Ide Terbaru (Home) | `GET /api/ideas/latest` | Query: `limit` (1–20); dipakai untuk banner & carousel Home |
| Detail Ide | `GET /api/ideas/{id}` | Mengambil detail lengkap ide termasuk `can_edit` & `can_delete` |
| Dokumen PDF | `GET /api/ideas/{id}/document` | Tambah `?download=1` untuk mengunduh file |
| Tambah Ide | `POST /api/ideas` | Multipart (`title`, `category_id`, `location`, `summary`, `image`, `document`) |
| Edit Ide | `POST /api/ideas/{id}` | Multipart dengan `_method=PUT` (file `image`/`document` opsional) |
| Hapus Ide | `DELETE /api/ideas/{id}` | Menghapus ide |
| Like Ide | `POST /api/ideas/{id}/like` | Mengembalikan `{idea_id, likes_count, is_liked}` |
| Unlike Ide | `DELETE /api/ideas/{id}/like` | Mengembalikan `{idea_id, likes_count, is_liked}` |

---

## Pengujian & Build

```powershell
flutter analyze
flutter test
flutter build web
```
