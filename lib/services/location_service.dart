import 'dart:async';
import 'dart:math' as math;
import 'package:location/location.dart';
import '../models/trip.dart';
import 'background_location_service_v2.dart';
import 'wake_lock_service.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  // Location instance
  final Location _location = Location();

  // Background location service
  final BackgroundLocationServiceV2 _backgroundService =
      BackgroundLocationServiceV2();

  final WakeLockService _wakeLockService = WakeLockService();

  // State variables
  StreamSubscription<LocationData>? _locationStream;
  LocationData? _lastLocationData;
  bool _isTracking = false;
  bool _isMonitoring = false;
  bool _isBackgroundTrackingEnabled = false;
  Trip? _currentTrip;
  String? _currentVehicleId;
  String? _currentUserId;
  DateTime? _lastZeroSpeedTime;
  Timer? _autoStopTimer;
  double _currentSpeed = 0.0;

  // Last accepted GPS point of the active trip (used to add up real road
  // distance segment by segment instead of measuring a straight line).
  double? _lastTripLat;
  double? _lastTripLon;
  DateTime? _lastTripPointTime;
  static const double _maxAccuracyMeters = 30.0; // ignore weak GPS fixes
  static const double _minSegmentKm = 0.004; // ignore jitter under 4 m
  static const double _maxSpeedKmh = 250.0; // ignore impossible jumps

  // Motion detection confirmation variables
  bool _motionConfirmationPending = false;
  DateTime? _lastMotionDenialTime;
  Timer? _cooldownTimer;
  static const Duration _cooldownDuration = Duration(minutes: 10);

  // Stream controller for trip updates
  final StreamController<Trip> _tripUpdateController =
      StreamController<Trip>.broadcast();
  Stream<Trip> get tripUpdates => _tripUpdateController.stream;

  // Stream controller for speed updates
  final StreamController<double> _speedUpdateController =
      StreamController<double>.broadcast();
  Stream<double> get speedUpdates => _speedUpdateController.stream;

  // Stream controller for motion detection events
  final StreamController<Map<String, dynamic>> _motionDetectionController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get motionDetectionEvents =>
      _motionDetectionController.stream;

  // Getters
  bool get isTracking => _isTracking;
  bool get isMonitoring => _isMonitoring;
  bool get isBackgroundTrackingEnabled => _isBackgroundTrackingEnabled;
  Trip? get currentTrip => _currentTrip;
  LocationData? get lastLocationData => _lastLocationData;
  double get currentSpeed => _currentSpeed;
  bool get isGpsSpeedAvailable =>
      _lastLocationData?.speed != null && _lastLocationData!.speed! >= 0;
  bool get isInCooldown =>
      _lastMotionDenialTime != null &&
      DateTime.now().difference(_lastMotionDenialTime!) < _cooldownDuration;

  // Get remaining cooldown time
  Duration? get cooldownRemaining {
    if (!isInCooldown) return null;

    final elapsed = DateTime.now().difference(_lastMotionDenialTime!);
    return _cooldownDuration - elapsed;
  }

  // Initialize the location service
  Future<bool> initialize() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        await _location.requestService();
        serviceEnabled = await _location.serviceEnabled();
        if (!serviceEnabled) {
          return false;
        }
      }

      // Check location permission
      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          return false;
        }
      }

      // Set location settings
      await _location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 2000, // 2 seconds (saves battery)
        distanceFilter: 3, // 3 meters (less GPS jitter)
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // Start monitoring location
  Future<void> startMonitoring(String vehicleId, String userId) async {
    try {
      _currentVehicleId = vehicleId;
      _currentUserId = userId;
      _isMonitoring = true;

      // Enable wake lock when monitoring starts
      await _wakeLockService.enableForTracking();

      // Start location stream
      await _startLocationStream();
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Enable background tracking
  Future<bool> enableBackgroundTracking() async {
    try {
      // Check background location permission
      bool hasPermission = await _backgroundService.checkServiceStatus();
      if (!hasPermission) {
        hasPermission = await _backgroundService.checkServiceStatus();
        if (!hasPermission) {
          return false;
        }
      }

      _isBackgroundTrackingEnabled = true;

      // Start background service if monitoring is active
      if (_isMonitoring &&
          _currentVehicleId != null &&
          _currentUserId != null) {
        await _backgroundService.startService(
          _currentVehicleId!,
          _currentUserId!,
        );
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Disable background tracking
  Future<bool> disableBackgroundTracking() async {
    try {
      _isBackgroundTrackingEnabled = false;
      await _backgroundService.stopService();

      return true;
    } catch (e) {
      return false;
    }
  }

  // Handle location changes
  void _onLocationChanged(LocationData locationData) {
    try {
      _lastLocationData = locationData;

      // Get speed from Fused Location Provider (in meters per second)
      double speedInMps = locationData.speed ?? 0.0;

      // Convert to kilometers per hour
      double speedInKmh = speedInMps * 3.6;

      // Filter out noise: ignore values below 2 km/h when standing still
      if (speedInKmh < 2.0) {
        speedInKmh = 0.0;
      }

      // Handle invalid or negative speed values
      if (speedInKmh.isNaN || speedInKmh.isInfinite || speedInKmh < 0) {
        speedInKmh = 0.0;
      }

      _currentSpeed = speedInKmh;

      // Broadcast speed update
      _speedUpdateController.add(speedInKmh);

      // Update trip if tracking
      if (_isTracking && _currentTrip != null) {
        _updateTrip(locationData);
      }

      // Auto-start/stop logic with motion confirmation
      _handleAutoStartStop(speedInKmh);
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Update trip with new location data
  void _updateTrip(LocationData locationData) {
    if (_currentTrip == null) return;

    try {
      final now = DateTime.now();
      final trip = _currentTrip!;

      // Update trip with new location using copyWith
      _currentTrip = trip.copyWith(
        endLatitude: locationData.latitude ?? trip.endLatitude,
        endLongitude: locationData.longitude ?? trip.endLongitude,
        endTime: now,
        updatedAt: now,
      );

      // Add the distance since the last accepted point (cumulative distance).
      final lat = locationData.latitude;
      final lon = locationData.longitude;
      if (lat != null && lon != null) {
        final accuracy = locationData.accuracy;
        final goodFix = accuracy == null || accuracy <= _maxAccuracyMeters;
        if (_lastTripLat == null || _lastTripLon == null) {
          if (goodFix) {
            _lastTripLat = lat;
            _lastTripLon = lon;
            _lastTripPointTime = now;
          }
        } else if (goodFix) {
          final segment = _calculateDistance(
            _lastTripLat!,
            _lastTripLon!,
            lat,
            lon,
          );
          final hours =
              now.difference(_lastTripPointTime ?? now).inMilliseconds /
              3600000.0;
          final plausible = hours <= 0 || (segment / hours) <= _maxSpeedKmh;
          if (segment >= _minSegmentKm && plausible && _currentSpeed > 0) {
            _currentTrip = _currentTrip!.copyWith(
              distance: _currentTrip!.distance + segment,
            );
            _lastTripLat = lat;
            _lastTripLon = lon;
            _lastTripPointTime = now;
          }
        }
      }

      // Update speed statistics
      if (_currentSpeed > trip.maxSpeed) {
        _currentTrip = _currentTrip!.copyWith(maxSpeed: _currentSpeed);
      }

      // Calculate average speed
      final duration = now.difference(trip.startTime).inSeconds;
      if (duration > 0) {
        final averageSpeed =
            (_currentTrip!.distance / duration) * 3600; // Convert to km/h
        _currentTrip = _currentTrip!.copyWith(
          averageSpeed: averageSpeed,
          duration: duration,
        );
      }

      // Broadcast trip update
      _tripUpdateController.add(_currentTrip!);
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Calculate distance between two points using Haversine formula
  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.sin(_degreesToRadians(lat1)) *
            math.sin(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }

  // Handle auto start/stop based on speed
  void _handleAutoStartStop(double speed) {
    if (speed > 5.0) {
      // Lowered threshold to 5 km/h for better motion detection
      // Start tracking when speed > 5 km/h
      if (!_isTracking && !_motionConfirmationPending) {
        _handleMotionDetection();
      }
      _lastZeroSpeedTime = null;
    } else if (speed <= 5.0) {
      // Stop tracking when speed <= 5 km/h for 2 minutes
      if (_lastZeroSpeedTime == null) {
        _lastZeroSpeedTime = DateTime.now();
      } else {
        final timeSinceZeroSpeed = DateTime.now().difference(
          _lastZeroSpeedTime!,
        );
        if (timeSinceZeroSpeed.inMinutes >= 2 && _isTracking) {
          // Auto-stop after 2 minutes of zero/low speed
          _handleAutoStop();
        }
      }
    }
  }

  // Handle auto-stop with unsaved trip check
  void _handleAutoStop() async {
    try {
      // Check if there's an unsaved trip that needs to be saved first
      if (_currentTrip != null && _currentTrip!.id.isEmpty) {
        // There's an unsaved trip, we need to save it before stopping
        await _saveUnsavedTripBeforeStop();
      }

      // Now stop tracking
      stopTracking();
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Save unsaved trip before stopping
  Future<void> _saveUnsavedTripBeforeStop() async {
    try {
      if (_currentTrip != null && _currentTrip!.id.isEmpty) {
        // Mark the trip as completed
        final now = DateTime.now();
        final completedTrip = _currentTrip!.copyWith(
          endTime: now,
          isActive: false,
          updatedAt: now,
        );

        // Send the completed trip to be saved
        _tripUpdateController.add(completedTrip);

        // Clear the current trip
        _currentTrip = null;
      }
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Handle motion detection
  void _handleMotionDetection() {
    if (_motionConfirmationPending) return;

    _motionConfirmationPending = true;

    // Check if there's already an active trip
    if (_isTracking && _currentTrip != null) {
      // There's already an active trip, just send motion detection event
      _sendMotionDetectionEvent();
    } else if (!_isTracking &&
        _currentVehicleId != null &&
        _currentUserId != null) {
      // No active trip, start tracking immediately
      _startTrackingImmediately();
    }

    // Start cooldown timer
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer(_cooldownDuration, () {
      _motionConfirmationPending = false;
      _lastMotionDenialTime = null;
    });
  }

  // Send motion detection event
  void _sendMotionDetectionEvent() {
    _motionDetectionController.add({
      'type': 'motion_detected',
      'speed': _currentSpeed,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'hasActiveTrip': _isTracking && _currentTrip != null,
    });
  }

  // Check for unsaved trips and handle them
  Future<void> _handleUnsavedTrips() async {
    try {
      if (_currentTrip != null && _currentTrip!.id.isEmpty) {
        // There's an unsaved trip, we need to save it first
        // This will be handled by the AppProvider when it receives the trip update
        // For now, we'll just mark it as needing to be saved
        _currentTrip = _currentTrip!.copyWith(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        );
      }
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Start tracking immediately when motion is detected
  void _startTrackingImmediately() async {
    try {
      // First handle any unsaved trips
      await _handleUnsavedTrips();

      _isTracking = true;

      // Create new trip
      final now = DateTime.now();
      _lastTripLat = _lastLocationData?.latitude;
      _lastTripLon = _lastLocationData?.longitude;
      _lastTripPointTime = now;
      _currentTrip = Trip(
        id: '',
        vehicleId: _currentVehicleId!,
        userId: _currentUserId!,
        startTime: now,
        endTime: now,
        startLatitude: _lastLocationData?.latitude ?? 0.0,
        startLongitude: _lastLocationData?.longitude ?? 0.0,
        endLatitude: _lastLocationData?.latitude,
        endLongitude: _lastLocationData?.longitude,
        distance: 0.0,
        averageSpeed: 0.0,
        maxSpeed: 0.0,
        duration: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      // Broadcast trip update
      _tripUpdateController.add(_currentTrip!);

      // Send motion detection event
      _sendMotionDetectionEvent();
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Handle user response to motion detection
  void handleMotionDetectionResponse(bool confirmed) {
    if (confirmed) {
      // User confirmed - handle existing trip if any
      if (_isTracking && _currentTrip != null) {
        // There's already an active trip, continue with it
        // No action needed, trip continues normally
      } else {
        // No active trip, start a new one
        if (_currentVehicleId != null && _currentUserId != null) {
          _startTrackingImmediately();
        }
      }
    } else {
      // User denied - stop tracking and delete the trip
      if (_isTracking) {
        _stopTrackingAndDeleteTrip();
      }
    }
  }

  // Stop tracking and delete the current trip
  void _stopTrackingAndDeleteTrip() {
    try {
      _isTracking = false;
      _motionConfirmationPending = false;

      // Clear the current trip
      _currentTrip = null;

      // Don't send null update - the UI will handle the trip state change
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Start tracking a trip
  Future<void> startTracking(String vehicleId, String userId) async {
    if (_isTracking) {
      return;
    }

    try {
      // Initialize location service if not already monitoring
      if (!_isMonitoring) {
        await startMonitoring(vehicleId, userId);
      }

      _isTracking = true;
      _currentVehicleId = vehicleId;
      _currentUserId = userId;

      // Create new trip
      final now = DateTime.now();
      _lastTripLat = _lastLocationData?.latitude;
      _lastTripLon = _lastLocationData?.longitude;
      _lastTripPointTime = now;
      _currentTrip = Trip(
        id: '',
        vehicleId: vehicleId,
        userId: userId,
        startTime: now,
        endTime: now,
        startLatitude: _lastLocationData?.latitude ?? 0.0,
        startLongitude: _lastLocationData?.longitude ?? 0.0,
        endLatitude: _lastLocationData?.latitude,
        endLongitude: _lastLocationData?.longitude,
        distance: 0.0,
        averageSpeed: 0.0,
        maxSpeed: 0.0,
        duration: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
    } catch (e) {
      // Error handling without print statements
      _isTracking = false;
    }
  }

  // Start location stream
  Future<void> _startLocationStream() async {
    try {
      // Initialize location service first
      bool initialized = await initialize();
      if (!initialized) {
        return;
      }

      // Start listening to location changes
      _locationStream = _location.onLocationChanged.listen(
        (LocationData locationData) {
          _onLocationChanged(locationData);
        },
        onError: (error) {
          // Error handling without print statements
        },
      );

      // Start background tracking if enabled
      if (_isBackgroundTrackingEnabled) {
        await _backgroundService.startService(
          _currentVehicleId!,
          _currentUserId!,
        );
      }
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Stop tracking current trip
  Future<void> stopTracking() async {
    try {
      _isTracking = false;

      // Disable wake lock when tracking stops
      await _wakeLockService.disableForTracking();

      // Clear current trip
      _currentTrip = null;
      // Don't send null update - the UI will handle the trip state change
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Stop monitoring location
  Future<void> stopMonitoring() async {
    try {
      _isMonitoring = false;
      _isTracking = false;

      // Disable wake lock when monitoring stops
      await _wakeLockService.disableForTracking();

      // Stop location stream
      _locationStream?.cancel();
      _locationStream = null;

      // Clear current trip
      _currentTrip = null;
      // Don't send null update - the UI will handle the trip state change
    } catch (e) {
      // Error handling without print statements
    }
  }

  // Get current position (for GPS test)
  Future<LocationData?> getCurrentPosition() async {
    try {
      return await _location.getLocation();
    } catch (e) {
      // Error handling without print statements
      return null;
    }
  }

  // Dispose resources
  void dispose() {
    _locationStream?.cancel();
    _autoStopTimer?.cancel();
    _cooldownTimer?.cancel();
    _tripUpdateController.close();
    _speedUpdateController.close();
    _motionDetectionController.close();
    _backgroundService.dispose();
  }
}
