# Car Maintenance Tracker - Setup Instructions

## Overview

This Flutter app helps car owners track their vehicle maintenance and kilometers driven using GPS. It features real-time location tracking, maintenance scheduling, and comprehensive vehicle management.

## Prerequisites

- Flutter SDK 3.8.1 or higher
- Android Studio / VS Code
- Firebase project
- Android device or emulator

## Setup Steps

### 1. Firebase Configuration

#### Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "Car Maintenance Tracker"
3. Enable Authentication with Anonymous sign-in
4. Create Firestore database in test mode
5. Enable Cloud Messaging

#### Add Android App

1. In Firebase Console, go to Project Settings
2. Add Android app with package name: `com.example.kmfixing`
3. Download `google-services.json` and place it in `android/app/`
4. The file should already be present in the project

### 2. Firestore Security Rules

Update your Firestore rules to:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /vehicles/{vehicleId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
    }
    match /trips/{tripId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
    }
    match /maintenance_events/{eventId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Build and Run

#### For Debug Build

```bash
flutter run
```

#### For Release Build

```bash
flutter build apk --release
```

## App Features

### 🚗 Vehicle Management

- Add multiple vehicles with make, model, year
- Automatic car make/model selection from NHTSA API
- Track current kilometers and maintenance history

### 📍 GPS Tracking

- Real-time location tracking during trips
- Automatic distance calculation
- Speed monitoring (average and maximum)
- Trip duration tracking

### 🔧 Maintenance Management

- Track various maintenance types (oil change, brake pads, filters, etc.)
- Maintenance reminders based on kilometers
- Service cost tracking
- Maintenance history with detailed records

### 📊 Dashboard

- Real-time trip tracking with live updates
- Vehicle statistics and overview
- Trip history with detailed information
- Maintenance cost analysis

### 🔔 Notifications

- Maintenance reminder notifications
- Driving detection alerts
- Background notification support

## Project Structure

```
lib/
├── models/           # Data models
├── services/         # Business logic and external services
├── providers/        # State management
├── screens/          # UI screens
├── widgets/          # Reusable UI components
└── main.dart         # App entry point
```

## Key Files

- `lib/main.dart` - App entry point with Firebase initialization
- `lib/screens/main_screen.dart` - Main dashboard with navigation
- `lib/services/location_service.dart` - GPS tracking logic
- `lib/services/firebase_service.dart` - Firebase data operations
- `lib/providers/app_provider.dart` - State management

## Usage Guide

### Getting Started

1. Launch the app
2. Tap "Get Started" to sign in anonymously
3. Add your first vehicle using the + button
4. Start tracking trips using the tracking button

### Adding a Vehicle

1. Navigate to Vehicles tab
2. Tap the + button
3. Select car make from dropdown or enter manually
4. Select car model or enter manually
5. Enter year and current kilometers
6. Tap "Add Vehicle"

### Tracking a Trip

1. Select a vehicle from dashboard
2. Tap "Start Tracking" button
3. App tracks location and calculates distance
4. Tap "Stop Tracking" when destination reached
5. Trip data is automatically saved

### Adding Maintenance

1. Navigate to Maintenance tab
2. Tap the + button
3. Select maintenance type
4. Enter service details (kilometers, date, cost, etc.)
5. Tap "Add Maintenance Event"

## Troubleshooting

### Build Issues

- Ensure all dependencies are installed: `flutter pub get`
- Check Firebase configuration is correct
- Verify `google-services.json` is in `android/app/`

### Location Issues

- Grant location permissions when prompted
- Enable location services on device
- Check app has background location permission

### Firebase Issues

- Verify Firestore rules are set correctly
- Check Firebase project configuration
- Ensure Authentication is enabled

## Next Steps

1. **Firebase Setup**: Complete the Firebase configuration steps above
2. **Test the App**: Run `flutter run` to test on device/emulator
3. **Customize**: Modify themes, add features, or integrate additional APIs
4. **Deploy**: Build release APK for distribution

## Development Notes

- The app uses Provider for state management
- Location tracking works in foreground and background
- Firebase Firestore stores all data in real-time
- NHTSA API provides car make/model data
- Material Design 3 with light/dark theme support

## Support

For issues or questions:

1. Check the troubleshooting section above
2. Review Firebase documentation
3. Check Flutter and plugin documentation
4. Open an issue in the project repository
