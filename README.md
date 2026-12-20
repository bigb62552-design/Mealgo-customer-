# MealGo Platform

MealGo is a multi-app food-delivery platform foundation with four Flutter apps, a NestJS API and PostgreSQL.

## Current application status

### Customer app — root Flutter project
- OTP sign-up/sign-in with secure token storage.
- Live restaurant and meal catalogue when the API is reachable; clearly labelled sample fallback when it is not.
- Cart and checkout for live meals from one restaurant branch.
- Server-side meal pricing and order creation.
- Order history and order detail screens.
- Customer profile and saved address management.
- Delivery tracking using rider GPS updates, refreshed while the tracking screen is open.
- A one-time six-digit delivery PIN is shown after order placement for the rider handoff.
- Wallet, mobile-money payments, reviews, chat, scheduled/group ordering and many other destinations remain previews or unconnected.

### Merchant app — `apps/merchant_app`
- OTP sign-in for merchant-role accounts and secure token storage.
- Live order inbox and server-backed accept/reject/prepare/ready actions.
- Menu listing, branch-aware meal creation, editing, price changes and availability controls.
- Business profile name/description editing.
- Branch open/close controls and seven-day opening-hours schedules.
- MealGo packaging requests and request history.
- Staff permissions and payout settlement are not connected.

### Rider app — `apps/rider_app`
- OTP sign-in and secure token storage.
- Live rider profile, verification and vehicle information.
- Online/offline availability restored from the server.
- Available and assigned delivery lists; claim, pickup and delivery actions.
- Foreground GPS sharing for active assigned deliveries while the Deliveries screen is open.
- Customer delivery PIN is required before the API marks an order delivered.
- Completed delivery history.
- Background GPS, earnings ledger and payouts are not connected. Android/iOS location permission entries must be added when native platform folders are generated.

### Admin app — `apps/admin_app`
- OTP sign-in for admin-role accounts.
- Live platform overview and order list.
- Pending merchant/rider verification queue with approve/reject.
- MealGo packaging request review, approval, rejection and fulfilment.
- Finance visibility for delivered gross order value and delivery-fee totals. These are GMV/operational figures, not platform revenue.
- Admin audit history now records verification and packaging decisions. Refunds, payout/settlement ledger, settings and staff/role management are not connected.

## Backend and database
The NestJS API includes:
- OTP challenge flow, role-specific JWT claims and role guards.
- Customer profile, address book, catalogue, order creation, order history and tracking endpoints.
- Merchant profile, branch availability, menu CRUD, order lifecycle and packaging request endpoints.
- Rider profile, availability, order claim/pickup/delivery, foreground location and delivery PIN verification.
- Admin overview, order, verification, packaging operations and finance summary endpoints.
- PostgreSQL migrations and order lifecycle safeguards.

The API has test coverage and GitHub Actions CI. A green CI run verifies code checks; it does not prove a production deployment or real-world provider/device integration.

## Local backend setup
1. Copy `.env.example` to `.env`.
2. Replace secret placeholders with long random values. Never commit `.env`.
3. Start services: `docker compose up --build -d`.
4. Wait for the `migrate` service to finish; Docker Compose applies numbered migrations automatically before starting the API. Check `docker compose logs migrate` if startup fails.
5. Optional fictional development data: `docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < database/seeds/001_demo_catalog.sql`.
6. Verify `http://localhost:3000/api/v1/health`.

The Compose `migrate` service applies checked-in numbered SQL migrations in numeric order and records each successful migration in `mealgo_schema_migrations`. Already-recorded migrations are skipped on subsequent starts. Back up persistent databases before schema changes. Never load demo seed records into production. Back up persistent databases before schema changes. Never load demo seed records into production.

## Flutter apps

Run Customer from repository root:
```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Run each separate app from its directory:
```sh
cd apps/merchant_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test
cd apps/rider_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test
cd apps/admin_app && flutter pub get && flutter analyze --no-fatal-infos && flutter test
```

Set the API base URL with `--dart-define=MEALGO_API_BASE_URL=...`:
- Android emulator: `http://10.0.2.2:3000/api/v1`.
- Physical Android phone on the same LAN as the API host: use the host's reachable LAN IP and ensure port 3000 is reachable.
- Production: use a deployed HTTPS API URL. No production host is configured in this repository.

## Remaining release blockers (finite MVP list)
1. Deploy API and PostgreSQL to a production/staging host with TLS, backups, monitoring and restricted database access.
2. Configure production secrets and SMS delivery (Africa's Talking or the selected provider); test OTP on real Tanzanian phone numbers.
3. Connect and test a payment provider, transaction ledger, merchant settlements, rider payouts and refunds. Cash-on-delivery is the only checkout method currently wired.
4. Generate/check in Android/iOS platform scaffolds for each Flutter app, add location permission declarations, and test on physical devices. Rider GPS currently runs in the foreground only.
5. Add push notifications and operational alerting for new orders, status changes and rider assignments.
6. Complete admin settings and merchant staff management if required for the launch scope. Admin audit logging for verification and packaging decisions is connected.
7. Run end-to-end staging tests across Customer → Merchant → Rider → Admin, then produce signed release APK/AAB builds.

Do not treat the project as production-ready until these blockers are completed and a staging order has passed end to end.

## Architecture references
- `docs/architecture.md`
- `docs/api-contract.md`
- `database/schema.sql`
- `services/api/README.md`
- `docs/platform-implementation-roadmap.md`
- `services/api/src/auth/README.md`
- `services/api/src/catalog/README.md`


## Build Android test APKs from GitHub
After deploying a reachable HTTPS API, open **Actions → Android debug APK builds → Run workflow** and enter the API base URL ending in `/api/v1`. The workflow generates the missing Android project scaffolds in the runner, builds Customer, Merchant, Rider and Admin debug APKs, and uploads each as a separate 14-day artifact. Rider location permissions are added to the generated Android manifest.

These are **debug/test APKs**, not Play Store release builds. Production distribution still requires release signing keys, application IDs, privacy/legal review and physical-device acceptance testing.
