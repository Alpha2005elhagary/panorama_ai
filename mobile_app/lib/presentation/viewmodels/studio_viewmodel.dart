import 'package:flutter/foundation.dart';

import '../../data/models/panorama_project.dart';
import '../../domain/usecases/panorama_usecases.dart';

/// ViewModel managing stitching studio workflow via Domain UseCases.
class StudioViewModel extends ChangeNotifier {
  final StitchImagesUseCase? _stitchImages;

  final List<String> _selectedFrames = ['IMG_401', 'IMG_402', 'IMG_403'];
  StitchMode _mode = StitchMode.homography;
  StitchResolution _resolution = StitchResolution.original;
  bool _isProcessing = false;
  double _progress = 0.0;
  int _activeStep = 0;
  String? _errorMessage;

  StudioViewModel({StitchImagesUseCase? stitchImages})
      : _stitchImages = stitchImages;

  List<String> get selectedFrames => List.unmodifiable(_selectedFrames);
  StitchMode get mode => _mode;
  StitchResolution get resolution => _resolution;
  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  int get activeStep => _activeStep;
  String? get errorMessage => _errorMessage;

  void setMode(StitchMode newMode) {
    _mode = newMode;
    notifyListeners();
  }

  void setResolution(StitchResolution newRes) {
    _resolution = newRes;
    notifyListeners();
  }

  void reorderFrames(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _selectedFrames.removeAt(oldIndex);
    _selectedFrames.insert(newIndex, item);
    notifyListeners();
  }

  void removeFrame(int index) {
    _selectedFrames.removeAt(index);
    notifyListeners();
  }

  void addFrame(String frameName) {
    _selectedFrames.add(frameName);
    notifyListeners();
  }

  Future<void> startStitching() async {
    if (_selectedFrames.isEmpty) return;
    _isProcessing = true;
    _errorMessage = null;
    _progress = 0.15;
    _activeStep = 0;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!_isProcessing) return;
    _progress = 0.58;
    _activeStep = 1;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!_isProcessing) return;
    _progress = 1.0;
    _activeStep = 2;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _isProcessing = false;
    notifyListeners();
  }

  /// Calls the real backend stitching endpoint through [StitchImagesUseCase].
  Future<Map<String, dynamic>?> stitchFiles({
    required String image1Path,
    required String image2Path,
  }) async {
    final useCase = _stitchImages;
    if (useCase == null) return null;

    _isProcessing = true;
    _errorMessage = null;
    _progress = 0.25;
    notifyListeners();

    try {
      final result = await useCase(
        image1Path: image1Path,
        image2Path: image2Path,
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
