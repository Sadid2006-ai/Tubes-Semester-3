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
}
