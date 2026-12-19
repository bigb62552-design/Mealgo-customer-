# MealGo — Master Implementation Specification

**Status:** Planning and acceptance baseline  
**Repository:** bigb62552-design/Mealgo-customer-  
**Product:** MealGo food ordering and delivery platform

> A screen listed here is a required product specification, not proof that the screen or its backend workflow has been implemented. Current implementation status must be updated only after verification.

## 1. Product scope

MealGo consists of four connected products:

1. **Customer App** — discover food, order, pay, and follow delivery.
2. **Merchant App** — manage branches, menus, incoming orders, preparation, staff, and settlement.
3. **Rider App** — receive delivery jobs, navigate, collect orders, and confirm handover.
4. **Admin Dashboard** — operate the marketplace, manage users and disputes, monitor delivery, finance, and platform configuration.

Shared platform services: NestJS API, PostgreSQL, Redis/cache and queues, object storage, push/SMS providers, payment integrations, maps/routing, observability, and audit logging.

## 2. Screen inventory — 30 screens per product

These are target screens. Some may be combined into tabs or dialogs on smaller devices, but each capability must remain reachable and testable.

### 2.1 Customer App

| # | Screen | Required behaviour |
|---:|---|---|
| 1 | Welcome | Brand introduction and entry to sign-in/register |
| 2 | Sign in | Phone number and OTP sign-in |
| 3 | Verify OTP | Verify challenge, handle expiry and resend limits |
| 4 | Create profile | Name, preferred language, and profile basics |
| 5 | Home | Search, categories, nearby merchants, featured meals |
| 6 | Search | Search meals and merchants with filters |
| 7 | Search results | Sort and filter available results |
| 8 | Meal details | Images, options, price, availability, add to cart |
| 9 | Merchant details | Branch information, hours, menu and delivery coverage |
| 10 | Merchant menu | Browse categories and meals for one branch |
| 11 | Cart | Edit quantities, remove items, calculate totals |
| 12 | Checkout | Confirm items, address, fees, and final amount |
| 13 | Address book | List and select saved addresses |
| 14 | Add/edit address | Pin/location, directions, label, validation |
| 15 | Payment methods | Add/select supported payment method or cash option |
| 16 | Order confirmation | Submit order safely with idempotency |
| 17 | Order success | Show order reference and next action |
| 18 | My orders | Current and previous orders |
| 19 | Order details | Items, totals, merchant, rider and status timeline |
| 20 | Live tracking | Map, rider status, ETA and refresh/realtime updates |
| 21 | Notifications | Order and account notification inbox |
| 22 | Favorites | Save and remove meals/merchants |
| 23 | Offers | Valid promotions and eligibility |
| 24 | MealGo Wallet | Wallet balance and permitted actions |
| 25 | Transactions | Wallet/payment transaction history |
| 26 | Support chat | Contact support with order context |
| 27 | Help centre | Search FAQs and policies |
| 28 | Report issue | Submit categorized issue with evidence |
| 29 | Reviews and rating | Rate completed order, merchant and delivery |
| 30 | Account/settings | Profile, language, privacy, logout and account deletion request |

### 2.2 Merchant App

| # | Screen | Required behaviour |
|---:|---|---|
| 1 | Welcome | Merchant product introduction |
| 2 | Sign in | Secure merchant staff sign-in |
| 3 | OTP verification | Verify phone challenge |
| 4 | Business onboarding | Business identity and contact details |
| 5 | Document submission | Upload required business documents |
| 6 | Onboarding status | Show review, approval or rejection reason |
| 7 | Dashboard | Orders, sales, preparation and availability summary |
| 8 | Branch selector | Switch only between authorized branches |
| 9 | Branch profile | Address, contacts, service area and details |
| 10 | Opening hours | Configure weekly hours and special closures |
| 11 | Order inbox | New, accepted, preparing and overdue orders |
| 12 | Order details | Items, options, notes, payment and customer delivery info |
| 13 | Accept/reject order | Accept with prep estimate or reject with reason |
| 14 | Preparation board | Move accepted order through preparation states |
| 15 | Ready for pickup | Mark packed and ready for rider |
| 16 | Menu dashboard | Manage menu categories and items |
| 17 | Add/edit meal | Name, description, price, images and options |
| 18 | Meal availability | Pause, resume and set stock/availability |
| 19 | Category management | Create, reorder and archive categories |
| 20 | Add-ons/options | Configure sizes, extras and price changes |
| 21 | Promotions | Create eligible merchant offers subject to approval |
| 22 | Packaging requests | Request MealGo branded packaging and track fulfilment |
| 23 | Packaging inventory | Record stock received and used |
| 24 | Sales analytics | Sales, order counts, popular meals and date filters |
| 25 | Payouts | Settlement history, pending and paid amounts |
| 26 | Statements | Downloadable transaction and commission statements |
| 27 | Staff management | Invite staff and assign branch-scoped roles |
| 28 | Customer feedback | Read ratings and respond where allowed |
| 29 | Support and disputes | Contact support and respond to order disputes |
| 30 | Settings/security | Profile, password/session, language and audit-relevant settings |

