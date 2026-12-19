# MealGo Platform

MealGo is organized as four product applications plus a shared NestJS API and PostgreSQL database.

## Applications
- **Customer App:** repository root Flutter app (`lib/`).
- **Merchant App:** `apps/merchant_app/` — merchant dashboard, demo order inbox, local menu availability preview and packaging request preview.
- **Rider App:** `apps/rider_app/` — rider dashboard, demo delivery queue, earnings and account entry points.
- **Admin App:** `apps/admin_app/` — overview, order operations, approvals, finance and settings UI foundation.

Merchant, Rider and Admin apps currently use demo data or placeholder modules; none is connected to production identity, authorization or live operations.

Flutter customer-facing app prototype for MealGo, using the supplied food-app visual reference.

## Visual system
- Coral accent: #FF6B4A
- Warm cream background: #FFF9F4
- White rounded content cards and soft surfaces
- Bold, readable headings and food-first content
- Consistent spacing and rounded controls

## 30 customer destinations
Welcome, Home, Search, Meal Details, Restaurant Details, Cart, Checkout, Address Book, Add Address, Payment Methods, Place Order, Order Success, My Orders, Order Details, Live Tracking, Notifications, Favorites, Offers, MealGo Wallet, Transactions, Chat Support, Help Center, Report Issue, Reviews, Rate Order, Reorder, Scheduled Orders, Group Order, Language and Account Settings.

The 30 destinations are reachable from the Profile tab. Home, Search and Cart are implemented as dedicated app screens. The remaining destinations have screen-specific layouts and local preview interactions. They are not yet 30 production-ready workflows.

## Current working functionality
- Browse demo meals and search meal/restaurant names.
- Add meals to a shared in-memory cart.
- Increase/decrease quantities and calculate subtotal.
- Open the checkout preview from the cart.
- Navigate to all 30 customer destinations.
- Select a demo payment method and fill feature forms.
- Unit tests cover cart add/remove/clear and subtotal calculations.

## Run Flutter app
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Backend foundation
A NestJS + TypeScript API foundation lives in `services/api/`. It includes:
- `GET /api/v1/health` — database-backed health check.
- `GET /api/v1/categories` — active food categories.
- `GET /api/v1/merchants` — merchants with open branches and available meals.
- `GET /api/v1/meals` — searchable, filterable and paginated meals from open branches.

Catalogue search uses parameterized SQL. Pagination totals are calculated independently of the requested page, so empty later pages still report the correct total. Migration 004 adds supporting catalogue indexes. Migration 005 adds merchant packaging request and rider delivery event tables; API authorization is required before enabling writes. Migration 006 enforces allowed order status transitions and automatically records status history. A disposable-database integration test is provided at `database/tests/006_order_lifecycle_guard_test.sql`.

### Start locally with Docker
1. Install Docker Engine/Desktop with Compose.
2. From the repository root, run `docker compose up --build`.
3. Apply the database migrations in order:
   ```bash
   for migration in database/migrations/00{1,2,3,4,5,6}_*.sql; do
     docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < "$migration"
   done
   ```
4. Check `http://localhost:3000/api/v1/health`, then try `/api/v1/categories` and `/api/v1/meals`.

The local database starts empty. After applying migrations, load clearly labelled demo catalogue records with:\n\n```bash\ndocker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < database/seeds/001_demo_catalog.sql\n```\n\nThe seed creates one sample merchant, one Morogoro demo branch, three categories and three sample meals so the Customer catalogue can be exercised locally. These are fictional development records, not real restaurants or offers. Do not load them into production. The example database password is for local development only. Change it before exposing any service beyond your own machine.

## Architecture and implementation notes
- [Platform architecture](docs/architecture.md)
- [API contract draft](docs/api-contract.md)
- [PostgreSQL logical schema](database/schema.sql)
- [Backend implementation plan](services/api/README.md)
- [Platform implementation roadmap](docs/platform-implementation-roadmap.md)
- [Authentication security notes](services/api/src/auth/README.md)
- [Customer catalogue API](services/api/src/catalog/README.md)

Database migrations must be applied once, in order: 001 initial schema, 002 auth safeguards, 003 role profiles/audit foundations, 004 catalogue indexes, 005 packaging/delivery events, and 006 order lifecycle guard. To exercise migration 006 on a disposable database, run `psql -v ON_ERROR_STOP=1 -f database/tests/006_order_lifecycle_guard_test.sql` after all migrations. Migration 003 depends on the timestamp trigger function created in migration 002.

## Flutter catalogue connection
The Customer Home and Search screens now request meals from the API and parse the returned TZS prices and merchant names. If the API cannot be reached, the app falls back to clearly labelled sample meals; those samples are not live merchant listings.

The API URL can be configured at build/run time:
- Android emulator default: `http://10.0.2.2:3000/api/v1`.
- Physical Android phone: pass the computer's reachable LAN address, for example `--dart-define=MEALGO_API_BASE_URL=http://192.168.1.10:3000/api/v1`, while both devices are on the same network and the API port is reachable.
- Production: use the deployed HTTPS API URL. No production API server is currently configured by this repository.

Example:
```bash
flutter run --dart-define=MEALGO_API_BASE_URL=http://10.0.2.2:3000/api/v1
```

## Production gaps
This is still a prototype and backend foundation. There is no production authentication/OTP delivery, role authorization, order creation/lifecycle, payment provider, refund flow, GPS dispatch, maps, push notifications, live chat, or deployed infrastructure. The Flutter checkout and wallet are previews and do not charge money or create real orders. No successful build, test run, or deployment has yet been confirmed in this workspace.


## Separate app commands
Run each app from its own directory:
```bash
cd apps/merchant_app && flutter pub get && flutter run
cd apps/rider_app && flutter pub get && flutter run
cd apps/admin_app && flutter pub get && flutter run
```

The GitHub Actions workflow checks the root Customer app and each separate app. A workflow run must finish with a successful conclusion before CI is described as green. UI previews and committed SQL are not proof of live server functionality.
