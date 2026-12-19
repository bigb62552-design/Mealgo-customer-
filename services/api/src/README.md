# API source status

The NestJS application currently exposes GET /api/v1/health. It checks PostgreSQL connectivity through the shared DatabaseService.

## Local run
1. Copy .env.example to .env and use a private local password.
2. Start PostgreSQL with docker compose up -d postgres.
3. From services/api run npm install.
4. Export DATABASE_URL from .env in your shell.
5. Run npm run start:dev.
6. Open GET http://localhost:3000/api/v1/health.

The Docker Compose API service uses the same local PostgreSQL container. The current API does not yet expose customer, merchant, rider, order or payment endpoints. Authentication, migrations and provider integrations are still pending.
