# MealGo catalogue API

The catalogue is a read-only API slice for the Customer app.

## Routes

- `GET /api/v1/categories` — active categories ordered by configured sort order.
- `GET /api/v1/meals` — available meals from currently open branches.

Meal search supports:
- `query`: optional text search across meal name, description, and merchant name.
- `categoryId`: optional category UUID.
- `branchId`: optional merchant branch UUID.
- `page`: positive page number; defaults to 1.
- `limit`: positive page size; defaults to 20 and is capped at 50.

The API uses parameterized SQL for user-provided filters. Results include merchant and branch labels and prices in TZS.

## Important

This module does not implement authentication, customer-specific location ranking, distance-based delivery availability, or merchant authorization. Those are separate slices and must be added before production use. The database must be migrated and populated with category, merchant, branch, and meal records before these endpoints return useful catalogue data.
