import test from 'node:test';
import assert from 'node:assert/strict';
import { OtpService } from '../dist/auth/otp.service.js';
import { OtpRateLimitService } from '../dist/auth/otp-rate-limit.service.js';

const service = new OtpService();
const originalSecret = process.env.OTP_HMAC_SECRET;

test.before(() => {
  process.env.OTP_HMAC_SECRET = 'mealgo-test-secret-with-at-least-32-characters';
});

test.after(() => {
  if (originalSecret === undefined) delete process.env.OTP_HMAC_SECRET;
  else process.env.OTP_HMAC_SECRET = originalSecret;
});

test('generates six-digit OTP values including leading zeroes', () => {
  for (let i = 0; i < 100; i += 1) {
    assert.match(service.generate(), /^\d{6}$/);
  }
});

test('stores a keyed digest rather than the plaintext OTP', () => {
  const code = '004219';
  const digest = service.hash('challenge-a', code);
  assert.match(digest, /^[a-f0-9]{64}$/);
  assert.notEqual(digest, code);
  assert.equal(service.hash('challenge-a', code), digest);
  assert.notEqual(service.hash('challenge-b', code), digest);
  assert.notEqual(service.hash('challenge-a', '004220'), digest);
});

test('verifies only the matching code and challenge', () => {
  const digest = service.hash('challenge-a', '123456');
  assert.equal(service.verify('challenge-a', '123456', digest), true);
  assert.equal(service.verify('challenge-a', '123455', digest), false);
  assert.equal(service.verify('challenge-b', '123456', digest), false);
  assert.equal(service.verify('challenge-a', 'bad', digest), false);
  assert.equal(service.verify('challenge-a', '123456', 'not-a-digest'), false);
});

test('rejects malformed codes when hashing', () => {
  assert.throws(() => service.hash('challenge-a', '12345'));
  assert.throws(() => service.hash('challenge-a', 'abcdef'));
});

test('rate limiter stores keyed destination and IP digests, not raw values', async () => {
  process.env.OTP_RATE_LIMIT_HMAC_SECRET = 'mealgo-rate-limit-test-secret-at-least-32-chars';
  let captured;
  const database = {
    async query(sql, parameters) {
      captured = { sql, parameters };
      return [{ allowed: true }];
    },
  };
  const limiter = new OtpRateLimitService(database);
  const ipHash = await limiter.consume('+255700000001', '203.0.113.10');
  assert.match(ipHash, /^[a-f0-9]{64}$/);
  assert.equal(captured.parameters.length, 2);
  assert.ok(captured.parameters.every((value) => /^[a-f0-9]{64}$/.test(value)));
  assert.ok(!captured.parameters.includes('+255700000001'));
  assert.ok(!captured.parameters.includes('203.0.113.10'));
  assert.match(captured.sql, /ON CONFLICT/);
});

test('rate limiter rejects requests after a configured limit is exceeded', async () => {
  process.env.OTP_RATE_LIMIT_HMAC_SECRET = 'mealgo-rate-limit-test-secret-at-least-32-chars';
  const database = { async query() { return [{ allowed: false }]; } };
  const limiter = new OtpRateLimitService(database);
  await assert.rejects(
    limiter.consume('+255700000001', '203.0.113.10'),
    (error) => error.getStatus?.() === 429,
  );
});

test('rate limiter rejects missing destination or client IP', async () => {
  process.env.OTP_RATE_LIMIT_HMAC_SECRET = 'mealgo-rate-limit-test-secret-at-least-32-chars';
  const limiter = new OtpRateLimitService({ async query() { return [{ allowed: true }]; } });
  await assert.rejects(limiter.consume('', '203.0.113.10'));
  await assert.rejects(limiter.consume('+255700000001', ''));
});


