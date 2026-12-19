# MealGo Merchant App

Separate Flutter app for restaurant and branch operators.

## Included in this first foundation
- Merchant dashboard with sample metrics and recent orders.
- Order inbox with local preview transitions: accept, reject, start preparation, mark ready.
- Menu overview and sample availability controls.
- Settings entry points for business profile, opening hours, MealGo packaging, staff, payouts and support.
- MealGo cream, dark and coral theme.

## Run locally
From this directory run:

```sh
flutter pub get
flutter run
flutter analyze --no-fatal-infos
flutter test
```

## Not connected yet
All displayed merchant figures and orders are demo data. Order transitions, menu edits, authentication, staff permissions, packaging requests and payouts are not connected to a live API. Do not use this prototype to accept real orders.
