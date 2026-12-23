import '../../data/models/panorama_project.dart';

/// Contract for panorama stitching and project gallery operations.
abstract class PanoramaRepository {
  /// Returns all saved/recent panorama projects.
  Future<List<PanoramaProject>> getProjects();

  /// Adds a new panorama project to the gallery (or updates it by id).
  Future<void> addProject(PanoramaProject project);

  /// Deletes a panorama project by [id].
  Future<void> deleteProject(String id);

  /// Toggles favorite status for a panorama project by [id].
  Future<void> toggleFavorite(String id);

  /// Sends two or more image files to the stitching backend.
  Future<Map<String, dynamic>> stitch({
    required List<String> imagePaths,
    String mode,
    String resolution,
  });

  /// Persists a stitching history record locally.
  Future<void> saveHistory(Map<String, dynamic> record);
}
