import 'package:dio/dio.dart';

class CommentService {
  final Dio dio;

  CommentService(this.dio);

  // Mengambil semua komentar berdasarkan ID ide
  Future<List<dynamic>> getComments(int ideaId) async {
    try {
      final response = await dio.get('/komentar/ide/$ideaId');

      return response.data['data'] ?? [];
    } catch (e) {
      rethrow;
    }
  }

  // Menambahkan komentar
  Future<void> addComment({
    required int ideaId,
    required int userId,
    required String content,
    required int rating,
  }) async {
    try {
      await dio.post('/komentar', data: {
        'idea_id': ideaId,
        'user_id': userId,
        'content': content,
        'rating': rating,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Like atau unlike komentar
  Future<Map<String, dynamic>> toggleLike({
    required int commentId,
    required int userId,
  }) async {
    try {
      final response = await dio.post(
        '/komentar/$commentId/like',
        data: {
          'user_id': userId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
