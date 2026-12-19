# MealGo API Service

NestJS API foundation shared by MealGo Customer, Merchant, Rider and Admin applications.

## Current implementation
- PostgreSQL connection pool and health check.
- Catalogue read endpoints for categories, merchants and meals.
- Global request throttling: 60 requests per IP per 60 seconds (baseline; tune behind a trusted proxy).
- Helmet HTTP security headers.
- Global DTO validation: unknown fields are rejected and supported fields are transformed.
- CORS uses explicit origins from `CORS_ORIGINS`. In production, configure the exact trusted web origins; the development localhost default is not used.
- Docker Compose for local PostgreSQL and API development.

## Run locally
1. Copy `.env.example` to `.env` and set a strong local database password.
2. Start PostgreSQL using the repository root `docker-compose.yml`.
3. Apply migrations in numeric order: `001` through `006`.
4. Install dependencies with `npm install`.
5. Run `npm run start:dev`.

## Security status and limitations
This is not yet production-ready authentication. OTP challenge storage exists in the database, but there is no OTP endpoint, SMS provider, token issuance, refresh-token rotation, account authorization guard, or role-based access control. Do not expose customer-specific or write endpoints until those controls are implemented and tested.

The global throttler is a basic per-IP safeguard. When deploying behind a reverse proxy or load balancer, configure Nest/Express proxy trust deliberately so client IPs cannot be spoofed. Add distributed throttling (for example Redis) before horizontal scaling.

Production deployment must use TLS, managed secrets, exact CORS origins, database backups, monitoring, and a security review. Never commit real credentials.
