import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/local_database.dart';
import '../../domain/repositories/panorama_repository.dart';
import '../models/panorama_project.dart';

/// Concrete [PanoramaRepository] backed by [ApiClient] and [LocalDatabase].
class PanoramaRepositoryImpl implements PanoramaRepository {
  final ApiClient apiClient;
  final LocalDatabase database;

  PanoramaRepositoryImpl({
    required this.apiClient,
    required this.database,
  });

  @override
  Future<List<PanoramaProject>> getProjects() async {
    return List<PanoramaProject>.unmodifiable(await database.getProjects());
  }

  @override
  Future<void> addProject(PanoramaProject project) async {
    await database.insertProject(project);
  }

  @override
  Future<void> deleteProject(String id) async {
    final projects = await database.getProjects();
    for (final project in projects) {
      if (project.id == id && project.localPath != null) {
        try {
          final file = File(project.localPath!);
          if (await file.exists()) await file.delete();
        } catch (_) {
          // Ignore local file cleanup errors.
        }
      }
    }
    await database.deleteProject(id);
  }

  @override
  Future<void> toggleFavorite(String id) async {
    await database.toggleFavorite(id);
  }

  @override
  Future<Map<String, dynamic>> stitch({
    required List<String> imagePaths,
    String mode = 'homography',
    String resolution = 'original',
  }) async {
    final images = imagePaths.map(File.new).toList();
    final result = await apiClient.postMultipart(
      images: images,
      mode: mode,
      resolution: resolution,
    );

    final resultPath = result['result_path'] as String?;
    if (resultPath != null && resultPath.isNotEmpty) {
      final imageUrl = apiClient.resolveUrl(resultPath);
      result['image_url'] = imageUrl;
      final localPath = await _downloadResult(
        imageUrl,
        result['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      );
      if (localPath != null) result['local_path'] = localPath;
    }
    return result;
  }

  /// Downloads the stitched panorama to app storage so it stays available
  /// offline and after server restarts/deploys.
  Future<String?> _downloadResult(String imageUrl, String id) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final panoramaDir = Directory(p.join(dir.path, 'panoramas'));
      if (!await panoramaDir.exists()) await panoramaDir.create(recursive: true);
      final client = HttpClient();
      try {
        final request = await client.getUrl(Uri.parse(imageUrl));
        final response = await request.close();
        if (response.statusCode < 200 || response.statusCode >= 300) return null;
        final file = File(p.join(panoramaDir.path, '$id.jpg'));
        final sink = file.openWrite();
        await response.pipe(sink);
        await sink.close();
        return file.path;
      } finally {
        client.close(force: true);
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveHistory(Map<String, dynamic> record) async {
    await database.insertHistory(record);
  }
}
