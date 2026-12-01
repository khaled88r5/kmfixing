import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/trip.dart';
import '../widgets/trip_card.dart';
import 'dashboard/dashboard_redesign.dart';
import 'add_trip_screen.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: () async {
            await provider.refreshTrips();
          },
          child: provider.trips.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.route, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        t('No trips recorded yet'),
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t('Start tracking or add a manual trip'),
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddTripScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.add),
                        label: Text(t('Add Manual Trip')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      if (kDebugMode) ...[
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => provider.addTestTrip(),
                        icon: const Icon(Icons.bug_report),
                        label: Text(t('Add Test Trip')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.trips.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WeekStatsRow(trips: provider.trips),
                            const SizedBox(height: 18),
                            Text(
                              t('Recent trips'),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final trip = provider.trips[index - 1];
                    return TripCard(
                      trip: trip,
                      onDelete: () =>
                          _showDeleteTripDialog(context, provider, trip),
                    );
                  },
                ),
        );
      },
    );
  }

  void _showDeleteTripDialog(
    BuildContext context,
    AppProvider provider,
    Trip trip,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(t('Delete Trip')),
          content: Text(
            'Are you sure you want to delete this trip (${trip.formattedDistance})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t('Cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.deleteTrip(trip.id);
              },
              child: Text(t('Delete'), style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
