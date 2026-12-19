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

## Merchant operations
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
