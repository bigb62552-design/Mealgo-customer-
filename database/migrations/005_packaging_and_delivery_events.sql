-- Migration 005: merchant packaging requests and delivery event history
-- Apply after migrations 001-004. API authorization is mandatory for all writes.

CREATE TABLE merchant_packaging_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid NOT NULL REFERENCES merchants(id) ON DELETE CASCADE,
  branch_id uuid REFERENCES merchant_branches(id) ON DELETE SET NULL,
  requested_by uuid NOT NULL REFERENCES accounts(id),
  status varchar(24) NOT NULL DEFAULT 'submitted'
    CHECK (status IN ('submitted', 'reviewing', 'approved', 'fulfilled', 'rejected', 'cancelled')),
  paper_bags_qty integer NOT NULL DEFAULT 0 CHECK (paper_bags_qty >= 0),
  meal_boxes_qty integer NOT NULL DEFAULT 0 CHECK (meal_boxes_qty >= 0),
  drink_cups_qty integer NOT NULL DEFAULT 0 CHECK (drink_cups_qty >= 0),
  merchant_note text,
  reviewed_by uuid REFERENCES accounts(id),
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (paper_bags_qty + meal_boxes_qty + drink_cups_qty > 0)
);

CREATE INDEX idx_packaging_requests_merchant_created
  ON merchant_packaging_requests(merchant_id, created_at DESC);
CREATE INDEX idx_packaging_requests_status_created
  ON merchant_packaging_requests(status, created_at DESC);

CREATE TABLE rider_delivery_events (
  id bigserial PRIMARY KEY,
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  rider_id uuid NOT NULL REFERENCES accounts(id),
  event_type varchar(32) NOT NULL
    CHECK (event_type IN ('accepted', 'arrived_pickup', 'picked_up', 'arrived_dropoff', 'delivered', 'delivery_failed')),
  note text,
  proof_image_url text,
  recorded_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_rider_delivery_events_order
  ON rider_delivery_events(order_id, recorded_at);
CREATE INDEX idx_rider_delivery_events_rider
  ON rider_delivery_events(rider_id, recorded_at DESC);

CREATE TRIGGER trg_packaging_requests_updated_at
BEFORE UPDATE ON merchant_packaging_requests
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- The API must verify the authenticated merchant owns merchant_id/branch_id.
-- Riders may append events only for orders assigned to their authenticated
-- rider account. Never trust rider_id or merchant_id from request bodies.
