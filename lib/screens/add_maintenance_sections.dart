import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

class MaintenanceReminderSection extends StatelessWidget {
  final bool kmReminderEnabled;
  final bool dateReminderEnabled;
  final String dateReminderUnit;
  final TextEditingController kmReminderController;
  final TextEditingController dateReminderController;
  final ValueChanged<bool> onKmReminderToggle;
  final ValueChanged<bool> onDateReminderToggle;
  final ValueChanged<String?> onDateReminderUnitChanged;

  const MaintenanceReminderSection({
    super.key,
    required this.kmReminderEnabled,
    required this.dateReminderEnabled,
    required this.dateReminderUnit,
    required this.kmReminderController,
    required this.dateReminderController,
    required this.onKmReminderToggle,
    required this.onDateReminderToggle,
    required this.onDateReminderUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t('Maintenance Reminders'),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.straighten, color: const Color(0xFFFF7A00)),
                    const SizedBox(width: 8),
                    Text(
                      t('KM-based Reminder'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: kmReminderEnabled,
                      onChanged: onKmReminderToggle,
                    ),
                  ],
                ),
                if (kmReminderEnabled) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: kmReminderController,
                    decoration: InputDecoration(
                      labelText: t('Remind every (km)'),
                      border: OutlineInputBorder(),
                      hintText: 'e.g., 5000',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (kmReminderEnabled &&
                          (value == null || value.isEmpty)) {
                        return 'Please enter km interval';
                      }
                      if (kmReminderEnabled &&
                          double.tryParse(value ?? '') == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      t('Date-based Reminder'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: dateReminderEnabled,
                      onChanged: onDateReminderToggle,
                    ),
                  ],
                ),
                if (dateReminderEnabled) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: dateReminderController,
                          decoration: InputDecoration(
                            labelText: t('Remind every'),
                            border: OutlineInputBorder(),
                            hintText: 'e.g., 6',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (dateReminderEnabled &&
                                (value == null || value.isEmpty)) {
                              return 'Please enter interval';
                            }
                            if (dateReminderEnabled &&
                                int.tryParse(value ?? '') == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: dateReminderUnit,
                          decoration: InputDecoration(
                            labelText: t('Unit'),
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'day',
                              child: Text(t('Day(s)')),
                            ),
                            DropdownMenuItem(
                              value: 'month',
                              child: Text(t('Month(s)')),
                            ),
                            DropdownMenuItem(
                              value: 'year',
                              child: Text(t('Year(s)')),
                            ),
                          ],
                          onChanged: onDateReminderUnitChanged,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
