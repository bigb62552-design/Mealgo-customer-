# MealGo API Service — Implementation Plan

This folder reserves the shared backend service boundary. No production server code is present yet.

## Proposed stack
- Node.js LTS + TypeScript
- NestJS modules and controllers
- PostgreSQL with migration-managed schema
- Redis for caching and job coordination when needed
- OpenAPI/Swagger for API documentation
- Docker for repeatable local and deployment environments

## Planned modules
- auth
- accounts
- customers
- merchants
- catalog
- cart-pricing
- orders
- payments
- dispatch
- notifications
- support
- admin
- audit

## Minimum implementation order
1. Create NestJS app, environment validation and health endpoint.
2. Configure PostgreSQL and migrations.
3. Implement authentication and role-based authorization.
4. Implement merchant branches, categories and meals.
5. Implement transactional order creation and order status history.
6. Implement payment adapter interface and sandbox provider integration.
7. Implement merchant and rider operations.
8. Add notification worker, observability, backup and deployment.

## Environment variables (names only)
DATABASE_URL
REDIS_URL
ACCESS_TOKEN_SECRET
REFRESH_TOKEN_SECRET
PAYMENT_PROVIDER_BASE_URL
PAYMENT_PROVIDER_CLIENT_ID
PAYMENT_PROVIDER_CLIENT_SECRET
PAYMENT_WEBHOOK_SECRET
OBJECT_STORAGE_ENDPOINT
OBJECT_STORAGE_BUCKET

Never commit real credentials or production environment files. Use a local .env ignored by Git and a committed .env.example containing placeholders only.
