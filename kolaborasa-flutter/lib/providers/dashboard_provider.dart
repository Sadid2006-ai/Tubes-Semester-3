import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/dashboard_model.dart';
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
