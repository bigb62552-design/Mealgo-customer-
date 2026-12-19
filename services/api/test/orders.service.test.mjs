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
