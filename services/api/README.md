# MealGo API Service

NestJS API foundation shared by MealGo Customer, Merchant, Rider and Admin applications.

## Current implementation
- PostgreSQL connection pool and health check.
- Catalogue read endpoints for categories, merchants and meals.
- Global request throttling: 60 requests per IP per 60 seconds (baseline; tune behind a trusted proxy).
- Helmet HTTP security headers.
- Global DTO validation: unknown fields are rejected and supported fields are transformed.
- CORS uses explicit origins from `CORS_ORIGINS`. In production, configure the exact trusted web origins; the development localhost default is not used.
- Authentication foundation includes OTP HMAC generation/verification, five-minute challenge persistence, single-use verification, hourly OTP request limits (5 per destination / 10 per client IP), JWT access-token service, and role guards.
- Native Node.js auth tests cover OTP format/digest verification, keyed rate-limit storage and rejection, challenge creation ordering, failed-attempt behavior, expiry/replay rejection, and conditional single-use consumption.
- Native Node.js catalogue tests cover parameterized filters, pagination offsets/metadata, empty results, active categories, and open/available merchant listings.
- Migration `008` adds `cleanup_expired_auth_records()` to remove expired/consumed OTP challenges after 24 hours and stale OTP rate-limit keys after 48 hours. Schedule this function from a trusted maintenance job. These are service-level foundations, not yet public authentication endpoints.
- Docker Compose for local PostgreSQL and API development.

## Run locally
1. Copy `.env.example` to `.env` and set a strong local database password.
2. Start PostgreSQL using the repository root `docker-compose.yml`.
3. Apply migrations in numeric order: `001` through `008`.
4. Install dependencies with `npm install`.
5. Run `npm run start:dev`.

## Security status and limitations
This is not yet production-ready authentication. There are no public OTP request/verification endpoints, SMS/email delivery adapter, refresh-token store/rotation, account-status enforcement, or complete role-scoped business APIs. JWT issuance and role guards exist as internal foundations only; they must be called after verified identity and account-status checks. Do not expose customer-specific or write endpoints until the complete flow is implemented and tested.

The global throttler is a basic per-IP safeguard. OTP requests also have dedicated database-backed hourly limits; those counters use keyed hashes rather than storing raw IP addresses or destinations. When deploying behind a reverse proxy or load balancer, configure Nest/Express proxy trust deliberately so client IPs cannot be spoofed. Add distributed throttling (for example Redis) before horizontal scaling.

Production deployment must use TLS, managed secrets, exact CORS origins, database backups, monitoring, and a security review. Never commit real credentials.
