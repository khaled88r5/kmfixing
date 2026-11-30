import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/vehicle.dart';
import '../models/trip.dart';
import '../models/maintenance_event.dart';
import '../models/maintenance_type.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';
import '../services/maintenance_reminder_service.dart';

class AppProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final LocationService _locationService = LocationService();
  final MaintenanceReminderService _maintenanceReminderService =
      MaintenanceReminderService();

  // State variables
  User? _currentUser;
  List<Vehicle> _vehicles = [];
  List<Trip> _trips = [];
  List<MaintenanceEvent> _maintenanceEvents = [];
  Vehicle? _selectedVehicle;
  bool _isLoading = false;
  final bool _isBootstrapping = false;
  String? _error;
  List<Map<String, dynamic>> _pendingMaintenanceReminders = [];

  // Stream subscriptions
  StreamSubscription<Trip>? _tripUpdateSubscription;
  StreamSubscription<double>? _speedUpdateSubscription;
  StreamSubscription<User?>? _authSubscription;
  final List<StreamSubscription<dynamic>> _dataSubscriptions = [];

  // Getters
  User? get currentUser => _currentUser;
  List<Vehicle> get vehicles => _vehicles;
  List<Trip> get trips => _trips;
  List<MaintenanceEvent> get maintenanceEvents => _maintenanceEvents;
  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;
  bool get isBootstrapping => _isBootstrapping;
  String? get error => _error;
  bool get isTracking => _locationService.isTracking;
  bool get isMonitoring => _locationService.isMonitoring;
  Trip? get currentTrip => _locationService.currentTrip;
  double get currentSpeed => _locationService.currentSpeed;
  bool get isGpsSpeedAvailable => _locationService.isGpsSpeedAvailable;
  LocationService get locationService => _locationService;

  /// Get calculated current kilometers for selected vehicle
  double get selectedVehicleCurrentKm {
    if (_selectedVehicle == null) return 0.0;
    return _selectedVehicle!.calculateCurrentKilometers(_trips);
  }

  // Initialize the provider
  Future<void> initialize() async {
    try {
      // Initialize location service
      await _locationService.initialize();

      // Setup trip updates listener
      _setupTripUpdates();

      // Follow the sign-in state. The first event is the current user, so this
      // also loads the data on app start. Without this listener the UI never
      // moved past "Get Started" after signing in.
      _authSubscription?.cancel();
      _authSubscription = _firebaseService.authStateChanges.listen((user) {
        final changed = _currentUser?.uid != user?.uid;
        _currentUser = user;
        if (changed) {
          for (final sub in _dataSubscriptions) {
            sub.cancel();
          }
          _dataSubscriptions.clear();
          _vehicles = [];
          _trips = [];
          _maintenanceEvents = [];
          _selectedVehicle = null;
          if (user != null) {
            _loadUserData();
          }
        }
        notifyListeners();
      });
    } catch (e) {
      _setError('Failed to initialize: $e');
    }
  }

  // Load user data from Firebase
  Future<void> _loadUserData() async {
    if (_currentUser == null) return;

    try {
      // Load vehicles
      _dataSubscriptions.add(_firebaseService.getVehicles(_currentUser!.uid).listen((vehicles) {
        _vehicles.clear();
        _vehicles.addAll(vehicles);
        if (_vehicles.isNotEmpty && _selectedVehicle == null) {
          _selectedVehicle = _vehicles.first;
        }
        notifyListeners();
      }));

      // Load trips
      _dataSubscriptions.add(_firebaseService.getTrips(_currentUser!.uid).listen((trips) {
        _trips.clear();
        _trips.addAll(trips);
        notifyListeners();
      }));

      // Load maintenance events
      _dataSubscriptions.add(_firebaseService.getMaintenanceEvents(_currentUser!.uid).listen((
        maintenanceEvents,
      ) {
        _maintenanceEvents.clear();
        _maintenanceEvents.addAll(maintenanceEvents);
        notifyListeners();
      }));
    } catch (e) {
      _setError('Failed to load user data: $e');
    }
  }

  // Load data for a specific vehicle
  Future<void> _loadVehicleData(Vehicle vehicle) async {
    try {
      _firebaseService.getTrips(_currentUser!.uid).listen((trips) {
        _trips = trips.where((trip) => trip.vehicleId == vehicle.id).toList();
        notifyListeners();
      });

      _firebaseService.getMaintenanceEvents(_currentUser!.uid).listen((events) {
        _maintenanceEvents = events
            .where((event) => event.vehicleId == vehicle.id)
            .toList();
        notifyListeners();
      });
    } catch (e) {
      _setError('Error loading vehicle data: $e');
    }
  }

  // Refresh trips for the selected vehicle
  Future<void> refreshTrips() async {
    if (_selectedVehicle == null || _currentUser == null) return;

    try {
      _firebaseService.getTrips(_currentUser!.uid).listen((trips) {
        _trips = trips
            .where((trip) => trip.vehicleId == _selectedVehicle!.id)
            .toList();
        notifyListeners();
      });
    } catch (e) {
      _setError('Error refreshing trips: $e');
    }
  }

  // Add a test trip for debugging purposes
  Future<void> addTestTrip() async {
    if (_selectedVehicle == null || _currentUser == null) return;

    try {
      _setLoading(true);
      final testTrip = Trip(
        id: '',
        vehicleId: _selectedVehicle!.id,
        userId: _currentUser!.uid,
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        endTime: DateTime.now(),
        startLatitude: 40.7128,
        startLongitude: -74.0060,
        endLatitude: 40.7589,
        endLongitude: -73.9851,
        distance: 5.2,
        averageSpeed: 35.0,
        maxSpeed: 60.0,
        duration: 540, // 9 minutes
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final tripId = await _firebaseService.addTrip(testTrip);

      // Create trip with Firebase ID and add to local list
      final savedTestTrip = testTrip.copyWith(id: tripId);
      _trips.add(savedTestTrip);
      notifyListeners();

      // Refresh data to get updated calculations
      if (_selectedVehicle != null) {
        _loadVehicleData(_selectedVehicle!);
      }

      _setLoading(false);
    } catch (e) {
      _setError('Failed to add test trip: $e');
      _setLoading(false);
    }
  }

  // Add a manual trip
  Future<void> addManualTrip(Trip trip) async {
    if (_currentUser == null) return;

    try {
      _setLoading(true);
      final tripId = await _firebaseService.addTrip(trip);

      // Create trip with Firebase ID and add to local list
      final savedTrip = trip.copyWith(id: tripId);
      _trips.add(savedTrip);
      notifyListeners(); // Update UI immediately

      // Check for maintenance reminders after manual trip is added
      await _checkMaintenanceAfterTrip(savedTrip);

      _setLoading(false);
    } catch (e) {
      _setError('Failed to add manual trip: $e');
      _setLoading(false);
    }
  }

  Vehicle vehiclePlaceholder() => Vehicle(
    id: '',
    make: '',
    model: '',
    year: 0,
    userId: _currentUser?.uid ?? '',
    currentKilometers: 0,
    lastMaintenanceDate: DateTime.now(),
    maintenanceIntervals: const {},
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    startKilometers: 0,
  );

  // Clear user data

  // Sign in anonymously
  Future<void> signInAnonymously() async {
    try {
      _setLoading(true);
      final result = await _firebaseService.signInAnonymously();
      if (result == null) {
        _setError('Sign in failed. Please try again.');
      }
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to sign in: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseService.signOut();
      await stopMonitoring(); // Stop monitoring when signing out
    } catch (e) {
      _setError('Failed to sign out: $e');
    }
  }

  // Vehicle operations
  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      _setLoading(true);
      final newId = await _firebaseService.addVehicle(vehicle);

      // Select the newly added vehicle (with ID) and load its data
      final created = vehicle.copyWith(id: newId);
      _selectedVehicle = created;
      await _addStarterServices(created);
      _loadVehicleData(created);

      _setLoading(false);
    } catch (e) {
      _setError('Failed to add vehicle: $e');
    }
  }

  // Starter service schedule for a new vehicle: typical km intervals and
  // rough EGP costs (estimates the user can edit). Assumes the services were
  // last done at the odometer the vehicle was added with.
  Future<void> _addStarterServices(Vehicle v) async {
    final now = DateTime.now();
    final starters = <List<dynamic>>[
      [MaintenanceType.oilChange, 'Engine Oil & Filter', 10000.0, 1200.0],
      [MaintenanceType.tireRotation, 'Tire Rotation & Balance', 10000.0, 300.0],
      [MaintenanceType.airFilterChange, 'Air Filter', 20000.0, 400.0],
      [MaintenanceType.brakePadReplacement, 'Front Brake Pads', 40000.0, 2500.0],
      [MaintenanceType.brakeFluidChange, 'Brake Fluid', 40000.0, 500.0],
      [MaintenanceType.coolantChange, 'Coolant', 40000.0, 600.0],
      [MaintenanceType.sparkPlugReplacement, 'Spark Plugs', 40000.0, 900.0],
      [MaintenanceType.transmissionFluidChange, 'Transmission Fluid', 60000.0, 2500.0],
    ];
    for (final s in starters) {
      try {
        await _firebaseService.addMaintenanceEvent(
          MaintenanceEvent(
            id: '',
            vehicleId: v.id,
            userId: v.userId,
            type: s[0] as MaintenanceType,
            title: s[1] as String,
            description: 'Starter schedule item',
            kilometersAtService: v.startKilometers,
            serviceDate: now,
            cost: s[3] as double,
            serviceProvider: '',
            attachments: const [],
            createdAt: now,
            updatedAt: now,
            kmReminderEnabled: true,
            kmReminderInterval: s[2] as double,
          ),
        );
      } catch (_) {
        // Starter items are optional; ignore failures.
      }
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      _setLoading(true);
      await _firebaseService.updateVehicle(vehicle);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to update vehicle: $e');
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      _setLoading(true);
      await _firebaseService.deleteVehicle(vehicleId);
      if (_selectedVehicle?.id == vehicleId) {
        final remaining = _vehicles.where((v) => v.id != vehicleId).toList();
        _selectedVehicle = remaining.isNotEmpty ? remaining.first : null;
      }
      _setLoading(false);
    } catch (e) {
      _setError('Failed to delete vehicle: $e');
    }
  }

  // Delete trip
  Future<void> deleteTrip(String tripId) async {
    try {
      _setLoading(true);

      // Find the trip before removing it
      final tripToDelete = _trips.firstWhere((t) => t.id == tripId);

      // Find and remove the trip from local data immediately
      final tripIndex = _trips.indexWhere((t) => t.id == tripId);
      if (tripIndex != -1) {
        _trips.removeAt(tripIndex);
        notifyListeners(); // Update UI immediately
      }

      // Delete the trip from Firebase
      await _firebaseService.deleteTrip(tripId);

      // Check maintenance after trip deletion (kilometers decreased)
      await _checkMaintenanceAfterTripDeletion(tripToDelete);

      _setLoading(false);
    } catch (e) {
      _setError('Failed to delete trip: $e');
      _setLoading(false);
    }
  }

  // Select vehicle
  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    // Load trips and maintenance data for the selected vehicle
    _loadVehicleData(vehicle);

    // Start monitoring for automatic trip management
    if (_currentUser != null) {
      _startMonitoring(vehicle);
    }

    notifyListeners();
  }

  // Start monitoring for automatic trip management
  Future<void> _startMonitoring(Vehicle vehicle) async {
    if (_currentUser == null) return;

    try {
      await _locationService.startMonitoring(vehicle.id, _currentUser!.uid);

      // Listen to trip updates
      _tripUpdateSubscription?.cancel();
      _tripUpdateSubscription = _locationService.tripUpdates.listen((trip) {
        notifyListeners();

        // Save trip to Firebase when it's completed (not active)
        if (!trip.isActive && trip.distance > 0) {
          _saveTripToFirebase(trip);
        }
      });

      // Listen to speed updates
      _speedUpdateSubscription?.cancel();
      _speedUpdateSubscription = _locationService.speedUpdates.listen((speed) {
        notifyListeners();
      });
    } catch (e) {
      _setError('Failed to start monitoring: $e');
    }
  }

  // Save trip to Firebase
  Future<void> _saveTripToFirebase(Trip trip) async {
    if (_currentUser == null) return;

    try {
      final tripId = await _firebaseService.addTrip(trip);

      // Create a new trip with the Firebase ID
      final savedTrip = trip.copyWith(id: tripId);

      // Add to local trips list immediately for instant UI update
      _trips.add(savedTrip);
      notifyListeners();

      // Update vehicle kilometers
      if (_selectedVehicle != null && _selectedVehicle!.id == trip.vehicleId) {
        final newKilometers =
            _selectedVehicle!.currentKilometers + trip.distance;
        await _firebaseService.updateVehicleKilometers(
          _selectedVehicle!.id,
          newKilometers,
        );
      }

      // Check for maintenance reminders after trip is saved
      await _checkMaintenanceAfterTrip(savedTrip);
    } catch (e) {
      _setError('Failed to save trip: $e');
    }
  }

  // Check for maintenance reminders after a trip is completed
  Future<void> _checkMaintenanceAfterTrip(Trip trip) async {
    try {
      if (_selectedVehicle == null) return;

      // Calculate current kilometers for the vehicle
      final currentKm =
          _selectedVehicle!.startKilometers +
          _trips.fold<double>(0, (sum, t) => sum + t.distance);

      // Check for maintenance reminders
      final reminders = await _maintenanceReminderService
          .checkMaintenanceAfterTrip(
            _maintenanceEvents,
            currentKm,
            trip.distance,
          );

      // Show maintenance popups if any reminders
      if (reminders.isNotEmpty) {
        _showMaintenanceReminders(reminders);
      }
    } catch (e) {
      // Don't show error to user for maintenance check failures
    }
  }

  // Show maintenance reminder popups
  void _showMaintenanceReminders(List<Map<String, dynamic>> reminders) {
    // This will be called by the UI to show maintenance popups
    // For now, we'll store them to be displayed
    _pendingMaintenanceReminders = reminders;
    notifyListeners();
  }

  // Get pending maintenance reminders
  List<Map<String, dynamic>> get pendingMaintenanceReminders =>
      _pendingMaintenanceReminders;

  // Clear maintenance reminders after showing
  void clearMaintenanceReminders() {
    _pendingMaintenanceReminders.clear();
    notifyListeners();
  }

  // Check for maintenance reminders after a trip is deleted
  Future<void> _checkMaintenanceAfterTripDeletion(Trip deletedTrip) async {
    try {
      if (_selectedVehicle == null) return;

      // Calculate current kilometers for the vehicle (after deletion)
      final currentKm =
          _selectedVehicle!.startKilometers +
          _trips.fold<double>(0, (sum, t) => sum + t.distance) -
          deletedTrip.distance; // Negative distance to indicate deletion

      // Check for maintenance reminders
      final reminders = await _maintenanceReminderService
          .checkMaintenanceAfterTrip(
            _maintenanceEvents,
            currentKm,
            -deletedTrip.distance, // Negative distance to indicate deletion
          );

      // Show maintenance popups if any reminders
      if (reminders.isNotEmpty) {
        _showMaintenanceReminders(reminders);
      }
    } catch (e) {
      // Don't show error to user for maintenance check failures
    }
  }

  // Check for maintenance reminders after maintenance event is updated
  Future<void> _checkMaintenanceAfterMaintenanceUpdate() async {
    try {
      if (_selectedVehicle == null) return;

      // Calculate current kilometers for the vehicle
      final currentKm =
          _selectedVehicle!.startKilometers +
          _trips.fold<double>(0, (sum, t) => sum + t.distance);

      // Check for maintenance reminders
      final reminders = await _maintenanceReminderService
          .checkMaintenanceReminders(_maintenanceEvents, currentKm);

      // Show maintenance popups if any reminders
      if (reminders.isNotEmpty) {
        _showMaintenanceReminders(reminders);
      }
    } catch (e) {
      // Don't show error to user for maintenance check failures
    }
  }

  // Start tracking a trip
  Future<void> startTracking() async {
    try {
      if (_selectedVehicle == null || _currentUser == null) {
        _setError('Please select a vehicle first');
        return;
      }

      // Check if there's already an active trip
      if (isTracking && currentTrip != null) {
        // There's already an active trip, don't start a new one
        return;
      }

      // Check if there's an unsaved trip that needs to be saved first
      if (currentTrip != null && currentTrip!.id.startsWith('temp_')) {
        // Save the temporary trip first
        await _saveCurrentTrip();
      }

      // Start tracking immediately (will also start monitoring if needed)
      await _locationService.startTracking(
        _selectedVehicle!.id,
        _currentUser!.uid,
      );

      notifyListeners();
    } catch (e) {
      _setError('Failed to start tracking: $e');
    }
  }

  // Save the current trip if it's temporary
  Future<void> _saveCurrentTrip() async {
    try {
      if (currentTrip != null && currentTrip!.id.startsWith('temp_')) {
        // Remove the temporary ID
        final tripToSave = currentTrip!.copyWith(id: '');

        // Save to Firebase
        final tripId = await _firebaseService.addTrip(tripToSave);

        // Update the trip with the real ID
        final updatedTrip = tripToSave.copyWith(id: tripId);

        // Add to local trips list
        _trips.insert(0, updatedTrip);

        notifyListeners();
      }
    } catch (e) {
      // Error handling without print statements
    }
  }

  Future<void> stopTracking() async {
    try {
      // The location service ends the current leg and emits the completed
      // trip once; the trip-update listener saves it (no double save).
      await _locationService.stopTracking();
      notifyListeners();
    } catch (e) {
      _setError('Failed to stop tracking: $e');
    }
  }

  // Throw away the current trip without saving it.
  void discardCurrentTrip() {
    _locationService.handleMotionDetectionResponse(false);
    notifyListeners();
  }

  // Stop monitoring (completely stop location services)
  Future<void> stopMonitoring() async {
    try {
      await _locationService.stopMonitoring();

      // Cancel subscriptions
      await _tripUpdateSubscription?.cancel();
      _tripUpdateSubscription = null;
      await _speedUpdateSubscription?.cancel();
      _speedUpdateSubscription = null;

      notifyListeners();
    } catch (e) {
      _setError('Failed to stop monitoring: $e');
    }
  }

  // Handle motion detection notification response
  void handleMotionDetectionResponse(bool confirmed) {
    try {
      if (confirmed) {
        // User confirmed - trip continues normally
      } else {
        // User denied - trip is already stopped by LocationService
        _setError('Trip tracking stopped as requested');

        // Clear error after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          clearError();
        });
      }

      notifyListeners();
    } catch (e) {
      _setError('Error handling motion detection response: $e');
    }
  }

  // Check if motion detection is in cooldown
  bool get isMotionDetectionInCooldown => _locationService.isInCooldown;

  // Get cooldown remaining time
  Duration? get motionDetectionCooldownRemaining =>
      _locationService.cooldownRemaining;

  // Maintenance operations
  Future<void> addMaintenanceEvent(MaintenanceEvent event) async {
    try {
      _setLoading(true);
      await _firebaseService.addMaintenanceEvent(event);

      // Update local data immediately for instant UI update
      _maintenanceEvents.add(event);
      notifyListeners(); // Update UI immediately

      // Check for maintenance reminders after adding new maintenance event
      await _checkMaintenanceAfterMaintenanceUpdate();

      _setLoading(false);
    } catch (e) {
      _setError('Failed to add maintenance event: $e');
      _setLoading(false);
    }
  }

  Future<void> updateMaintenanceEvent(MaintenanceEvent event) async {
    try {
      _setLoading(true);
      await _firebaseService.updateMaintenanceEvent(event);

      // Update local data immediately for instant UI update
      final index = _maintenanceEvents.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        _maintenanceEvents[index] = event;
        notifyListeners(); // Update UI immediately
      }

      // Check for maintenance reminders after updating maintenance event
      await _checkMaintenanceAfterMaintenanceUpdate();

      _setLoading(false);
    } catch (e) {
      _setError('Failed to update maintenance event: $e');
      _setLoading(false);
    }
  }

  Future<void> deleteMaintenanceEvent(String eventId) async {
    try {
      _setLoading(true);
      await _firebaseService.deleteMaintenanceEvent(eventId);

      // Update local data immediately for instant UI update
      final index = _maintenanceEvents.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        _maintenanceEvents.removeAt(index);
        notifyListeners(); // Update UI immediately
      }

      _setLoading(false);
    } catch (e) {
      _setError('Failed to delete maintenance event: $e');
      _setLoading(false);
    }
  }

  // Reset maintenance kilometers (called when user completes service)
  Future<void> resetMaintenanceKm(MaintenanceEvent event) async {
    try {
      if (_selectedVehicle == null) return;

      // Calculate current kilometers for the vehicle
      final currentKm = _selectedVehicle!.calculateCurrentKilometers(_trips);

      // Update the maintenance event with new reset information
      final updatedEvent = event.copyWith(
        lastKmReset: DateTime.now(),
        kmAtReset: currentKm,
        updatedAt: DateTime.now(),
      );

      // Update in Firebase
      await _firebaseService.updateMaintenanceEvent(updatedEvent);

      // Update local data
      final index = _maintenanceEvents.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        _maintenanceEvents[index] = updatedEvent;
        notifyListeners();
      }

      // Show confirmation notification
      await _maintenanceReminderService.resetMaintenanceKm(
        updatedEvent,
        currentKm,
      );
    } catch (e) {
      _setError('Failed to reset maintenance kilometers: $e');
    }
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Dispose method to clean up resources
  @override
  void dispose() {
    _authSubscription?.cancel();
    for (final sub in _dataSubscriptions) {
      sub.cancel();
    }
    _tripUpdateSubscription?.cancel();
    _speedUpdateSubscription?.cancel();
    _locationService.dispose();
    super.dispose();
  }

  Future<void> checkLocationStatus() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await _locationService.getCurrentPosition() != null;

      // Check current monitoring status
      // Show status in UI
      _setError(
        'Location Status: Service=$serviceEnabled, Monitor=${_locationService.isMonitoring}',
      );
      // Clear error after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        clearError();
      });
    } catch (e) {
      _setError('Error checking location status: $e');
    }
  }

  Future<void> forceStartMonitoring() async {
    if (_selectedVehicle == null || _currentUser == null) {
      return;
    }

    try {
      await _locationService.startMonitoring(
        _selectedVehicle!.id,
        _currentUser!.uid,
      );

      // Set up listeners
      _tripUpdateSubscription?.cancel();
      _tripUpdateSubscription = _locationService.tripUpdates.listen((trip) {
        notifyListeners();

        // Save trip to Firebase when it's completed (not active)
        if (!trip.isActive && trip.distance > 0) {
          _saveTripToFirebase(trip);
        }
      });

      // Set up speed listeners
      _speedUpdateSubscription?.cancel();
      _speedUpdateSubscription = _locationService.speedUpdates.listen((speed) {
        notifyListeners();
      });

      _setError('Monitoring started successfully');
      // Clear error after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        clearError();
      });
    } catch (e) {
      _setError('Error starting monitoring: $e');
    }
  }

  // Handle trip updates from LocationService
  void _setupTripUpdates() {
    _tripUpdateSubscription?.cancel();
    _tripUpdateSubscription = _locationService.tripUpdates.listen(
      (trip) async {
        // Check if this is a completed trip that needs to be saved
        if (trip.id.isEmpty && !trip.isActive) {
          // This is a completed unsaved trip, save it
          await _saveCompletedTrip(trip);
        }
        // Note: We don't update _currentTrip here as it's managed by LocationService
        notifyListeners();
      },
      onError: (e) {
        // Error handling without print statements
      },
    );
  }

  // Save a completed trip
  Future<void> _saveCompletedTrip(Trip trip) async {
    try {
      // Save to Firebase
      final tripId = await _firebaseService.addTrip(trip);

      // Update the trip with the real ID
      final savedTrip = trip.copyWith(id: tripId);

      // Add to local trips list
      _trips.insert(0, savedTrip);

      // Check for maintenance reminders after trip completion
      await _checkMaintenanceAfterTrip(savedTrip);

      notifyListeners();
    } catch (e) {
      // Error handling without print statements
    }
  }
}
