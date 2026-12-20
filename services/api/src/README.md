# MealGo API

NestJS API with PostgreSQL persistence, OTP authentication, catalogue, customer orders, merchant operations, rider operations and admin operations.

## Implemented route groups

All routes use the global `/api/v1` prefix.

- `GET /health` — database health check.
- `POST /auth/otp/request` and `POST /auth/otp/verify` — OTP registration/sign-in.
- Catalog routes — public merchant/menu discovery.
- `/customers/me` — customer profile, addresses and orders.
- `/customers/me/orders/:orderId/tracking` — customer order tracking snapshot.
- `/merchant/me` — merchant profile, branches, menu, orders and packaging requests.
- `/rider/me` — rider profile, availability, available/current orders, claiming, delivery steps and location updates.
- `/admin/me` — admin overview, orders, verification, packaging and finance operations.

The Flutter clients have connected workflows, but the exact live behavior still needs staging and physical-device end-to-end verification. Passing CI is not proof of a production deployment or live provider integration.

## Local setup

1. At repository root, copy `.env.example` to `.env`.
2. Replace the database password and all three secrets with private random values (at least 32 characters).
3. Start services from repository root with `docker compose up --build -d`.
4. Compose waits for PostgreSQL, applies numbered migrations through the `migrate` service and starts the API only after migration succeeds.
5. Check `GET http://localhost:3000/api/v1/health`.

For running the API outside Docker, copy this directory's `.env.example` to `.env`, set `DATABASE_URL` to your local PostgreSQL connection, install dependencies with `npm install`, then run `npm run start:dev`.

## SMS setup

OTP delivery uses Africa's Talking. Set `AT_USERNAME`, `AT_API_KEY`, and `AT_ENVIRONMENT=sandbox` in the root `.env` for sandbox testing. Production delivery requires an approved Africa's Talking account, production credentials and any required sender-ID approval. Never commit credentials.

## Important limitations

- SMS is unavailable until provider credentials are configured and delivery is verified.
- No payment provider integration, payment webhook, refund or settlement ledger is present.
- Rider location sharing is foreground-only; background tracking and native permission configuration remain to be completed and tested.
- Push notifications are not connected.
- Use HTTPS, production secrets, database backups, monitoring and a full end-to-end test before launch.
