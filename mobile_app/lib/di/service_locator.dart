import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/storage/local_database.dart';
import '../core/storage/local_storage_service.dart';
import '../data/datasources/appwrite_auth_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/panorama_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/panorama_repository.dart';
import '../domain/usecases/auth_usecases.dart';
import '../domain/usecases/panorama_usecases.dart';
import '../presentation/viewmodels/auth_viewmodel.dart';
import '../presentation/viewmodels/gallery_viewmodel.dart';
import '../presentation/viewmodels/settings_viewmodel.dart';
import '../presentation/viewmodels/studio_viewmodel.dart';

/// Simple manual Dependency Injection container (Clean Architecture wiring).
class ServiceLocator {
  ServiceLocator._();

  static late final LocalStorageService localStorage;
  static late final LocalDatabase localDatabase;
  static late final ApiClient apiClient;

  // Data Sources
  static late final AppwriteAuthDataSource authDataSource;

  // Repositories (domain contracts)
  static late final AuthRepository authRepository;
  static late final PanoramaRepository panoramaRepository;

  // Use Cases
  static late final GetCurrentUserUseCase getCurrentUserUseCase;
  static late final CreateGoogleOAuthTokenUseCase createGoogleOAuthTokenUseCase;
  static late final CreateAppleOAuthTokenUseCase createAppleOAuthTokenUseCase;
  static late final CreateSessionFromTokenUseCase createSessionFromTokenUseCase;
  static late final SignInWithEmailUseCase signInWithEmailUseCase;
  static late final SignUpWithEmailUseCase signUpWithEmailUseCase;
  static late final RequestPasswordResetUseCase requestPasswordResetUseCase;
  static late final ResetPasswordUseCase resetPasswordUseCase;
  static late final SignOutUseCase signOutUseCase;
  static late final UpdateNameUseCase updateNameUseCase;

  static late final GetProjectsUseCase getProjectsUseCase;
  static late final AddProjectUseCase addProjectUseCase;
  static late final DeleteProjectUseCase deleteProjectUseCase;
  static late final ToggleFavoriteProjectUseCase toggleFavoriteProjectUseCase;
  static late final StitchImagesUseCase stitchImagesUseCase;
  static late final SaveHistoryUseCase saveHistoryUseCase;

  // Presentation ViewModels
  static late final AuthViewModel authViewModel;
  static late final StudioViewModel studioViewModel;
  static late final GalleryViewModel galleryViewModel;
  static late final SettingsViewModel settingsViewModel;

  static bool _initialized = false;

  /// Picks the backend URL: saved setting first, then the hosted cloud API.
  static Future<String> _resolveBaseUrl() async {
    final saved = localStorage.getBackendUrl();
    if (saved != null && saved.trim().isNotEmpty) return saved;
    if (kIsWeb) return AppConstants.defaultStitchBaseUrl();
    return AppConstants.defaultStitchBaseUrl();
  }

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    localStorage = LocalStorageService();
    await localStorage.init();

    localDatabase = LocalDatabase();
    await localDatabase.init();

    apiClient = ApiClient(baseUrl: await _resolveBaseUrl());

    // Data sources
    authDataSource = AppwriteAuthDataSource();

    // Repositories
    authRepository = AuthRepositoryImpl(authDataSource);
    panoramaRepository = PanoramaRepositoryImpl(
      apiClient: apiClient,
      database: localDatabase,
    );

    // Use cases - Auth
    getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);
    createGoogleOAuthTokenUseCase =
        CreateGoogleOAuthTokenUseCase(authRepository);
    createAppleOAuthTokenUseCase =
        CreateAppleOAuthTokenUseCase(authRepository);
    createSessionFromTokenUseCase =
        CreateSessionFromTokenUseCase(authRepository);
    signInWithEmailUseCase = SignInWithEmailUseCase(authRepository);
    signUpWithEmailUseCase = SignUpWithEmailUseCase(authRepository);
    requestPasswordResetUseCase =
        RequestPasswordResetUseCase(authRepository);
    resetPasswordUseCase = ResetPasswordUseCase(authRepository);
    signOutUseCase = SignOutUseCase(authRepository);
    updateNameUseCase = UpdateNameUseCase(authRepository);

    // Use cases - Panorama
    getProjectsUseCase = GetProjectsUseCase(panoramaRepository);
    addProjectUseCase = AddProjectUseCase(panoramaRepository);
    deleteProjectUseCase = DeleteProjectUseCase(panoramaRepository);
    toggleFavoriteProjectUseCase =
        ToggleFavoriteProjectUseCase(panoramaRepository);
    stitchImagesUseCase = StitchImagesUseCase(panoramaRepository);
    saveHistoryUseCase = SaveHistoryUseCase(panoramaRepository);

    // ViewModels (inject only use cases)
    authViewModel = AuthViewModel(
      getCurrentUser: getCurrentUserUseCase,
      createGoogleOAuthToken: createGoogleOAuthTokenUseCase,
      createAppleOAuthToken: createAppleOAuthTokenUseCase,
      createSessionFromToken: createSessionFromTokenUseCase,
      signInWithEmail: signInWithEmailUseCase,
      signUpWithEmail: signUpWithEmailUseCase,
      requestPasswordReset: requestPasswordResetUseCase,
      resetPassword: resetPasswordUseCase,
      signOutUseCase: signOutUseCase,
      updateNameUseCase: updateNameUseCase,
      localStorage: localStorage,
      localDatabase: localDatabase,
    );

    // Keep persisted data scoped to the signed-in user (avatar, history,
    // gallery, panorama) and refresh the gallery whenever the account changes.
    String? lastUid = authViewModel.user?.id;
    localStorage.setUser(lastUid);
    localDatabase.setUser(lastUid);
    if (lastUid == null) {
      galleryViewModel.clearProjects();
    } else {
      galleryViewModel.loadProjects();
    }
    authViewModel.addListener(() {
      final uid = authViewModel.user?.id;
      if (uid == lastUid) return;
      lastUid = uid;
      localStorage.setUser(uid);
      localDatabase.setUser(uid);
      if (uid == null) {
        galleryViewModel.clearProjects();
      } else {
        galleryViewModel.loadProjects();
      }
    });

    authViewModel.attachToDeepLinks();

    studioViewModel = StudioViewModel(
      stitchImages: stitchImagesUseCase,
      addProject: addProjectUseCase,
      saveHistory: saveHistoryUseCase,
    );
    galleryViewModel = GalleryViewModel(
      getProjects: getProjectsUseCase,
      addProjectUseCase: addProjectUseCase,
      deleteProjectUseCase: deleteProjectUseCase,
      toggleFavoriteUseCase: toggleFavoriteProjectUseCase,
    );
    settingsViewModel = SettingsViewModel(
      apiClient: apiClient,
      localStorage: localStorage,
      database: localDatabase,
    );
  }
}
