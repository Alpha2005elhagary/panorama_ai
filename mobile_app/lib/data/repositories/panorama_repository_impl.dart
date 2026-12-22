import 'dart:io';

import '../../core/network/api_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../domain/repositories/panorama_repository.dart';
import '../mock/mock_panorama_repository.dart';
import '../models/panorama_project.dart';

/// Concrete [PanoramaRepository] backed by [ApiClient] and [LocalStorageService].
class PanoramaRepositoryImpl implements PanoramaRepository {
  final ApiClient apiClient;
  final LocalStorageService localStorage;
  final List<PanoramaProject> _projects;

  PanoramaRepositoryImpl({
    required this.apiClient,
    required this.localStorage,
    List<PanoramaProject>? seedProjects,
  }) : _projects = List<PanoramaProject>.from(
          seedProjects ?? MockPanoramaRepository.sampleProjects(),
        );

  @override
  Future<List<PanoramaProject>> getProjects() async {
    return List<PanoramaProject>.unmodifiable(_projects);
  }

  @override
  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final index = _projects.indexWhere((p) => p.id == id);
    if (index == -1) return;
    final p = _projects[index];
    _projects[index] = PanoramaProject(
      id: p.id,
      title: p.title,
      resolutionLabel: p.resolutionLabel,
      dimensions: p.dimensions,
      frameCount: p.frameCount,
      keypoints: p.keypoints,
      processingSeconds: p.processingSeconds,
      createdAt: p.createdAt,
      isFavorite: !p.isFavorite,
      mode: p.mode,
    );
  }

  @override
  Future<Map<String, dynamic>> stitch({
    required String image1Path,
    required String image2Path,
  }) async {
    final image1 = File(image1Path);
    final image2 = File(image2Path);
    return apiClient.postMultipart(image1: image1, image2: image2);
  }

  @override
  Future<void> saveHistory(Map<String, dynamic> record) async {
    final history = localStorage.getHistory();
    history.add(record);
    await localStorage.clearHistory();
    // Persisted locally via SharedPreferences
    await localStorage.saveLastPanorama(
      path: (record['path'] as String?) ?? '',
      timestamp:
          (record['timestamp'] as String?) ?? DateTime.now().toIso8601String(),
      image1Size: (record['image1_size'] as int?) ?? 0,
      image2Size: (record['image2_size'] as int?) ?? 0,
    );
  }
}
