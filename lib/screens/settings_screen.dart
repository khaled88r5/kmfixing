import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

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

  String _label(int s) {
    final sec = isArabic ? 'ث' : 'sec';
    final min = isArabic ? 'د' : 'min';
    return s < 60
        ? '$s $sec'
        : (s % 60 == 0 ? '${s ~/ 60} $min' : '${s ~/ 60} $min ${s % 60} $sec');
  }

  Widget _section(ThemeData theme, IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t('Settings'))),
      body: !_loaded
          ? Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _section(theme, Icons.language, t('LANGUAGE')),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('English'),
                          selected: !isArabic,
                          onSelected: (_) => setAppLanguage('en'),
                        ),
                        ChoiceChip(
                          label: const Text('العربية'),
                          selected: isArabic,
                          onSelected: (_) => setAppLanguage('ar'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _section(theme, Icons.gps_fixed, t('GPS & TRIP DETECTION')),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('End trip after stopping for'),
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
                const SizedBox(height: 18),
                _section(theme, Icons.tune, t('UNITS & CURRENCY')),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.straighten),
                        title: Text(t('Distance')),
                        trailing: Text(t('Kilometers (km)')),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.payments_outlined),
                        title: Text(t('Currency')),
                        trailing: Text(t('Egyptian pound (EGP)')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _section(theme, Icons.build_circle_outlined, t('SERVICE REMINDERS')),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Reminders show when a service reaches its km interval or '
                      'date. Set the interval when you add or edit a service.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
