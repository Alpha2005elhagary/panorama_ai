import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/panorama_project.dart';
import '../../domain/usecases/panorama_usecases.dart';

enum GalleryFilter { all, favorites, recent }

/// ViewModel managing gallery projects via Domain UseCases.
class GalleryViewModel extends ChangeNotifier {
  final GetProjectsUseCase _getProjects;
  final DeleteProjectUseCase _deleteProjectUseCase;
  final ToggleFavoriteProjectUseCase _toggleFavoriteUseCase;

  List<PanoramaProject> _projects = [];
  GalleryFilter _filter = GalleryFilter.all;
  String _query = '';

  GalleryViewModel({
    required GetProjectsUseCase getProjects,
    required DeleteProjectUseCase deleteProjectUseCase,
    required ToggleFavoriteProjectUseCase toggleFavoriteUseCase,
  })  : _getProjects = getProjects,
        _deleteProjectUseCase = deleteProjectUseCase,
        _toggleFavoriteUseCase = toggleFavoriteUseCase {
    unawaited(loadProjects());
  }

  GalleryFilter get filter => _filter;
  String get query => _query;

  List<PanoramaProject> get filteredProjects {
    return _projects.where((p) {
      final matchesFilter = switch (_filter) {
        GalleryFilter.all => true,
        GalleryFilter.favorites => p.isFavorite,
        GalleryFilter.recent =>
          DateTime.now().difference(p.createdAt).inDays <= 2,
      };
      final matchesQuery =
          _query.isEmpty || p.title.toLowerCase().contains(_query.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> loadProjects() async {
    _projects = await _getProjects();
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
