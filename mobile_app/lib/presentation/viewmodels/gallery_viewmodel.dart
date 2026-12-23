import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/panorama_project.dart';
import '../../domain/usecases/panorama_usecases.dart';

enum GalleryFilter { all, favorites, recent }

/// ViewModel managing gallery projects via Domain UseCases.
class GalleryViewModel extends ChangeNotifier {
  final GetProjectsUseCase _getProjects;
  final AddProjectUseCase _addProjectUseCase;
  final DeleteProjectUseCase _deleteProjectUseCase;
  final ToggleFavoriteProjectUseCase _toggleFavoriteUseCase;

  List<PanoramaProject> _projects = [];
  GalleryFilter _filter = GalleryFilter.all;
  String _query = '';

  GalleryViewModel({
    required GetProjectsUseCase getProjects,
    required AddProjectUseCase addProjectUseCase,
    required DeleteProjectUseCase deleteProjectUseCase,
    required ToggleFavoriteProjectUseCase toggleFavoriteUseCase,
  })  : _getProjects = getProjects,
        _addProjectUseCase = addProjectUseCase,
        _deleteProjectUseCase = deleteProjectUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase {
    unawaited(loadProjects());
  }

  GalleryFilter get filter => _filter;
  String get query => _query;
  List<PanoramaProject> get projects => List.unmodifiable(_projects);

  List<PanoramaProject> get filteredProjects {
    return _projects.where((p) {
      final matchesFilter = switch (_filter) {
        GalleryFilter.all => true,
        GalleryFilter.favorites => p.isFavorite,
        GalleryFilter.recent =>
          DateTime.now().difference(p.createdAt).inDays <= 2,
      };
      final q = _query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.modeLabel.toLowerCase().contains(q) ||
          p.resolutionLabel.toLowerCase().contains(q) ||
          p.dimensions.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  PanoramaProject? projectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> loadProjects() async {
    _projects = await _getProjects();
    notifyListeners();
  }

  void clearProjects() {
    _projects = [];
    notifyListeners();
  }

  void setFilter(GalleryFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  Future<void> saveProject(PanoramaProject project) async {
    await _addProjectUseCase(project);
    _projects = await _getProjects();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    await _toggleFavoriteUseCase(id);
    _projects = await _getProjects();
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _deleteProjectUseCase(id);
    _projects = await _getProjects();
    notifyListeners();
  }
}
