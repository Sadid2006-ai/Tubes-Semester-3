import 'idea_model.dart';
import 'user_model.dart';

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class DashboardSummary {
  final int total;
  final int diajukan;
  final int diproses;
  final int diterima;
  final int realisasiIde;
  final int selesai;
  final int myIdeasCount;

  const DashboardSummary({
    this.total = 0,
    this.diajukan = 0,
    this.diproses = 0,
    this.diterima = 0,
    this.realisasiIde = 0,
    this.selesai = 0,
    this.myIdeasCount = 0,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      total: _parseInt(json['total']),
      diajukan: _parseInt(json['diajukan']),
      diproses: _parseInt(json['diproses']),
      diterima: _parseInt(json['diterima']),
      realisasiIde: _parseInt(json['realisasi_ide']),
      selesai: _parseInt(json['selesai']),
      myIdeasCount: _parseInt(json['my_ideas_count']),
    );
  }
}

class DashboardData {
  final UserModel? user;
  final DashboardSummary summary;
  final List<IdeaModel> myRecentIdeas;

  const DashboardData({
    this.user,
    this.summary = const DashboardSummary(),
    this.myRecentIdeas = const [],
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final rawSummary = json['summary'];
    final rawRecent = json['my_recent_ideas'];

    return DashboardData(
      user: json['user'] is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(json['user']))
          : null,
      summary: rawSummary is Map
          ? DashboardSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : const DashboardSummary(),
      myRecentIdeas: rawRecent is List
          ? rawRecent
                .whereType()
                .map((e) => IdeaModel.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }
}
