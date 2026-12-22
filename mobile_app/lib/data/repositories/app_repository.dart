import 'dart:io';
import 'package:panorama_mobile_app/core/network/api_client.dart';
import 'package:panorama_mobile_app/core/storage/local_storage_service.dart';

class AppRepository {
  final ApiClient apiClient;
  final LocalStorageService localStorage;

  AppRepository({required this.apiClient, required this.localStorage});

  Future<Map<String, dynamic>> stitch({
    required String image1Path,
    required String image2Path,
  }) async {
    final image1 = File(image1Path);
    final image2 = File(image2Path);
    final response = await apiClient.postMultipart(
      image1: image1,
      image2: image2,
    );
    return response;
  }

  Future<void> saveHistory(Map<String, dynamic> record) async {
    final history = localStorage.getHistory();
    history.add(record);
    await localStorage.clearHistory();
    // save again
  }
}
