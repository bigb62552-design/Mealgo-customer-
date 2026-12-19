-- Parse and plan the exact public merchant-discovery query used by CatalogService.
-- This catches PostgreSQL clause-order and schema drift even with an empty database.
BEGIN;
PREPARE mealgo_catalog_merchants(integer) AS
  SELECT
    br.id,
    br.display_name,
    br.logo_url,
    COUNT(DISTINCT b.id)::text AS branch_count,
    COUNT(m.id)::text AS meal_count
  FROM merchants br
  JOIN merchant_branches b ON b.merchant_id = br.id AND b.is_open = true
  LEFT JOIN meals m ON m.branch_id = b.id AND m.is_available = true
  WHERE br.verification_status = 'approved'
  GROUP BY br.id, br.display_name, br.logo_url
  HAVING COUNT(m.id) > 0
  ORDER BY br.display_name ASC
  LIMIT $1;
EXPLAIN EXECUTE mealgo_catalog_merchants(20);
DEALLOCATE mealgo_catalog_merchants;
ROLLBACK;
