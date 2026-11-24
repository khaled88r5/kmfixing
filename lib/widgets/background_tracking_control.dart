// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/background_location_service_v2.dart';
import '../services/permission_handler_v2.dart';

class BackgroundTrackingControl extends StatefulWidget {
  const BackgroundTrackingControl({super.key});

  @override
  State<BackgroundTrackingControl> createState() =>
      _BackgroundTrackingControlState();
}

class _BackgroundTrackingControlState extends State<BackgroundTrackingControl> {
  final BackgroundLocationServiceV2 _backgroundService =
      BackgroundLocationServiceV2();
  final PermissionHandlerV2 _permissionHandler = PermissionHandlerV2();

  bool _isLoading = false;
  bool _isServiceRunning = false;
  String? _currentVehicleId;
  String? _currentUserId;
  Map<String, dynamic>? _lastLocationData;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// Initialize the background service
  Future<void> _initializeService() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Initialize permission handler
      await _permissionHandler.initialize();

      // Initialize background service
      await _backgroundService.initialize();

      // Check if service is running
      _isServiceRunning = await _backgroundService.checkServiceStatus();

      // Get current vehicle from provider
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      _currentVehicleId = appProvider.selectedVehicle?.id;
      _currentUserId = appProvider.currentUser?.uid;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      // Listen to service status updates
      _backgroundService.serviceStatusUpdates.listen((isRunning) {
        if (mounted) {
          setState(() {
            _isServiceRunning = isRunning;
          });
        }
      });

      // Listen to location updates
      _backgroundService.locationUpdates.listen((locationData) {
        // Handle location updates
        _handleLocationUpdate(locationData);
      });
    } catch (e) {
      // Error handling without print statements
    }
  }

  /// Handle location updates from background service
  void _handleLocationUpdate(Map<String, dynamic> locationData) {
    // You can process location data here
    // For example, update UI, store data, or trigger actions
  }

  /// Start background tracking
  Future<void> _startBackgroundTracking() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Store context and check if still mounted before async operations
      if (!mounted) return;
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final currentContext = context;

      // Get current vehicle and user
      final appProvider = Provider.of<AppProvider>(
        currentContext,
        listen: false,
      );
      final vehicle = appProvider.selectedVehicle;
      final user = appProvider.currentUser;

      if (vehicle == null || user == null) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Please select a vehicle first'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Request permissions
      bool permissionsGranted = await _permissionHandler.requestAllPermissions(
        currentContext,
      );
      if (!permissionsGranted) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Location permissions are required for background tracking',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Start the background service
      bool success = await _backgroundService.startService(
        vehicle.id,
        user.uid,
      );

      if (success) {
        if (mounted) {
          setState(() {
            _isServiceRunning = true;
            _currentVehicleId = vehicle.id;
            _currentUserId = user.uid;
          });

          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Background location tracking started'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Failed to start background tracking'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Error handling without print statements
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Stop background tracking
  Future<void> _stopBackgroundTracking() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Stop the background service
      bool success = await _backgroundService.stopService();

      if (success) {
        if (mounted) {
          setState(() {
            _isServiceRunning = false;
            _currentVehicleId = null;
            _currentUserId = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Background location tracking stopped'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to stop background tracking'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Error handling without print statements
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Show service logs
  void _showServiceLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Service Logs'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: StreamBuilder<String>(
            stream: _backgroundService.logs,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return SingleChildScrollView(
                  child: Text(
                    snapshot.data!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const Text('No logs available');
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Show permission status
  void _showPermissionStatus() {
    final status = _permissionHandler.permissionStatus;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPermissionRow('Location', status['location'] ?? false),
            _buildPermissionRow(
              'Background Location',
              status['backgroundLocation'] ?? false,
            ),
            _buildPermissionRow(
              'Notification',
              status['notification'] ?? false,
            ),
            const Divider(),
            _buildPermissionRow(
              'All Permissions',
              status['allGranted'] ?? false,
              isTotal: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Build permission row
  Widget _buildPermissionRow(
    String permission,
    bool granted, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? Colors.green : Colors.red,
            size: isTotal ? 20 : 16,
          ),
          const SizedBox(width: 8),
          Text(
            permission,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          const Spacer(),
          Text(
            granted ? 'Granted' : 'Denied',
            style: TextStyle(
              color: granted ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: _isServiceRunning ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Background Location Tracking',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isServiceRunning
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isServiceRunning ? Colors.green : Colors.grey,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isServiceRunning ? Icons.play_circle : Icons.stop_circle,
                    color: _isServiceRunning ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isServiceRunning
                              ? 'Tracking Active'
                              : 'Tracking Inactive',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isServiceRunning
                                ? Colors.green
                                : Colors.grey,
                          ),
                        ),
                        if (_isServiceRunning && _currentVehicleId != null)
                          Text(
                            'Vehicle ID: $_currentVehicleId',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Control buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading || _isServiceRunning
                        ? null
                        : _startBackgroundTracking,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Tracking'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading || !_isServiceRunning
                        ? null
                        : _stopBackgroundTracking,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Tracking'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Additional controls
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showPermissionStatus,
                    icon: const Icon(Icons.security),
                    label: const Text('Permissions'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showServiceLogs,
                    icon: const Icon(Icons.list),
                    label: const Text('Logs'),
                  ),
                ),
              ],
            ),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
