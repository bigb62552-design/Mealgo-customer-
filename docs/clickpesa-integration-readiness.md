# ClickPesa integration readiness

## Decision
MealGo's first mobile-money gateway target is ClickPesa. Its published Tanzania payment-method page lists Airtel Money, HaloPesa, M-Pesa and Mixx by Yas (formerly Tigo Pesa), and says it supports collections and payouts.

## Important onboarding constraint
ClickPesa's current documentation states that it does **not** provide a sandbox. It instructs merchants to review live Invoices, Payment Pages and BillPay before KYC, and to call the API only after KYC approval. Therefore no live payment request should be sent from development or CI.

## API integration requirements
- Create a ClickPesa merchant account and complete business KYC.
- Create an API application and obtain Client ID and API Key.
- Register MealGo's public HTTPS webhook URL and whitelist the production API server IP.
- Store credentials only in the deployment secret manager / environment; never commit them.
- Generate and cache the authorization JWT. ClickPesa documents a one-hour token lifetime and a token-generation rate limit of one successful token per Client ID per IP every three minutes.
- Implement USSD-PUSH preview before initiation, persist a unique internal payment attempt and provider order reference, and query provider status server-side.
- Verify webhook authenticity using the current ClickPesa checksum/webhook contract; deduplicate provider event IDs; reconcile order reference, amount and currency before marking a payment paid.
- Keep payment state transitions idempotent. A browser/app redirect is not proof of payment.
- Treat merchant settlements, rider payouts and refunds as separate audited financial workflows; do not infer them from a successful customer collection.

## MealGo repository observations
- PostgreSQL already defines `payments` and `payment_webhook_events` in migration 001.
- The current NestJS API has no PaymentsModule and the order checkout currently creates orders without initiating a digital payment.
- The repository's `docs/api-contract.md` contains proposed payment endpoints, but these are not implemented API routes.

## Required production secrets (names only)
```env
CLICKPESA_CLIENT_ID=
CLICKPESA_API_KEY=
CLICKPESA_WEBHOOK_SECRET=
CLICKPESA_API_BASE_URL=https://api.clickpesa.com/third-parties
CLICKPESA_ENABLED=false
```

Keep `CLICKPESA_ENABLED=false` until KYC, credentials, webhook verification, and end-to-end live verification are complete.
