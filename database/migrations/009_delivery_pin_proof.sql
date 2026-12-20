-- Migration 009: customer-to-rider delivery PIN proof
-- Only a salted scrypt hash is stored; plaintext is returned once to the customer.
ALTER TABLE orders ADD COLUMN IF NOT EXISTS delivery_pin_hash text;