### 2.3 Rider App

| # | Screen | Required behaviour |
|---:|---|---|
| 1 | Welcome | Rider product introduction |
| 2 | Sign in | Secure rider sign-in |
| 3 | OTP verification | Verify rider identity challenge |
| 4 | Rider onboarding | Personal and contact information |
| 5 | Document verification | Submit required identity/vehicle documents |
| 6 | Approval status | Show pending, approved or rejected status |
| 7 | Home/availability | Go online/offline and show connection state |
| 8 | Delivery request | Show offer details and accept/decline deadline |
| 9 | Pickup navigation | Navigate to merchant branch |
| 10 | Pickup details | Merchant contact, instructions and order reference |
| 11 | Arrival at merchant | Record arrival and handle waiting |
| 12 | Pickup verification | Verify order using pickup code/QR where enabled |
| 13 | Active delivery | Show customer destination and delivery instructions |
| 14 | Navigation | Launch supported map navigation |
| 15 | Customer contact | Masked call or in-app contact where supported |
| 16 | Delivery PIN | Validate customer handover PIN |
| 17 | Proof of delivery | Capture permitted proof and completion metadata |
| 18 | Delivery issue | Report unreachable customer, wrong address or incident |
| 19 | Return/cancellation | Follow authorized return or cancellation workflow |
| 20 | Current task | View active task and status history |
| 21 | Task history | Completed, cancelled and failed tasks |
| 22 | Earnings dashboard | Daily/weekly earnings summary |
| 23 | Earnings details | Per-delivery earning, incentives and deductions |
| 24 | Payout methods | View/configure supported payout destination |
| 25 | Payout history | Pending and completed settlements |
| 26 | Performance | Acceptance, completion and service metrics |
| 27 | Notifications | New task and account alerts |
| 28 | Support and safety | Support, emergency guidance and incident report |
| 29 | Profile/documents | Update permitted details and document status |
| 30 | Settings/security | Availability preferences, language and logout |

### 2.4 Admin Dashboard

| # | Screen | Required behaviour |
|---:|---|---|
| 1 | Admin sign in | Strong authentication and session controls |
| 2 | Overview | Marketplace, delivery, finance and risk KPIs |
| 3 | Live operations | Monitor active orders and delivery exceptions |
| 4 | Customer management | Search, view, restrict and support customer accounts |
| 5 | Merchant applications | Review onboarding submissions |
| 6 | Merchant management | Approve, suspend and manage merchant accounts |
| 7 | Branch management | Review branch details, coverage and operating status |
| 8 | Rider applications | Review rider onboarding and documents |
| 9 | Rider management | Approve, suspend and manage rider accounts |
| 10 | Order management | Search orders and inspect full lifecycle |
| 11 | Order intervention | Apply authorized cancellation/refund/reassignment actions |
| 12 | Dispatch monitor | View assignment queue and delivery exceptions |
| 13 | Manual dispatch | Assign/reassign rider with reason and audit record |
| 14 | Menu moderation | Review merchant menu content and prohibited listings |
| 15 | Category management | Manage global marketplace categories |
| 16 | Promotions | Create platform-funded campaigns and eligibility rules |
| 17 | Commission rules | Configure versioned merchant commission policies |
| 18 | Payments | Monitor payment attempts, callbacks and reconciliation |
| 19 | Refunds | Review and process authorized refunds |
| 20 | Merchant settlements | Review payout batches and exceptions |
| 21 | Rider settlements | Review rider payout batches and exceptions |
| 22 | Wallet ledger | Inspect wallet entries and reconciliation |
| 23 | Packaging operations | Stock, requests, dispatch and packaging costs |
| 24 | Support tickets | Queue, assign, respond and escalate tickets |
| 25 | Disputes | Review evidence and record decisions |
| 26 | Reviews moderation | Investigate and moderate policy-violating reviews |
| 27 | Notifications/content | Manage templates and approved announcements |
| 28 | Reports/exports | Permission-controlled operational and finance reports |
| 29 | Roles and permissions | Manage least-privilege staff access |
| 30 | Audit/system settings | Audit trail, integrations, service health and configuration |

