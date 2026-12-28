import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

/// Exception khusus untuk error validasi 422 dari Laravel atau error API lainnya.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  @override
  String toString() => message;
}

/// Satu API client Dio untuk seluruh aplikasi.
/// Otomatis memasang header Accept: application/json, Bearer token jika ada,
/// dan X-Dev-User-Id khusus mode debug untuk akun uji lokal.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(tokenStorageKey);

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            options.headers.remove('X-Dev-User-Id');
          } else if (kDebugMode) {
            final devUserId = prefs.getString(devUserIdStorageKey);
            if (devUserId != null && devUserId.isNotEmpty) {
              options.headers['X-Dev-User-Id'] = devUserId;
            }
          }

          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();

  static const String tokenStorageKey = 'token';
  static const String userStorageKey = 'kolaborasa_user';
  static const String devUserIdStorageKey = 'dev_user_id';

  late final Dio _dio;

  Dio get dio => _dio;

  /// Mengubah DioException menjadi ApiException yang mudah ditampilkan di UI.
  static ApiException parseError(Object error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      if (kDebugMode) {
        debugPrint(
          '[ApiClient] DioException type=${error.type} '
          'status=${error.response?.statusCode} '
          'uri=${error.requestOptions.uri} '
          'message=${error.message} '
          'error=${error.error}',
        );
      }

      final response = error.response;
      final statusCode = response?.statusCode;
      final data = response?.data;

      if (data is Map<String, dynamic>) {
        final rawErrors = data['errors'];
        final Map<String, String> fieldErrors = {};

        if (rawErrors is Map) {
          rawErrors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              fieldErrors[key.toString()] = value.first.toString();
            } else if (value != null) {
              fieldErrors[key.toString()] = value.toString();
            }
          });
        }

        final message = data['message']?.toString() ??
            'Permintaan gagal (kode $statusCode).';

        return ApiException(
          message: message,
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return ApiException(
          message: 'Koneksi ke server habis waktu. Coba lagi.',
          statusCode: statusCode,
        );
      }

      return ApiException(
        message: 'Gagal terhubung ke server API. Pastikan server sedang berjalan.',
        statusCode: statusCode,
      );
    }

    return ApiException(message: 'Terjadi kesalahan tidak terduga.');
  }
}
