import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/maintenance_event.dart';
import '../widgets/maintenance_card.dart';
import 'dashboard/dashboard_redesign.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) => _ServiceListView(owner: this);

  void _showDeleteMaintenanceDialog(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(t('Delete Maintenance Event')),
          content: Text('Are you sure you want to delete "${event.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t('Cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteMaintenanceEvent(event.id);
              },
              child: Text(t('Delete'), style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _resetMaintenanceKm(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    provider.resetMaintenanceKm(event);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('Maintenance kilometers reset successfully')),
      ),
    );
  }

  void _resetMaintenanceDate(
    BuildContext context,
    AppProvider provider,
    MaintenanceEvent event,
  ) {
    final updatedEvent = event.copyWith(lastDateReset: DateTime.now());
    provider.updateMaintenanceEvent(updatedEvent);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t('Date reminder reset successfully'))),
    );
  }
}


class _ServiceListView extends StatefulWidget {
  final MaintenanceScreen owner;
  const _ServiceListView({required this.owner});

  @override
  State<_ServiceListView> createState() => _ServiceListViewState();
}

class _ServiceListViewState extends State<_ServiceListView> {
  int _filter = 0; // 0 all, 1 overdue, 2 due soon, 3 healthy

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final km = provider.selectedVehicleCurrentKm;
        final vid = provider.selectedVehicle?.id;
        final all = provider.maintenanceEvents
            .where((e) => vid == null || e.vehicleId == vid)
            .where((e) => e.kmReminderEnabled && e.kmReminderInterval > 0)
            .map((e) => ServiceItem(e, km))
            .toList()
          ..sort((a, b) => b.progress.compareTo(a.progress));
        if (all.isEmpty) {
          return Center(child: Text(t('No services yet. Tap + to add one.')));
        }
        const labels = ['All', 'Overdue', 'Due soon', 'Healthy'];
        const names = [null, 'Overdue', 'Due soon', 'Healthy'];
        final shown = _filter == 0
            ? all
            : all.where((i) => i.status == names[_filter]).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              t('Service schedule'),
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            Text(
              provider.selectedVehicle?.displayName ?? '',
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t(labels[i])),
                        selected: _filter == i,
                        onSelected: (_) => setState(() => _filter = i),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text(t('Nothing in this group'))),
              ),
            for (final item in shown)
              ServiceCard(
                item: item,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'reset') {
                      widget.owner._resetMaintenanceKm(context, provider, item.event);
                    } else {
                      widget.owner._showDeleteMaintenanceDialog(
                          context, provider, item.event);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'reset', child: Text(t('Mark as done (reset km)'))),
                    PopupMenuItem(value: 'delete', child: Text(t('Delete'))),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
