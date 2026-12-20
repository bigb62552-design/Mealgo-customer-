# MealGo API Service

NestJS + TypeScript API shared by the MealGo Customer, Merchant, Rider and Admin applications.

## Implemented API foundation

- PostgreSQL connection pool and database-backed health check.
- Food catalogue reads: active categories, open merchants/branches and available meals, with parameterized search and pagination.
- Customer OTP request/verification, HMAC-backed one-time challenges, expiry and database-backed rate limits.
- Short-lived JWT access tokens and role/resource guards.
- Customer profile/address endpoints and customer-scoped order history, detail and order creation. Order creation validates availability/prices on the server and records item price snapshots in a transaction.
- Merchant-owned order listing/detail and guarded order transitions, menu operations, branch availability and packaging requests.
- Rider approval/availability checks, available/current orders, atomic order claim, pickup/delivery transitions and active-delivery location updates.
- Customer-owned order tracking with latest rider location.
- Admin overview/order reads, merchant/rider verification, packaging operations and finance summary.
- Helmet, DTO validation, explicit CORS configuration and PostgreSQL order lifecycle/audit safeguards.

## Client integration status

The repository contains four Flutter applications. Customer supports OTP authentication, catalogue, cart/checkout, order history/details, profile/address management and order tracking. Merchant supports OTP authentication, order operations, menu and branch management, profile editing and packaging requests. Rider supports OTP authentication, availability, delivery actions, foreground GPS sharing and delivery PIN verification. Admin supports OTP authentication, platform overview, verification, packaging review and finance visibility.

These capabilities still require staging and physical-device end-to-end verification. Do not infer production readiness from the presence of API endpoints or passing CI.

## Local development

1. Copy the repository root `.env.example` to `.env`.
2. Replace secret placeholders with long random values. Never commit `.env`.
3. Start services from repository root: `docker compose up --build -d`.
4. Docker Compose waits for PostgreSQL, runs the `migrate` service, and starts the API only after migrations succeed. Check `docker compose logs migrate` if startup fails.
5. Optional fictional development data: `docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U mealgo -d mealgo < database/seeds/001_demo_catalog.sql`.
6. Verify `http://localhost:3000/api/v1/health`.

The migration service applies numbered SQL files in numeric order and records successful files in `mealgo_schema_migrations`. It skips files already recorded. Do not manually run the legacy `scripts/apply-migrations.sh` against a database managed by the Compose migration service. Back up persistent data before schema changes. The development catalogue seed contains fictional records only and must never be loaded into production.

## Tests and CI

- `npm run typecheck` checks TypeScript types.
- `npm run build` compiles the NestJS API.
- `npm run test:auth` runs Node.js service tests.
- GitHub Actions starts PostgreSQL, applies migrations and runs SQL safeguards and API tests.
- Flutter CI analyzes and tests Customer, Merchant, Rider and Admin separately.

A green CI run proves only the automated checks in that workflow passed. It does not prove real SMS delivery, production deployment, payment processing, background GPS, push notifications or complete end-to-end ordering.

## Production readiness gaps

- Configure and test a real SMS provider account, sender/route approval and Tanzania network delivery.
- Connect a payment provider and implement verified/idempotent webhooks, refunds, reconciliation, merchant settlements and rider payouts. Cash on delivery is the only checkout method currently wired.
- Implement rider device background GPS, native location permissions and physical-device testing. Current GPS sharing is foreground-only.
- Add push notifications and operational alerting for order and delivery events.
- Deploy with HTTPS, managed secrets, database backups/restore drills, monitoring, rate-limit strategy behind trusted proxies, load testing and independent security review.
- Run a staging order end to end across Customer → Merchant → Rider → Admin, then produce signed release APK/AAB builds.

Never commit real credentials or use example development secrets in production.
