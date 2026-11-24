import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PermissionHandlerV2 {
  static final PermissionHandlerV2 _instance = PermissionHandlerV2._internal();
  factory PermissionHandlerV2() => _instance;
  PermissionHandlerV2._internal();

  // Permission states
  bool _hasLocationPermission = false;
  bool _hasBackgroundLocationPermission = false;
  bool _hasNotificationPermission = false;

  // Getters
  bool get hasLocationPermission => _hasLocationPermission;
  bool get hasBackgroundLocationPermission => _hasBackgroundLocationPermission;
  bool get hasNotificationPermission => _hasNotificationPermission;

  // Initialize the permission handler
  Future<bool> initialize() async {
    try {
      // Load saved permission states
      await _loadPermissionStates();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check all permissions
  Future<void> checkAllPermissions() async {
    await checkLocationPermission();
    await checkBackgroundLocationPermission();
    await checkNotificationPermission();
  }

  // Check if location services are enabled
  Future<bool> _checkLocationServices() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      return false;
    }
  }

  // Check location permission
  Future<bool> checkLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      bool hasPermission = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
      return hasPermission;
    } catch (e) {
      return false;
    }
  }

  // Check background location permission
  Future<bool> checkBackgroundLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      bool hasPermission = permission == LocationPermission.always;
      return hasPermission;
    } catch (e) {
      return false;
    }
  }

  // Check notification permission
  Future<bool> checkNotificationPermission() async {
    try {
      // For now, assume notification permission is granted
      // This can be enhanced later with actual notification permission checking
      return true;
    } catch (e) {
      return false;
    }
  }

  // Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await _checkLocationServices();
      if (!serviceEnabled) {
        return false;
      }

      // Request permission
      LocationPermission permission = await Geolocator.requestPermission();
      bool granted = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;

      if (granted) {
        _hasLocationPermission = true;
        await _savePermissionState();
      }

      return granted;
    } catch (e) {
      return false;
    }
  }

  // Request background location permission
  Future<bool> requestBackgroundLocationPermission() async {
    try {
      // Check if basic location permission is granted first
      if (!_hasLocationPermission) {
        return false;
      }

      // Request background permission
      LocationPermission permission = await Geolocator.requestPermission();
      bool granted = permission == LocationPermission.always;

      if (granted) {
        _hasBackgroundLocationPermission = true;
        await _savePermissionState();
      }

      return granted;
    } catch (e) {
      return false;
    }
  }

  // Request notification permission
  Future<bool> requestNotificationPermission() async {
    try {
      // For now, assume notification permission is granted
      // This can be enhanced later with actual notification permission checking
      _hasNotificationPermission = true;
      await _savePermissionState();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Show permission explanation dialog
  Future<bool> showPermissionExplanationDialog(BuildContext context, String permissionType) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Permission Required'),
          content: _buildPermissionContent(permissionType),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
              },
              child: Text('Grant Permission'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  /// Show background location explanation dialog
  Future<bool> showBackgroundLocationExplanationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Background Location Access'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This app needs background location access to:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Automatically start trips when you begin driving'),
              Text('• Track your route and calculate distances'),
              Text('• Provide maintenance reminders based on kilometers'),
              Text('• Continue working even when the app is closed'),
              SizedBox(height: 16),
              Text(
                'Your location data is only used locally and never shared.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 16),
              if (Platform.isAndroid)
                Text(
                  'Note: Android will show a separate system dialog for background location permission.',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
              },
              child: Text('Enable Background Location'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  /// Build permission content based on type
  Widget _buildPermissionContent(String permissionType) {
    switch (permissionType) {
      case 'location':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This app needs access to your location to:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• Track your trips and calculate distances'),
            Text('• Provide accurate maintenance reminders'),
            Text('• Show your current speed and location'),
            SizedBox(height: 16),
            Text(
              'Your location data is only used locally and never shared.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        );
      case 'notification':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This app needs notification permission to:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• Show maintenance reminders'),
            Text('• Display trip completion notifications'),
            Text('• Alert you about service due dates'),
            SizedBox(height: 16),
            Text(
              'You can customize notification settings later.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        );
      default:
        return Text('Permission is required for this feature to work properly.');
    }
  }

  /// Show settings dialog when permission is denied
  Future<bool> showSettingsDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Permission Required'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Location permission is required for background tracking to work properly.',
              ),
              SizedBox(height: 16),
              Text(
                'Please go to your device settings and grant location permission to this app.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
                // Open app settings
                await Geolocator.openAppSettings();
              },
              child: Text('Open Settings'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  /// Save permission state
  Future<void> _savePermissionState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('location_permission', _hasLocationPermission);
      await prefs.setBool('background_location_permission', _hasBackgroundLocationPermission);
      await prefs.setBool('notification_permission', _hasNotificationPermission);
    } catch (e) {
      // print('PermissionHandlerV2: Error saving permission state: $e'); // Removed print
    }
  }

  /// Load permission states
  Future<void> _loadPermissionStates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasLocationPermission = prefs.getBool('location_permission') ?? false;
      _hasBackgroundLocationPermission = prefs.getBool('background_location_permission') ?? false;
      _hasNotificationPermission = prefs.getBool('notification_permission') ?? false;
      
      // print('PermissionHandlerV2: Loaded permission states - Location: $_hasLocationPermission, Background: $_hasBackgroundLocationPermission, Notification: $_hasNotificationPermission'); // Removed print
    } catch (e) {
      // print('PermissionHandlerV2: Error loading permission states: $e'); // Removed print
    }
  }

  /// Check if all required permissions are granted
  bool get hasAllRequiredPermissions {
    return _hasLocationPermission && _hasBackgroundLocationPermission && _hasNotificationPermission;
  }

  /// Get permission status summary
  Map<String, bool> get permissionStatus {
    return {
      'location': _hasLocationPermission,
      'backgroundLocation': _hasBackgroundLocationPermission,
      'notification': _hasNotificationPermission,
      'allGranted': hasAllRequiredPermissions,
    };
  }

  /// Request all required permissions
  Future<bool> requestAllPermissions(BuildContext context) async {
    try {
      // Request location permission first
      if (!_hasLocationPermission) {
        bool granted = await showPermissionExplanationDialog(context, 'location');
        if (!granted) return false;
        
        granted = await requestLocationPermission();
        if (!granted) {
          await showSettingsDialog(context);
          return false;
        }
      }

      // Request background location permission
      if (!_hasBackgroundLocationPermission) {
        bool granted = await showBackgroundLocationExplanationDialog(context);
        if (!granted) return false;
        
        granted = await requestBackgroundLocationPermission();
        if (!granted) {
          await showSettingsDialog(context);
          return false;
        }
      }

      // Request notification permission
      if (!_hasNotificationPermission) {
        bool granted = await showPermissionExplanationDialog(context, 'notification');
        if (!granted) return false;
        
        granted = await requestNotificationPermission();
        if (!granted) {
          await showSettingsDialog(context);
          return false;
        }
      }

      return hasAllRequiredPermissions;
    } catch (e) {
      // print('PermissionHandlerV2: Error requesting all permissions: $e'); // Removed print
      return false;
    }
  }
}
