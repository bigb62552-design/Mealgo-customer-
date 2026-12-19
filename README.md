# MealGo Customer App

Flutter customer-facing food ordering app starter for the MealGo project.

## Current MVP foundation
- Home screen with categories and trending meals
- Search meals and restaurants
- Add/remove meals and update quantities in a local cart
- Cart subtotal display
- Profile navigation placeholders
- Material 3 bottom navigation

## Run locally
1. Install Flutter SDK.
2. Run `flutter pub get`.
3. Run `flutter analyze`.
4. Run `flutter run`.

## Project structure
```
lib/
  data/       Sample meal data
  models/     Meal model
  screens/    Home, search, cart, profile and app shell
  state/      Local cart state
  theme/      App theme
  widgets/    Reusable meal card
  app.dart
  main.dart
```

## Not yet production-ready
This is a frontend prototype. Authentication, live merchant menus, order submission, delivery tracking, notifications, payments, backend APIs and database persistence still need implementation. Sample meals and prices are demonstration data, not live merchant listings.
