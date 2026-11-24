# Troubleshooting Guide

## Firebase Dependency Conflicts

If you encounter Firebase dependency conflicts during build, try these solutions:

### Solution 1: Update Firebase Dependencies

Update your `pubspec.yaml` to use compatible Firebase versions:

```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.3
  firebase_messaging: ^15.1.3
```

### Solution 2: Clean and Rebuild

```bash
flutter clean
flutter pub get
flutter build apk --debug
```

### Solution 3: Update Android Configuration

If you still get conflicts, update `android/app/build.gradle.kts`:

```kotlin
android {
    // ... existing config ...

    packaging {
        resources {
            excludes += "/META-INF/{AL2.0,LGPL2.1}"
            pickFirsts += "META-INF/DEPENDENCIES"
            pickFirsts += "META-INF/LICENSE"
            pickFirsts += "META-INF/LICENSE.txt"
            pickFirsts += "META-INF/license.txt"
            pickFirsts += "META-INF/NOTICE"
            pickFirsts += "META-INF/NOTICE.txt"
            pickFirsts += "META-INF/notice.txt"
            pickFirsts += "META-INF/ASL2.0"
            pickFirsts += "META-INF/*.kotlin_module"
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
```

### Solution 4: Force Specific Versions

If conflicts persist, add this to `android/app/build.gradle.kts`:

```kotlin
configurations.all {
    resolutionStrategy {
        force("com.google.firebase:firebase-auth:22.3.1")
        force("com.google.firebase:firebase-firestore:24.10.2")
        force("com.google.firebase:firebase-messaging:23.4.0")
    }
}
```

## Common Build Issues

### 1. NDK Version Mismatch

**Error**: `Your project is configured with Android NDK 26.3.11579264, but the following plugin(s) depend on a different Android NDK version`

**Solution**: Update `android/app/build.gradle.kts`:

```kotlin
android {
    ndkVersion = "27.0.12077973"
}
```

### 2. Core Library Desugaring

**Error**: `Dependency requires core library desugaring to be enabled`

**Solution**: Add to `android/app/build.gradle.kts`:

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
```

### 3. Minimum SDK Version

**Error**: `uses-sdk:minSdkVersion 21 cannot be smaller than version 23 declared in library [com.google.firebase:firebase-auth:23.2.1]`

**Solution**: Update `android/app/build.gradle.kts`:

```kotlin
android {
    defaultConfig {
        minSdk = 23  // Updated to meet Firebase Auth requirements
        // ... other config
    }
}
```

### 4. Location Permissions

**Error**: Location services not working

**Solution**: Ensure these permissions are in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
```

### 5. Firebase Configuration

**Error**: Firebase not initialized

**Solution**:

1. Ensure `google-services.json` is in `android/app/`
2. Verify Firebase project is set up correctly
3. Check Firestore rules are configured

## Alternative Solutions

### If Firebase Issues Persist

Consider using a different backend approach:

1. **Local Storage Only**: Use `shared_preferences` and `sqflite`
2. **REST API**: Replace Firebase with a custom REST API
3. **Simplified Firebase**: Use only Firebase Auth and Firestore, remove Messaging

### Minimal Firebase Setup

If you want to test without Firebase initially:

1. Comment out Firebase imports in `lib/main.dart`
2. Use mock data in `lib/providers/app_provider.dart`
3. Remove Firebase dependencies from `pubspec.yaml`

## Testing Without Firebase

To test the app without Firebase:

1. Update `lib/main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Comment out Firebase initialization
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  runApp(const MyApp());
}
```

2. Update `lib/providers/app_provider.dart` to use mock data
3. Remove Firebase dependencies from `pubspec.yaml`

## Getting Help

1. **Check Flutter Doctor**: `flutter doctor -v`
2. **Check Dependencies**: `flutter pub deps`
3. **Clean Build**: `flutter clean && flutter pub get`
4. **Update Flutter**: `flutter upgrade`
5. **Check Firebase Console**: Verify project configuration

## Next Steps

1. Try the solutions in order
2. If issues persist, consider the alternative approaches
3. Check Flutter and Firebase documentation
4. Open an issue with specific error messages
