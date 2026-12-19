# MealGo authentication foundation

## Implemented
- `OtpService` generates six-digit codes and stores no plaintext OTP; it uses a dedicated HMAC secret and constant-time comparison helper.
- `OtpChallengeService` persists HMAC-only challenges, expires them after five minutes, increments failed attempts atomically, and consumes a successful challenge once.
- OTP challenge storage is defined by database migration 002. HTTP endpoints and SMS/email delivery are not yet implemented.
- `AccessTokenService` issues short-lived (15-minute) HS256 access tokens after a trusted authentication flow has verified the account.
- `JwtAuthGuard` verifies signature, expiry, issuer, audience, UUID subject and one of the four MealGo roles.
- `Roles` decorator and `RolesGuard` enforce role allow-lists on controllers/routes.
- Authenticated identity is attached to the request as `request.user = { id, role }`. Never accept account IDs or roles from request bodies as authority.

## Protect a route
Apply `@UseGuards(JwtAuthGuard, RolesGuard)` and `@Roles('merchant')` (or the appropriate role) to a controller or handler. Use the authenticated request identity to scope all database reads and writes. Do not apply role-only checks without JWT authentication.

## Token contract
Tokens use HS256, `ACCESS_TOKEN_SECRET` (minimum 32 characters), issuer `mealgo-api`, audience `mealgo-client`, and claims `sub` (account UUID), `role`, and `exp`. Access tokens expire after 15 minutes.

## Not implemented / do not misrepresent
There is no OTP request/verification endpoint, SMS provider, refresh-token store/rotation, logout/revocation, account-status check, or complete role-scoped business API yet. Token issuance is a service intended to be called only after successful verification and account-status checks; it is not exposed as an HTTP endpoint. Never create a fixed OTP or expose OTP values in responses/logs.

Configure a cryptographically random secret in deployment secrets. Do not commit real secrets.
