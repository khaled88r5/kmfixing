import 'dart:io';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PermissionHandlerService {
  static const MethodChannel _channel = MethodChannel('permission_handler_channel');
  
  static final PermissionHandlerService _instance = PermissionHandlerService._internal();
  factory PermissionHandlerService() => _instance;
  PermissionHandlerService._internal();

  // Permission states
  bool _hasLocationPermission = false;
  bool _hasBackgroundLocationPermission = false;
  bool _hasNotificationPermission = false;

  // Getters
  bool get hasLocationPermission => _hasLocationPermission;
  bool get hasBackgroundLocationPermission => _hasBackgroundLocationPermission;
  bool get hasNotificationPermission => _hasNotificationPermission;

  /// Initialize permission service
  Future<void> initialize() async {
    try {
      print('PermissionHandlerService: Initializing...');
      
      // Load saved permission states
      await _loadPermissionStates();
      
      // Check current permission states
      await checkAllPermissions();
      
      print('PermissionHandlerService: Initialization successful');
    } catch (e) {
      print('PermissionHandlerService: Error initializing: $e');
    }
  }

  /// Check all permissions
  Future<void> checkAllPermissions() async {
    await checkLocationPermission();
    await checkBackgroundLocationPermission();
    await checkNotificationPermission();
  }

  /// Check location permission
  Future<bool> checkLocationPermission() async {
    try {
      bool hasPermission = false;
      
      if (Platform.isAndroid) {
        hasPermission = await _checkAndroidLocationPermission();
      } else if (Platform.isIOS) {
        hasPermission = await _checkIOSLocationPermission();
      }
      
      _hasLocationPermission = hasPermission;
      await _savePermissionState('location_permission', hasPermission);
      
      print('PermissionHandlerService: Location permission: $hasPermission');
      return hasPermission;
    } catch (e) {
      print('PermissionHandlerService: Error checking location permission: $e');
      return false;
    }
  }

  /// Check background location permission
  Future<bool> checkBackgroundLocationPermission() async {
    try {
      bool hasPermission = false;
      
      if (Platform.isAndroid) {
        hasPermission = await _checkAndroidBackgroundLocationPermission();
      } else if (Platform.isIOS) {
        // iOS doesn't have separate background location permission
        hasPermission = _hasLocationPermission;
      }
      
      _hasBackgroundLocationPermission = hasPermission;
      await _savePermissionState('background_location_permission', hasPermission);
      
      print('PermissionHandlerService: Background location permission: $hasPermission');
      return hasPermission;
    } catch (e) {
      print('PermissionHandlerService: Error checking background location permission: $e');
      return false;
    }
  }

  /// Check notification permission
  Future<bool> checkNotificationPermission() async {
    try {
      bool hasPermission = false;
      
      if (Platform.isAndroid) {
        hasPermission = await _checkAndroidNotificationPermission();
      } else if (Platform.isIOS) {
        hasPermission = await _checkIOSNotificationPermission();
      }
      
      _hasNotificationPermission = hasPermission;
      await _savePermissionState('notification_permission', hasPermission);
      
      print('PermissionHandlerService: Notification permission: $hasPermission');
      return hasPermission;
    } catch (e) {
      print('PermissionHandlerService: Error checking notification permission: $e');
      return false;
    }
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      print('PermissionHandlerService: Requesting location permission...');
      
      bool granted = false;
      
      if (Platform.isAndroid) {
        granted = await _requestAndroidLocationPermission();
      } else if (Platform.isIOS) {
        granted = await _requestIOSLocationPermission();
      }
      
      if (granted) {
        _hasLocationPermission = true;
        await _savePermissionState('location_permission', true);
        
        // Check background location permission after location permission is granted
        await checkBackgroundLocationPermission();
      }
      
      print('PermissionHandlerService: Location permission request result: $granted');
      return granted;
    } catch (e) {
      print('PermissionHandlerService: Error requesting location permission: $e');
      return false;
    }
  }

  /// Request background location permission
  Future<bool> requestBackgroundLocationPermission() async {
    try {
      print('PermissionHandlerService: Requesting background location permission...');
      
      if (!_hasLocationPermission) {
        print('PermissionHandlerService: Location permission not granted, cannot request background permission');
        return false;
      }
      
      bool granted = false;
      
      if (Platform.isAndroid) {
        granted = await _requestAndroidBackgroundLocationPermission();
      } else if (Platform.isIOS) {
        // iOS background location is enabled in Info.plist
        granted = _hasLocationPermission;
      }
      
      if (granted) {
        _hasBackgroundLocationPermission = true;
        await _savePermissionState('background_location_permission', true);
      }
      
      print('PermissionHandlerService: Background location permission request result: $granted');
      return granted;
    } catch (e) {
      print('PermissionHandlerService: Error requesting background location permission: $e');
      return false;
    }
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    try {
      print('PermissionHandlerService: Requesting notification permission...');
      
      bool granted = false;
      
      if (Platform.isAndroid) {
        granted = await _requestAndroidNotificationPermission();
      } else if (Platform.isIOS) {
        granted = await _requestIOSNotificationPermission();
      }
      
      if (granted) {
        _hasNotificationPermission = true;
        await _savePermissionState('notification_permission', true);
      }
      
      print('PermissionHandlerService: Notification permission request result: $granted');
      return granted;
    } catch (e) {
      print('PermissionHandlerService: Error requesting notification permission: $e');
      return false;
    }
  }

  // Android-specific permission methods
  Future<bool> _checkAndroidLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('checkLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error checking Android location permission: $e');
      return false;
    }
  }

  Future<bool> _checkAndroidBackgroundLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('checkBackgroundLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error checking Android background location permission: $e');
      return false;
    }
  }

  Future<bool> _checkAndroidNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod('checkNotificationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error checking Android notification permission: $e');
      return false;
    }
  }

  Future<bool> _requestAndroidLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('requestLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error requesting Android location permission: $e');
      return false;
    }
  }

  Future<bool> _requestAndroidBackgroundLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('requestBackgroundLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error requesting Android background location permission: $e');
      return false;
    }
  }

  Future<bool> _requestAndroidNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod('requestNotificationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error requesting Android notification permission: $e');
      return false;
    }
  }

  // iOS-specific permission methods
  Future<bool> _checkIOSLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('checkLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error checking iOS location permission: $e');
      return false;
    }
  }

  Future<bool> _checkIOSNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod('checkNotificationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error checking iOS notification permission: $e');
      return false;
    }
  }

  Future<bool> _requestIOSLocationPermission() async {
    try {
      final result = await _channel.invokeMethod('requestLocationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error requesting iOS location permission: $e');
      return false;
    }
  }

  Future<bool> _requestIOSNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod('requestNotificationPermission');
      return result as bool? ?? false;
    } catch (e) {
      print('PermissionHandlerService: Error requesting iOS notification permission: $e');
      return false;
    }
  }

  // Save permission state
  Future<void> _savePermissionState(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      print('PermissionHandlerService: Error saving permission state: $e');
    }
  }

  // Load permission states
  Future<void> _loadPermissionStates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasLocationPermission = prefs.getBool('location_permission') ?? false;
      _hasBackgroundLocationPermission = prefs.getBool('background_location_permission') ?? false;
      _hasNotificationPermission = prefs.getBool('notification_permission') ?? false;
      
      print('PermissionHandlerService: Loaded permission states - Location: $_hasLocationPermission, Background: $_hasBackgroundLocationPermission, Notification: $_hasNotificationPermission');
    } catch (e) {
      print('PermissionHandlerService: Error loading permission states: $e');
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

  /// Show permission explanation dialog
  Future<void> showPermissionExplanation(String permissionType) async {
    try {
      await _channel.invokeMethod('showPermissionExplanation', {
        'permissionType': permissionType,
      });
    } catch (e) {
      print('PermissionHandlerService: Error showing permission explanation: $e');
    }
  }

  /// Open app settings
  Future<void> openAppSettings() async {
    try {
      await _channel.invokeMethod('openAppSettings');
    } catch (e) {
      print('PermissionHandlerService: Error opening app settings: $e');
    }
  }
}
