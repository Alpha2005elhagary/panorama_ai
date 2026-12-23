import '../../data/models/panorama_project.dart';
import '../repositories/panorama_repository.dart';

class GetProjectsUseCase {
  final PanoramaRepository _repository;
  const GetProjectsUseCase(this._repository);

  Future<List<PanoramaProject>> call() => _repository.getProjects();
}

class AddProjectUseCase {
  final PanoramaRepository _repository;
  const AddProjectUseCase(this._repository);

  Future<void> call(PanoramaProject project) => _repository.addProject(project);
}

class DeleteProjectUseCase {
  final PanoramaRepository _repository;
  const DeleteProjectUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteProject(id);
}

class ToggleFavoriteProjectUseCase {
  final PanoramaRepository _repository;
  const ToggleFavoriteProjectUseCase(this._repository);

  Future<void> call(String id) => _repository.toggleFavorite(id);
}

class StitchImagesUseCase {
  final PanoramaRepository _repository;
  const StitchImagesUseCase(this._repository);

  Future<Map<String, dynamic>> call({
    required List<String> imagePaths,
    String mode = 'homography',
    String resolution = 'original',
  }) =>
      _repository.stitch(
        imagePaths: imagePaths,
        mode: mode,
        resolution: resolution,
      );
}

class SaveHistoryUseCase {
  final PanoramaRepository _repository;
  const SaveHistoryUseCase(this._repository);

  Future<void> call(Map<String, dynamic> record) =>
      _repository.saveHistory(record);
}
