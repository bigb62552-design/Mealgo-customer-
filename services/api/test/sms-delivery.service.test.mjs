import test from 'node:test';
import assert from 'node:assert/strict';
import { SmsDeliveryService } from '../dist/auth/sms-delivery.service.js';

const service = new SmsDeliveryService();
const keys = ['AT_USERNAME', 'AT_API_KEY', 'AT_ENVIRONMENT', 'AT_SENDER_ID'];
const originalEnv = Object.fromEntries(keys.map((key) => [key, process.env[key]]));
const originalFetch = globalThis.fetch;

test.beforeEach(() => {
  process.env.AT_USERNAME = 'sandbox';
  process.env.AT_API_KEY = 'test-api-key';
  process.env.AT_ENVIRONMENT = 'sandbox';
  delete process.env.AT_SENDER_ID;
});

test.afterEach(() => {
  for (const key of keys) {
    if (originalEnv[key] === undefined) delete process.env[key];
    else process.env[key] = originalEnv[key];
  }
  globalThis.fetch = originalFetch;
});

test('refuses to send when provider credentials are missing', async () => {
  delete process.env.AT_API_KEY;
  await assert.rejects(service.sendOtp('+255712345678', '123456'), (error) => error.getStatus?.() === 503);
});

test('rejects destinations that are not E.164 before making a request', async () => {
  let called = false;
  globalThis.fetch = async () => { called = true; throw new Error('must not call'); };
  await assert.rejects(service.sendOtp('0712345678', '123456'), (error) => error.getStatus?.() === 503);
  assert.equal(called, false);
});

test('sends sandbox OTP using form encoding and keeps sender optional', async () => {
  let request;
  globalThis.fetch = async (url, options) => {
    request = { url, options };
    return { ok: true, async json() { return { SMSMessageData: { Recipients: [{ statusCode: 101, status: 'Success' }] } }; } };
  };

  await service.sendOtp('+255712345678', '004219');
  assert.equal(request.url, 'https://api.sandbox.africastalking.com/version1/messaging');
  assert.equal(request.options.method, 'POST');
  assert.equal(request.options.headers.apiKey, 'test-api-key');
  assert.match(request.options.headers['content-type'], /application\/x-www-form-urlencoded/);
  const body = new URLSearchParams(request.options.body);
  assert.equal(body.get('username'), 'sandbox');
  assert.equal(body.get('to'), '+255712345678');
  assert.match(body.get('message'), /004219/);
  assert.equal(body.has('from'), false);
});

test('uses production endpoint and approved sender ID when configured', async () => {
  process.env.AT_ENVIRONMENT = 'production';
  process.env.AT_USERNAME = 'mealgo';
  process.env.AT_SENDER_ID = 'MEALGO';
  let requestUrl;
  let requestBody;
  globalThis.fetch = async (url, options) => {
    requestUrl = url;
    requestBody = new URLSearchParams(options.body);
    return { ok: true, async json() { return { SMSMessageData: { Recipients: [{ statusCode: 100 }] } }; } };
  };

  await service.sendOtp('+255712345678', '123456');
  assert.equal(requestUrl, 'https://api.africastalking.com/version1/messaging');
  assert.equal(requestBody.get('username'), 'mealgo');
  assert.equal(requestBody.get('from'), 'MEALGO');
});

test('rejects invalid provider configuration and unsuccessful provider responses', async () => {
  process.env.AT_ENVIRONMENT = 'live';
  await assert.rejects(service.sendOtp('+255712345678', '123456'), (error) => error.getStatus?.() === 503);

  process.env.AT_ENVIRONMENT = 'sandbox';
  globalThis.fetch = async () => ({
    ok: true,
    async json() { return { SMSMessageData: { Recipients: [{ statusCode: 400, status: 'Failed' }] } }; },
  });
  await assert.rejects(service.sendOtp('+255712345678', '123456'), (error) => error.getStatus?.() === 503);
});

test('converts provider HTTP and network failures to a safe service error', async () => {
  globalThis.fetch = async () => ({ ok: false, async json() { return {}; } });
  await assert.rejects(service.sendOtp('+255712345678', '123456'), (error) => error.getStatus?.() === 503);

  globalThis.fetch = async () => { throw new Error('network detail must not escape'); };
  await assert.rejects(service.sendOtp('+255712345678', '123456'), (error) =>
    error.getStatus?.() === 503 && !error.message.includes('network detail'));
});
