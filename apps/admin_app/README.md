# MealGo Admin App

Flutter admin dashboard foundation with overview, order operations, merchant/rider approvals, finance and settings sections.

Run:
```bash
cd apps/admin_app
flutter pub get
flutter run
flutter analyze --no-fatal-infos
flutter test
```

This is a UI foundation only. It has no production admin authentication, RBAC, live data, refund controls or audit API. Do not expose it as a live admin console until authorization and audit enforcement are implemented server-side.
