import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolaborasa_flutter/models/dashboard_model.dart';
import 'package:kolaborasa_flutter/models/idea_model.dart';
import 'package:kolaborasa_flutter/providers/dashboard_provider.dart';
import 'package:kolaborasa_flutter/services/dashboard_service.dart';

class _FakeDashboardService extends DashboardService {
  _FakeDashboardService(this.data);

  final DashboardData data;

  @override
  Future<DashboardData> fetchDashboard({CancelToken? cancelToken}) async {
    return data;
  }

  @override
  Future<String> updateIdeaStatus({
    required int ideaId,
    required String status,
  }) async {
    return status;
  }
}

void main() {
  test('dashboard response parses all recent ideas', () {
    final data = DashboardData.fromJson({
      'summary': {'total': 1, 'diajukan': 1},
      'recent_ideas': [
        {
          'id': 12,
          'title': 'Ruang terbuka hijau',
          'status': 'Diajukan',
          'user_id': 2,
        },
      ],
    });

    expect(data.recentIdeas.single.id, 12);
    expect(data.recentIdeas.single.status, 'Diajukan');
  });

  test('updating an idea status updates dashboard data and counts', () async {
    final idea = IdeaModel(
      id: 12,
      title: 'Ruang terbuka hijau',
      location: 'Bandung',
      summary: 'Tambah ruang terbuka hijau.',
      status: 'Diajukan',
      categoryId: 1,
      userId: 2,
      imageUrl: '',
      documentUrl: '',
      likesCount: 0,
      isLiked: false,
      canEdit: false,
      canDelete: false,
    );
    final dashboardData = DashboardData(
      summary: const DashboardSummary(total: 1, diajukan: 1),
      recentIdeas: [idea],
      myRecentIdeas: [idea],
    );
    final provider = DashboardProvider(
      service: _FakeDashboardService(dashboardData),
    );
    addTearDown(provider.dispose);

    await provider.loadDashboard();
    await provider.updateIdeaStatus(ideaId: idea.id, status: 'Diproses');

    expect(provider.data.recentIdeas.single.status, 'Diproses');
    expect(provider.data.myRecentIdeas.single.status, 'Diproses');
    expect(provider.summary.diajukan, 0);
    expect(provider.summary.diproses, 1);
    expect(provider.summary.total, 1);
  });
}
