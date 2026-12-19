-- Authentication challenge schema integration test.
-- Run after migrations 001-006 on a disposable database.
-- All fixtures are rolled back.

BEGIN;

DO $$
DECLARE
  challenge_id uuid := gen_random_uuid();
  inserted_id uuid;
  attempt_count integer;
  consumed timestamptz;
BEGIN
  INSERT INTO auth_otp_challenges(
    id, destination, purpose, otp_hash, expires_at, max_attempts
  )
  VALUES (
    challenge_id, '+255700000001', 'sign_in', repeat('a', 64),
    now() + interval '5 minutes', 3
  )
  RETURNING id INTO inserted_id;

  IF inserted_id <> challenge_id THEN
    RAISE EXCEPTION 'OTP challenge ID was not persisted';
  END IF;

  -- Failed attempts must be counted and remain unconsumed.
  UPDATE auth_otp_challenges
  SET attempts = attempts + 1
  WHERE id = challenge_id AND consumed_at IS NULL
  RETURNING attempts, consumed_at INTO attempt_count, consumed;

  IF attempt_count <> 1 OR consumed IS NOT NULL THEN
    RAISE EXCEPTION 'Failed OTP attempt was not recorded safely';
  END IF;

  -- A successful verification consumes the challenge.
  UPDATE auth_otp_challenges
  SET attempts = attempts + 1, consumed_at = now()
  WHERE id = challenge_id AND consumed_at IS NULL
  RETURNING attempts, consumed_at INTO attempt_count, consumed;

  IF attempt_count <> 2 OR consumed IS NULL THEN
    RAISE EXCEPTION 'Successful OTP verification did not consume challenge';
  END IF;

  -- A consumed challenge must not be consumable again.
  UPDATE auth_otp_challenges
  SET attempts = attempts + 1
  WHERE id = challenge_id AND consumed_at IS NULL;

  IF FOUND THEN
    RAISE EXCEPTION 'Consumed OTP challenge was modified again';
  END IF;

  -- The database must reject a challenge configured with zero attempts.
  BEGIN
    INSERT INTO auth_otp_challenges(
      destination, purpose, otp_hash, expires_at, max_attempts
    )
    VALUES (
      '+255700000002', 'sign_in', repeat('b', 64),
      now() + interval '5 minutes', 0
    );
    RAISE EXCEPTION 'Expected max_attempts check constraint to reject zero';
  EXCEPTION WHEN check_violation THEN
    NULL;
  END;
END;
$$;

ROLLBACK;
