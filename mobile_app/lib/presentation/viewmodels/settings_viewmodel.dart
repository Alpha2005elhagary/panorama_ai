import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/local_database.dart';
import '../../core/storage/local_storage_service.dart';

class SettingsViewModel extends ChangeNotifier {
  final ApiClient _apiClient;
  final LocalStorageService _localStorage;
  final LocalDatabase _database;

  bool _isConnected = false;
  bool _isTesting = false;
  bool _isClearingCache = false;
  int? _latencyMs;
  int _cacheBytes = 0;
  int _databaseBytes = 0;
  int _imageBytes = 0;
  int _historyCount = 0;
  int _projectCount = 0;
  List<Map<String, dynamic>> _history = [];

  late ThemeMode _themeMode;

  SettingsViewModel({
    required ApiClient apiClient,
    required LocalStorageService localStorage,
    required LocalDatabase database,
  })  : _apiClient = apiClient,
        _localStorage = localStorage,
        _database = database {
    _themeMode = _parseThemeMode(_localStorage.getThemeMode());
  }

  ThemeMode get themeMode => _themeMode;

  static ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  /// Changes and persists the app theme mode (dark / light / system).
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final value = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.system
            ? 'system'
            : 'dark';
    await _localStorage.saveThemeMode(value);
  }

  String get backendUrl => _apiClient.baseUrl;
  bool get isConnected => _isConnected;
  bool get isTesting => _isTesting;
  bool get isClearingCache => _isClearingCache;
  int? get latencyMs => _latencyMs;
  int get cacheBytes => _cacheBytes;
  int get databaseBytes => _databaseBytes;
  int get imageBytes => _imageBytes;
  int get historyCount => _historyCount;
  int get projectCount => _projectCount;
  List<Map<String, dynamic>> get history => List.unmodifiable(_history);
  int get totalBytes => _cacheBytes + _databaseBytes + _imageBytes;
  String get defaultCloudUrl => AppConstants.cloudStitchBaseUrl;

  String get cacheSizeLabel => formatBytes(_cacheBytes);
  String get databaseSizeLabel => formatBytes(_databaseBytes);
  String get imageSizeLabel => formatBytes(_imageBytes);
  String get totalSizeLabel => formatBytes(totalBytes);

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Loads real storage stats and checks the backend connection once.
  Future<void> ensureLoaded() async {
    await refresh();
  }

  /// Recomputes cache/database/image usage and history list.
  Future<void> refresh() async {
    await refreshStorage();
    await testConnection();
  }

  /// Recomputes real storage stats from the device.
  Future<void> refreshStorage() async {
    _cacheBytes = await _calculateCacheBytes();
    _databaseBytes = await _database.getDatabaseSizeBytes();
    _imageBytes = await _calculateImageBytes();
    _projectCount = await _database.getProjectCount();
    _history = await _database.getHistory();
    _historyCount = _history.length;
    notifyListeners();
  }

  Future<int> _calculateCacheBytes() async {
    try {
      final dir = await getTemporaryDirectory();
      if (!await dir.exists()) return 0;
      var total = 0;
      await for (final entity
          in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {
            // Skip files that disappear while counting.
          }
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _calculateImageBytes() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final panoramaDir = Directory('${dir.path}/panoramas');
      if (!await panoramaDir.exists()) return 0;
      var total = 0;
      await for (final entity in panoramaDir.list(followLinks: false)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {
            // Skip unreadable files.
          }
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  Future<void> updateBackendUrl(String url) async {
    _apiClient.setBaseUrl(url);
    await _localStorage.saveBackendUrl(_apiClient.baseUrl);
    _isConnected = false;
    _latencyMs = null;
    notifyListeners();
  }

  Future<void> resetBackendUrl() async {
    await updateBackendUrl(AppConstants.cloudStitchBaseUrl);
    await testConnection();
  }

  /// Calls `GET /api/health` on the configured backend URL.
  Future<bool> testConnection() async {
    if (_isTesting) return _isConnected;
    if (_apiClient.baseUrl.trim().isEmpty) {
      _isConnected = false;
      _latencyMs = null;
      notifyListeners();
      return false;
    }
    _isTesting = true;
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    final ok = await _apiClient.checkHealth();
    stopwatch.stop();

    _isTesting = false;
    _isConnected = ok;
    _latencyMs = ok ? stopwatch.elapsedMilliseconds : null;
    notifyListeners();
    return ok;
  }

  /// Deletes temporary/cached files and returns how many bytes were freed.
  Future<int> clearCache() async {
    if (_isClearingCache) return 0;
    _isClearingCache = true;
    notifyListeners();

    final before = await _calculateCacheBytes();
    try {
      final dir = await getTemporaryDirectory();
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {
            // Some files may be in use; skip them.
          }
        }
      }
    } catch (_) {
      // Ignore filesystem errors and report the real remaining size.
    }

    _cacheBytes = await _calculateCacheBytes();
    await refreshStorage();
    _isClearingCache = false;
    notifyListeners();
    final freed = before - _cacheBytes;
    return freed < 0 ? 0 : freed;
  }

  /// Clears persisted stitching history (keeps saved gallery projects).
  Future<void> clearHistory() async {
    await _database.clearHistory();
    await refreshStorage();
  }

  /// Deletes one history record by its database row id.
  Future<void> deleteHistoryRecord(int rowId) async {
    await _database.deleteHistory(rowId);
    await refreshStorage();
  }
}
