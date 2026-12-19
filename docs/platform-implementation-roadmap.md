# MealGo platform implementation roadmap

This repository is the shared starting point for four product surfaces: Customer, Merchant, Rider and Admin.

## Service boundaries

- **Identity and access:** phone/email verification, token lifecycle, role and resource authorization.
- **Customer:** account profile, saved addresses, favourites, cart, orders, reviews and support.
- **Merchant:** onboarding, branches, operating hours, catalogue, availability, incoming orders and fulfilment updates.
- **Rider:** onboarding, availability, assigned deliveries, pickup/drop-off confirmation and location updates.
- **Admin:** merchant/rider verification, customer support, operational monitoring, refunds and audit trail.
- **Payments:** provider adapters, payment intents, verified callbacks, reconciliation and refunds. Never trust client-submitted payment success.
- **Notifications:** SMS, push and email adapters with retry and delivery tracking.

## Database migrations

Apply in order on a new database:

1. `001_initial_schema.sql`
2. `002_auth_and_customer_safeguards.sql`
3. `003_operations_profiles_and_audit.sql`
4. `004_catalog_indexes.sql`
5. `005_packaging_and_delivery_events.sql`
6. `006_order_lifecycle_guard.sql`

A rollback-only PostgreSQL integration test for migration 006 is available at `database/tests/006_order_lifecycle_guard_test.sql`. It checks allowed transitions, rejection of a skipped transition, and automatic actor/status history recording. Run it only against a disposable development/test database after all migrations.

Migration 006 rejects invalid order status transitions and appends each valid change to `order_status_history`. The API should set `LOCAL mealgo.actor_id` to the verified account UUID inside the same database transaction before updating an order. Migrations should be run by a controlled migration job in production. Do not re-run a migration blindly.

## Critical security rules

- Never trust account, merchant, branch or rider IDs supplied by a client as proof of access.
- Derive identity and role from a verified access token.
- Enforce resource ownership in every query, not only in UI navigation.
- Store OTP hashes, expire challenges, rate-limit requests and consume OTPs atomically.
- Keep payment secrets server-side; verify provider webhook signatures and idempotency.
- Restrict rider location to the active delivery context and delete old location records under a documented retention policy.
- Audit privileged admin actions and avoid logging passwords, OTPs, access tokens or payment secrets.

## Delivery phases

### Foundation
Repository structure, database schema, API health, catalogue reads and CI.

### Identity and customer
Real OTP provider integration, token issuance/refresh/revocation, customer profile and secured address endpoints.

### Commerce
Merchant onboarding and catalogue management, cart validation, server-priced order creation, order status transitions and customer order history.

### Delivery
Rider onboarding, dispatch/assignment, pickup and delivery confirmation, location updates and ETA calculation.

### Payments and support
Mobile-money/card provider adapters, verified webhooks, refunds, notifications, support cases and admin audit workflows.

### Production readiness
Automated unit/integration/e2e tests, secrets management, monitoring, backups, rate limits, load tests, incident procedures and security review.

## Current limitations

The schema and docs provide foundations, not a live delivery service. Real SMS, payments, push notifications, maps, identity, role guards and dispatch integrations require provider credentials, tested implementations and operational configuration. Do not advertise production readiness until those are deployed and verified.
