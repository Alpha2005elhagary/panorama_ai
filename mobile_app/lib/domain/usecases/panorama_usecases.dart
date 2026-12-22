import '../../data/models/panorama_project.dart';
import '../repositories/panorama_repository.dart';

class GetProjectsUseCase {
  final PanoramaRepository _repository;
  const GetProjectsUseCase(this._repository);

  Future<List<PanoramaProject>> call() => _repository.getProjects();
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
    required String image1Path,
    required String image2Path,
  }) =>
      _repository.stitch(image1Path: image1Path, image2Path: image2Path);
}
