import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/l10n.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/app_router.dart';
import 'screens/firebase_error_screen.dart';
import 'screens/main_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/wake_lock_service.dart';

class AppBootstrap extends StatefulWidget {
  final bool firebaseInitialized;
  final WakeLockService wakeLockService;
  final VoidCallback onRetryFirebase;

  const AppBootstrap({
    super.key,
    required this.firebaseInitialized,
    required this.wakeLockService,
    required this.onRetryFirebase,
  });

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    loadAppLanguage();
    WidgetsBinding.instance.addObserver(this);
    widget.wakeLockService.enableForAppActive();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        widget.wakeLockService.enableForAppActive();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        widget.wakeLockService.disableForAppInactive();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.firebaseInitialized) {
      return _buildAppShell(
        home: FirebaseErrorScreen(onRetry: widget.onRetryFirebase),
      );
    }

    return ChangeNotifierProvider(
      create: (context) {
        final provider = AppProvider();
        provider.initialize();
        return provider;
      },
      child: _buildAppShell(
        home: const AppRouter(),
      ),
    );
  }

  Widget _buildAppShell({required Widget home}) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) => _buildMaterialApp(home, locale),
    );
  }

  Widget _buildMaterialApp(Widget home, Locale locale) {
    return MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorKey: _navigatorKey,
      title: 'Car Maintenance Tracker',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      home: home,
      routes: {
        '/': (context) => const AppRouter(),
        '/main': (context) => const MainScreen(),
        '/welcome': (context) => const WelcomeScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/notification_response') {
          final args = settings.arguments as Map<String, dynamic>?;
          final confirmed = args?['confirmed'] as bool?;
          if (confirmed != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final navContext = _navigatorKey.currentContext;
              if (navContext != null) {
                final provider = Provider.of<AppProvider>(
                  navContext,
                  listen: false,
                );
                provider.handleMotionDetectionResponse(confirmed);
              }
            });
          }
        }
        return null;
      },
    );
  }
}

/// Service-status colors used across the app.
class KmColors {
  static const ok = Color(0xFF22C55E);
  static const soon = Color(0xFFF5B301);
  static const overdue = Color(0xFFEF4444);
}

/// Shared Material 3 theme: automotive blue/teal palette, rounded cards,
/// filled inputs and 48dp+ touch targets (light and dark).
ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  // "Garage" look: near-black graphite surfaces with a signal-orange accent.
  // Service status uses green / amber / red (see KmColors).
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFFF7A00),
    brightness: brightness,
  ).copyWith(
    primary: const Color(0xFFFF7A00),
    onPrimary: Colors.black,
    secondary: const Color(0xFF22C55E),
    surface: dark ? const Color(0xFF0D1014) : const Color(0xFFF6F4F1),
    surfaceContainerLow: dark ? const Color(0xFF161A20) : Colors.white,
    surfaceContainerHighest:
        dark ? const Color(0xFF232830) : const Color(0xFFE9E5E0),
    primaryContainer: dark ? const Color(0xFF3A2208) : const Color(0xFFFFE0C2),
    onPrimaryContainer: dark ? const Color(0xFFFFB066) : const Color(0xFF5C2E00),
    outlineVariant: dark ? const Color(0xFF2B313A) : const Color(0xFFDDD8D2),
  );
  final radius = BorderRadius.circular(14);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.error),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
