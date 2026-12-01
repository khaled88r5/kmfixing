import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'main_screen_widgets.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isBootstrapping) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              const ['Dashboard', 'My Vehicles', 'Trips', 'Maintenance'][_currentIndex],
            ),
            actions: [
              IconButton(
                tooltip: t('Settings'),
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
              IconButton(
                tooltip: t('Sign out'),
                icon: const Icon(Icons.logout),
                onPressed: () => provider.signOut(),
              ),
            ],
          ),
          body: MainBody(currentIndex: _currentIndex),
          bottomNavigationBar: MainBottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
          floatingActionButton: MainFloatingActionButton(
            currentIndex: _currentIndex,
            provider: provider,
          ),
        );
      },
    );
  }
}
