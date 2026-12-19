# MealGo authentication foundation

## Implemented
- OTP challenge storage is defined by database migration 002; OTP delivery and verification endpoints are not yet implemented.
- `JwtAuthGuard` verifies HS256 access tokens with issuer `mealgo-api`, audience `mealgo-client`, expiration, UUID subject and one of the four MealGo roles.
- `Roles` decorator and `RolesGuard` enforce role allow-lists on controllers/routes.
- Authenticated identity is attached to the request as `request.user = { id, role }`. Never accept account IDs or roles from request bodies as authority.

## Protect a route
Apply `@UseGuards(JwtAuthGuard, RolesGuard)` and `@Roles('merchant')` (or the appropriate role) to a controller or handler. Use the authenticated request identity to scope all database reads and writes. Do not apply role-only checks without JWT authentication.

## Token contract
The guard accepts only HS256 tokens signed with `ACCESS_TOKEN_SECRET`, at least 32 characters, and claims:
- `sub`: account UUID
- `role`: customer, merchant, rider, or admin
- `iss`: mealgo-api
- `aud`: mealgo-client
- `exp`: required expiry claim

The guard validates token signature and claims, but does not yet load account status from PostgreSQL or revoke compromised tokens. Implement short access-token lifetimes and refresh-token rotation before production.

## Not implemented / do not misrepresent
There is no token-issuing endpoint, OTP verification endpoint, SMS provider, refresh-token store/rotation, logout/revocation, account-status check, or complete role-scoped business API yet. Never create a fixed OTP or expose OTP values in responses/logs. Do not expose protected write endpoints until the full sign-in and account-status checks are implemented.

Configure a cryptographically random secret in deployment secrets. Do not commit real secrets.
