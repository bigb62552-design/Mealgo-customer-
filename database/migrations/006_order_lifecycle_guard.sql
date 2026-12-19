-- Migration 006: enforce order lifecycle transitions and record history.
-- Apply after migrations 001-005.
-- API must set LOCAL mealgo.actor_id to the authenticated account UUID
-- inside the same transaction before changing an order status.

CREATE OR REPLACE FUNCTION mealgo_guard_order_status()
RETURNS trigger AS $$
DECLARE
  actor_setting text;
  actor_id_value uuid;
  transition_allowed boolean := false;
BEGIN
  IF NEW.status IS NOT DISTINCT FROM OLD.status THEN
    RETURN NEW;
  END IF;

  transition_allowed := CASE OLD.status
    WHEN 'pending_confirmation' THEN NEW.status IN ('confirmed', 'accepted', 'rejected', 'cancelled')
    WHEN 'confirmed' THEN NEW.status IN ('accepted', 'rejected', 'cancelled')
    WHEN 'accepted' THEN NEW.status IN ('preparing', 'cancelled')
    WHEN 'preparing' THEN NEW.status IN ('ready_for_pickup', 'cancelled')
    WHEN 'ready_for_pickup' THEN NEW.status IN ('rider_assigned', 'cancelled')
    WHEN 'rider_assigned' THEN NEW.status IN ('picked_up', 'cancelled')
    WHEN 'picked_up' THEN NEW.status IN ('delivered')
    ELSE false
  END;

  IF NOT transition_allowed THEN
    RAISE EXCEPTION 'Invalid order status transition: % -> %', OLD.status, NEW.status
      USING ERRCODE = 'check_violation';
  END IF;

  actor_setting := NULLIF(current_setting('mealgo.actor_id', true), '');
  IF actor_setting IS NOT NULL THEN
    BEGIN
      actor_id_value := actor_setting::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RAISE EXCEPTION 'mealgo.actor_id must be a valid UUID'
        USING ERRCODE = 'invalid_parameter_value';
    END;
  END IF;

  INSERT INTO order_status_history(order_id, changed_by, old_status, new_status)
  VALUES (OLD.id, actor_id_value, OLD.status, NEW.status);

  NEW.updated_at := now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_orders_guard_status
BEFORE UPDATE OF status ON orders
FOR EACH ROW EXECUTE FUNCTION mealgo_guard_order_status();

-- Record the initial state for orders created after this migration.
CREATE OR REPLACE FUNCTION mealgo_record_initial_order_status()
RETURNS trigger AS $$
DECLARE
  actor_setting text;
  actor_id_value uuid;
BEGIN
  actor_setting := NULLIF(current_setting('mealgo.actor_id', true), '');
  IF actor_setting IS NOT NULL THEN
    actor_id_value := actor_setting::uuid;
  END IF;

  INSERT INTO order_status_history(order_id, changed_by, old_status, new_status)
  VALUES (NEW.id, actor_id_value, NULL, NEW.status);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_orders_initial_status_history
AFTER INSERT ON orders
FOR EACH ROW EXECUTE FUNCTION mealgo_record_initial_order_status();

-- Terminal states cannot be reopened. Delivery completion is terminal too.
-- Rejected/cancelled/delivered have no outgoing transitions in the guard above.
