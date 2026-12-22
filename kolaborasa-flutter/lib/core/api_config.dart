/// Konfigurasi alamat API terpusat untuk seluruh aplikasi Kolaborasa.
class ApiConfig {
  ApiConfig._();

  /// Alamat dasar REST API Laravel.
  /// Bisa diubah saat build/run dengan:
  /// `--dart-define=API_URL=http://10.0.2.2:8000/api` (Android Emulator)
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Menyesuaikan host URL media/PDF dari backend agar mengikuti host API_URL
  /// (berguna saat diuji di emulator Android 10.0.2.2 atau perangkat fisik).
  static String resolveMediaUrl(String url) {
    if (url.isEmpty) return url;
    final apiUri = Uri.tryParse(baseUrl);
    final mediaUri = Uri.tryParse(url);
    if (apiUri == null || mediaUri == null || !mediaUri.hasAuthority) {
      return url;
    }

    if ((mediaUri.host == '127.0.0.1' || mediaUri.host == 'localhost') &&
        apiUri.host != mediaUri.host) {
      return mediaUri
          .replace(
            scheme: apiUri.scheme,
            host: apiUri.host,
            port: apiUri.hasPort ? apiUri.port : null,
          )
          .toString();
    }
    return url;
  }
}
