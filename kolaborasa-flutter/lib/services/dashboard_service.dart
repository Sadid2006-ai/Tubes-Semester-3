import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  DashboardService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<DashboardData> fetchDashboard({CancelToken? cancelToken}) async {
    try {
      final response = await _dio.get('/dashboard', cancelToken: cancelToken);

      final body = response.data;
      final payload = (body is Map<String, dynamic> && body['data'] is Map)
          ? Map<String, dynamic>.from(body['data'] as Map)
          : (body is Map<String, dynamic> ? body : <String, dynamic>{});

      return DashboardData.fromJson(payload);
    } catch (error) {
      throw ApiClient.parseError(error);
    }
  }

  Future<String> updateIdeaStatus({
    required int ideaId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch(
        '/ideas/$ideaId/status',
        data: {'status': status},
      );
      final rawData = response.data?['data'];
      if (rawData is Map && rawData['status'] != null) {
        return rawData['status'].toString();
      }
      throw ApiException(message: 'Format respons status ide tidak valid.');
    } catch (error) {
      throw ApiClient.parseError(error);
    }
  }
}
