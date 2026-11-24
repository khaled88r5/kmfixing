import 'package:flutter/material.dart';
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
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Car Maintenance Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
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
