import 'package:wakelock_plus/wakelock_plus.dart';

class WakeLockService {
  static final WakeLockService _instance = WakeLockService._internal();
  factory WakeLockService() => _instance;
  WakeLockService._internal();

  bool _isWakeLockEnabled = false;

  /// Enable wake lock to keep the device awake
  Future<void> enableWakeLock() async {
    try {
      await WakelockPlus.enable();
      _isWakeLockEnabled = true;
    } catch (e) {
      // Error handling without print statements
    }
  }

  /// Disable wake lock to allow normal sleep behavior
  Future<void> disableWakeLock() async {
    try {
      await WakelockPlus.disable();
      _isWakeLockEnabled = false;
    } catch (e) {
      // Error handling without print statements
    }
  }

  /// Check if wake lock is currently enabled
  bool get isWakeLockEnabled => _isWakeLockEnabled;

  /// Toggle wake lock state
  Future<void> toggleWakeLock() async {
    if (_isWakeLockEnabled) {
      await disableWakeLock();
    } else {
      await enableWakeLock();
    }
  }

  /// Enable wake lock when tracking starts
  Future<void> enableForTracking() async {
    await enableWakeLock();
  }

  /// Disable wake lock when tracking stops
  Future<void> disableForTracking() async {
    await disableWakeLock();
  }

  /// Enable wake lock when app becomes active
  Future<void> enableForAppActive() async {
    await enableWakeLock();
  }

  /// Disable wake lock when app becomes inactive
  Future<void> disableForAppInactive() async {
    await disableWakeLock();
  }
}
