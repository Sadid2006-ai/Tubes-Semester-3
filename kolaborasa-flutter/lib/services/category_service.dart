import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  CategoryService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final list = (response.data?['data'] as List?) ?? [];
      return list
          .whereType<Map>()
          .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
