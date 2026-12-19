-- OTP request rate-limit persistence test. Run after migrations 001-007.
BEGIN;
DO $$
DECLARE
  key_value char(64) := repeat('c', 64);
  count_value integer;
BEGIN
  INSERT INTO auth_otp_rate_limits(scope, key_hash, window_started_at, request_count)
  VALUES ('destination', key_value, date_trunc('hour', now()), 1);

  UPDATE auth_otp_rate_limits
  SET request_count = request_count + 1
  WHERE scope = 'destination' AND key_hash = key_value
  RETURNING request_count INTO count_value;

  IF count_value <> 2 THEN
    RAISE EXCEPTION 'Expected OTP rate-limit counter to increment atomically';
  END IF;

  -- Same key in a different scope must remain isolated.
  INSERT INTO auth_otp_rate_limits(scope, key_hash, window_started_at, request_count)
  VALUES ('ip', key_value, date_trunc('hour', now()), 1);

  IF (SELECT COUNT(*) FROM auth_otp_rate_limits WHERE key_hash = key_value) <> 2 THEN
    RAISE EXCEPTION 'OTP destination and IP counters must be independent';
  END IF;
END;
$$;
ROLLBACK;
