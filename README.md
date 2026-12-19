# MealGo Customer App

Flutter customer app prototype for MealGo.

## Design direction
The customer experience uses the supplied reference direction: warm cream/off-white surfaces, coral-orange highlights, rounded white cards, bold readable headings and food-first layouts.

## Customer screen inventory (30)
1. Welcome
2. Home
3. Search
4. Meal details
5. Restaurant details
6. Cart
7. Checkout
8. Address book
9. Add address
10. Payment methods
11. Place order
12. Order success
13. My orders
14. Order details
15. Live tracking
16. Notifications
17. Favorites
18. Offers
19. MealGo Wallet
20. Transactions
21. Chat support
22. Help center
23. Report issue
24. Reviews
25. Rate order
26. Reorder
27. Scheduled orders
28. Group order
29. Language
30. Account settings

The inventory is available from the Profile tab. Home, Search and Cart have dedicated implementations; the remaining destinations currently use a shared data-driven screen template with screen-specific content and actions. Dedicated workflows will be implemented incrementally.

## Run
1. Install Flutter SDK.
2. Run `flutter pub get`.
3. Run `flutter analyze`.
4. Run `flutter run`.

## Prototype limitations
Demo meals/prices are local sample data. Authentication, APIs, database persistence, real checkout, mobile-money payments, maps/GPS, push notifications, chat service and production order management are not connected. Do not use this prototype to accept real customer payments or orders.
