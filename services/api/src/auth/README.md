# MealGo authentication foundation

## Implemented
- Six-digit OTP generation, HMAC-only persistence, constant-time verification, five-minute expiry and one-time consumption.
- Atomic hourly limits: 5 requests per destination and 10 per client IP. Raw destination/IP values are not stored in the rate-limit table.
- Short-lived (15-minute) HS256 access tokens; the JWT guard checks signature, expiry, issuer, audience, UUID subject and role.
- Public customer endpoints:
  - POST /api/v1/auth/otp/request with JSON fields phoneE164 and purpose (sign_in or sign_up).
  - POST /api/v1/auth/otp/verify with challengeId and code; fullName is required for sign_up.
- New customer accounts are created only after successful phone verification. Sign-in is limited to active customer accounts.
- OTP codes are delivered only through the configured HTTPS SMS gateway and never returned in HTTP responses or logged.
- SMS gateway contract: SMS_GATEWAY_URL must be an HTTPS endpoint accepting JSON fields to, message and senderId. Configure SMS_GATEWAY_TOKEN and SMS_SENDER_ID. The adapter has a 10-second timeout and fails closed when configuration is absent. This is an adapter contract, not a claim that a Tanzanian SMS provider has been connected.
- Required secrets: ACCESS_TOKEN_SECRET, OTP_HMAC_SECRET and OTP_RATE_LIMIT_HMAC_SECRET, each at least 32 random characters. Never commit production secrets.
- Client IP uses the direct socket address/framework IP. Configure trusted proxy handling deliberately; do not blindly trust arbitrary X-Forwarded-For headers.

## Not implemented yet
- No SMS vendor account/provider has been selected or configured, so real SMS delivery still requires deployment configuration and a compatible gateway endpoint.
- No refresh-token rotation, logout/revocation, account recovery, phone-change verification, or complete merchant/rider/admin authentication workflow.
- SMS OTP is not phishing-resistant and must not be the sole approval for high-risk financial actions.
