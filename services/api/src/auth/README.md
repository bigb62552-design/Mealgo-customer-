# MealGo authentication

## Implemented
- Six-digit OTP generation, HMAC-only persistence, constant-time verification, five-minute expiry and one-time consumption.
- Atomic hourly limits: 5 requests per destination and 10 per client IP. Raw destination/IP values are not stored in the rate-limit table.
- Short-lived (15-minute) HS256 access tokens; the JWT guard checks signature, expiry, issuer, audience, UUID subject and role.
- Public customer endpoints: POST /api/v1/auth/otp/request (phoneE164, purpose sign_in or sign_up) and POST /api/v1/auth/otp/verify (challengeId, code; fullName required for sign_up).
- New customer accounts are created only after successful phone verification. Sign-in is limited to active customer accounts.
- OTP codes are never returned in HTTP responses or logged.
- Africa's Talking adapter uses its form-encoded messaging endpoint, apiKey header and application username. Sandbox and production endpoints are selected explicitly. Sender ID is optional.
- The adapter has a 10-second timeout, validates E.164 destinations, checks the provider response and fails closed when credentials or a valid response are absent.
- Required application secrets: ACCESS_TOKEN_SECRET, OTP_HMAC_SECRET and OTP_RATE_LIMIT_HMAC_SECRET, each at least 32 random characters. Never commit production secrets.
- Client IP uses the direct socket address/framework IP. Configure trusted proxy handling deliberately.

## Configure Africa's Talking
- AT_ENVIRONMENT=sandbox for test mode or production for live delivery.
- AT_USERNAME=sandbox for sandbox, or your live application username.
- AT_API_KEY from the Africa's Talking application dashboard.
- AT_SENDER_ID only if you have an approved sender ID/short code; otherwise leave it unset.
- Sandbox does not send real OTPs to ordinary customers. Use sandbox-authorized test numbers. Switch to production only after the account is funded and live application approved.
- Never put the API key in Flutter, the repository or logs.

## Not implemented yet
- Provider credentials, account funding, sender ID approval and live delivery have not been configured or verified.
- No refresh-token rotation, logout/revocation, account recovery, phone-change verification, or complete merchant/rider/admin authentication workflow.
- SMS OTP is not phishing-resistant and must not be the sole approval for high-risk financial actions.