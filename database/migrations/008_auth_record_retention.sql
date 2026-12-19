-- Migration 008: bounded retention for authentication security records.
-- Invoke cleanup_expired_auth_records() from a trusted scheduled maintenance job.
-- The function only removes records outside the documented retention windows.

CREATE INDEX idx_auth_otp_challenges_retention
  ON auth_otp_challenges(created_at)
  WHERE consumed_at IS NOT NULL;

CREATE OR REPLACE FUNCTION cleanup_expired_auth_records()
RETURNS TABLE(deleted_challenges bigint, deleted_rate_limit_keys bigint)
LANGUAGE plpgsql
AS $$
BEGIN
  DELETE FROM auth_otp_challenges
  WHERE (expires_at < now() - interval '24 hours')
     OR (consumed_at IS NOT NULL AND consumed_at < now() - interval '24 hours');
  GET DIAGNOSTICS deleted_challenges = ROW_COUNT;

  DELETE FROM auth_otp_rate_limits
  WHERE window_started_at < date_trunc('hour', now()) - interval '48 hours';
  GET DIAGNOSTICS deleted_rate_limit_keys = ROW_COUNT;

  RETURN NEXT;
END;
$$;
