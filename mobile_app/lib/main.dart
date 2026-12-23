import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:panorama_mobile_app/presentation/viewmodels/viewmodels.dart';

import 'package:panorama_mobile_app/core/services/deep_link_handler.dart';
import 'package:panorama_mobile_app/core/services/notification_service.dart';
import 'package:panorama_mobile_app/core/theme/app_colors.dart';
import 'package:panorama_mobile_app/di/service_locator.dart';
import 'package:panorama_mobile_app/superwall_setup.dart';
import 'package:panorama_mobile_app/presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Log uncaught Flutter errors to the console.
  FlutterError.onError = FlutterError.dumpErrorToConsole;

  // Show a readable banner instead of the default red screen.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.red.shade100,
        child: SingleChildScrollView(
          child: Text(
            details.exception.toString(),
            style: TextStyle(color: Colors.red.shade900, fontSize: 12),
          ),
        ),
      ),
    );
  };

  // Initialize Clean Architecture DI container (DataSources -> Repos -> UseCases -> ViewModels)
  await ServiceLocator.init();

  // Start listening for Appwrite OAuth2 callback deep links
  await DeepLinkHandler.instance.init();

  // Initialize local notifications (works even while app is open)
  await NotificationService.instance.init();

  // Configure Superwall analytics (stays off without a public key)
  configureSuperwall();

  final router = AppRouter.createRouter(ServiceLocator.authViewModel);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ServiceLocator.localStorage),
        ChangeNotifierProvider.value(value: ServiceLocator.authViewModel),
        ChangeNotifierProvider.value(value: ServiceLocator.studioViewModel),
        ChangeNotifierProvider.value(value: ServiceLocator.galleryViewModel),
        ChangeNotifierProvider.value(value: ServiceLocator.settingsViewModel),
      ],
      child: PanoramaApp(router: router),
    ),
  );
}

class PanoramaApp extends StatefulWidget {
  final GoRouter router;

  const PanoramaApp({super.key, required this.router});

  @override
  State<PanoramaApp> createState() => _PanoramaAppState();
}

class _PanoramaAppState extends State<PanoramaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (mounted) setState(() {});
  }

  bool _isDarkFor(ThemeMode mode) {
    if (mode == ThemeMode.dark) return true;
    if (mode == ThemeMode.light) return false;
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return brightness == Brightness.dark;
  }

  ThemeData _buildTheme(Brightness brightness) {
    final baseText = GoogleFonts.interTextTheme(
      TextTheme(
        displayLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.75,
          height: 42 / 36,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          height: 34 / 28,
        ),
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          height: 30 / 24,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.25,
          height: 26 / 20,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 22 / 16,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          height: 20 / 14,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
          height: 16 / 12,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 20 / 14,
        ),
        labelSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          height: 14 / 12,
        ),
      ),
    ).copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.75,
        height: 42 / 36,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 34 / 28,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        height: 30 / 24,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 26 / 20,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 22 / 16,
      ),
    );

    final colorScheme = brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: AppColors.primary,
            secondary: AppColors.cyanNeon,
            surface: AppColors.onyx,
            error: AppColors.error,
            onSurface: AppColors.onSurface,
            onSurfaceVariant: AppColors.onSurfaceVariant,
            outline: AppColors.outline,
            outlineVariant: AppColors.outlineVariant,
          )
        : ColorScheme.light(
            primary: AppColors.primary,
            secondary: AppColors.cyanNeon,
            surface: AppColors.onyx,
            error: AppColors.error,
            onSurface: AppColors.onSurface,
            onSurfaceVariant: AppColors.onSurfaceVariant,
            outline: AppColors.outline,
            outlineVariant: AppColors.outlineVariant,
          );

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: baseText,
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceContainerHigh,
        titleTextStyle: baseText.titleMedium?.copyWith(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
        contentTextStyle: baseText.bodyMedium?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surfaceContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, settings, child) {
        final isDark = _isDarkFor(settings.themeMode);
        AppColors.setDark(isDark);
        final brightness = isDark ? Brightness.dark : Brightness.light;
        final theme = _buildTheme(brightness);

        return MaterialApp.router(
          title: 'PANORAMA AI',
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: theme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: widget.router,
        );
      },
    );
  }
}
