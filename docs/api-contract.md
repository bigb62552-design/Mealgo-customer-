# MealGo API Contract (Initial Draft)

Base path: /api/v1
Transport: HTTPS + JSON. All timestamps are ISO-8601 UTC. Money values are integer TZS shillings; clients must not calculate authoritative totals.

## Authentication
- POST /auth/register
- POST /auth/login
- POST /auth/refresh
- POST /auth/logout
- GET /me

Authenticated requests use Authorization: Bearer <access-token>. Refresh tokens must be rotated and revoked on logout. Role permissions are checked server-side.

## Customer and discovery
- GET /categories
- GET /meals?query=&categoryId=&branchId=&page=
- GET /meals/{mealId}
- GET /restaurants?query=&latitude=&longitude=
- GET /restaurants/{branchId}
- GET /me/addresses
- POST /me/addresses
- PATCH /me/addresses/{addressId}
- DELETE /me/addresses/{addressId}
- GET /me/favorites
- PUT /me/favorites/{mealId}
- DELETE /me/favorites/{mealId}

## Orders
- POST /orders — requires an Idempotency-Key header; server reloads prices and availability, validates address and computes fees.
- GET /me/orders
- GET /orders/{orderId}
- POST /orders/{orderId}/cancel — only allowed for configured statuses and policy.
- POST /orders/{orderId}/reorder — creates a new cart/order draft; it does not reuse old prices.
- GET /orders/{orderId}/tracking

## Order lifecycle enforcement
Migration 006 enforces these server-side transitions:

- `pending_confirmation` → `confirmed`, `accepted`, `rejected`, or `cancelled`.
- `confirmed` → `accepted`, `rejected`, or `cancelled`.
- `accepted` → `preparing` or `cancelled`.
- `preparing` → `ready_for_pickup` or `cancelled`.
- `ready_for_pickup` → `rider_assigned` or `cancelled`.
- `rider_assigned` → `picked_up` or `cancelled`.
- `picked_up` → `delivered`.
- `delivered`, `rejected`, and `cancelled` are terminal states.

Every status update automatically inserts a row into `order_status_history`. The API must set the transaction-local PostgreSQL setting `mealgo.actor_id` to the authenticated account UUID before the update so the actor is recorded. The database trigger is a guardrail, not a substitute for API role/ownership authorization.

## Merchant operations
- GET /merchant/me/branches — list branches owned by the authenticated merchant.
- GET /merchant/me/meals — list meals belonging to the authenticated merchant.
- POST /merchant/me/meals — create a meal under an owned branch; server verifies branch ownership and validates price/name.
- PATCH /merchant/me/meals/{mealId} — update meal details, price or category within an owned branch.
- PATCH /merchant/me/meals/{mealId}/availability — toggle availability for an owned meal.
- GET /merchant/orders?status=
- POST /merchant/orders/{orderId}/accept
- POST /merchant/orders/{orderId}/reject
- POST /merchant/orders/{orderId}/status
- GET /merchant/meals
- POST /merchant/meals
- PATCH /merchant/meals/{mealId}
- PATCH /merchant/meals/{mealId}/availability

## Rider operations
- GET /rider/offers
- POST /rider/orders/{orderId}/accept
- POST /rider/orders/{orderId}/pickup
- POST /rider/orders/{orderId}/deliver — delivery PIN verification is server-side.
- POST /rider/location — authenticated, rate-limited location update for an active delivery.

## Admin verification
- GET /admin/me/verifications/pending — returns pending merchant and rider applications for the authenticated admin.
- PATCH /admin/me/merchants/{merchantId}/verification — approve, reject or return to pending.
- PATCH /admin/me/riders/{riderId}/verification — approve, reject or return to pending.

## Payment
- POST /orders/{orderId}/payments — creates a payment attempt and returns provider instructions/reference.
- GET /payments/{paymentId}
- POST /payments/webhooks/{provider} — provider-only callback; verify signature/authenticity, deduplicate event ID and reconcile amount/reference before changing status.

