# MealGo API Service

NestJS + TypeScript API shared by MealGo Customer, Merchant, Rider and Admin applications.

## Implemented foundation

- PostgreSQL connection pool and database-backed health check.
- Catalogue read endpoints for active categories, open merchants/branches and available meals. Search and pagination use parameterized SQL.
- Customer OTP endpoints: `POST /api/v1/auth/otp/request` and `POST /api/v1/auth/otp/verify`.
- OTP challenges are persisted, expire after five minutes, are single-use, and use HMAC-based code verification. Database-backed hourly limits apply per destination and client IP.
- SMS delivery adapter supports Africa's Talking configuration. Automated tests verify request formatting/error handling, but a successful real delivery requires valid provider credentials and a live Tanzania phone-number test.
- JWT access-token issuance and customer-role checks for customer order-history read endpoints.
- Customer order list/detail reads are scoped to the authenticated customer. Order creation, merchant/rider order operations and full lifecycle orchestration are not yet complete.
- Global request throttling, Helmet security headers, DTO validation and explicit CORS origin configuration.
- PostgreSQL migrations and SQL safeguards are exercised in GitHub Actions.
- Docker Compose provides a local PostgreSQL + API development environment.

## Run locally

1. Copy `.env.example` to `.env` and configure strong local credentials.
2. Start PostgreSQL and the API with `docker compose up --build`.
3. Apply migrations `001` through `008` in numeric order. Use a disposable database for integration tests.
4. Install API dependencies with `npm install`.
5. Run `npm run start:dev`.

## Tests and CI

- `npm run typecheck` checks TypeScript types.
- `npm run build` compiles the NestJS API.
- `npm run test:auth` runs the Node.js test files under `test/*.test.mjs`, including authentication/OTP, SMS delivery, customer and order service coverage.
- GitHub Actions starts PostgreSQL, applies migrations, and executes SQL safeguards for order lifecycle, OTP challenge, rate-limit storage and authentication-record retention.

A green CI run proves the automated checks passed; it does not prove live SMS delivery, production deployment, real payments, GPS dispatch or end-to-end ordering.

## Production readiness gaps

The API is still a foundation, not a production service. Before launch, complete and test:

- Real Africa's Talking credentials, sender ID/route approval and end-to-end OTP delivery on supported Tanzanian networks.
- Refresh-token/session lifecycle, revocation, account recovery and security monitoring.
- Role-scoped merchant, rider and admin authentication/authorization and business APIs.
- Customer order creation, inventory/availability validation, pricing snapshots, merchant acceptance, rider assignment and cancellation/refund rules.
- Payment provider integration and verified payment webhooks; never trust client-reported payment success.
- Live GPS/location updates, push notifications, chat and customer support workflows.
- Production HTTPS deployment, managed secrets, backups/restore drills, monitoring, rate-limit strategy behind trusted proxies, and independent security review.

Never commit real credentials or use the example development passwords in production.
