import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/dashboard_model.dart';
import '../models/idea_model.dart';
import '../services/dashboard_service.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider({DashboardService? service})
    : _service = service ?? DashboardService();

  final DashboardService _service;

  DashboardData _data = const DashboardData();
  bool _loading = false;
  String? _errorMessage;
  bool _unauthorized = false;
  CancelToken? _cancelToken;

  DashboardData get data => _data;
  DashboardSummary get summary => _data.summary;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  bool get unauthorized => _unauthorized;

  Future<void> loadDashboard({bool force = false}) async {
    if (_loading && !force) return;

    _cancelToken?.cancel('Refresh dashboard');
    _cancelToken = CancelToken();

    _loading = true;
    _errorMessage = null;
    _unauthorized = false;
    notifyListeners();

    try {
      _data = await _service.fetchDashboard(cancelToken: _cancelToken);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        _unauthorized = true;
        _errorMessage = 'Sesi berakhir. Silakan masuk kembali.';
      } else {
        _errorMessage = e.message.isNotEmpty
            ? e.message
            : 'Gagal memuat data dashboard dari server.';
      }
    } catch (_) {
      _errorMessage = 'Gagal memuat data dashboard dari server.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updateIdeaStatus({
    required int ideaId,
    required String status,
  }) async {
    try {
      final updatedStatus = await _service.updateIdeaStatus(
        ideaId: ideaId,
        status: status,
      );
      final ideaIndex = _data.recentIdeas.indexWhere(
        (idea) => idea.id == ideaId,
      );
      if (ideaIndex < 0) {
        await loadDashboard(force: true);
        return;
      }

      final previousStatus = _data.recentIdeas[ideaIndex].status;
      final oldSummary = _data.summary;
      final nextSummary = oldSummary.copyWith(
        diajukan: _adjustStatusCount(
          oldSummary.diajukan,
          'Diajukan',
          previousStatus,
          updatedStatus,
        ),
        diproses: _adjustStatusCount(
          oldSummary.diproses,
          'Diproses',
          previousStatus,
          updatedStatus,
        ),
        diterima: _adjustStatusCount(
          oldSummary.diterima,
          'Diterima',
          previousStatus,
          updatedStatus,
        ),
        realisasiIde: _adjustStatusCount(
          oldSummary.realisasiIde,
          'Realisasi Ide',
          previousStatus,
          updatedStatus,
        ),
        selesai: _adjustStatusCount(
          oldSummary.selesai,
          'Selesai',
          previousStatus,
          updatedStatus,
        ),
      );

      List<IdeaModel> updateStatusIn(List<IdeaModel> ideas) {
        return ideas
            .map(
              (idea) => idea.id == ideaId
                  ? idea.copyWith(status: updatedStatus)
                  : idea,
            )
            .toList();
      }

      _data = _data.copyWith(
        summary: nextSummary,
        recentIdeas: updateStatusIn(_data.recentIdeas),
        myRecentIdeas: updateStatusIn(_data.myRecentIdeas),
      );
      notifyListeners();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        _unauthorized = true;
        notifyListeners();
      }
      rethrow;
    }
  }

  int _adjustStatusCount(
    int count,
    String status,
    String previousStatus,
    String updatedStatus,
  ) {
    if (previousStatus == updatedStatus) return count;
    if (previousStatus == status) return count > 0 ? count - 1 : 0;
    if (updatedStatus == status) return count + 1;
    return count;
  }

  void reset() {
    _cancelToken?.cancel();
    _data = const DashboardData();
    _errorMessage = null;
    _unauthorized = false;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }
}
