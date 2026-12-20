# MealGo Rider App

Separate Flutter app foundation for delivery riders.

## Run
```bash
cd apps/rider_app
flutter pub get
flutter run
flutter analyze --no-fatal-infos
flutter test
```

## Current scope
- Rider dashboard and availability preview.
- Demo delivery queue with local accept state.
- Earnings and account entry points.
- Cream, charcoal and coral MealGo theme.

All displayed orders and earnings are sample data. Authentication, rider verification, real-time dispatch, GPS tracking, proof-of-delivery PIN, push notifications, payout processing and API persistence are not implemented yet.


## Foreground rider location
The Rider app streams GPS updates while the Deliveries screen is open and the rider has active assigned deliveries. It posts the order ID, latitude, longitude and accuracy to the authenticated location endpoint. This is foreground-only; background tracking is not enabled.

When the full Android/iOS Flutter platform folders are generated, configure:
- Android: `ACCESS_COARSE_LOCATION` and `ACCESS_FINE_LOCATION` in `android/app/src/main/AndroidManifest.xml`.
- iOS: `NSLocationWhenInUseUsageDescription` in `ios/Runner/Info.plist`.

The app requests location permission at runtime and shows a status message if GPS or permission is unavailable.


## Live rider profile
The account screen loads the authenticated rider's profile and verification status from the API. The dashboard restores the actual online/offline state from the server instead of assuming offline after each app launch.
