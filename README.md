# Car Maintenance Tracker

A comprehensive Flutter mobile application that helps car owners automatically track their driven kilometers using GPS and manage vehicle maintenance schedules.

## Features

### 🚗 Vehicle Management

- Add and manage multiple vehicles
- Track vehicle information (make, model, year, current kilometers)
- Automatic car make/model selection from NHTSA API
- Vehicle maintenance history and statistics

### 📍 GPS Tracking

- Real-time location tracking during trips
- Automatic distance calculation
- Speed monitoring (average and maximum)
- Trip duration tracking
- Background location monitoring

### 🔧 Maintenance Management

- Track various maintenance types (oil change, brake pads, filters, etc.)
- Maintenance reminders based on kilometers driven
- Service cost tracking
- Maintenance history with detailed records
- Upcoming maintenance notifications

### 📊 Dashboard & Analytics

- Real-time trip tracking with live updates
- Vehicle statistics and overview
- Trip history with detailed information
- Maintenance cost analysis
- Quick stats and insights

### 🔔 Notifications

- Maintenance reminder notifications
- Driving detection alerts
- Background notification support
- Customizable notification settings

## Technical Stack

- **Framework**: Flutter 3.x
- **State Management**: Provider
- **Backend**: Firebase (Auth, Firestore, Messaging)
- **Location Services**: Geolocator
- **Notifications**: Flutter Local Notifications
- **HTTP Requests**: HTTP package
- **Car Data API**: NHTSA Vehicle API

## Prerequisites

- Flutter SDK 3.8.1 or higher
- Dart SDK 3.8.1 or higher
- Android Studio / VS Code
- Firebase project setup
- Android device or emulator

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd kmfixing
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication (Anonymous sign-in)
4. Create Firestore database
5. Enable Cloud Messaging

#### Configure Firebase

1. Add your Android app to Firebase project
2. Download `google-services.json` and place it in `android/app/`
3. Update `android/app/build.gradle.kts` with Firebase configuration

#### Firestore Rules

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

### 4. Android Permissions

Add the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
```

### 5. Run the App

```bash
flutter run
```

## Usage Guide

### Getting Started

1. Launch the app
2. Tap "Get Started" to sign in anonymously
3. Add your first vehicle using the + button
4. Start tracking trips using the tracking button

### Adding a Vehicle

1. Navigate to Vehicles tab
2. Tap the + button
3. Select car make from the dropdown or enter manually
4. Select car model or enter manually
5. Enter year and current kilometers
6. Tap "Add Vehicle"

### Tracking a Trip

1. Select a vehicle from the dashboard
2. Tap "Start Tracking" button
3. The app will track your location and calculate distance
4. Tap "Stop Tracking" when you reach your destination
5. Trip data is automatically saved

### Adding Maintenance

1. Navigate to Maintenance tab
2. Tap the + button
3. Select maintenance type
4. Enter service details (kilometers, date, cost, etc.)
5. Tap "Add Maintenance Event"

## Project Structure

```
lib/
├── models/
│   ├── vehicle.dart
│   ├── trip.dart
│   ├── maintenance_event.dart
│   └── maintenance_type.dart
├── services/
│   ├── firebase_service.dart
│   ├── location_service.dart
│   ├── notification_service.dart
│   └── car_api_service.dart
├── providers/
│   └── app_provider.dart
├── screens/
│   ├── main_screen.dart
│   ├── add_vehicle_screen.dart
│   ├── add_maintenance_screen.dart
│   └── vehicle_details_screen.dart
├── widgets/
│   ├── vehicle_card.dart
│   ├── trip_card.dart
│   ├── maintenance_card.dart
│   └── tracking_button.dart
└── main.dart
```

## Key Features Implementation

### GPS Tracking

- Uses Geolocator package for location services
- Real-time position updates every 10 meters
- Distance calculation using Haversine formula
- Speed calculation and monitoring

### Background Processing

- Background location tracking
- Notification scheduling
- Data persistence with Firestore

### State Management

- Provider pattern for app-wide state
- Real-time data synchronization
- Offline support with local caching

### UI/UX

- Material Design 3
- Dark/Light theme support
- Responsive design
- Intuitive navigation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue on GitHub or contact the development team.

## Roadmap

- [ ] iOS support
- [ ] Offline mode improvements
- [ ] Advanced analytics
- [ ] Multiple user support
- [ ] Export functionality
- [ ] Integration with car diagnostic systems
- [ ] Fuel tracking
- [ ] Service appointment scheduling
