import 'package:flutter/foundation.dart';

class SettingsViewModel extends ChangeNotifier {
  String _backendUrl = 'http://192.168.1.42:8000';
  bool _isConnected = true;
  bool _isDarkTheme = true;
  int _cacheSizeMb = 142;

  String get backendUrl => _backendUrl;
  bool get isConnected => _isConnected;
  bool get isDarkTheme => _isDarkTheme;
  int get cacheSizeMb => _cacheSizeMb;

  void updateBackendUrl(String url) {
    _backendUrl = url;
    notifyListeners();
  }

  Future<void> testConnection() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isConnected = _backendUrl.startsWith('http');
    notifyListeners();
  }

  void clearCache() {
    _cacheSizeMb = 0;
    notifyListeners();
  }

  void toggleTheme(bool value) {
    _isDarkTheme = value;
    notifyListeners();
  }
}