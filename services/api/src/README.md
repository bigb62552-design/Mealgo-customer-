# MealGo API

NestJS API with PostgreSQL persistence, OTP authentication, catalog, customer orders, merchant operations, rider operations and admin operations.

## Implemented route groups

All routes use the global `/api/v1` prefix.

- `GET /health` — database health check.
- `POST /auth/otp/request` and `POST /auth/otp/verify` — customer OTP registration/sign-in.
- Catalog routes — public merchant/menu discovery.
- `/customers/me/orders` — authenticated customer order create/list/detail.
- `/customers/me/orders/:orderId/tracking` — customer order tracking snapshot.
- `/merchant/me/orders` — merchant order inbox and status transitions.
- `/rider/me` — rider availability, available/current orders, claiming, delivery steps and location updates.
- `/admin/me` — admin overview, orders and merchant/rider verification.

These server endpoints do not mean the Flutter screens are already connected. Merchant and Rider apps currently document demo data; the Admin app is a UI foundation. Verify each client integration before using it operationally.

## Local setup

1. At repository root, copy `.env.example` to `.env`.
2. Replace the database password and all three secrets with private random values (at least 32 characters).
3. Start services from repository root with `docker compose up --build`.
4. Apply SQL migrations in order from `database/migrations/` to the PostgreSQL database. The compose file does not automatically apply migrations.
5. Check `GET http://localhost:3000/api/v1/health`.

For running the API outside Docker, copy this directory's `.env.example` to `.env`, set `DATABASE_URL` to your local PostgreSQL connection, install dependencies with `npm install`, then run `npm run start:dev`.

## SMS setup

OTP delivery uses Africa's Talking. Set `AT_USERNAME`, `AT_API_KEY`, and `AT_ENVIRONMENT=sandbox` in the root `.env` for sandbox testing. Production delivery requires an approved Africa's Talking account, production credentials and any required sender-ID approval. Never commit credentials.

## Important limitations

- SMS is unavailable until provider credentials are configured.
- No payment provider integration is present yet.
- Rider location API stores updates; a mobile app must capture and submit real device location for live tracking.
- Flutter merchant/rider demo screens and admin UI are not production-connected.
- Use HTTPS, production secrets, database backups, monitoring and a full end-to-end test before launch.
