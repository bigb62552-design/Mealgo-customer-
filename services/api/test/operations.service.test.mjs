import test from 'node:test';
import assert from 'node:assert/strict';
import { OperationsService } from '../dist/operations/operations.service.js';

test('rider dispatch feed requires an approved rider who is online', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      if (sql.includes('rider_profiles')) return [{ account_id: 'rider-1' }];
      return [{ id: 'order-1', status: 'ready_for_pickup' }];
    },
  });
  const result = await service.riderAvailableOrders({ id: 'rider-1', role: 'rider' });
  assert.equal(result.data[0].id, 'order-1');
  assert.deepEqual(calls[0].params, ['rider-1']);
  assert.match(calls[1].sql, /status = 'ready_for_pickup'/);
  assert.doesNotMatch(calls[1].sql, /delivery_address_snapshot/);
});

test('unapproved or offline rider cannot read customer delivery addresses', async () => {
  const service = new OperationsService({
    async query() { return []; },
  });
  await assert.rejects(
    service.riderAvailableOrders({ id: 'rider-2', role: 'rider' }),
    error => error.getStatus?.() === 403,
  );
});

test('customer tracking query is scoped to the order owner', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      return [{ orderId: 'order-1', status: 'picked_up', latitude: '-6.8', longitude: '37.6' }];
    },
  });
  const result = await service.customerTrackOrder('customer-1', '11111111-1111-4111-8111-111111111111');
  assert.equal(result.data.status, 'picked_up');
  assert.deepEqual(calls[0].params, ['11111111-1111-4111-8111-111111111111', 'customer-1']);
  assert.match(calls[0].sql, /o.customer_id = \$2/);
});

test('admin pending verification queue returns only pending merchants and riders', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      if (sql.includes('FROM merchants')) return [{ id: 'merchant-1', displayName: 'Test Kitchen' }];
      if (sql.includes('FROM rider_profiles')) return [{ id: 'rider-1', fullName: 'Test Rider' }];
      throw new Error('Unexpected query');
    },
  });
  const result = await service.adminPendingVerifications();
  assert.equal(result.data.merchants[0].id, 'merchant-1');
  assert.equal(result.data.riders[0].id, 'rider-1');
  assert.equal(calls.length, 2);
  assert.ok(calls.every(call => call.sql.includes("verification_status = 'pending'")));
});
