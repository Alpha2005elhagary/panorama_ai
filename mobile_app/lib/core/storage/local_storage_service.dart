import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart';

class LocalStorageService extends ChangeNotifier {
  static SharedPreferences? _prefs;
  static LocalStorageService? _instance;

  // Scopes persisted data to the currently signed-in user so that
  // each account keeps its own history, gallery, avatar and panorama.
  String? _currentUserId;

  LocalStorageService._();

  String? get currentUserId => _currentUserId;

  /// Binds all user-scoped keys to [userId]. Pass null to detach (sign out).
  void setUser(String? userId) {
    _currentUserId = userId;
  }

  String _scoped(String key) =>
      _currentUserId == null ? key : '${_currentUserId}_$key';

  factory LocalStorageService() => _instance ??= LocalStorageService._();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isReady => _prefs != null;

  SharedPreferences get prefs => _prefs!;

  Future<void> saveAuthToken(String token) async => await _prefs?.setString('auth_token', token);
  String? getAuthToken() => _prefs?.getString('auth_token');
  Future<void> clearAuthToken() async => await _prefs?.remove('auth_token');

  Future<void> saveOnboardingSeen() async => await _prefs?.setBool('onboarding_seen', true);
  bool getOnboardingSeen() => _prefs?.getBool('onboarding_seen') ?? false;

  // Backend URL (Python stitching API)
  Future<void> saveBackendUrl(String url) async => await _prefs?.setString('backend_url', url);
  String? getBackendUrl() => _prefs?.getString('backend_url');

  // Appearance / theme mode
  Future<void> saveThemeMode(String mode) async => await _prefs?.setString('theme_mode', mode);
  String? getThemeMode() => _prefs?.getString('theme_mode');

  // Profile avatar (local file path) - scoped per user
  Future<void> saveAvatarPath(String? path) async {
    final key = _scoped('profile_avatar_path');
    if (path == null || path.isEmpty) {
      await _prefs?.remove(key);
    } else {
      await _prefs?.setString(key, path);
    }
  }
  String? getAvatarPath() => _prefs?.getString(_scoped('profile_avatar_path'));

  Future<void> saveLastPanorama({required String path, required String timestamp, required int image1Size, required int image2Size}) async {
    await _prefs?.setString(_scoped('last_panorama'), jsonEncode({'path': path, 'timestamp': timestamp, 'image1_size': image1Size, 'image2_size': image2Size}));
  }

  Map<String, dynamic>? getLastPanorama() {
    final data = _prefs?.getString(_scoped('last_panorama'));
    return data == null ? null : jsonDecode(data) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getHistory() {
    final data = _prefs?.getString(_scoped('stitching_history'));
    if (data == null) return [];
    try {
      return (jsonDecode(data) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  /// Appends [record] to the persisted stitching history (newest first).
  Future<void> addHistory(Map<String, dynamic> record) async {
    final history = getHistory();
    history.insert(0, record);
    await _prefs?.setString(_scoped('stitching_history'), jsonEncode(history));
  }

  Future<void> saveHistory(List<Map<String, dynamic>> history) async {
    await _prefs?.setString(_scoped('stitching_history'), jsonEncode(history));
  }

  Future<void> clearHistory() async {
    await _prefs?.remove(_scoped('stitching_history'));
    await _prefs?.remove(_scoped('last_panorama'));
  }

  // Persisted gallery projects
  Future<void> saveProjects(List<Map<String, dynamic>> projects) async {
    await _prefs?.setString(_scoped('gallery_projects'), jsonEncode(projects));
  }

  List<Map<String, dynamic>>? getProjects() {
    final data = _prefs?.getString(_scoped('gallery_projects'));
    if (data == null) return null;
    try {
      return (jsonDecode(data) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  /// Size in bytes of the locally stored database records
  /// (gallery projects, stitching history and last panorama).
  int getDatabaseSizeBytes() {
    final keys = [
      _scoped('gallery_projects'),
      _scoped('stitching_history'),
      _scoped('last_panorama'),
    ];
    var total = 0;
    for (final key in keys) {
      final value = _prefs?.getString(key);
      if (value != null) total += utf8.encode(value).length;
    }
    return total;
  }

  /// Removes all app-owned temporary data without touching auth or settings.
  Future<void> clearAppData() async {
    await clearHistory();
    await _prefs?.remove(_scoped('gallery_projects'));
  }
}
