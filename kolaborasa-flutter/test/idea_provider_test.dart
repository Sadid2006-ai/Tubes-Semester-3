import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolaborasa_flutter/models/idea_model.dart';
import 'package:kolaborasa_flutter/providers/idea_provider.dart';
import 'package:kolaborasa_flutter/services/idea_service.dart';

class _MemoryIdeaService extends IdeaService {
  _MemoryIdeaService() : super(dio: Dio());

  final List<IdeaModel> _ideas = [];

  @override
  Future<PaginatedIdeas> getIdeas({
    int page = 1,
    int perPage = 9,
    String? location,
    int? categoryId,
    String? search,
  }) async {
    final start = (page - 1) * perPage;
    final end = start + perPage < _ideas.length
        ? start + perPage
        : _ideas.length;
    final items = start >= _ideas.length
        ? <IdeaModel>[]
        : _ideas.sublist(start, end);
    return PaginatedIdeas(
      data: items,
      meta: IdeaMeta(
        currentPage: page,
        lastPage: _ideas.isEmpty ? 1 : (_ideas.length + perPage - 1) ~/ perPage,
        perPage: perPage,
        total: _ideas.length,
      ),
    );
  }

  @override
  Future<List<IdeaModel>> getLatestIdeas({int limit = 9}) async {
    return _ideas.take(limit).toList();
  }

  @override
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
    final idea = IdeaModel(
      id: _ideas.length + 1,
      title: title,
      location: location,
      summary: summary,
      status: 'Diajukan',
      categoryId: categoryId,
      userId: 1,
      imageUrl: '',
      documentUrl: '',
      likesCount: 0,
      isLiked: false,
      canEdit: true,
      canDelete: true,
    );
    _ideas.insert(0, idea);
    return idea;
  }
}

void main() {
  test('creating an idea refreshes home and idea-list totals', () async {
    final provider = IdeaProvider(ideaService: _MemoryIdeaService());
    addTearDown(provider.dispose);

    await provider.createIdea(
      title: 'Ruang terbuka hijau',
      categoryId: 1,
      location: 'Bandung',
      summary: 'Tambah ruang terbuka hijau.',
      imageBytes: Uint8List.fromList([1]),
      imageName: 'idea.jpg',
      documentBytes: Uint8List.fromList([1]),
      documentName: 'idea.pdf',
    );

    expect(provider.totalIdeasCount, 1);
    expect(provider.meta.total, 1);
    expect(provider.ideas.single.title, 'Ruang terbuka hijau');
  });
}
