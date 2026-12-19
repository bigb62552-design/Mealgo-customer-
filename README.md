# MealGo Customer App

Flutter customer-facing app prototype for MealGo, using the supplied food-app visual reference.

## Visual system
- Coral accent: #FF6B4A
- Warm cream background: #FFF9F4
- White rounded content cards and soft surfaces
- Bold, readable headings and food-first content
- Consistent spacing and rounded controls

## 30 customer destinations
Welcome, Home, Search, Meal Details, Restaurant Details, Cart, Checkout, Address Book, Add Address, Payment Methods, Place Order, Order Success, My Orders, Order Details, Live Tracking, Notifications, Favorites, Offers, MealGo Wallet, Transactions, Chat Support, Help Center, Report Issue, Reviews, Rate Order, Reorder, Scheduled Orders, Group Order, Language and Account Settings.

The 30 destinations are reachable from the Profile tab. Home, Search and Cart are implemented as dedicated app screens. The remaining destinations have screen-specific layouts and local preview interactions, including meal selection, quantity controls, address and contact forms, payment-method selection, rating controls, tracking status, wallet preview, support/report forms and scheduling/group-order forms.

## Current working functionality
- Browse demo meals and search meal/restaurant names.
- Add meals to a shared in-memory cart.
- Increase/decrease quantities and calculate subtotal.
- Open the checkout preview from the cart.
- Navigate to all 30 customer destinations.
- Select a demo payment method and fill feature forms.
- Use coral/cream design styling based on the supplied reference.
- Unit tests cover cart add/remove/clear and subtotal calculations.

## Run and verify
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Important production gaps
This repository is still a frontend prototype. It does not yet connect to a production backend, PostgreSQL database, authentication, real merchant catalogue, payment gateway/mobile-money APIs, GPS/maps, push notifications, live chat, order dispatch or rider tracking. Wallet balance and sample meals/prices are mock data. Checkout and form submissions do not create real orders or charge money. Do not use this build to process real customer payments or orders.


## Shared platform architecture (design documents)
- [Platform architecture](docs/architecture.md)
- [API contract draft](docs/api-contract.md)
- [PostgreSQL logical schema](database/schema.sql)
- [Backend service implementation plan](services/api/README.md)

These documents define the intended shared platform for Customer, Merchant, Rider and Admin. They are architecture and implementation specifications; backend endpoints, database migrations, payment providers and production integrations are not yet deployed.


## Backend foundation added
A NestJS + TypeScript API foundation now lives in `services/api/`. It includes a PostgreSQL connection service and a database-backed health endpoint at `GET /api/v1/health`. A local PostgreSQL + API Docker Compose setup is provided at the repository root.

### Start locally with Docker
1. Install Docker Desktop or Docker Engine with Compose.
2. From the repository root, run:
   ```bash
   docker compose up --build
   ```
3. Check `http://localhost:3000/api/v1/health`.

The local database starts empty. Apply `database/migrations/001_initial_schema.sql` to create the initial tables, for example:
```bash
docker compose exec -T postgres psql -U mealgo -d mealgo < database/migrations/001_initial_schema.sql
```

For local use, change the default database password before exposing any service beyond your own machine. Never use the committed example password in production.


## Additional platform foundations
- [Platform implementation roadmap](docs/platform-implementation-roadmap.md)
- [Authentication security notes](services/api/src/auth/README.md)
- [Customer catalogue API](services/api/src/catalog/README.md)

### Database migration order
On a new local database, apply migrations in this order:
1. `database/migrations/001_initial_schema.sql`
2. `database/migrations/002_auth_and_customer_safeguards.sql`
3. `database/migrations/003_operations_profiles_and_audit.sql`

Each migration is intended to run once, in order. Migration 003 depends on the timestamp trigger function created in migration 002.
