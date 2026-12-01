import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../app_bootstrap.dart';
import '../../models/maintenance_event.dart';
import '../../models/trip.dart';
import '../../models/vehicle.dart';

/// Row of three stat tiles (this week): distance, trips, drive time.
class WeekStatsRow extends StatelessWidget {
  final List<Trip> trips;
  const WeekStatsRow({super.key, required this.trips});

  @override
  Widget build(BuildContext context) {
    final since = DateTime.now().subtract(const Duration(days: 7));
    final week = trips.where((t) => t.startTime.isAfter(since)).toList();
    final km = week.fold<double>(0, (s, t) => s + t.distance);
    final secs = week.fold<int>(0, (s, t) => s + t.duration);
    final h = secs ~/ 3600;
    final m = (secs % 3600) ~/ 60;
    return Row(
      children: [
        Expanded(child: _Tile(label: t('THIS WEEK'), value: '${km.toStringAsFixed(1)} km')),
        const SizedBox(width: 10),
        Expanded(child: _Tile(label: t('TRIPS'), value: '${week.length}')),
        const SizedBox(width: 10),
        Expanded(child: _Tile(label: t('DRIVE TIME'), value: '${h}h ${m}m')),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final String value;
  const _Tile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Next service due" list with a progress bar and status chip per item.
class ServiceDueSection extends StatelessWidget {
  final List<MaintenanceEvent> events;
  final Vehicle? vehicle;
  final List<Trip> trips;
  final VoidCallback onViewAll;
  const ServiceDueSection({
    super.key,
    required this.events,
    required this.vehicle,
    required this.trips,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final km = vehicle?.calculateCurrentKilometers(trips) ?? 0;
    final items = events
        .where((e) => e.vehicleId == vehicle?.id &&
             e.kmReminderEnabled && e.kmReminderInterval > 0)
        .map((e) => ServiceItem(e, km))
        .toList()
      ..sort((a, b) => b.progress.compareTo(a.progress));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t('Next service due'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(onPressed: onViewAll, child: Text(t('View all'))),
          ],
        ),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                t('No km reminders yet. Add a service with a reminder to see it here.'),
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ),
          )
        else
          ...items.take(3).map((i) => ServiceCard(item: i)),
      ],
    );
  }
}

class ServiceItem {
  final MaintenanceEvent event;
  final double currentKm;
  ServiceItem(this.event, this.currentKm);

  double get target => event.getNextKmMaintenance(currentKm);
  double get remaining => target - currentKm;
  double get progress {
    final base = target - event.kmReminderInterval;
    return ((currentKm - base) / event.kmReminderInterval).clamp(0.0, 1.0);
  }

  String get status => remaining <= 0
      ? 'Overdue'
      : (remaining <= event.kmReminderInterval * 0.1 ? 'Due soon' : 'Healthy');
  Color get color => remaining <= 0
      ? KmColors.overdue
      : (remaining <= event.kmReminderInterval * 0.1
          ? KmColors.soon
          : KmColors.ok);
}

class ServiceCard extends StatelessWidget {
  final ServiceItem item;
  final Widget? trailing;
  const ServiceCard({super.key, required this.item, this.trailing});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rem = item.remaining;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.build, size: 18, color: item.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    t(item.status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.color,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: item.progress,
                minHeight: 8,
                color: item.color,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rem <= 0
                        ? '${(-rem).toStringAsFixed(0)} km over'
                        : isArabic ? '${rem.toStringAsFixed(0)} كم متبقي' : '${rem.toStringAsFixed(0)} km left',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ),
                Text(
                  '${item.event.cost.toStringAsFixed(0)} EGP',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
