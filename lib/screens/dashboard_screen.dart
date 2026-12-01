import 'dart:async';

import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/location_service.dart';
import '../services/wake_lock_service.dart';
import 'add_maintenance_screen.dart';
import 'maintenance_screen.dart';
import 'dashboard/dashboard_dialogs.dart';
import 'dashboard/dashboard_redesign.dart';
import 'dashboard/dashboard_sections.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocationService _locationService = LocationService();
  final WakeLockService _wakeLockService = WakeLockService();
  StreamSubscription<Map<String, dynamic>>? _motionDetectionSubscription;
  int _lastOverdueCount = 0;

  @override
  void initState() {
    super.initState();
    _setupMotionDetection();
    _setupMaintenanceReminders();
  }

  @override
  void dispose() {
    _motionDetectionSubscription?.cancel();
    super.dispose();
  }

  void _setupMotionDetection() {
    _motionDetectionSubscription = _locationService.motionDetectionEvents.listen(
      (event) {
        if (event['type'] == 'motion_detected') {
          _showMotionDetectionDialog(event);
        }
      },
      onError: (error) {
        // Intentional: silence background stream errors.
      },
    );
  }

  void _setupMaintenanceReminders() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      if (provider.pendingMaintenanceReminders.isNotEmpty) {
        _showMaintenanceReminders(provider.pendingMaintenanceReminders);
        provider.clearMaintenanceReminders();
      }
    });
  }

  void _showMaintenanceReminders(List<Map<String, dynamic>> reminders) {
    final overdue = reminders
        .where((r) => (r['isOverdue'] as bool?) == true)
        .toList();
    final due = reminders
        .where((r) => (r['isOverdue'] as bool?) != true)
        .toList();

    if (overdue.isNotEmpty) {
      _showCombinedOverdueDialog(overdue);
    }

    for (final reminder in due) {
      _showMaintenanceReminderDialog(reminder);
    }
  }

  void _showCombinedOverdueDialog(List<Map<String, dynamic>> overdue) {
    final currentCount = overdue.length;
    final isIncrease = currentCount > _lastOverdueCount;
    final increase = currentCount - _lastOverdueCount;
    _lastOverdueCount = currentCount;

    showCombinedOverdueDialog(
      context: context,
      overdue: overdue,
      currentCount: currentCount,
      isIncrease: isIncrease,
      increase: increase,
    );
  }

  void _showMaintenanceReminderDialog(Map<String, dynamic> reminder) {
    final event = reminder['event'];
    final isOverdue = reminder['isOverdue'] as bool;

    showMaintenanceReminderDialog(
      context: context,
      reminder: reminder,
      onResetMaintenance: () => _resetMaintenance(event),
    );

    if (!isOverdue) {
      return;
    }
  }

  void _resetMaintenance(dynamic event) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.resetMaintenanceKm(event);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('Maintenance reset successfully')),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showMotionDetectionDialog(Map<String, dynamic> event) {
    final speed = event['speed'] as double? ?? 0.0;
    final hasActiveTrip = event['hasActiveTrip'] as bool? ?? false;

    showMotionDetectionDialog(
      context: context,
      speed: speed,
      hasActiveTrip: hasActiveTrip,
      onConfirm: () => _handleMotionConfirmation(hasActiveTrip),
      onDeny: _handleMotionDenial,
    );
  }

  void _handleMotionConfirmation(bool hasActiveTrip) {
    if (hasActiveTrip) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('Continuing with existing trip.')),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('Trip tracking confirmed and continuing.')),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _handleMotionDenial() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.discardCurrentTrip();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('Trip tracking stopped and deleted')),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (provider.pendingMaintenanceReminders.isNotEmpty) {
            _showMaintenanceReminders(provider.pendingMaintenanceReminders);
            provider.clearMaintenanceReminders();
          }
        });

        final selectedVehicle = provider.selectedVehicle;

        return Column(
          children: [
            DashboardHeaderControls(
              isWakeLockEnabled: _wakeLockService.isWakeLockEnabled,
              onGpsTest: () => _showGpsTestDialog(context, provider),
              onTestNotification: () => _testNotification(context),
              onToggleWakeLock: _toggleWakeLock,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (selectedVehicle != null) ...[
                      TrackingSectionCard(
                        provider: provider,
                        isWakeLockEnabled: _wakeLockService.isWakeLockEnabled,
                        cooldownText: _formatCooldownTime(
                          provider.motionDetectionCooldownRemaining,
                        ),
                      ),
                      const SizedBox(height: 14),
                      WeekStatsRow(trips: provider.trips),
                      const SizedBox(height: 14),
                    ],
                    if (provider.vehicles.isNotEmpty) ...[
                      VehicleSelectionCard(
                        provider: provider,
                        selectedVehicle: selectedVehicle,
                      ),
                      const SizedBox(height: 18),
                      ServiceDueSection(
                        events: provider.maintenanceEvents,
                        vehicle: selectedVehicle,
                        trips: provider.trips,
                        onViewAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(title: Text(t('Service schedule'))),
                              body: const MaintenanceScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (provider.trips.isNotEmpty) ...[
                      RecentTripsSection(provider: provider),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showGpsTestDialog(BuildContext context, AppProvider provider) async {
    showGpsLoadingDialog(context);

    try {
      final locationData = await provider.locationService.getCurrentPosition();
      Navigator.of(context).pop();

      if (locationData != null) {
        showGpsResultDialog(context, locationData);
      } else {
        showGpsErrorDialog(context);
      }
    } catch (e) {
      Navigator.of(context).pop();
      showGpsErrorDialog(context, error: e.toString());
    }
  }

  String _formatCooldownTime(Duration? duration) {
    if (duration == null) return 'unknown time';

    if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''}';
    } else if (duration.inSeconds > 0) {
      return '${duration.inSeconds} second${duration.inSeconds > 1 ? 's' : ''}';
    } else {
      return 'less than a minute';
    }
  }

  void _testNotification(BuildContext context) {
    showTestNotificationDialog(context);
  }

  void _toggleWakeLock() {
    final isEnabled = _wakeLockService.isWakeLockEnabled;

    showToggleWakeLockDialog(
      context: context,
      isEnabled: isEnabled,
      onConfirm: () {
        if (isEnabled) {
          _wakeLockService.disableWakeLock();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('Wake lock disabled.')),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          _wakeLockService.enableWakeLock();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('Wake lock enabled.')),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
    );
  }
}
