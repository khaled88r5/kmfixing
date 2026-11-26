# KM Fixing - Car Maintenance Tracker

A Flutter + Firebase Android app for tracking a car's trips and its maintenance by kilometers and date.

## Status

Personal project. Development has paused. The core flow (add a car, track trips with GPS, log maintenance) is implemented; the UI is basic and the app has no automated tests. It has not been published to the Play Store.

## What it does

- **Vehicles:** add and manage several cars (make, model, year, current km). Make and model lists come from the public NHTSA vPIC API, or can be typed manually.
- **Trip tracking:** records distance, duration and speed from GPS, with start/stop control. The code can also detect driving by speed and ask you to confirm a trip. A wake lock keeps the screen on while the app is open.
- **Maintenance log:** record services (oil, brake pads, filters, tire rotation, fluids, coolant, spark plugs, custom) with km, date, cost and provider.
- **Reminder settings:** each service can store a km interval and/or a date interval, with a "reset" action after the service is done. Reminders are shown inside the app; there are no push or local notifications yet.
- **Accounts and storage:** anonymous Firebase sign-in; data is stored in Cloud Firestore.

## Tech stack

Flutter, Dart, Provider, Firebase Auth (anonymous), Cloud Firestore, `location` and `geolocator` for GPS, `wakelock_plus`, `http` (NHTSA API), Material 3 with light/dark theme.

## Project structure

```text
lib/
  models/      vehicle, trip, maintenance event and type
  services/    firebase, location, background location, car API, wake lock
  providers/   app_provider.dart (app state)
  screens/     welcome, dashboard, add vehicle, maintenance, vehicle details
  widgets/     reusable cards and controls
  main.dart
```

## Run it locally

1. Install Flutter (Dart SDK ^3.8.1) and an Android device or emulator.
2. Create your own Firebase project, enable Anonymous sign-in and Firestore, and add your `google-services.json` to `android/app/`.
3. Add Firestore rules so each user only accesses their own data, for example:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{collection}/{docId} {
      allow read, update, delete: if request.auth != null
        && collection in ['vehicles', 'trips', 'maintenance_events']
        && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null
        && collection in ['vehicles', 'trips', 'maintenance_events']
        && request.resource.data.userId == request.auth.uid;
    }
  }
}
```

4. `flutter pub get` then `flutter run`.

Location permissions (fine, coarse, background) are declared in the Android manifest and requested at runtime.

## Known limitations

- Android only; not tested on iOS.
- Background tracking depends on the device's battery settings and has not been tested widely.
- No automated tests yet.
- Reminders are in-app only.

## Possible next steps

- Local notifications for due services
- Automated tests
- Export of trips and maintenance history
- UI polish


## Preview

Screenshots and a short write-up: https://mostaql.com/portfolio/3945701-km-fixing-%D8%AA%D8%B7%D8%A8%D9%8A%D9%82-%D8%AA%D8%AA%D8%A8%D8%B9-%D8%B1%D8%AD%D9%84%D8%A7%D8%AA-%D8%A7%D9%84%D8%B3%D9%8A%D8%A7%D8%B1%D8%A9-%D9%88%D8%B3%D8%AC%D9%84-%D8%A7%D9%84%D8%B5%D9%8A%D8%A7%D9%86%D8%A9

<img src="docs/screenshots/dashboard.svg" alt="Dashboard" width="200">
<img src="docs/screenshots/vehicles.svg" alt="Vehicles" width="200">
<img src="docs/screenshots/trips.svg" alt="Trips" width="200">
<img src="docs/screenshots/maintenance.svg" alt="Maintenance" width="200">
