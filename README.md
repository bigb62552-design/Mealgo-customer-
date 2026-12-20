# MealGo Platform

MealGo is a multi-app food-delivery platform foundation: Customer, Merchant, Rider and Admin Flutter apps, a NestJS API, and PostgreSQL.

## Applications
- Customer: root Flutter project. Home/Search catalogue can call the API; several other destinations remain previews.
- Merchant: apps/merchant_app. OTP sign-in for merchant-role accounts, secure token storage, live order list and server-backed accept/reject/prepare/ready actions. Authenticated menu API now supports listing, creating, editing and toggling meal availability for the merchant's own branches; the Merchant Flutter dashboard now includes a server-backed Menu tab with item listing, price/description editing and availability toggles; item creation still needs branch-selection UI. Packaging requests are connected to the API; admin packaging review/fulfilment operations are available.
- Rider: apps/rider_app. OTP sign-in for rider-role accounts, secure token storage, server-backed availability, available/assigned order lists, claim, pickup and delivery actions. Assigned/available deliveries are connected to the API; completed delivery history is connected. Rider earnings and payouts are not wired.
- Admin: apps/admin_app. OTP sign-in for admin-role accounts, secure token storage, live platform overview, live order list and pending merchant/rider verification queue with approve/reject actions. Packaging request review/approval/fulfilment is connected. Finance, refunds and settings are not yet connected.

## Backend capabilities
The NestJS API in services/api includes health and catalogue endpoints, OTP authentication foundation, access-token validation and role guards, customer profile/address and order endpoints, merchant/rider operations, customer tracking, admin overview/order/verification endpoints, and PostgreSQL order lifecycle safeguards.

Merchant, Rider and Admin apps now consume selected protected operations endpoints. API presence does not mean every app workflow is complete. Payment collection/refunds, push notifications, live chat, device GPS/background tracking, production maps/dispatch and production deployment are not implemented. SMS requires valid Africa's Talking credentials. Real flows require configured secrets, migrated database, reachable API and authenticated role accounts.

## Customer prototype
- Coral accent #FF6B4A; warm cream #FFF9F4.
- 30 customer destinations are represented; several are previews rather than complete production workflows.
- Cart calculations and selected interactions are local. Checkout and wallet previews do not charge money.

## Prerequisites
Docker Engine/Desktop with Compose, compatible Flutter SDK, and a Node.js version supported by services/api/package.json.

## Local backend setup
1. Copy .env.example to .env.
2. Replace all secret placeholders with long random values. Never commit .env.
3. Start services: docker compose up --build -d
4. Apply migrations once to a fresh database: bash scripts/apply-migrations.sh
5. Optional fictional development data: docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < database/seeds/001_demo_catalog.sql
6. Verify http://localhost:3000/api/v1/health.

The migration runner applies all checked-in SQL migrations in numeric order (currently 001–008). Migrations are not automatically applied by Docker Compose and must not be re-run on an already migrated database. Back up any persistent database before schema changes. Never load demo seed records into production.

## Customer Flutter app
From repository root:
- flutter pub get
- flutter analyze
- flutter test
- flutter run

Configure the API with --dart-define=MEALGO_API_BASE_URL=...:
- Android emulator: http://10.0.2.2:3000/api/v1
- Physical Android phone: use the computer's reachable LAN IP, e.g. http://192.168.1.10:3000/api/v1, with both devices on the same network and port 3000 reachable.
- Production: use a deployed HTTPS URL. No production API host is configured here.

## Separate Flutter apps
Run each from its own directory:
- cd apps/merchant_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test
- cd apps/rider_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test
- cd apps/admin_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test

## Architecture references
- docs/architecture.md
- docs/api-contract.md
- database/schema.sql
- services/api/README.md
- docs/platform-implementation-roadmap.md
- services/api/src/auth/README.md
- services/api/src/catalog/README.md

## Production readiness checklist
- [ ] Deploy API/PostgreSQL with backups, TLS, monitoring and restricted network access.
- [ ] Configure production secrets and Africa's Talking; test OTP delivery and abuse limits.
- [ ] Finish Customer authentication, real checkout, payment provider and refund reconciliation.
- [ ] Add merchant branch selection and menu-item creation UI; complete packaging workflows. Current menu listing/editing/availability and order operations use authenticated API calls.
- [ ] Finish Rider device location permissions/background tracking and delivery PIN proof; current availability and order lifecycle actions use authenticated API calls.
- [ ] Connect Admin screens to protected endpoints and audit-safe workflows.
- [ ] Add push notifications, customer support/chat and operational alerting.
- [ ] Run staging end-to-end tests and test on physical Android devices.
- [ ] Build, sign and distribute release APK/AAB after staging acceptance.

GitHub Actions CI is a build/test gate. A green run does not prove production deployment, provider credentials, real-device GPS, payment processing or end-to-end business operations.