## 3. Core order lifecycle

The backend must enforce legal state transitions. Client apps must not directly set arbitrary order statuses.

1. Customer creates a cart and requests a server-side quote.
2. API validates branch availability, item availability, quantities, delivery coverage, fees, discounts and final total.
3. Customer submits order with an idempotency key.
4. API creates order and immutable item/price snapshots in a database transaction.
5. Payment is authorized/collected according to the selected payment method.
6. Merchant accepts or rejects; accepted order enters preparation.
7. Merchant marks order ready for pickup.
8. Dispatch service offers delivery to eligible riders.
9. Rider accepts, reaches merchant and verifies pickup.
10. Rider travels to customer and validates delivery PIN or approved proof.
11. Order is marked delivered; payment/ledger and notifications are reconciled.
12. Customer can rate and report an issue; disputes follow a separate audited workflow.

Every transition must record actor, timestamp, previous state, new state and optional reason. Duplicate requests and payment callbacks must be safe to retry.

## 4. API domains required

All routes use versioned prefix /api/v1. Exact DTOs, response envelopes and authorization rules must be documented before implementation.

| Domain | Required capabilities |
|---|---|
| Auth | OTP request/verify, token refresh/revoke, session management |
| Customers | Profile read/update, account lifecycle |
| Addresses | CRUD, default address, geocoding validation |
| Catalog | Categories, merchants, branches, meals, options, availability |
| Search | Search, filters, sorting and pagination |
| Cart/quotes | Cart validation, fees, promotion and quote calculation |
| Orders | Create, read, cancel where permitted, status timeline |
| Payments | Initiate, provider callback/webhook, status and reconciliation |
| Wallet | Balance projection, ledger, top-up/adjustment policy |
| Dispatch | Rider eligibility, offers, accept/decline, reassignment |
| Rider location | Authenticated location updates and tracking reads |
| Merchant operations | Order actions, menu, branch hours, staff |
| Packaging | Requests, inventory movements and fulfilment |
| Notifications | Device registration, preferences, delivery status |
| Reviews | Create, read, moderation |
| Support | Tickets, messages, attachments and dispute workflow |
| Admin | Moderation, operational actions, reports and audit |
| Finance | Commission, settlement batches, refunds and reconciliation |

Existing repository routes include health and initial catalogue endpoints. The table above is the target API scope, not a claim that all endpoints currently exist.

## 5. Database domain inventory

Use PostgreSQL as the system of record.

- **Identity:** users, roles, permissions, user-role assignments, OTP challenges, sessions.
- **Customer:** customer profiles, addresses, saved places, device tokens.
- **Merchant:** merchants, branches, branch hours, merchant staff, documents.
- **Catalog:** categories, meals, meal images, option groups, options, availability.
- **Commerce:** carts (if persisted), quotes, orders, order items, order status events.
- **Delivery:** rider profiles, vehicles/documents, rider availability, location samples, delivery tasks, task offers, proof of delivery.
- **Money:** payment attempts, provider events, refunds, wallet accounts, ledger entries, commission rules, settlements and payout items.
- **Growth:** promotions, coupon rules, redemptions, favorites, reviews.
- **Operations:** support tickets, ticket messages, disputes, packaging requests, packaging inventory movements.
- **Platform:** notification outbox, audit logs, idempotency keys, background job records.

