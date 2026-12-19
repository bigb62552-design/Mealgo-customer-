-- Migration 001: initial MealGo platform schema
-- Apply once to a new database using a migration runner or psql.
-- MealGo initial PostgreSQL logical schema.
-- Review and apply through versioned migrations; do not run directly on production.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE account_role AS ENUM ('customer','merchant','rider','admin');
CREATE TYPE account_status AS ENUM ('active','pending','suspended','closed');
CREATE TYPE order_status AS ENUM (
  'pending_confirmation','confirmed','accepted','preparing','ready_for_pickup',
  'rider_assigned','picked_up','delivered','rejected','cancelled'
);
CREATE TYPE payment_status AS ENUM ('created','pending','paid','failed','refund_pending','refunded');
CREATE TYPE payment_method AS ENUM ('cash_on_delivery','mobile_money','card','wallet');

CREATE TABLE accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role account_role NOT NULL,
  status account_status NOT NULL DEFAULT 'pending',
  full_name varchar(160) NOT NULL,
  phone_e164 varchar(24) UNIQUE,
  email varchar(254) UNIQUE,
  password_hash text,
  preferred_language varchar(8) NOT NULL DEFAULT 'sw',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (phone_e164 IS NOT NULL OR email IS NOT NULL)
);

CREATE TABLE customer_addresses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid NOT NULL REFERENCES accounts(id),
  label varchar(40) NOT NULL,
  recipient_name varchar(160) NOT NULL,
  recipient_phone varchar(24) NOT NULL,
  address_text text NOT NULL,
  landmark text,
  latitude numeric(9,6),
  longitude numeric(9,6),
  is_default boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((latitude IS NULL AND longitude IS NULL) OR
         (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180))
);

CREATE TABLE merchants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_account_id uuid NOT NULL REFERENCES accounts(id),
  display_name varchar(160) NOT NULL,
  description text,
  logo_url text,
  verification_status varchar(24) NOT NULL DEFAULT 'pending',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE merchant_branches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id uuid NOT NULL REFERENCES merchants(id),
  name varchar(160) NOT NULL,
  address_text text NOT NULL,
  latitude numeric(9,6),
  longitude numeric(9,6),
  phone varchar(24),
  is_open boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name varchar(100) NOT NULL UNIQUE,
  image_url text,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE meals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id uuid NOT NULL REFERENCES merchant_branches(id),
  category_id uuid REFERENCES categories(id),
  name varchar(160) NOT NULL,
  description text,
  image_url text,
  price_tzs bigint NOT NULL CHECK (price_tzs >= 0),
  is_available boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number varchar(32) NOT NULL UNIQUE,
  customer_id uuid NOT NULL REFERENCES accounts(id),
  branch_id uuid NOT NULL REFERENCES merchant_branches(id),
  rider_id uuid REFERENCES accounts(id),
  status order_status NOT NULL DEFAULT 'pending_confirmation',
  delivery_address_snapshot jsonb NOT NULL,
  subtotal_tzs bigint NOT NULL CHECK (subtotal_tzs >= 0),
  delivery_fee_tzs bigint NOT NULL DEFAULT 0 CHECK (delivery_fee_tzs >= 0),
  discount_tzs bigint NOT NULL DEFAULT 0 CHECK (discount_tzs >= 0),
  tax_tzs bigint NOT NULL DEFAULT 0 CHECK (tax_tzs >= 0),
  total_tzs bigint NOT NULL CHECK (total_tzs >= 0),
  delivery_pin_hash text,
  customer_note text,
  scheduled_for timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  meal_id uuid REFERENCES meals(id),
  meal_name_snapshot varchar(160) NOT NULL,
  unit_price_tzs bigint NOT NULL CHECK (unit_price_tzs >= 0),
  quantity integer NOT NULL CHECK (quantity BETWEEN 1 AND 99),
  line_total_tzs bigint NOT NULL CHECK (line_total_tzs >= 0)
);

CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id),
  method payment_method NOT NULL,
  status payment_status NOT NULL DEFAULT 'created',
  amount_tzs bigint NOT NULL CHECK (amount_tzs >= 0),
  provider varchar(80),
  provider_reference varchar(160),
  idempotency_key varchar(160) NOT NULL UNIQUE,
  paid_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payment_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider varchar(80) NOT NULL,
  provider_event_id varchar(180) NOT NULL,
  signature_verified boolean NOT NULL DEFAULT false,
  payload jsonb NOT NULL,
  processed_at timestamptz,
  received_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_event_id)
);

CREATE TABLE order_status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id),
  changed_by uuid REFERENCES accounts(id),
  old_status order_status,
  new_status order_status NOT NULL,
  note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id),
  customer_id uuid NOT NULL REFERENCES accounts(id),
  branch_id uuid NOT NULL REFERENCES merchant_branches(id),
  rating smallint NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(order_id, customer_id)
);

CREATE INDEX idx_meals_branch_available ON meals(branch_id, is_available);
CREATE INDEX idx_orders_customer_created ON orders(customer_id, created_at DESC);
CREATE INDEX idx_orders_branch_status ON orders(branch_id, status, created_at DESC);
CREATE INDEX idx_orders_rider_status ON orders(rider_id, status) WHERE rider_id IS NOT NULL;
CREATE INDEX idx_payments_order ON payments(order_id, created_at DESC);
CREATE INDEX idx_addresses_customer ON customer_addresses(customer_id);

-- Production migrations must additionally implement updated_at triggers,
-- role-specific profile tables, authorization policies, audit log retention,
-- status transition enforcement and provider-specific payment verification.
