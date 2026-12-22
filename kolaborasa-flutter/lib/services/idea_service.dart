import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/idea_model.dart';

class IdeaService {
  IdeaService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<PaginatedIdeas> getIdeas({
    int page = 1,
    int perPage = 9,
    String? location,
    int? categoryId,
    String? search,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (location != null && location.trim().isNotEmpty) {
        query['location'] = location.trim();
      }
      if (categoryId != null) {
        query['category_id'] = categoryId;
      }
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }

      final response = await _dio.get('/ideas', queryParameters: query);
      final rawList = (response.data?['data'] as List?) ?? [];
      final rawMeta = response.data?['meta'];

      final items = rawList
          .whereType<Map>()
          .map((e) => IdeaModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final meta = rawMeta is Map
          ? IdeaMeta.fromJson(Map<String, dynamic>.from(rawMeta))
          : const IdeaMeta();

      return PaginatedIdeas(data: items, meta: meta);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<IdeaModel>> getLatestIdeas({int limit = 9}) async {
    try {
      final response = await _dio.get(
        '/ideas/latest',
        queryParameters: {'limit': limit},
      );
      final rawList = (response.data?['data'] as List?) ?? [];
      return rawList
          .whereType<Map>()
          .map((e) => IdeaModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<IdeaModel> getIdeaDetail(int id) async {
    try {
      final response = await _dio.get('/ideas/$id');
      final rawData = response.data?['data'];
      if (rawData is Map) {
        return IdeaModel.fromJson(Map<String, dynamic>.from(rawData));
      }
      throw ApiException(message: 'Format respons detail ide tidak valid.');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<IdeaModel> createIdea({
    required String title,
    required int categoryId,
    required String location,
    required String summary,
    required Uint8List imageBytes,
    required String imageName,
    required Uint8List documentBytes,
    required String documentName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'title': title.trim(),
        'category_id': categoryId,
        'location': location.trim(),
        'summary': summary.trim(),
        'image': MultipartFile.fromBytes(imageBytes, filename: imageName),
        'document':
            MultipartFile.fromBytes(documentBytes, filename: documentName),
      });

      final response = await _dio.post('/ideas', data: formData);
      final rawData = response.data?['data'];
      if (rawData is Map) {
        return IdeaModel.fromJson(Map<String, dynamic>.from(rawData));
      }
      throw ApiException(message: 'Gagal memproses respons ide baru.');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<IdeaModel> updateIdea({
    required int id,
    required String title,
    required int categoryId,
    required String location,
    required String summary,
    Uint8List? imageBytes,
    String? imageName,
    Uint8List? documentBytes,
    String? documentName,
  }) async {
    try {
      final map = <String, dynamic>{
        '_method': 'PUT',
        'title': title.trim(),
        'category_id': categoryId,
        'location': location.trim(),
        'summary': summary.trim(),
      };

      if (imageBytes != null && imageName != null) {
        map['image'] = MultipartFile.fromBytes(imageBytes, filename: imageName);
      }
      if (documentBytes != null && documentName != null) {
        map['document'] =
            MultipartFile.fromBytes(documentBytes, filename: documentName);
      }

      final formData = FormData.fromMap(map);
      final response = await _dio.post('/ideas/$id', data: formData);
      final rawData = response.data?['data'];
      if (rawData is Map) {
        return IdeaModel.fromJson(Map<String, dynamic>.from(rawData));
      }
      throw ApiException(message: 'Gagal memproses respons pembaruan ide.');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> deleteIdea(int id) async {
    try {
      await _dio.delete('/ideas/$id');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<LikeResult> likeIdea(int id) async {
    try {
      final response = await _dio.post('/ideas/$id/like');
      final rawData = response.data?['data'];
      if (rawData is Map) {
        return LikeResult.fromJson(Map<String, dynamic>.from(rawData));
      }
      throw ApiException(message: 'Format respons like tidak valid.');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<LikeResult> unlikeIdea(int id) async {
    try {
      final response = await _dio.delete('/ideas/$id/like');
      final rawData = response.data?['data'];
      if (rawData is Map) {
        return LikeResult.fromJson(Map<String, dynamic>.from(rawData));
      }
      throw ApiException(message: 'Format respons unlike tidak valid.');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
