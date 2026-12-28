import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../models/user_model.dart';
import '../services/profile_service.dart';
import 'auth_provider.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileService? service})
    : _service = service ?? ProfileService();

  final ProfileService _service;

  UserModel? _profileUser;
  int _ideasCount = 0;
  bool _loading = false;
  bool _saving = false;
  String? _message;
  String? _submitError;
  Map<String, String> _fieldErrors = const {};
  bool _unauthorized = false;
  CancelToken? _cancelToken;

  UserModel? get profileUser => _profileUser;
  int get ideasCount => _ideasCount;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get message => _message;
  String? get submitError => _submitError;
  Map<String, String> get fieldErrors => _fieldErrors;
  bool get unauthorized => _unauthorized;

  Future<void> loadProfile({AuthProvider? auth}) async {
    _cancelToken?.cancel('Load profile');
    _cancelToken = CancelToken();

    _loading = true;
    _submitError = null;
    _unauthorized = false;
    notifyListeners();

    try {
      final res = await _service.fetchProfile(cancelToken: _cancelToken);
      _ideasCount = res.ideasCount;

      if (res.user != null) {
        _profileUser = res.user;
        await _persistUser(res.user!, auth: auth);
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        _unauthorized = true;
        _submitError = 'Sesi berakhir. Silakan masuk kembali.';
      } else {
        _submitError = e.message.isNotEmpty
            ? e.message
            : 'Gagal memuat data profil. Pastikan backend & sesi login aktif.';
      }
    } catch (_) {
      _submitError =
          'Gagal memuat data profil. Pastikan backend & sesi login aktif.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    AuthProvider? auth,
  }) async {
    _message = null;
    _submitError = null;
    _fieldErrors = const {};
    _unauthorized = false;
    _saving = true;
    notifyListeners();

    try {
      final res = await _service.updateProfile(name: name, email: email);
      if (res.user != null) {
        _profileUser = res.user;
        await _persistUser(res.user!, auth: auth);
      }
      _message = res.message;
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        _unauthorized = true;
        _submitError = 'Sesi berakhir. Silakan masuk kembali.';
      } else if (e.fieldErrors.isNotEmpty) {
        _fieldErrors = e.fieldErrors;
        _submitError = e.message.isNotEmpty ? e.message : null;
      } else {
        _submitError = e.message.isNotEmpty
            ? e.message
            : 'Gagal memperbarui profil. Silakan coba lagi.';
      }
      return false;
    } catch (_) {
      _submitError = 'Gagal memperbarui profil. Silakan coba lagi.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  void clearFeedback() {
    _message = null;
    _submitError = null;
    _fieldErrors = const {};
    notifyListeners();
  }

  Future<void> _persistUser(UserModel user, {AuthProvider? auth}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiClient.userStorageKey, jsonEncode(user.toJson()));

    final token = auth?.token ?? prefs.getString(ApiClient.tokenStorageKey);
    if (auth != null && token != null && token.isNotEmpty) {
      await auth.setAuthSession(user: user, token: token);
    }
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }
}
