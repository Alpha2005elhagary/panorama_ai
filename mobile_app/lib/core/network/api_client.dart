import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:panorama_mobile_app/core/constants/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
}

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> postMultipart({
    required File image1,
    required File image2,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('${AppConstants.stitchBaseUrl}/api/stitch'))
      ..files.add(await http.MultipartFile.fromPath('image1', image1.path))
      ..files.add(await http.MultipartFile.fromPath('image2', image2.path));

    try {
      final streamedResponse = await request.send().timeout(AppConstants.apiTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      throw ApiException('Server error', response.statusCode);
    } on SocketException {
      throw ApiException('No internet connection');
    } catch (e) {
      throw ApiException('API error: $e');
    }
  }

  void dispose() => _client.close();
}
