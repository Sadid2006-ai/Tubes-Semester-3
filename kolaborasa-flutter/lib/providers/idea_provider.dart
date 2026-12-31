import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/idea_model.dart';
import '../services/idea_service.dart';

class IdeaProvider extends ChangeNotifier {
  IdeaProvider({IdeaService? ideaService})
      : _ideaService = ideaService ?? IdeaService();

  final IdeaService _ideaService;

  // State Home
  List<IdeaModel> _latestIdeas = [];
  int _totalIdeasCount = 0;
  bool _homeLoading = false;
  String? _homeError;
  int _homeRequestId = 0;

  // State List Ide
  List<IdeaModel> _ideas = [];
  IdeaMeta _meta = const IdeaMeta();
  bool _listLoading = false;
  bool _loadingMore = false;
  String? _listError;
  String _locationFilter = '';
  int? _categoryIdFilter;
  int _listRequestId = 0;

  // State Detail Ide
  IdeaModel? _selectedIdea;
  bool _detailLoading = false;
  String? _detailError;

  // State Like per ide (untuk mencegah double submit)
  final Set<int> _likingIdeaIds = {};

  // Getters
  List<IdeaModel> get latestIdeas => _latestIdeas;
  int get totalIdeasCount => _totalIdeasCount;
  bool get homeLoading => _homeLoading;
  String? get homeError => _homeError;

  List<IdeaModel> get ideas => _ideas;
  IdeaMeta get meta => _meta;
  bool get listLoading => _listLoading;
  bool get loadingMore => _loadingMore;
  String? get listError => _listError;
  String get locationFilter => _locationFilter;
  int? get categoryIdFilter => _categoryIdFilter;
  bool get hasMore => _meta.currentPage < _meta.lastPage;

  IdeaModel? get selectedIdea => _selectedIdea;
  bool get detailLoading => _detailLoading;
  String? get detailError => _detailError;

  bool isLiking(int ideaId) => _likingIdeaIds.contains(ideaId);

