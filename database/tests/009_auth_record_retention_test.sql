-- Retention maintenance test. Run after migrations 001-008.
BEGIN;
DO $$
DECLARE
  challenge_key uuid := gen_random_uuid();
  rate_key char(64) := repeat('d', 64);
  removed record;
BEGIN
  INSERT INTO auth_otp_challenges(
    id, destination, purpose, otp_hash, expires_at, created_at, consumed_at
  ) VALUES (
    challenge_key, '+255700000099', 'sign_in', repeat('e', 64),
    now() - interval '25 hours', now() - interval '2 days', now() - interval '25 hours'
  );

  INSERT INTO auth_otp_rate_limits(scope, key_hash, window_started_at, request_count)
  VALUES ('ip', rate_key, date_trunc('hour', now()) - interval '49 hours', 1);

  SELECT * INTO removed FROM cleanup_expired_auth_records();

  IF removed.deleted_challenges < 1 THEN
    RAISE EXCEPTION 'Expected expired OTP challenge to be removed';
  END IF;
  IF removed.deleted_rate_limit_keys < 1 THEN
    RAISE EXCEPTION 'Expected stale OTP rate-limit key to be removed';
  END IF;
  IF EXISTS (SELECT 1 FROM auth_otp_challenges WHERE id = challenge_key) THEN
    RAISE EXCEPTION 'Expired OTP challenge remains after cleanup';
  END IF;
  IF EXISTS (SELECT 1 FROM auth_otp_rate_limits WHERE scope = 'ip' AND key_hash = rate_key) THEN
    RAISE EXCEPTION 'Stale rate-limit key remains after cleanup';
  END IF;
END;
$$;
ROLLBACK;
