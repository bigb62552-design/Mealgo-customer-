# MealGo API Service

NestJS API foundation shared by MealGo Customer, Merchant, Rider and Admin applications.

## Current implementation
- PostgreSQL connection pool and health check.
- Catalogue read endpoints for categories, merchants and meals.
- Global request throttling, Helmet headers, DTO validation and explicit CORS origins.
- Customer authentication endpoints issue short-lived access tokens only after phone OTP verification. OTP challenges are stored as HMAC digests, expire after five minutes, are single-use and have database-backed hourly limits.
- Africa's Talking SMS adapter supports sandbox and production REST endpoints. Real delivery requires valid account credentials and, for production, an active funded account.
- Customer profile/address and order-history API foundations are implemented.
- Native Node.js auth and catalogue tests cover core validation, OTP lifecycle/rate limits and catalogue query behavior.
- Database migrations 001 through 008 establish the current schema and OTP retention function.
- Docker Compose supports local PostgreSQL and API development.

## Run locally
1. Copy .env.example to .env and set a strong local database password and application secrets.
2. Start PostgreSQL using the repository root docker-compose.yml.
3. Apply migrations in numeric order: 001 through 008.
4. Install dependencies with npm install.
5. Run npm run start:dev.

## Africa's Talking SMS configuration
Set AT_ENVIRONMENT=sandbox, AT_USERNAME=sandbox and your sandbox AT_API_KEY in the API process environment. Use only sandbox-authorized test numbers during development. For real SMS, configure the live application username, live API key and AT_ENVIRONMENT=production after the account is funded and approved. AT_SENDER_ID is optional and must be an approved sender ID/short code. Never commit credentials or expose them in Flutter.

## Security status and limitations
Refresh-token rotation, logout/revocation, account recovery, phone-change verification and complete role-scoped business APIs remain outstanding. SMS OTP is not phishing-resistant and should not be the sole approval for high-risk financial actions.
Production requires TLS, managed secrets, exact CORS origins, database backups, monitoring and a security review. Never commit real credentials.