  Future<void> fetchHomeData() async {
    final requestId = ++_homeRequestId;
    _homeLoading = true;
    _homeError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _ideaService.getLatestIdeas(limit: 9),
        _ideaService.getIdeas(page: 1, perPage: 1),
      ]);
      if (requestId != _homeRequestId) return;
      _latestIdeas = results[0] as List<IdeaModel>;
      final paginated = results[1] as PaginatedIdeas;
      _totalIdeasCount = paginated.meta.total;
    } catch (e) {
      if (requestId == _homeRequestId) {
        _homeError = ApiClient.parseError(e).message;
      }
    } finally {
      if (requestId == _homeRequestId) {
        _homeLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> setFilters({
    String? location,
    int? categoryId,
    bool clearCategory = false,
  }) async {
    _locationFilter = location?.trim() ?? _locationFilter;
    if (clearCategory) {
      _categoryIdFilter = null;
    } else if (categoryId != null) {
      _categoryIdFilter = categoryId;
    }
    await fetchIdeas(refresh: true);
  }

  Future<void> resetFilters() async {
    _locationFilter = '';
    _categoryIdFilter = null;
    await fetchIdeas(refresh: true);
  }

  Future<void> fetchIdeas({bool refresh = false}) async {
    if (_listLoading && !refresh) return;

    final requestId = ++_listRequestId;
    _listLoading = true;
    _loadingMore = false;
    _listError = null;
    notifyListeners();

    try {
      final result = await _ideaService.getIdeas(
        page: 1,
        perPage: 10,
        location: _locationFilter,
        categoryId: _categoryIdFilter,
      );
      if (requestId != _listRequestId) return;
      _ideas = result.data;
      _meta = result.meta;
    } catch (e) {
      if (requestId == _listRequestId) {
        _listError = ApiClient.parseError(e).message;
      }
    } finally {
      if (requestId == _listRequestId) {
        _listLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreIdeas() async {
    if (_listLoading || _loadingMore || !hasMore) return;

    final requestId = _listRequestId;
    _loadingMore = true;
    notifyListeners();

    try {
      final nextPage = _meta.currentPage + 1;
      final result = await _ideaService.getIdeas(
        page: nextPage,
        perPage: _meta.perPage,
        location: _locationFilter,
        categoryId: _categoryIdFilter,
      );
      if (requestId != _listRequestId) return;
      _ideas = [..._ideas, ...result.data];
      _meta = result.meta;
    } catch (_) {
      // Abaikan error load more agar list yang sudah tampil tetap terjaga.
    } finally {
      if (requestId == _listRequestId) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchIdeaDetail(int id) async {
    _detailLoading = true;
    _detailError = null;
    notifyListeners();

    try {
      _selectedIdea = await _ideaService.getIdeaDetail(id);
    } catch (e) {
      _detailError = ApiClient.parseError(e).message;
      _selectedIdea = null;
    } finally {
      _detailLoading = false;
      notifyListeners();
    }
  }

  /// Toggle like secara optimistic dan kembalikan ke nilai awal jika gagal.
  Future<void> toggleLike(IdeaModel idea) async {
    if (_likingIdeaIds.contains(idea.id)) return;

    final prevCount = idea.likesCount;
    final prevLiked = idea.isLiked;
    final nextLiked = !prevLiked;
    final nextCount = nextLiked ? prevCount + 1 : (prevCount > 0 ? prevCount - 1 : 0);

    _likingIdeaIds.add(idea.id);
    _syncIdeaLikeState(idea.id, nextCount, nextLiked);
    notifyListeners();

    try {
      final result = prevLiked
          ? await _ideaService.unlikeIdea(idea.id)
          : await _ideaService.likeIdea(idea.id);
      _syncIdeaLikeState(idea.id, result.likesCount, result.isLiked);
    } catch (e) {
      _syncIdeaLikeState(idea.id, prevCount, prevLiked);
      rethrow;
    } finally {
      _likingIdeaIds.remove(idea.id);
      notifyListeners();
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
    final created = await _ideaService.createIdea(
      title: title,
      categoryId: categoryId,
      location: location,
      summary: summary,
      imageBytes: imageBytes,
      imageName: imageName,
      documentBytes: documentBytes,
      documentName: documentName,
    );
    await Future.wait([
      fetchIdeas(refresh: true),
      fetchHomeData(),
    ]);
    return created;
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
    final updated = await _ideaService.updateIdea(
      id: id,
      title: title,
      categoryId: categoryId,
      location: location,
      summary: summary,
      imageBytes: imageBytes,
      imageName: imageName,
      documentBytes: documentBytes,
      documentName: documentName,
    );
    _selectedIdea = updated;
    _replaceIdeaInLists(updated);
    notifyListeners();
    return updated;
  }

  Future<void> deleteIdea(int id) async {
    await _ideaService.deleteIdea(id);
    _ideas.removeWhere((item) => item.id == id);
    _latestIdeas.removeWhere((item) => item.id == id);
    if (_selectedIdea?.id == id) {
      _selectedIdea = null;
    }
    if (_totalIdeasCount > 0) {
      _totalIdeasCount -= 1;
    }
    if (_meta.total > 0) {
      _meta = IdeaMeta(
        currentPage: _meta.currentPage,
        lastPage: _meta.lastPage,
        perPage: _meta.perPage,
        total: _meta.total - 1,
      );
    }
    notifyListeners();
  }

  void _syncIdeaLikeState(int ideaId, int likesCount, bool isLiked) {
    _ideas = _ideas
        .map((item) => item.id == ideaId
            ? item.copyWith(likesCount: likesCount, isLiked: isLiked)
            : item)
        .toList();
    _latestIdeas = _latestIdeas
        .map((item) => item.id == ideaId
            ? item.copyWith(likesCount: likesCount, isLiked: isLiked)
            : item)
        .toList();
    if (_selectedIdea?.id == ideaId) {
      _selectedIdea = _selectedIdea!.copyWith(
        likesCount: likesCount,
        isLiked: isLiked,
      );
    }
  }

  void _replaceIdeaInLists(IdeaModel updated) {
    _ideas = _ideas
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    _latestIdeas = _latestIdeas
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
  }
}
