import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_bootstrap.dart';
import 'firebase_options.dart';
import 'services/wake_lock_service.dart';

Future<void> main() async {
  await _startApp();
}

Future<void> _startApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseInitialized = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseInitialized = true;
  } catch (_) {
    firebaseInitialized = false;
  }

  runApp(
    AppBootstrap(
      firebaseInitialized: firebaseInitialized,
      wakeLockService: WakeLockService(),
      onRetryFirebase: _startApp,
    ),
  );
}
