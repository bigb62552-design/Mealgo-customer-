-- Manual integration test for migration 006.
-- Run against a disposable database after migrations 001-006:
-- psql -v ON_ERROR_STOP=1 -f database/tests/006_order_lifecycle_guard_test.sql
-- The transaction is rolled back; no fixture data remains.

BEGIN;

DO $$
DECLARE
  customer_id uuid;
  merchant_id_value uuid;
  branch_id_value uuid;
  order_id_value uuid;
  history_count integer;
BEGIN
  INSERT INTO accounts(role, status, full_name, email)
  VALUES ('customer', 'active', 'Lifecycle Test Customer',
          'lifecycle-customer-' || gen_random_uuid() || '@mealgo.invalid')
  RETURNING id INTO customer_id;

  INSERT INTO accounts(role, status, full_name, email)
  VALUES ('merchant', 'active', 'Lifecycle Test Merchant',
          'lifecycle-merchant-' || gen_random_uuid() || '@mealgo.invalid')
  RETURNING id INTO merchant_id_value;

  INSERT INTO merchants(owner_account_id, display_name)
  VALUES (merchant_id_value, 'Lifecycle Test Merchant')
  RETURNING id INTO merchant_id_value;

  INSERT INTO merchant_branches(merchant_id, name, address_text, is_open)
  VALUES (merchant_id_value, 'Test Branch', 'Test address', true)
  RETURNING id INTO branch_id_value;

  PERFORM set_config('mealgo.actor_id', customer_id::text, true);

  INSERT INTO orders(
    order_number, customer_id, branch_id, delivery_address_snapshot,
    subtotal_tzs, delivery_fee_tzs, discount_tzs, tax_tzs, total_tzs
  )
  VALUES (
    'TEST-' || left(replace(gen_random_uuid()::text, '-', ''), 27),
    customer_id, branch_id_value, '{"address":"Test address"}'::jsonb,
    10000, 1000, 0, 0, 11000
  )
  RETURNING id INTO order_id_value;

  UPDATE orders SET status = 'confirmed' WHERE id = order_id_value;
  UPDATE orders SET status = 'accepted' WHERE id = order_id_value;

  BEGIN
    UPDATE orders SET status = 'delivered' WHERE id = order_id_value;
    RAISE EXCEPTION 'Expected invalid transition accepted -> delivered to be rejected';
  EXCEPTION WHEN check_violation THEN
    NULL;
  END;

  SELECT COUNT(*) INTO history_count
  FROM order_status_history
  WHERE order_id = order_id_value;

  IF history_count <> 3 THEN
    RAISE EXCEPTION 'Expected 3 status history rows (initial + 2 valid transitions), got %',
      history_count;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM order_status_history
    WHERE order_id = order_id_value
      AND changed_by = customer_id
      AND old_status = 'pending_confirmation'
      AND new_status = 'confirmed'
  ) THEN
    RAISE EXCEPTION 'Expected actor and initial transition to be recorded';
  END IF;
END;
$$;

ROLLBACK;
