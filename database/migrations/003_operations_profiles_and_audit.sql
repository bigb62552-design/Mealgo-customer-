-- Migration 003: merchant, rider and platform operations foundations
-- Apply after 001 and 002. These tables hold role-specific information;
-- authorization and location retention policies remain API responsibilities.

CREATE TABLE merchant_profiles (
  account_id uuid PRIMARY KEY REFERENCES accounts(id) ON DELETE CASCADE,
  business_legal_name varchar(180),
  support_phone varchar(24),
  onboarding_notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE rider_profiles (
  account_id uuid PRIMARY KEY REFERENCES accounts(id) ON DELETE CASCADE,
  transport_type varchar(32) NOT NULL DEFAULT 'motorcycle',
  vehicle_registration varchar(40),
  is_available boolean NOT NULL DEFAULT false,
  verification_status varchar(24) NOT NULL DEFAULT 'pending',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE merchant_branch_hours (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id uuid NOT NULL REFERENCES merchant_branches(id) ON DELETE CASCADE,
  weekday smallint NOT NULL CHECK (weekday BETWEEN 0 AND 6),
  opens_at time NOT NULL,
  closes_at time NOT NULL,
  is_closed boolean NOT NULL DEFAULT false,
  UNIQUE(branch_id, weekday),
  CHECK (is_closed OR opens_at <> closes_at)
);

CREATE TABLE rider_location_updates (
  id bigserial PRIMARY KEY,
  rider_id uuid NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  order_id uuid REFERENCES orders(id) ON DELETE SET NULL,
  latitude numeric(9,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
  longitude numeric(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
  accuracy_meters numeric(8,2),
  recorded_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_rider_location_latest
  ON rider_location_updates(rider_id, recorded_at DESC);
CREATE INDEX idx_rider_location_order
  ON rider_location_updates(order_id, recorded_at DESC)
  WHERE order_id IS NOT NULL;

CREATE TABLE admin_audit_logs (
  id bigserial PRIMARY KEY,
  actor_account_id uuid REFERENCES accounts(id) ON DELETE SET NULL,
  action varchar(120) NOT NULL,
  entity_type varchar(80) NOT NULL,
  entity_id varchar(100),
  request_id varchar(100),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_admin_audit_actor_created
  ON admin_audit_logs(actor_account_id, created_at DESC);
CREATE INDEX idx_admin_audit_entity
  ON admin_audit_logs(entity_type, entity_id, created_at DESC);

CREATE TRIGGER trg_merchant_profiles_updated_at
BEFORE UPDATE ON merchant_profiles
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_rider_profiles_updated_at
BEFORE UPDATE ON rider_profiles
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Rider GPS is sensitive operational data. Production must enforce access
-- only for the assigned order/customer and authorized operations staff,
-- apply a retention schedule, and never expose this table publicly.
