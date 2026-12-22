import '../core/network/api_client.dart';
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
  static late final ApiClient apiClient;

  // Data Sources
  static late final AppwriteAuthDataSource authDataSource;

  // Repositories (domain contracts)
  static late final AuthRepository authRepository;
  static late final PanoramaRepository panoramaRepository;

  // Use Cases
  static late final GetCurrentUserUseCase getCurrentUserUseCase;
  static late final CreateGoogleOAuthTokenUseCase createGoogleOAuthTokenUseCase;
  static late final CreateSessionFromTokenUseCase createSessionFromTokenUseCase;
  static late final SignInWithEmailUseCase signInWithEmailUseCase;
  static late final SignUpWithEmailUseCase signUpWithEmailUseCase;
  static late final SignOutUseCase signOutUseCase;

  static late final GetProjectsUseCase getProjectsUseCase;
  static late final DeleteProjectUseCase deleteProjectUseCase;
  static late final ToggleFavoriteProjectUseCase toggleFavoriteProjectUseCase;
  static late final StitchImagesUseCase stitchImagesUseCase;

  // Presentation ViewModels
  static late final AuthViewModel authViewModel;
  static late final StudioViewModel studioViewModel;
  static late final GalleryViewModel galleryViewModel;
  static late final SettingsViewModel settingsViewModel;

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    localStorage = LocalStorageService();
    await localStorage.init();

    apiClient = ApiClient();

    // Data sources
    authDataSource = AppwriteAuthDataSource();

    // Repositories
    authRepository = AuthRepositoryImpl(authDataSource);
    panoramaRepository = PanoramaRepositoryImpl(
      apiClient: apiClient,
      localStorage: localStorage,
    );

    // Use cases - Auth
    getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);
    createGoogleOAuthTokenUseCase =
        CreateGoogleOAuthTokenUseCase(authRepository);
    createSessionFromTokenUseCase =
        CreateSessionFromTokenUseCase(authRepository);
    signInWithEmailUseCase = SignInWithEmailUseCase(authRepository);
    signUpWithEmailUseCase = SignUpWithEmailUseCase(authRepository);
    signOutUseCase = SignOutUseCase(authRepository);

    // Use cases - Panorama
    getProjectsUseCase = GetProjectsUseCase(panoramaRepository);
    deleteProjectUseCase = DeleteProjectUseCase(panoramaRepository);
    toggleFavoriteProjectUseCase =
        ToggleFavoriteProjectUseCase(panoramaRepository);
    stitchImagesUseCase = StitchImagesUseCase(panoramaRepository);

    // ViewModels (inject only use cases)
    authViewModel = AuthViewModel(
      getCurrentUser: getCurrentUserUseCase,
      createGoogleOAuthToken: createGoogleOAuthTokenUseCase,
      createSessionFromToken: createSessionFromTokenUseCase,
      signInWithEmail: signInWithEmailUseCase,
      signUpWithEmail: signUpWithEmailUseCase,
      signOutUseCase: signOutUseCase,
    );
    authViewModel.attachToDeepLinks();

    studioViewModel = StudioViewModel(stitchImages: stitchImagesUseCase);
    galleryViewModel = GalleryViewModel(
      getProjects: getProjectsUseCase,
      deleteProjectUseCase: deleteProjectUseCase,
      toggleFavoriteUseCase: toggleFavoriteProjectUseCase,
    );
    settingsViewModel = SettingsViewModel();
  }
}
