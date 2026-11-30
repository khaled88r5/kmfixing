import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'dart:async';

class SpeedMeter extends StatefulWidget {
  const SpeedMeter({super.key});

  @override
  State<SpeedMeter> createState() => _SpeedMeterState();
}

class _SpeedMeterState extends State<SpeedMeter> {
  double _currentSpeed = 0.0; // Speed in km/h
  StreamSubscription<LocationData>? _locationSubscription;
  bool _isListening = false;
  String? _errorMessage;
  Location location = Location();

  @override
  void initState() {
    super.initState();
    _initLocationListener();
  }

  @override
  void dispose() {
    _stopLocationUpdates();
    super.dispose();
  }

  Future<void> _initLocationListener() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          setState(() {
            _errorMessage = 'Location services are disabled';
          });
          return;
        }
      }

      // Check location permission
      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          setState(() {
            _errorMessage = 'Location permissions are denied';
          });
          return;
        }
      }

      // Configure location settings for optimal speed tracking
      location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 1000, // 1 second interval for fast updates
        distanceFilter: 1, // Update every 1 meter
      );

      // Start listening to location changes
      _locationSubscription = location.onLocationChanged.listen(
        (LocationData currentLocation) {
          _updateSpeed(currentLocation);
        },
        onError: (error) {
          setState(() {
            _errorMessage = 'Error getting location: $error';
            _isListening = false;
          });
        },
      );

      setState(() {
        _isListening = true;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error initializing location: $e';
      });
    }
  }

  void _updateSpeed(LocationData locationData) {
    try {
      // Get speed directly from Fused Location Provider (in meters per second)
      double speedInMps = locationData.speed ?? 0.0;

      // Convert to kilometers per hour
      // 1 m/s = 3.6 km/h
      double speedInKmh = speedInMps * 3.6;

      // Filter out noise: ignore values below 2 km/h when standing still
      if (speedInKmh < 2.0) {
        speedInKmh = 0.0;
      }

      // Handle invalid or negative speed values
      if (speedInKmh.isNaN || speedInKmh.isInfinite || speedInKmh < 0) {
        speedInKmh = 0.0;
      }

      setState(() {
        _currentSpeed = speedInKmh;
      });
    } catch (e) {
      setState(() {
        _currentSpeed = 0.0;
        _errorMessage = 'Error calculating speed: $e';
      });
    }
  }

  void _stopLocationUpdates() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    setState(() {
      _isListening = false;
    });
  }

  Future<void> _restartLocationUpdates() async {
    _stopLocationUpdates();
    await _initLocationListener();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF161A20),
        border: Border.all(color: const Color(0xFF2B313A)),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Status indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _isListening ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isListening ? Icons.gps_fixed : Icons.gps_off,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  _isListening ? 'GPS ACTIVE' : 'GPS INACTIVE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: 210,
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(210, 210),
                  painter: _GaugePainter((_currentSpeed / 180).clamp(0.0, 1.0)),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currentSpeed.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 64,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'KM/H',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Error message if any
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _isListening ? null : _restartLocationUpdates,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.black,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _isListening ? _stopLocationUpdates : null,
                icon: const Icon(Icons.stop),
                label: const Text('Stop'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _GaugePainter extends CustomPainter {
  final double value; // 0..1
  _GaugePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    const start = 2.35; // ~135 degrees
    const sweep = 4.7; // ~270 degrees
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2B313A);
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = value > 0.75 ? const Color(0xFFEF4444) : const Color(0xFFFF7A00);
    canvas.drawArc(rect, start, sweep, false, track);
    if (value > 0) canvas.drawArc(rect, start, sweep * value, false, fill);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
}
