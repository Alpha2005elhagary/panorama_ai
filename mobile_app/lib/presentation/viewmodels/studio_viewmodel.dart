import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/panorama_project.dart';
import '../../domain/usecases/panorama_usecases.dart';

/// ViewModel managing stitching studio workflow via Domain UseCases.
class StudioViewModel extends ChangeNotifier {
  final StitchImagesUseCase? _stitchImages;
  final AddProjectUseCase? _addProject;
  final SaveHistoryUseCase? _saveHistory;
  final ImagePicker _picker;

  final List<String> _selectedFrames = [];
  StitchMode _mode = StitchMode.homography;
  StitchResolution _resolution = StitchResolution.original;
  bool _isProcessing = false;
  double _progress = 0.0;
  int _activeStep = 0;
  String? _errorMessage;
  Map<String, dynamic>? _lastResult;
  PanoramaProject? _lastProject;
  int _zoom = 1;

  StudioViewModel({
    StitchImagesUseCase? stitchImages,
    AddProjectUseCase? addProject,
    SaveHistoryUseCase? saveHistory,
    ImagePicker? picker,
  })  : _stitchImages = stitchImages,
        _addProject = addProject,
        _saveHistory = saveHistory,
        _picker = picker ?? ImagePicker();

  List<String> get selectedFrames => List.unmodifiable(_selectedFrames);
  StitchMode get mode => _mode;
  StitchResolution get resolution => _resolution;
  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  int get activeStep => _activeStep;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get lastResult => _lastResult;
  PanoramaProject? get lastProject => _lastProject;
  int get zoom => _zoom;

  String frameName(int index) {
    if (index < 0 || index >= _selectedFrames.length) return '';
    return _selectedFrames[index].split(Platform.pathSeparator).last;
  }

  void setMode(StitchMode newMode) {
    _mode = newMode;
    notifyListeners();
  }

  void setResolution(StitchResolution newRes) {
    _resolution = newRes;
    notifyListeners();
  }

  void zoomIn() {
    _zoom = (_zoom + 1).clamp(1, 3);
    notifyListeners();
  }

  void zoomOut() {
    _zoom = (_zoom - 1).clamp(1, 3);
    notifyListeners();
  }

  /// Opens the system image picker and adds up to 6 frames.
  Future<bool> pickImages() async {
    try {
      _errorMessage = null;
      final picked = await _picker.pickMultiImage(imageQuality: 95);
      if (picked.isEmpty) return false;
      for (final image in picked) {
        if (_selectedFrames.length >= 6) break;
        if (!_selectedFrames.contains(image.path)) {
          _selectedFrames.add(image.path);
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not open the image picker: $e';
      notifyListeners();
      return false;
    }
  }

  void reorderFrames(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= _selectedFrames.length) return;
    final item = _selectedFrames.removeAt(oldIndex);
    _selectedFrames.insert(newIndex.clamp(0, _selectedFrames.length), item);
    notifyListeners();
  }

  void removeFrame(int index) {
    if (index < 0 || index >= _selectedFrames.length) return;
    _selectedFrames.removeAt(index);
    notifyListeners();
  }

  void addFrame(String frameName) {
    _selectedFrames.add(frameName);
    notifyListeners();
  }

  void clearFrames() {
    _selectedFrames.clear();
    notifyListeners();
  }

  /// Sends all selected frames to the backend `/api/stitch` endpoint.
  Future<bool> startStitching() async {
    if (_isProcessing) return false;
    final useCase = _stitchImages;
    if (useCase == null) {
      _errorMessage = 'Stitching service is not available.';
      notifyListeners();
      return false;
    }
    if (_selectedFrames.length < 2) {
      _errorMessage = 'Select at least 2 frames to stitch.';
      notifyListeners();
      return false;
    }

    _isProcessing = true;
    _errorMessage = null;
    _progress = 0.15;
    _activeStep = 0;
    _lastResult = null;
    _lastProject = null;
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    try {
      _progress = 0.45;
      _activeStep = 1;
      notifyListeners();

      final result = await useCase(
        imagePaths: List<String>.from(_selectedFrames),
        mode: _mode.name,
        resolution: _resolution.name,
      );
      stopwatch.stop();

      _progress = 0.85;
      _activeStep = 2;
      notifyListeners();

      final now = DateTime.now();
      final width = (result['width'] as num?)?.toInt() ?? 0;
      final height = (result['height'] as num?)?.toInt() ?? 0;
      final seconds = (result['processing_seconds'] as num?)?.toDouble() ??
          stopwatch.elapsedMilliseconds / 1000;
      final id = result['id']?.toString() ??
          'pano_${now.millisecondsSinceEpoch}';
      final resolutionLabel = width >= 7000
          ? '8K'
          : width >= 3500
              ? '4K'
              : 'HD';
      final frameCount =
          (result['frame_count'] as num?)?.toInt() ?? _selectedFrames.length;

      final project = PanoramaProject(
        id: id,
        title:
            'Panorama ${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        resolutionLabel: resolutionLabel,
        dimensions: width > 0 && height > 0 ? '$width × $height' : '—',
        frameCount: frameCount,
        keypoints: (result['keypoints'] as num?)?.toInt() ?? 0,
        processingSeconds: seconds,
        createdAt: now,
        mode: _mode,
        imageUrl: result['image_url'] as String?,
        localPath: result['local_path'] as String?,
      );

      _lastResult = result;
      _lastProject = project;

      await _addProject?.call(project);
      await _saveHistory?.call({
        ...result,
        'timestamp': now.toIso8601String(),
        'title': project.title,
        'mode': _mode.name,
        'resolution': _resolution.name,
      });

      _progress = 1.0;
      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      _progress = 0.0;
      notifyListeners();
      return false;
    }
  }

  /// Calls the real backend stitching endpoint with explicit paths.
  Future<Map<String, dynamic>?> stitchFiles({
    required List<String> imagePaths,
    String mode = 'homography',
    String resolution = 'original',
  }) async {
    final useCase = _stitchImages;
    if (useCase == null) return null;

    _isProcessing = true;
    _errorMessage = null;
    _progress = 0.25;
    notifyListeners();

    try {
      final result = await useCase(
        imagePaths: imagePaths,
        mode: mode,
        resolution: resolution,
      );
      _progress = 1.0;
      _isProcessing = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  void cancelStitching() {
    _isProcessing = false;
    _progress = 0.0;
    notifyListeners();
  }
}