Money values must use integer minor units or an explicitly documented decimal strategy; never use floating point for financial calculations. Store currency explicitly (initial launch currency: TZS). Preserve order item names and prices as snapshots so later menu edits do not rewrite historical orders.

## 6. Security and reliability requirements

- Enforce server-side authorization for every protected operation and scope merchant/rider access to their own records.
- Hash secrets and OTP values; enforce expiry, attempt limits, resend throttling and abuse protection.
- Never store raw card details or payment credentials in MealGo.
- Verify payment webhooks using provider signatures and make callback processing idempotent.
- Validate all request payloads; use parameterized database queries.
- Use HTTPS in every deployed environment; keep secrets out of Git.
- Record privileged admin actions in append-only audit history.
- Minimize rider/customer location retention and restrict access to active delivery needs.
- Add rate limits, structured logs, health checks, backups and restore tests.
- Use database transactions for order creation, ledger changes and settlement operations.
- Do not expose demo seed records as real merchants or real offers.

## 7. Delivery phases

### Phase 0 — Foundation and verification
- Confirm Flutter project builds and tests pass in CI.
- Run migrations in a disposable PostgreSQL environment.
- Run demo seed and verify catalogue endpoints.
- Add API integration tests and document local setup.
- Fix all analyzer/compiler errors before expanding features.

### Phase 1 — Customer ordering MVP
- Complete authentication and customer profile.
- Complete address management and catalogue availability.
- Complete cart quote, order creation and merchant order acceptance.
- Add one launch payment method plus cash handling if business policy permits.
- Implement basic dispatch, pickup and delivery confirmation.
- Add customer order history and essential notifications.

### Phase 2 — Merchant and Rider operations
- Build merchant onboarding, menu and order workflow.
- Build rider onboarding, availability, offers, pickup and delivery workflow.
- Add admin operational controls and audit trail.
- Add support and issue handling.

### Phase 3 — Money, scale and retention
- Reconciliation, settlements, wallet ledger and refunds.
- Promotions, reviews, favorites and analytics.
- Real-time tracking, scheduled/group ordering only after core order flow is stable.
- Load, security, backup/restore and operational readiness tests.

## 8. Definition of done

A feature is not complete merely because a screen exists. It is complete only when all applicable checks pass:

1. UI works on supported Android screen sizes and has loading, empty, error and success states.
2. Inputs have validation and accessible labels.
3. API enforces authentication, authorization, validation and business rules.
4. Database changes have ordered migrations and rollback/recovery notes where practical.
5. Critical paths have automated unit and integration tests.
6. Retry, duplicate submission, network loss and expired-session behaviour are handled.
7. Sensitive actions create audit records.
8. User-facing copy and error messages are clear.
9. Documentation and environment variables are updated.
10. CI is green and the feature is manually smoke-tested on a real device before release.

## 9. Current implementation boundary

At the time this specification is added:

- Customer Flutter prototype, initial catalogue API integration, database foundation, documentation and demo seed exist in the repository.
- Several Customer destinations are preview/placeholder screens; they are not complete workflows.
- Backend authentication, real payment processing, production order creation/authorization and dispatch are not yet complete. Migration 006 now enforces order status transition rules and appends status history; its rollback-only SQL integration test is committed but has not yet been run against PostgreSQL.
- Merchant App now has an initial Flutter foundation: dashboard, demo order inbox with local preview transitions, sample menu and settings entry points. It is not a complete product and is not connected to live merchant services.
- Rider App now has an initial Flutter foundation under `apps/rider_app`: dashboard, demo delivery queue with local accept state, earnings and account entry points. It is not connected to dispatch, GPS, rider verification or payout services.
- Admin App now has an initial Flutter foundation under `apps/admin_app`: overview, order operations, approvals, finance and settings sections. These are UI placeholders only; there is no production admin authentication, role-based access control or live data.
- Demo catalog SQL has been committed but must be run against a database to verify it.
- CI must be checked for a completed successful run; a queued run is not a passing test.

Update this section whenever a feature is verified. Do not mark work complete based only on files being committed.
