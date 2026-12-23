import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:panorama_mobile_app/core/constants/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// HTTP client for the FastAPI panorama stitching backend.
class ApiClient {
  final http.Client _client;
  String _baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = _normalize(baseUrl ?? AppConstants.defaultStitchBaseUrl());

  String get baseUrl => _baseUrl;

  /// Updates the backend URL (called from Settings).
  void setBaseUrl(String url) {
    final normalized = _normalize(url);
    if (normalized.isNotEmpty) _baseUrl = normalized;
  }

  static String _normalize(String url) {
    var value = url.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  /// Builds an absolute URL from a server-relative path (e.g. `/results/x.jpg`).
  String resolveUrl(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    final path = pathOrUrl.startsWith('/') ? pathOrUrl : '/$pathOrUrl';
    return '$_baseUrl$path';
  }

  /// Checks `GET /api/health`. Returns true when the backend is reachable.
  Future<bool> checkHealth({Duration timeout = const Duration(seconds: 5)}) async {
    try {
      final response =
          await _client.get(Uri.parse('$_baseUrl/api/health')).timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> postMultipart({
    required List<File> images,
    String mode = 'homography',
    String resolution = 'original',
  }) async {
    final request =
        http.MultipartRequest('POST', Uri.parse('$_baseUrl/api/stitch'))
          ..fields['mode'] = mode
          ..fields['resolution'] = resolution;
    for (final image in images) {
      request.files.add(await http.MultipartFile.fromPath('images', image.path));
    }

    try {
      final streamedResponse =
          await request.send().timeout(AppConstants.apiTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic>? decoded;
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) decoded = raw;
      } catch (_) {
        decoded = null;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          throw ApiException('Unexpected server response', response.statusCode);
        }
        return decoded;
      }

      final detail = decoded?['detail']?.toString();
      throw ApiException(
        detail ?? 'Server error (${response.statusCode})',
        response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Request timed out. Check the server URL.');
    } on SocketException {
      throw ApiException('Cannot reach the stitching server.');
    } on http.ClientException catch (e) {
      throw ApiException('API error: ${e.message}');
    } catch (e) {
      throw ApiException('API error: $e');
    }
  }

  void dispose() => _client.close();
}
