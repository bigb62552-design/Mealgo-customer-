# MealGo Merchant App

Separate Flutter app for restaurant and branch operators.

## Included in this first foundation
- Merchant dashboard connected to authenticated order and menu APIs.
- Order inbox connected to authenticated order transitions: accept, reject, prepare and mark ready.
- Menu creation, editing, pricing and availability saved through the merchant API.
- MealGo packaging requests are submitted to the API and show request history.
- MealGo cream, dark and coral theme.

## Run locally
From this directory run:

```sh
flutter pub get
flutter run
flutter analyze --no-fatal-infos
flutter test
```

## Still not connected
Merchant authentication, menu management, order actions and packaging requests use the MealGo API. Staff permissions, business profile editing, opening hours management, payout ledger and payment settlement are still pending. Production use requires configured API hosting, SMS delivery and the database migrations to be applied.
