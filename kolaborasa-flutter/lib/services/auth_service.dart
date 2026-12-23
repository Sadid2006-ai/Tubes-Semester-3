import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  /// Mengambil daftar akun uji lokal dari GET /api/dev/accounts (khusus debug).
  Future<List<UserModel>> getDevAccounts() async {
    try {
      final response = await _dio.get('/dev/accounts');
      final list = (response.data?['data'] as List?) ?? [];
      return list
          .whereType<Map>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({UserModel user, String token})> login({
    required String email,
    required String password,
  }) {
    return _authenticate('/login', {'email': email, 'password': password});
  }

  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authenticate('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<({UserModel user, String token})> _authenticate(
    String path,
    Map<String, String> body,
  ) async {
    try {
      final response = await _dio.post(path, data: body);
      final data = response.data['data'];
      return (
        user: UserModel.fromJson(Map<String, dynamic>.from(data['user'])),
        token: data['token'] as String,
      );
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
