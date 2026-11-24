// ignore_for_file: unused_field

import 'dart:async';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundLocationServiceV2 {
  static final BackgroundLocationServiceV2 _instance =
      BackgroundLocationServiceV2._internal();
  factory BackgroundLocationServiceV2() => _instance;
  BackgroundLocationServiceV2._internal();

  // Service state
  bool _isServiceRunning = false;
  bool _isTrackingEnabled = false;
  String? _currentVehicleId;
  String? _currentUserId;

  // Location tracking
  StreamSubscription<Position>? _positionStream;
  Position? _lastPosition;
  Timer? _locationUpdateTimer;

  // Stream controllers for UI updates
  final StreamController<Map<String, dynamic>> _locationUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<bool> _serviceStatusController =
      StreamController<bool>.broadcast();
  final StreamController<String> _logController =
      StreamController<String>.broadcast();

  // Getters
  Stream<Map<String, dynamic>> get locationUpdates =>
      _locationUpdateController.stream;
  Stream<bool> get serviceStatusUpdates => _serviceStatusController.stream;
  Stream<String> get logs => _logController.stream;
  bool get isServiceRunning => _isServiceRunning;
  bool get isTrackingEnabled => _isTrackingEnabled;
  Position? get lastPosition => _lastPosition;

  /// Initialize the background service
  Future<bool> initialize() async {
    try {
      _log('BackgroundLocationServiceV2: Initializing...');

      // For now, we'll use a simplified approach without flutter_background_service
      // This can be enhanced later when the package issues are resolved
      _log('BackgroundLocationServiceV2: Using simplified location tracking');

      _log('BackgroundLocationServiceV2: Initialization successful');
      return true;
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error initializing: $e');
      return false;
    }
  }

  /// Start the background location service
  Future<bool> startService(String vehicleId, String userId) async {
    try {
      _log(
        'BackgroundLocationServiceV2: Starting service for vehicle: $vehicleId',
      );

      if (_isServiceRunning) {
        _log('BackgroundLocationServiceV2: Service already running');
        return true;
      }

      // Check location permissions
      if (!await _checkLocationPermissions()) {
        _log('BackgroundLocationServiceV2: Location permissions not granted');
        return false;
      }

      // Save state
      _currentVehicleId = vehicleId;
      _currentUserId = userId;
      _isTrackingEnabled = true;
      await _saveServiceState(vehicleId, userId, true);

      // Start location tracking using Geolocator directly
      await _startLocationTracking();

      _isServiceRunning = true;
      _serviceStatusController.add(true);

      _log('BackgroundLocationServiceV2: Service started successfully');
      return true;
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error starting service: $e');
      return false;
    }
  }

  /// Stop the background location service
  Future<bool> stopService() async {
    try {
      _log('BackgroundLocationServiceV2: Stopping service');

      if (!_isServiceRunning) {
        _log('BackgroundLocationServiceV2: Service not running');
        return true;
      }

      // Stop location tracking
      await _stopLocationTracking();

      // Save state
      await _saveServiceState(null, null, false);

      _isServiceRunning = false;
      _isTrackingEnabled = false;
      _currentVehicleId = null;
      _currentUserId = null;

      _serviceStatusController.add(false);

      _log('BackgroundLocationServiceV2: Service stopped successfully');
      return true;
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error stopping service: $e');
      return false;
    }
  }

  /// Check if service is running
  Future<bool> checkServiceStatus() async {
    try {
      // For now, return the local state
      // This can be enhanced when flutter_background_service is working
      return _isServiceRunning;
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error checking service status: $e');
      return false;
    }
  }

  /// Start location tracking using Geolocator
  Future<void> _startLocationTracking() async {
    try {
      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5, // 5 meters
        timeLimit: Duration(seconds: 5), // 5 seconds
      );

      _positionStream =
          Geolocator.getPositionStream(
            locationSettings: locationSettings,
          ).listen(
            (Position position) {
              _handleLocationUpdate(position);
            },
            onError: (error) {
              _log('Location stream error: $error');
            },
          );

      _log('BackgroundLocationServiceV2: Location tracking started');
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error starting location tracking: $e');
      rethrow;
    }
  }

  /// Stop location tracking
  Future<void> _stopLocationTracking() async {
    try {
      await _positionStream?.cancel();
      _positionStream = null;
      _log('BackgroundLocationServiceV2: Location tracking stopped');
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error stopping location tracking: $e');
    }
  }

  /// Handle location updates
  void _handleLocationUpdate(Position position) {
    try {
      // Calculate speed in km/h
      double speedKmh = position.speed * 3.6;

      // Filter out noise
      if (speedKmh < 2.0) {
        speedKmh = 0.0;
      }

      // Send location data to main app via stream
      final locationData = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'speed': speedKmh,
        'accuracy': position.accuracy,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'altitude': position.altitude,
        'heading': position.heading,
      };

      _locationUpdateController.add(locationData);

      // Store location data locally
      _storeLocationData(locationData);

      _log(
        'Location update: ${speedKmh.toStringAsFixed(1)} km/h at ${position.latitude}, ${position.longitude}',
      );
    } catch (e) {
      _log('Error handling location update: $e');
    }
  }

  /// Store location data locally
  Future<void> _storeLocationData(Map<String, dynamic> locationData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locations = prefs.getStringList('stored_locations') ?? [];

      // Add new location data
      locations.add(locationData.toString());

      // Keep only last 1000 locations to prevent memory issues
      if (locations.length > 1000) {
        locations.removeRange(0, locations.length - 1000);
      }

      await prefs.setStringList('stored_locations', locations);
    } catch (e) {
      _log('Error storing location data: $e');
    }
  }

  /// Check location permissions
  Future<bool> _checkLocationPermissions() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _log('BackgroundLocationServiceV2: Location services are disabled');
        return false;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _log('BackgroundLocationServiceV2: Location permission denied');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _log('BackgroundLocationServiceV2: Location permission denied forever');
        return false;
      }

      // Check background location permission on Android
      if (Platform.isAndroid) {
        if (permission != LocationPermission.always) {
          _log(
            'BackgroundLocationServiceV2: Background location permission not granted',
          );
          return false;
        }
      }

      _log('BackgroundLocationServiceV2: Location permissions granted');
      return true;
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error checking permissions: $e');
      return false;
    }
  }

  /// Save service state for persistence
  Future<void> _saveServiceState(
    String? vehicleId,
    String? userId,
    bool enabled,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('background_tracking_enabled', enabled);
      if (vehicleId != null) {
        await prefs.setString('last_vehicle_id', vehicleId);
      }
      if (userId != null) {
        await prefs.setString('last_user_id', userId);
      }
    } catch (e) {
      _log('BackgroundLocationServiceV2: Error saving service state: $e');
    }
  }

  /// Log message
  void _log(String message) {
    // Logging disabled - removed print statements
  }

  /// Dispose resources
  void dispose() {
    _positionStream?.cancel();
    _locationUpdateTimer?.cancel();
    _locationUpdateController.close();
    _serviceStatusController.close();
    _logController.close();
  }
}
