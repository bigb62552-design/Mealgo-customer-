# MealGo Owner / Super Admin Authentication Design

## Decision
The Owner/Super Admin signs in with two independent factors:
1. Email + password.
2. A one-time code sent to the owner's verified phone.

This is an owner-only sign-in flow. Public customer, merchant and rider sign-up must never create an Owner or Admin account.

## Current repository baseline
- Admin Flutter app currently requests and verifies SMS OTP only.
- Shared API OTP verification currently accepts customer, merchant, rider and admin roles.
- The accounts table already has email and password_hash columns.
- The current role enum has admin but no distinct super_admin role.
- Admin app stores its short-lived access token in Flutter Secure Storage.
- Production SMS gateway configuration is not yet proven active.

## Target owner flow
1. Owner submits email and password to a dedicated owner-auth endpoint.
2. API verifies the password and checks that the account is active and explicitly designated as the owner.
3. API sends a short-lived, single-use OTP to the owner's verified phone.
4. Owner submits the OTP.
5. API issues a short-lived access token with an explicit owner claim and records a successful sign-in event.
6. Owner dashboard endpoints require an authenticated token and owner permission.

## Security requirements
- Provision the first owner account only through a controlled one-time setup/seed process; never through public sign-up.
- Hash passwords using a modern password-hashing algorithm with per-password salt; never store or log plaintext passwords.
- Rate-limit password attempts and OTP requests; use generic authentication errors to reduce account enumeration.
- OTPs must expire, be single-use, and be rate-limited.
- Keep SMS, email, database, JWT and payment credentials in server-side secret storage, never in Flutter source code.
- Add owner-only audit events for sign-ins, failed attempts, role changes, staff changes, payout/refund approvals and emergency lock actions.
- Add session revocation and a recovery procedure that does not bypass owner verification.
- Require fresh authentication for high-risk actions such as changing payout destinations, issuing refunds, changing staff permissions or disabling security.
- Do not expose private owner/financial controls to ordinary admins.

## Implementation sequence
1. Add explicit owner identity/permission model and migration without breaking existing admin accounts.
2. Add dedicated owner password challenge + OTP endpoints and tests.
3. Update Admin app login UI to email/password followed by OTP; keep ordinary admin access separate.
4. Add owner-only authorization guard and protected Owner Dashboard routes.
5. Add audit trail, rate limits, session revocation and recovery.
6. Run API tests, Flutter analysis/tests, then staging end-to-end tests with real SMS delivery.

## Payment provider decision
Payment integration is intentionally provider-neutral until the business selects a Tanzania-supported provider and obtains its merchant credentials. The integration must include signed webhook verification, idempotency, reconciliation, refunds, settlements and payout controls. Provider secrets must never be placed in client apps.

## Release gate
This design document is not an implementation claim. Owner login is not complete until the API, migration, Flutter flow, tests and staging verification are merged and confirmed.