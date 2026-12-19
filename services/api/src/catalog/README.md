# MealGo catalogue API

The catalogue is a read-only API slice for the Customer app.

## Routes

- `GET /api/v1/categories` — active categories ordered by configured sort order.
- `GET /api/v1/merchants?limit=20` — merchants with at least one open branch and one available meal; limit defaults to 20 and is capped at 50.
- `GET /api/v1/meals` — available meals from currently open branches.

Meal search supports:
- `query`: optional text search across meal name, description, and merchant name.
- `categoryId`: optional category UUID.
- `branchId`: optional merchant branch UUID.
- `page`: positive page number; defaults to 1.
- `limit`: positive page size; defaults to 20 and is capped at 50.

The API uses parameterized SQL for user-provided filters. Results include merchant and branch labels and prices in TZS. The response includes `items`, `page`, `limit`, `total`, and `totalPages`. Total count is queried separately from the page data, so it remains correct when a requested page has no rows.

## Database

Apply migrations 001 through 004 in numerical order. Migration 004 adds indexes for branch availability, category filtering, and newest-first catalogue sorting. The database must be populated with category, merchant, branch, and meal records before these endpoints return useful catalogue data.

## Important

This module is read-only. It does not implement authentication, customer-specific location ranking, distance-based delivery availability, or merchant authorization. These endpoints are a development foundation and should be protected/rate-limited and extended with delivery-zone rules before production use.
