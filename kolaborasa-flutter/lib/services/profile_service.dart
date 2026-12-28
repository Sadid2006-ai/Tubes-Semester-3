import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/profile_model.dart';
import '../models/user_model.dart';

class ProfileService {
  ProfileService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<ProfileResponse> fetchProfile({CancelToken? cancelToken}) async {
    try {
      final response = await _dio.get('/profile', cancelToken: cancelToken);

      final body = response.data;
      final payload = (body is Map<String, dynamic> && body['data'] is Map)
          ? Map<String, dynamic>.from(body['data'] as Map)
          : (body is Map<String, dynamic> ? body : <String, dynamic>{});

      return ProfileResponse.fromJson(payload);
    } catch (error) {
      throw ApiClient.parseError(error);
    }
  }

  Future<UpdateProfileResult> updateProfile({
    required String name,
    required String email,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put(
        '/profile',
        data: {'name': name.trim(), 'email': email.trim()},
        cancelToken: cancelToken,
      );

      final body = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      final payload = body['data'] is Map
          ? Map<String, dynamic>.from(body['data'] as Map)
          : body;

      final updatedUser = payload['user'] is Map
          ? UserModel.fromJson(
              Map<String, dynamic>.from(payload['user'] as Map),
            )
          : null;

      final message =
          body['message']?.toString() ?? 'Profil berhasil diperbarui.';

      return UpdateProfileResult(user: updatedUser, message: message);
    } catch (error) {
      throw ApiClient.parseError(error);
    }
  }
}
