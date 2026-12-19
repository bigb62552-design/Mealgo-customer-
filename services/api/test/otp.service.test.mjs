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
