# MealGo Platform Architecture

## 1. Purpose
MealGo is a multi-sided food ordering and delivery platform. The Customer, Merchant, Rider and Admin applications share one backend, one identity system, one operational database and a set of domain services. Each app receives role-scoped capabilities from the same API.

## 2. High-level architecture

    Customer App       Merchant App       Rider App       Admin Web
          |                 |                |                |
          +-----------------+----------------+----------------+
                                    |
                              HTTPS REST API
                                    |
                         API Gateway / Backend API
                                    |
       +----------------------------+-----------------------------+
       |            |              |             |                |
    Identity     Catalog         Orders       Dispatch          Support
       |            |              |             |                |
       +------------+--------------+-------------+----------------+
                                    |
                      PostgreSQL + Object Storage
                                    |
                    Background Jobs / Event Queue
                                    |
          Payment Provider | Maps | Push Notifications | SMS

The diagram is a target architecture. The current repository is a Flutter customer prototype and does not yet contain these live services.

## 3. Recommended technology choices
- Customer, Merchant and Rider mobile apps: Flutter/Dart.
- Admin dashboard: Flutter Web or a web frontend; choose one before implementation.
- Backend: TypeScript with NestJS, REST API and OpenAPI documentation.
- Primary database: PostgreSQL with migrations and foreign keys.
- Cache and short-lived coordination: Redis, introduced when traffic requires it.
- Background processing: queue-backed workers for notifications, payment reconciliation and dispatch.
- Images and receipts: S3-compatible object storage; keep files out of PostgreSQL.
- Deployment: Docker images, managed database, HTTPS, backups and separate staging/production environments.

## 4. Domain modules
1. Identity and access: customers, merchants, riders, admins, sessions and role permissions.
2. Merchant onboarding: merchant profile, branches, opening hours, verification and suspension.
3. Catalog: categories, meals, modifiers, availability, prices and images.
4. Cart and pricing: item quantities, option selections, delivery fee, discounts, tax and total calculation.
5. Orders: order lifecycle, order items, delivery address snapshot and cancellation rules.
6. Payments: payment attempts, provider references, verified webhooks, refunds and reconciliation.
7. Dispatch: rider availability, assignment, pickup, delivery PIN and proof of delivery.
8. Notifications: in-app notifications, push and SMS delivery attempts.
9. Support: conversations, issue reports, reviews and moderation.
10. Admin and audit: controlled operational actions and immutable audit records.

## 5. Order lifecycle
Draft cart -> Pending payment / Awaiting confirmation -> Confirmed -> Accepted by merchant -> Preparing -> Ready for pickup -> Rider assigned -> Picked up -> Delivered.

Exceptional states include rejected, cancelled, payment failed and refund pending/refunded. Backend state transitions must be validated; mobile apps must never set arbitrary order status values.

## 6. Security boundaries
- Every API request is authenticated where required.
- Role-based access control is enforced by the backend, not only by hiding buttons in apps.
- Customers can access only their own profile, addresses, orders and payment records.
- Merchants can access only their own merchant and branch data.
- Riders can access only assigned deliveries and the minimum customer information needed to complete them.
- Admin actions require explicit permissions and are audited.
- Store password hashes, never plaintext passwords. Use short-lived access tokens and securely rotated refresh tokens.
- Validate all input, rate-limit sensitive endpoints and avoid logging passwords, tokens, PINs or payment secrets.

## 7. Payment safety
The backend creates a payment attempt and asks the provider to collect payment. A client success screen is not proof of payment. Verify provider webhooks using provider signature/verification mechanisms, deduplicate webhook events, reconcile provider references and only then mark payment as paid. Never store mobile-money PINs or card security codes. Use integer minor currency units (TZS whole shillings for the initial Tanzania release) and document rounding rules.

## 8. Reliability and operations
- Use database migrations and automated backups with restore tests.
- Make order creation and payment initiation idempotent.
- Use transactional outbox or durable jobs for events that trigger notifications.
- Record correlation IDs and structured logs without secrets.
- Monitor API errors, payment mismatches, queue lag and dispatch delays.
- Keep staging data separate from production customer data.

## 9. Suggested repository organization

    apps/
      customer_flutter/
      merchant_flutter/
      rider_flutter/
      admin_web/
    services/
      api/
      worker/
    packages/
      api_client/
      design_system/
      shared_models/
    database/
      migrations/
      seeds/
    docs/

The existing Mealgo-customer- repository can remain the customer app repository while shared backend and other apps are added as separate repositories or moved into a monorepo after a deliberate migration plan.
