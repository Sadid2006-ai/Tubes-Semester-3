import 'user_model.dart';

class ProfileResponse {
  final UserModel? user;
  final int ideasCount;

  const ProfileResponse({this.user, this.ideasCount = 0});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final rawStats = json['stats'];

    int parsedCount = 0;
    if (rawStats is Map) {
      final v = rawStats['ideas_count'];
      if (v is num) {
        parsedCount = v.toInt();
      } else if (v != null) {
        parsedCount = int.tryParse(v.toString()) ?? 0;
      }
    }

    return ProfileResponse(
      user: rawUser is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(rawUser))
          : null,
      ideasCount: parsedCount,
    );
  }
}

class UpdateProfileResult {
  final UserModel? user;
  final String message;

  const UpdateProfileResult({this.user, required this.message});
}
