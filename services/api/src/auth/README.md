# MealGo authentication and customer identity — implementation notes

Migration `002_auth_and_customer_safeguards.sql` adds the database foundation for one-time verification challenges and a one-default-address constraint.

## Intended sign-in flow

1. Customer submits a phone number in E.164 format.
2. API applies rate limits by destination and source IP.
3. API creates a short-lived challenge and sends a one-time code using a configured SMS provider.
4. Only a keyed hash of the code is stored in PostgreSQL. The plaintext code is never returned by the API or written to logs.
5. Customer submits the code. The API checks expiry, attempt limits and whether the challenge was already consumed.
6. The challenge is consumed atomically, then the API issues a signed access token and a rotating refresh token.
7. Every customer endpoint obtains the account ID and role from verified token claims, never from a client-supplied account ID.

## Not implemented yet

This document and migration do not themselves provide sign-in endpoints, SMS delivery, token issuance, refresh-token rotation, password recovery or authorization guards. These require a selected SMS provider, secrets management, cryptographic implementation, rate limiting and automated security tests. Do not enable a fake OTP or a fixed development code in a public deployment.

## Customer address authorization

Address list/create/update/delete routes must be scoped to the account ID from a verified customer token. A client must not be allowed to read or change another customer's address by passing a different customer ID.