test('challenge creation rate-limits before persisting an HMAC-only challenge', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  const otp = new OtpService();
  const calls = [];
  const database = {
    async query(sql, parameters) {
      calls.push({ sql, parameters });
      return [];
    },
  };
  const rateLimit = {
    async consume(destination, ip) {
      calls.push({ rateLimit: [destination, ip] });
      return 'a'.repeat(64);
    },
  };
  const challenges = new OtpChallengeService(database, otp, rateLimit);
  const created = await challenges.create(
    { destination: ' +255700000001 ', purpose: 'sign_in' },
    '203.0.113.10',
  );

  assert.match(created.challengeId, /^[0-9a-f-]{36}$/i);
  assert.match(created.code, /^\\d{6}$/);
  assert.deepEqual(calls[0].rateLimit, ['+255700000001', '203.0.113.10']);
  assert.match(calls[1].sql, /INSERT INTO auth_otp_challenges/);
  assert.equal(calls[1].parameters[3], 'sign_in');
  assert.equal(calls[1].parameters[4], otp.hash(created.challengeId, created.code));
  assert.notEqual(calls[1].parameters[4], created.code);
  assert.equal(calls[1].parameters[5], 'a'.repeat(64));
});

test('challenge creation does not write a challenge when rate limiting fails', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  let writes = 0;
  const database = { async query() { writes += 1; return []; } };
  const rateLimit = { async consume() { throw new Error('rate limited'); } };
  const challenges = new OtpChallengeService(database, new OtpService(), rateLimit);

  await assert.rejects(
    challenges.create({ destination: '+255700000001', purpose: 'sign_in' }, '203.0.113.10'),
    /rate limited/,
  );
  assert.equal(writes, 0);
});

test('challenge verification consumes a correct code once using a conditional update', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  const otp = new OtpService();
  const challengeId = 'challenge-once';
  const code = '123456';
  const calls = [];
  const database = {
    async query(sql, parameters) {
      calls.push({ sql, parameters });
      if (sql.includes('SELECT otp_hash')) return [{ otp_hash: otp.hash(challengeId, code) }];
      if (sql.includes('UPDATE auth_otp_challenges')) return [{ consumed: true }];
      throw new Error('Unexpected SQL');
    },
  };
  const challenges = new OtpChallengeService(database, otp, { async consume() {} });

  assert.equal(await challenges.verify(challengeId, code), true);
  assert.equal(calls.length, 2);
  assert.match(calls[1].sql, /consumed_at IS NULL/);
  assert.match(calls[1].sql, /attempts < max_attempts/);
  assert.equal(calls[1].parameters[1], true);
});

test('wrong OTP increments an attempt but does not consume the challenge', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  const otp = new OtpService();
  const challengeId = 'challenge-wrong';
  let updateParameters;
  const database = {
    async query(sql, parameters) {
      if (sql.includes('SELECT otp_hash')) return [{ otp_hash: otp.hash(challengeId, '123456') }];
      if (sql.includes('UPDATE auth_otp_challenges')) {
        updateParameters = parameters;
        return [{ consumed: false }];
      }
      throw new Error('Unexpected SQL');
    },
  };
  const challenges = new OtpChallengeService(database, otp, { async consume() {} });

  assert.equal(await challenges.verify(challengeId, '999999'), false);
  assert.equal(updateParameters[1], false);
});

test('expired, exhausted, or already consumed challenge is rejected without update', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  let updates = 0;
  const database = {
    async query(sql) {
      if (sql.includes('SELECT otp_hash')) return [];
      if (sql.includes('UPDATE auth_otp_challenges')) updates += 1;
      return [];
    },
  };
  const challenges = new OtpChallengeService(database, new OtpService(), { async consume() {} });

  assert.equal(await challenges.verify('unavailable-challenge', '123456'), false);
  assert.equal(updates, 0);
});

test('a concurrent verification losing the conditional update cannot report success', async () => {
  const { OtpChallengeService } = await import('../dist/auth/otp-challenge.service.js');
  const otp = new OtpService();
  const challengeId = 'challenge-race';
  const code = '654321';
  const database = {
    async query(sql) {
      if (sql.includes('SELECT otp_hash')) return [{ otp_hash: otp.hash(challengeId, code) }];
      if (sql.includes('UPDATE auth_otp_challenges')) return [];
      throw new Error('Unexpected SQL');
    },
  };
  const challenges = new OtpChallengeService(database, otp, { async consume() {} });

  assert.equal(await challenges.verify(challengeId, code), false);
});
