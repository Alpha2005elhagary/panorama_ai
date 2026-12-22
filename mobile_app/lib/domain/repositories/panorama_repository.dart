import '../../data/models/panorama_project.dart';

/// Contract for panorama stitching and project gallery operations.
abstract class PanoramaRepository {
  /// Returns all saved/recent panorama projects.
  Future<List<PanoramaProject>> getProjects();

  /// Deletes a panorama project by [id].
  Future<void> deleteProject(String id);

  /// Toggles favorite status for a panorama project by [id].
  Future<void> toggleFavorite(String id);

  /// Sends two image files to the stitching backend and returns the raw response.
  Future<Map<String, dynamic>> stitch({
    required String image1Path,
    required String image2Path,
  });

  /// Persists a stitching history record locally.
  Future<void> saveHistory(Map<String, dynamic> record);
}
