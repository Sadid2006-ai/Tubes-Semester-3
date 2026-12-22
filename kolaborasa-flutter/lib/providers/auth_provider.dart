import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../models/idea_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Satu tempat untuk status login, token, dan role (tamu, user, admin).
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  UserModel? _user;
  String? _token;
  List<UserModel> _devAccounts = [];
  bool _initialized = false;
  bool _loadingDevAccounts = false;

  UserModel? get user => _user;
  String? get token => _token;
  List<UserModel> get devAccounts => _devAccounts;
  bool get initialized => _initialized;
  bool get loadingDevAccounts => _loadingDevAccounts;

  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isGuest => _user == null;

  String get roleLabel {
    if (_user == null) return 'Tamu';
    return _user!.isAdmin ? 'Admin' : 'User';
  }

  bool canEditIdea(IdeaModel idea) {
    if (_user == null) return false;
    return idea.canEdit || idea.userId == _user!.id;
  }

  bool canDeleteIdea(IdeaModel idea) {
    if (_user == null) return false;
    return idea.canDelete || idea.userId == _user!.id || isAdmin;
  }

  Future<void> init() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(ApiClient.tokenStorageKey);
    final savedUserJson = prefs.getString(ApiClient.userStorageKey);

    if (savedUserJson != null && savedUserJson.isNotEmpty) {
      try {
        final map = jsonDecode(savedUserJson) as Map<String, dynamic>;
        _user = UserModel.fromJson(map);
      } catch (_) {
        _user = null;
      }
    }

    _initialized = true;
    notifyListeners();

    if (kDebugMode) {
      await loadDevAccounts();
    }
  }

  Future<void> loadDevAccounts() async {
    if (!kDebugMode) return;
    _loadingDevAccounts = true;
    notifyListeners();

    try {
      _devAccounts = await _authService.getDevAccounts();
    } catch (_) {
      _devAccounts = [];
    } finally {
      _loadingDevAccounts = false;
      notifyListeners();
    }
  }

  /// Khusus mode debug: ganti akun uji lokal (null = Tamu).
  Future<void> switchDevAccount(UserModel? account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiClient.tokenStorageKey);
    _token = null;

    if (account == null) {
      await prefs.remove(ApiClient.devUserIdStorageKey);
      await prefs.remove(ApiClient.userStorageKey);
      _user = null;
    } else {
      await prefs.setString(
        ApiClient.devUserIdStorageKey,
        account.id.toString(),
      );
      await prefs.setString(
        ApiClient.userStorageKey,
        jsonEncode(account.toJson()),
      );
      _user = account;
    }

    notifyListeners();
  }

  /// Dipakai saat modul login dari teman selesai.
  Future<void> setAuthSession({
    required UserModel user,
    required String token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiClient.devUserIdStorageKey);
    await prefs.setString(ApiClient.tokenStorageKey, token);
    await prefs.setString(ApiClient.userStorageKey, jsonEncode(user.toJson()));
    _token = token;
    _user = user;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiClient.tokenStorageKey);
    await prefs.remove(ApiClient.devUserIdStorageKey);
    await prefs.remove(ApiClient.userStorageKey);
    _token = null;
    _user = null;
    notifyListeners();
  }
}