## Support and communication
- GET /me/notifications
- PATCH /me/notifications/{notificationId}/read
- GET /me/conversations
- POST /me/conversations
- POST /conversations/{conversationId}/messages
- POST /orders/{orderId}/reviews
- POST /me/issues

## Standard response shape
Success:
    { "data": { ... }, "meta": { "requestId": "..." } }

Error:
    { "error": { "code": "VALIDATION_ERROR", "message": "Check the submitted fields", "fields": {} }, "meta": { "requestId": "..." } }

## Required server rules
1. Never trust client-supplied meal prices, discounts, fees, order totals, user roles or order statuses.
2. Recalculate order totals from current database prices inside a transaction.
3. Require idempotency for order creation and payment initiation.
4. Verify payment callbacks cryptographically or through the provider's official verification API.
5. Enforce ownership and role scope on every resource.
6. Keep delivery address and item name/price snapshots on the order for historical accuracy.
7. Rate-limit login, OTP, payment and location endpoints.
8. Do not expose internal stack traces or provider secrets to clients.

This document is a proposed contract, not a live API. Provider-specific payment endpoints and exact request fields must be added after selecting the licensed payment provider and reviewing its current documentation.


### Merchant packaging
- `GET /merchant/me/packaging-requests` — list packaging requests belonging to the authenticated merchant.
- `POST /merchant/me/packaging-requests` — submit a packaging request with `paperBagsQty`, `mealBoxesQty`, `drinkCupsQty`, and optional `branchId` / `merchantNote`. Quantities must be whole numbers from 0 to 10,000 and at least one must be greater than zero. A supplied branch must belong to the authenticated merchant.


### Rider delivery history
- `GET /rider/me/history` — returns the authenticated rider's completed deliveries (no payment/earnings claims).

### Admin packaging operations
- `GET /admin/me/packaging-requests?status=submitted` — list requests, optionally filtered by status.
- `PATCH /admin/me/packaging-requests/{requestId}` — update status to `reviewing`, `approved`, `fulfilled`, or `rejected`.


### Delivery PIN
- Customer order creation returns a one-time 6-digit `deliveryPin`; only a salted scrypt hash is stored in `orders.delivery_pin_hash`. The customer app displays the PIN in the order-received confirmation.
- Rider completion requires `PATCH /rider/me/orders/{orderId}/deliver` with a `deliveryPin` value. The order is marked delivered only after the authenticated assigned rider's PIN matches.


### Admin finance visibility
- `GET /admin/me/finance/summary` — delivered order counts, gross delivered order value, delivered delivery-fee totals and today's delivered volume. These are operational GMV figures, not platform revenue, settlements or payouts.


### Merchant profile and branch availability
- `GET /merchant/me/profile` — authenticated merchant profile and owned branch details.
- `PATCH /merchant/me/profile` — update business display name and description (optional HTTPS logo URL is supported by the API).
- `PATCH /merchant/me/branches/{branchId}/open` with `{"isOpen":true|false}` — toggle ordering availability only for a branch owned by the authenticated merchant.


### Rider profile
- `GET /rider/me/profile` — authenticated rider name, phone, transport, vehicle registration, verification status and availability.


### Admin audit history
- `GET /admin/me/audit-logs?limit=50` — returns recent administrative actions, actor, entity, metadata and timestamp (limit is bounded to 100).
- Merchant/rider verification decisions and packaging request status changes are written to `admin_audit_logs` in the same database transaction as the operation.


### Merchant branch opening hours
- `GET /merchant/me/branches/{branchId}/hours` — read the seven-day schedule for an owned branch.
- `PUT /merchant/me/branches/{branchId}/hours` with seven unique weekday entries — replace the schedule transactionally. Closed days and HH:mm opening/closing times are supported.
