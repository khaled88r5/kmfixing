import 'package:flutter/material.dart';

import '../services/location_service.dart';

/// App settings. Currently: how long the car must stay stopped before the
/// current trip ends (the next movement then starts a new trip).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const List<int> _options = [30, 60, 90, 120, 180, 300, 600];
  final LocationService _location = LocationService();
  int _seconds = LocationService.defaultStopAfterSeconds;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _location.loadSettings();
    if (!mounted) return;
    setState(() {
      _seconds = _location.stopAfterSeconds;
      _loaded = true;
    });
  }

  Future<void> _select(int seconds) async {
    setState(() => _seconds = seconds);
    await _location.setStopAfterSeconds(seconds);
  }

  String _label(int s) => s < 60
      ? '$s sec'
      : (s % 60 == 0 ? '${s ~/ 60} min' : '${s ~/ 60} min ${s % 60} sec');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'End trip after stopping for',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'When the car stays stopped longer than this, the '
                          'trip is saved. When you move again, a new trip '
                          'starts automatically.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final o in _options)
                              ChoiceChip(
                                label: Text(_label(o)),
                                selected: _seconds == o,
                                onSelected: (_) => _select(o),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Default: ${_label(LocationService.defaultStopAfterSeconds)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
