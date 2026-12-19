import test from 'node:test';
import assert from 'node:assert/strict';
import { OtpService } from '../dist/auth/otp.service.js';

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
