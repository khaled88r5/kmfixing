import 'package:flutter/material.dart';

void showCombinedOverdueDialog({
  required BuildContext context,
  required List<Map<String, dynamic>> overdue,
  required int currentCount,
  required bool isIncrease,
  required int increase,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.red.shade50,
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.red, size: 28),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'URGENT: Overdue Maintenance',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isIncrease && increase > 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade300, width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You have $increase new overdue maintenance item(s)!',
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Text(
            'Total overdue: $currentCount',
            style: TextStyle(
              color: Colors.red.shade800,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...overdue.map((r) {
            final event = r['event'];
            final body = r['body'] as String? ?? '';
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event?.title ?? 'Maintenance',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            );
          }),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void showMaintenanceReminderDialog({
  required BuildContext context,
  required Map<String, dynamic> reminder,
  required VoidCallback onResetMaintenance,
}) {
  final title = reminder['title'] as String;
  final body = reminder['body'] as String;
  final isOverdue = reminder['isOverdue'] as bool;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body),
          const SizedBox(height: 16),
          if (isOverdue) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This maintenance is OVERDUE! Please schedule service immediately.',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
        if (isOverdue)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onResetMaintenance();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset Maintenance'),
          ),
      ],
    ),
  );
}

void showMotionDetectionDialog({
  required BuildContext context,
  required double speed,
  required bool hasActiveTrip,
  required VoidCallback onConfirm,
  required VoidCallback onDeny,
}) {
  final content = hasActiveTrip
      ? 'We detected you\'re driving at ${speed.toStringAsFixed(1)} km/h.\n\n'
          'You already have an active trip running.\n\n'
          'Do you want to continue with the current trip?'
      : 'We detected you\'re driving at ${speed.toStringAsFixed(1)} km/h.\n\n'
          'Trip tracking has started automatically.\n\n'
          'Are you actually driving?';

  final confirmButtonText =
      hasActiveTrip ? 'Yes, Continue Trip' : 'Yes, I\'m Driving';

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Motion Detected'),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDeny();
          },
          child: const Text('No, Not Driving'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: Text(confirmButtonText),
        ),
      ],
    ),
  );
}

void showGpsLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('GPS Test'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Getting current location...'),
          ],
        ),
        actions: <Widget>[],
      );
    },
  );
}

void showGpsResultDialog(BuildContext context, dynamic locationData) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('GPS Location Test'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GpsInfoRow(
              label: 'Latitude',
              value:
                  '${locationData.latitude?.toStringAsFixed(6) ?? 'N/A'} deg',
            ),
            _GpsInfoRow(
              label: 'Longitude',
              value:
                  '${locationData.longitude?.toStringAsFixed(6) ?? 'N/A'} deg',
            ),
            _GpsInfoRow(
              label: 'Altitude',
              value: '${locationData.altitude?.toStringAsFixed(1) ?? 'N/A'} m',
            ),
            _GpsInfoRow(
              label: 'Speed',
              value:
                  '${((locationData.speed ?? 0.0) * 3.6).toStringAsFixed(1)} km/h',
            ),
            _GpsInfoRow(
              label: 'Accuracy',
              value: '${locationData.accuracy?.toStringAsFixed(1) ?? 'N/A'} m',
            ),
            _GpsInfoRow(
              label: 'Timestamp',
              value: DateTime.now().toLocal().toString().substring(0, 19),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'GPS location obtained successfully!',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Close'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}

void showGpsErrorDialog(BuildContext context, {String? error}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('GPS Test Failed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Unable to get current location. Please check:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('- Location services are enabled'),
            const Text('- Location permissions are granted'),
            const Text('- GPS signal is available'),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                'Error: $error',
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Close'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}

void showTestNotificationDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Test Popup'),
      content: const Text('This is a test popup dialog from your app!'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void showToggleWakeLockDialog({
  required BuildContext context,
  required bool isEnabled,
  required VoidCallback onConfirm,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Toggle Wake Lock'),
        content: Text(
          'Are you sure you want to ${isEnabled ? 'disable' : 'enable'} wake lock?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isEnabled ? Colors.orange : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(isEnabled ? 'Disable Wake Lock' : 'Enable Wake Lock'),
          ),
        ],
      );
    },
  );
}

class _GpsInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _GpsInfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
