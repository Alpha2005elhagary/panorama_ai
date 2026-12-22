import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart';

class LocalStorageService extends ChangeNotifier {
  static SharedPreferences? _prefs;
  static LocalStorageService? _instance;

  LocalStorageService._();

  factory LocalStorageService() => _instance ??= LocalStorageService._();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs => _prefs!;

  Future<void> saveAuthToken(String token) async => await _prefs?.setString('auth_token', token);
  String? getAuthToken() => _prefs?.getString('auth_token');
  Future<void> clearAuthToken() async => await _prefs?.remove('auth_token');

  Future<void> saveOnboardingSeen() async => await _prefs?.setBool('onboarding_seen', true);
  bool getOnboardingSeen() => _prefs?.getBool('onboarding_seen') ?? false;

  Future<void> saveLastPanorama({required String path, required String timestamp, required int image1Size, required int image2Size}) async {
    await _prefs?.setString('last_panorama', jsonEncode({'path': path, 'timestamp': timestamp, 'image1_size': image1Size, 'image2_size': image2Size}));
  }

  Map<String, dynamic>? getLastPanorama() {
    final data = _prefs?.getString('last_panorama');
    return data == null ? null : jsonDecode(data) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> getHistory() {
    final data = _prefs?.getString('stitching_history');
    if (data == null) return [];
    return (jsonDecode(data) as List).cast<Map<String, dynamic>>();
  }

  Future<void> clearHistory() async {
    await _prefs?.remove('stitching_history');
    await _prefs?.remove('last_panorama');
  }
}
