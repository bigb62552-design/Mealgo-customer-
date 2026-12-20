import test from 'node:test';
import assert from 'node:assert/strict';
import { OrdersService } from '../dist/orders/orders.service.js';

test('lists only the authenticated customer orders with bounded pagination values', async () => {
  const calls = [];
  const service = new OrdersService({
    async query(sql, params) {
      calls.push({ sql, params });
      if (sql.includes('COUNT(*)')) return [{ total: '21' }];
      return [{ id: 'order-1', orderNumber: 'MG-001', itemCount: 2 }];
    },
  });
  const result = await service.listForCustomer('customer-1', 2, 10);
  assert.equal(result.data.total, 21);
  assert.equal(result.data.totalPages, 3);
  assert.deepEqual(calls[0].params, ['customer-1', 10, 10]);
  assert.match(calls[0].sql, /WHERE o.customer_id = \$1/);
  assert.deepEqual(calls[1].params, ['customer-1']);
});

test('returns order details, item snapshots and status history for its owner', async () => {
  const calls = [];
  const service = new OrdersService({
    async query(sql, params) {
      calls.push({ sql, params });
      if (sql.includes('delivery_address_snapshot')) return [{ id: 'order-1', orderNumber: 'MG-001' }];
      if (sql.includes('FROM order_items')) return [{ mealName: 'Pilau', quantity: 2 }];
      return [{ newStatus: 'pending_confirmation' }];
    },
  });
  const result = await service.getForCustomer('customer-1', '11111111-1111-4111-8111-111111111111');
  assert.equal(result.data.order.orderNumber, 'MG-001');
  assert.equal(result.data.items[0].mealName, 'Pilau');
  assert.equal(result.data.statusHistory[0].newStatus, 'pending_confirmation');
  assert.match(calls[0].sql, /o.customer_id = \$1 AND o.id = \$2::uuid/);
  assert.deepEqual(calls[0].params, ['customer-1', '11111111-1111-4111-8111-111111111111']);
  assert.equal(calls.length, 3);
});

test('does not reveal orders belonging to another customer or malformed IDs', async () => {
  const service = new OrdersService({ async query() { return []; } });
  await assert.rejects(
    service.getForCustomer('customer-1', '11111111-1111-4111-8111-111111111111'),
    error => error.getStatus?.() === 404,
  );
  await assert.rejects(
    service.getForCustomer('customer-1', 'not-a-uuid'),
    error => error.getStatus?.() === 404,
  );
});


test('creates a customer order using database meal prices inside one transaction', async () => {
  const calls = [];
  const previousFee = process.env.DEFAULT_DELIVERY_FEE_TZS;
  process.env.DEFAULT_DELIVERY_FEE_TZS = '1500';
  const database = {
    async transaction(work) {
      return work({
        async query(sql, params = []) {
          calls.push({ sql, params });
          if (sql.includes('FROM meals')) {
            return { rows: [
              { id: '11111111-1111-4111-8111-111111111111', name: 'Pilau', price_tzs: '8000', branch_id: '22222222-2222-4222-8222-222222222222' },
            ] };
          }
          if (sql.includes('INSERT INTO orders')) {
            return { rows: [{ id: 'order-id', orderNumber: params[1], status: 'pending_confirmation', totalTzs: '17500' }] };
          }
          return { rows: [] };
        },
      });
    },
  };
  try {
    const service = new OrdersService(database);
    const result = await service.createForCustomer('customer-id', {
      branchId: '22222222-2222-4222-8222-222222222222',
      items: [{ mealId: '11111111-1111-4111-8111-111111111111', quantity: 2 }],
      deliveryAddress: { recipientName: 'Test', recipientPhone: '+255700000000', addressText: 'Morogoro' },
    });
    assert.equal(result.data.order.status, 'pending_confirmation');
    assert.match(result.data.deliveryPin, /^\\d{6}$/);
    assert.equal(result.data.items[0].lineTotalTzs, '16000');
    const insert = calls.find((call) => call.sql.includes('INSERT INTO orders'));
    assert.equal(insert.params[5], '16000');
    assert.equal(insert.params[6], 1500);
    assert.equal(insert.params[7], '17500');
    assert.ok(calls.some((call) => call.sql.includes('set_config')));
    assert.ok(calls.some((call) => call.sql.includes('INSERT INTO order_items')));
    const orderInsert = calls.find((call) => call.sql.includes('INSERT INTO orders'));
    assert.match(orderInsert.sql, /delivery_pin_hash/);
    assert.match(orderInsert.params[9], /^[a-f0-9]{32}:[a-f0-9]{128}$/);
  } finally {
    if (previousFee === undefined) delete process.env.DEFAULT_DELIVERY_FEE_TZS;
    else process.env.DEFAULT_DELIVERY_FEE_TZS = previousFee;
  }
});

test('rejects order creation when any selected meal is unavailable', async () => {
  const database = {
    async transaction(work) {
      return work({ async query(sql) {
        if (sql.includes('FROM meals')) return { rows: [] };
        return { rows: [] };
      } });
    },
  };
  const service = new OrdersService(database);
  await assert.rejects(
    service.createForCustomer('customer-id', {
      branchId: '22222222-2222-4222-8222-222222222222',
      items: [{ mealId: '11111111-1111-4111-8111-111111111111', quantity: 1 }],
      deliveryAddress: { recipientName: 'Test', recipientPhone: '+255700000000', addressText: 'Morogoro' },
    }),
    error => error.getStatus?.() === 400,
  );
});
