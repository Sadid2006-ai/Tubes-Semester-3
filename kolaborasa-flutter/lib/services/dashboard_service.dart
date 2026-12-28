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
}
