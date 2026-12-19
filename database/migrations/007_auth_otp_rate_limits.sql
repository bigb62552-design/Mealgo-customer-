-- Migration 007: atomic OTP request rate limits.
-- Store keyed digests only; never persist raw phone numbers or IP addresses here.
CREATE TABLE auth_otp_rate_limits (
  scope varchar(24) NOT NULL CHECK (scope IN ('destination', 'ip')),
  key_hash char(64) NOT NULL,
  window_started_at timestamptz NOT NULL,
  request_count integer NOT NULL DEFAULT 0 CHECK (request_count >= 0),
  PRIMARY KEY (scope, key_hash)
);

CREATE INDEX idx_auth_otp_rate_limits_window
  ON auth_otp_rate_limits(window_started_at);
