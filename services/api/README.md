# MealGo API Service

NestJS + TypeScript API shared by the MealGo Customer, Merchant, Rider and Admin applications.

## Implemented API foundation

- PostgreSQL connection pool and database-backed health check.
- Food catalogue reads: active categories, open merchants/branches and available meals, with parameterized search and pagination.
- Customer OTP request/verification, HMAC-backed one-time challenges, expiry and database-backed rate limits.
- Short-lived JWT access tokens and role/resource guards.
- Customer profile/address endpoints and customer-scoped order history, detail and order creation. Order creation validates availability/prices on the server and records item price snapshots in a transaction.
- Merchant-owned order listing/detail and guarded order transitions.
- Rider approval/availability checks, available/current orders, atomic order claim, pickup/delivery transitions and active-delivery location updates.
- Customer-owned order tracking with latest rider location.
- Admin overview/order reads and merchant/rider verification status operations.
- Helmet, DTO validation, explicit CORS configuration and PostgreSQL order lifecycle/audit safeguards.

## Important integration boundaries

The API endpoints above are backend capabilities; they are not proof that all four Flutter apps are connected to them. The Merchant, Rider and Admin apps currently contain demo data or placeholder screens. The Customer app has catalogue API clients, while checkout/order and identity workflows still require full app-side integration and end-to-end verification.

SMS delivery requires configured provider credentials and a successful live test. The repository does not contain a payment provider integration, verified payment webhooks, refunds, push notification service, live chat, production maps/dispatch or deployed production infrastructure.

## Local development

1. Copy the repository root .env.example to .env and replace secret placeholders with strong random values.
2. Start the services with docker compose up --build -d.
3. Apply SQL migrations once, in numeric order, using bash scripts/apply-migrations.sh.
4. Optional: install API dependencies from this directory using npm install.
5. Run npm run start:dev for a local development process, or use the Compose API service.
6. Verify GET /api/v1/health.

Do not re-run migrations against an already migrated database. Back up persistent data before schema changes. The development catalogue seed contains fictional records only.

## Tests and CI

- npm run typecheck checks TypeScript types.
- npm run build compiles the NestJS API.
- npm run test:auth runs Node.js unit/service tests.
- GitHub Actions starts PostgreSQL, applies migrations and runs SQL safeguards and API tests.

A green CI run proves only the automated checks in that workflow passed. It does not prove real SMS delivery, production deployment, payment processing, mobile GPS, or complete end-to-end ordering.

## Production readiness gaps

- Configure and test a real SMS provider account, sender/route approval and Tanzania network delivery.
- Complete client-side OTP login/session handling and refresh/revocation/account recovery.
- Connect Merchant, Rider and Admin apps to protected endpoints with secure token storage and role-aware error/loading states.
- Complete end-to-end checkout, payment provider integration, signed/idempotent webhooks, refunds and reconciliation.
- Implement rider device GPS permissions/background tracking and test customer tracking on real devices.
- Add push notifications, support/chat and operational alerting.
- Deploy with HTTPS, managed secrets, database backups/restore drills, monitoring, rate-limit strategy behind trusted proxies, load testing and independent security review.

Never commit real credentials or use example development secrets in production.
