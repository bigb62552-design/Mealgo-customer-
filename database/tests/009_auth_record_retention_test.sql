-- Retention maintenance test. Run after migrations 001-008.
BEGIN;
DO $$
DECLARE
  expired_challenge_key uuid := gen_random_uuid();
  active_challenge_key uuid := gen_random_uuid();
  stale_rate_key char(64) := repeat('d', 64);
  current_rate_key char(64) := repeat('f', 64);
  removed record;
BEGIN
  INSERT INTO auth_otp_challenges(
    id, destination, purpose, otp_hash, expires_at, created_at, consumed_at
  ) VALUES
    (expired_challenge_key, '+255700000099', 'sign_in', repeat('e', 64),
     now() - interval '25 hours', now() - interval '2 days', now() - interval '25 hours'),
    (active_challenge_key, '+255700000098', 'sign_in', repeat('a', 64),
     now() + interval '5 minutes', now(), NULL);

  INSERT INTO auth_otp_rate_limits(scope, key_hash, window_started_at, request_count)
  VALUES
    ('ip', stale_rate_key, date_trunc('hour', now()) - interval '49 hours', 1),
    ('ip', current_rate_key, date_trunc('hour', now()), 2);

  SELECT * INTO removed FROM cleanup_expired_auth_records();

  IF removed.deleted_challenges < 1 THEN
    RAISE EXCEPTION 'Expected expired OTP challenge to be removed';
  END IF;
  IF removed.deleted_rate_limit_keys < 1 THEN
    RAISE EXCEPTION 'Expected stale OTP rate-limit key to be removed';
  END IF;
  IF EXISTS (SELECT 1 FROM auth_otp_challenges WHERE id = expired_challenge_key) THEN
    RAISE EXCEPTION 'Expired OTP challenge remains after cleanup';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM auth_otp_challenges WHERE id = active_challenge_key) THEN
    RAISE EXCEPTION 'Active OTP challenge must be retained';
  END IF;
  IF EXISTS (SELECT 1 FROM auth_otp_rate_limits WHERE scope = 'ip' AND key_hash = stale_rate_key) THEN
    RAISE EXCEPTION 'Stale rate-limit key remains after cleanup';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM auth_otp_rate_limits WHERE scope = 'ip' AND key_hash = current_rate_key) THEN
    RAISE EXCEPTION 'Current rate-limit key must be retained';
  END IF;
END;
$$;
ROLLBACK;
