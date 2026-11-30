import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import 'main_screen.dart';
import 'welcome_screen.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isBootstrapping) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing app...'),
                ],
              ),
            ),
          );
        }

        if (provider.error != null && provider.currentUser == null) {
          return _AppErrorScreen(
            error: provider.error,
            onRetry: () {
              provider.clearError();
              provider.initialize();
            },
          );
        }

        if (provider.currentUser == null) {
          return _AuthScreen(
            error: provider.error,
            isLoading: provider.isLoading,
            onDismissError: provider.clearError,
            onGetStarted: provider.signInAnonymously,
          );
        }

        if (provider.vehicles.isEmpty) {
          return const WelcomeScreen();
        }

        return const MainScreen();
      },
    );
  }
}

class _AuthScreen extends StatelessWidget {
  final String? error;
  final bool isLoading;
  final VoidCallback onDismissError;
  final VoidCallback onGetStarted;

  const _AuthScreen({
    required this.error,
    required this.isLoading,
    required this.onDismissError,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_car, size: 100, color: const Color(0xFFFF7A00)),
            const SizedBox(height: 20),
            const Text(
              'Car Maintenance Tracker',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Track your vehicle maintenance and kilometers',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            if (error != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Column(
                  children: [
                    Text(
                      'Error: $error',
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onDismissError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ElevatedButton(
              onPressed: isLoading ? null : onGetStarted,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppErrorScreen extends StatelessWidget {
  final String? error;
  final VoidCallback onRetry;

  const _AppErrorScreen({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 100, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                'Something went wrong',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                error ?? 'Unknown error occurred',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
