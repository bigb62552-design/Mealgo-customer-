import test from 'node:test';
import assert from 'node:assert/strict';
import { CustomersService } from '../dist/customers/customers.module.js';

test('customer profile is scoped to an active customer account', async () => {
  let captured;
  const service = new CustomersService({
    async query(sql, params) { captured = { sql, params }; return [{ id: params[0], fullName: 'Test Customer' }]; },
  });
  const result = await service.profile('account-uuid');
  assert.equal(result.data.fullName, 'Test Customer');
  assert.match(captured.sql, /role = 'customer'/);
  assert.match(captured.sql, /status = 'active'/);
  assert.deepEqual(captured.params, ['account-uuid']);
});

test('address creation serializes per-customer first-address checks in a transaction', async () => {
  const calls = [];
  const service = new CustomersService({
    async transaction(work) {
      return work({ async query(sql, params) {
        calls.push({ sql, params });
        return { rows: [{ id: 'address-1', isDefault: true }] };
      } });
    },
  });
  const result = await service.addAddress('customer-1', {
    label: 'Home', recipientName: 'Test', recipientPhone: '+255700000001',
    addressText: 'Morogoro', latitude: -6.8, longitude: 37.6,
  });
  assert.equal(result.data.isDefault, true);
  assert.equal(calls.length, 2);
  assert.match(calls[0].sql, /pg_advisory_xact_lock/);
  assert.deepEqual(calls[0].params, ['customer-1']);
  assert.match(calls[1].sql, /NOT EXISTS/);
  assert.match(calls[1].sql, /customer_id/);
  assert.equal(calls[1].params[0], 'customer-1');
});

test('address updates use a fixed column allowlist and customer ownership scope', async () => {
  let captured;
  const service = new CustomersService({
    async query(sql, params) { captured = { sql, params }; return [{ id: 'address-1' }]; },
  });
  await service.updateAddress('customer-1', '11111111-1111-4111-8111-111111111111', {
    label: 'Work', addressText: 'Town centre',
  });
  assert.match(captured.sql, /label = \$3/);
  assert.match(captured.sql, /address_text = \$4/);
  assert.match(captured.sql, /customer_id=\$1 AND id=\$2/);
  assert.deepEqual(captured.params, ['customer-1', '11111111-1111-4111-8111-111111111111', 'Work', 'Town centre']);
});

test('default address changes clear the old default before setting the new one in a transaction', async () => {
  const calls = [];
  const service = new CustomersService({
    async transaction(work) {
      return work({ async query(sql, params) { calls.push({ sql, params }); return { rows: [{ id: params[1], isDefault: true }] }; } });
    },
  });
  const result = await service.defaultAddress('customer-1', '11111111-1111-4111-8111-111111111111');
  assert.equal(result.data.isDefault, true);
  assert.equal(calls.length, 3);
  assert.match(calls[0].sql, /pg_advisory_xact_lock/);
  assert.match(calls[1].sql, /is_default=false/);
  assert.match(calls[2].sql, /is_default=true/);
});

test('address coordinates must be supplied as a pair', async () => {
  const service = new CustomersService({ async query() { throw new Error('Database should not be called'); } });
  await assert.rejects(
    service.addAddress('customer-1', { label: 'Home', recipientName: 'Test', recipientPhone: '+255700000001', addressText: 'Town', latitude: -6.8 }),
    error => error.getStatus?.() === 409,
  );
});


test('deleting the default address promotes the newest remaining customer address', async () => {
  const calls = [];
  const service = new CustomersService({
    async transaction(work) {
      return work({ async query(sql, params) {
        calls.push({ sql, params });
        if (sql.startsWith('DELETE')) return { rows: [{ id: 'address-old', isDefault: true }] };
        return { rows: [] };
      } });
    },
  });
  const result = await service.deleteAddress('customer-1', '11111111-1111-4111-8111-111111111111');
  assert.deepEqual(result.data, { id: 'address-old', deleted: true });
  assert.equal(calls.length, 3);
  assert.match(calls[0].sql, /pg_advisory_xact_lock/);
  assert.deepEqual(calls[0].params, ['customer-1']);
  assert.match(calls[1].sql, /DELETE FROM customer_addresses/);
  assert.match(calls[1].sql, /customer_id=\$1 AND id=\$2/);
  assert.match(calls[2].sql, /SET is_default=true/);
  assert.match(calls[2].sql, /ORDER BY created_at DESC/);
  assert.deepEqual(calls[2].params, ['customer-1']);
});

test('deleting a non-default address does not change the remaining default', async () => {
  const calls = [];
  const service = new CustomersService({
    async transaction(work) {
      return work({ async query(sql, params) {
        calls.push({ sql, params });
        return { rows: [{ id: 'address-other', isDefault: false }] };
      } });
    },
  });
  await service.deleteAddress('customer-1', '11111111-1111-4111-8111-111111111111');
  assert.equal(calls.length, 2);
  assert.match(calls[0].sql, /pg_advisory_xact_lock/);
  assert.match(calls[1].sql, /DELETE FROM customer_addresses/);
});
