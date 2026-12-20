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

test('merchant can create a meal only inside an owned branch', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      return [{ id: 'meal-1', name: 'Pilau', priceTzs: '8000', isAvailable: true }];
    },
  });
  const result = await service.createMerchantMeal(
    { id: 'merchant-owner', role: 'merchant' },
    { branchId: '11111111-1111-4111-8111-111111111111', name: ' Pilau ', priceTzs: 8000 },
  );
  assert.equal(result.data.id, 'meal-1');
  assert.match(calls[0].sql, /merchant.owner_account_id = \$2/);
  assert.deepEqual(calls[0].params.slice(0, 2), ['11111111-1111-4111-8111-111111111111', 'merchant-owner']);
});

test('merchant meal creation rejects invalid price and empty name', async () => {
  const service = new OperationsService({ async query() { throw new Error('Database must not be called'); } });
  const base = { branchId: '11111111-1111-4111-8111-111111111111', name: 'Pilau', priceTzs: 8000 };
  await assert.rejects(service.createMerchantMeal({ id: 'merchant-owner', role: 'merchant' }, { ...base, priceTzs: -1 }), /priceTzs/);
  await assert.rejects(service.createMerchantMeal({ id: 'merchant-owner', role: 'merchant' }, { ...base, name: '  ' }), /Meal name/);
});

test('merchant meal availability update is scoped to merchant ownership', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      return [{ id: params[0], isAvailable: false }];
    },
  });
  const result = await service.setMerchantMealAvailability(
    { id: 'merchant-owner', role: 'merchant' },
    '11111111-1111-4111-8111-111111111111',
    false,
  );
  assert.equal(result.data.isAvailable, false);
  assert.match(calls[0].sql, /merchant.owner_account_id = \$2/);
});


test('merchant packaging requests are created only for an owned branch', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) {
      calls.push({ sql, params });
      return [{ id: 'request-1', status: 'submitted', paperBagsQty: 50 }];
    },
  });
  const result = await service.createMerchantPackagingRequest(
    { id: 'merchant-owner', role: 'merchant' },
    { branchId: '11111111-1111-4111-8111-111111111111', paperBagsQty: 50, mealBoxesQty: 0, drinkCupsQty: 25 },
  );
  assert.equal(result.data.id, 'request-1');
  assert.match(calls[0].sql, /merchant.owner_account_id = \$1/);
  assert.match(calls[0].sql, /branch.merchant_id = merchant.id/);
  assert.deepEqual(calls[0].params, ['merchant-owner', '11111111-1111-4111-8111-111111111111', 50, 0, 25, null]);
});

test('merchant packaging requests reject empty and invalid quantities before database access', async () => {
  const service = new OperationsService({ async query() { throw new Error('Database must not be called'); } });
  const user = { id: 'merchant-owner', role: 'merchant' };
  await assert.rejects(service.createMerchantPackagingRequest(user, {
    paperBagsQty: 0, mealBoxesQty: 0, drinkCupsQty: 0,
  }), /Select at least one/);
  await assert.rejects(service.createMerchantPackagingRequest(user, {
    paperBagsQty: -1, mealBoxesQty: 0, drinkCupsQty: 0,
  }), /whole numbers/);
});


test('rider delivery history is scoped to the authenticated rider and delivered orders', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) { calls.push({sql, params}); return [{id:'order-1', status:'delivered'}]; },
  });
  const result = await service.riderDeliveryHistory({id:'rider-1', role:'rider'});
  assert.equal(result.data[0].id, 'order-1');
  assert.deepEqual(calls[0].params, ['rider-1']);
  assert.match(calls[0].sql, /o\.rider_id = \$1/);
  assert.match(calls[0].sql, /o\.status = 'delivered'/);
});

test('admin packaging request status is validated before update', async () => {
  const service = new OperationsService({async query(){throw new Error('Database must not be called');}});
  await assert.rejects(service.adminUpdatePackagingRequest('admin-1', '11111111-1111-4111-8111-111111111111', 'invented'), /Unsupported packaging request status/);
});


test('rider can mark a picked-up order delivered only with its correct customer PIN', async () => {
  const { scryptSync } = await import('node:crypto');
  const salt = '0123456789abcdef0123456789abcdef';
  const hash = scryptSync('123456', salt, 64).toString('hex');
  const statements = [];
  const service = new OperationsService({
    async transaction(work) {
      return work({
        async query(sql, params = []) {
          statements.push({ sql, params });
          if (sql.includes('SELECT delivery_pin_hash')) return { rows: [{ delivery_pin_hash: salt + ':' + hash }] };
          if (sql.includes('UPDATE orders SET status')) return { rows: [{ id: params[0], status: 'delivered' }] };
          return { rows: [] };
        },
      });
    },
  });
  const result = await service.riderCompleteStep({ id: 'rider-1', role: 'rider' },
    '11111111-1111-4111-8111-111111111111', 'deliver', '123456');
  assert.equal(result.data.order.status, 'delivered');
  assert.ok(statements.some((entry) => entry.sql.includes('delivery_pin_hash')));
});

test('rider cannot complete delivery with an incorrect customer PIN', async () => {
  const { scryptSync } = await import('node:crypto');
  const salt = '0123456789abcdef0123456789abcdef';
  const hash = scryptSync('123456', salt, 64).toString('hex');
  const statements = [];
  const service = new OperationsService({
    async transaction(work) {
      return work({
        async query(sql) {
          statements.push(sql);
          if (sql.includes('SELECT delivery_pin_hash')) return { rows: [{ delivery_pin_hash: salt + ':' + hash }] };
          return { rows: [] };
        },
      });
    },
  });
  await assert.rejects(service.riderCompleteStep({ id: 'rider-1', role: 'rider' },
    '11111111-1111-4111-8111-111111111111', 'deliver', '000000'), /Incorrect delivery PIN/);
  assert.equal(statements.some((sql) => sql.includes('UPDATE orders SET status')), false);
});


test('admin finance summary reports delivered gross volume without labelling it platform revenue', async () => {
  const calls = [];
  const service = new OperationsService({
    async query(sql, params = []) { calls.push({sql, params}); return [{deliveredOrders:4,grossDeliveredTzs:'48000',deliveredFeesTzs:'6000',openOrders:2}]; },
  });
  const result = await service.adminFinanceSummary();
  assert.equal(result.data.deliveredOrders,4);
  assert.equal(result.data.grossDeliveredTzs,'48000');
  assert.match(calls[0].sql,/status = 'delivered'/);
  assert.match(calls[0].sql,/SUM\(total_tzs\)/);
});


test('merchant profile is scoped to the authenticated owner and returns owned branches', async () => {
  const calls=[];
  const service=new OperationsService({async query(sql,params=[]){calls.push({sql,params});if(sql.includes('FROM merchants'))return [{id:'merchant-1',displayName:'MealGo Cafe'}];return [{id:'branch-1',name:'Town'}];}});
  const result=await service.merchantProfile({id:'owner-1',role:'merchant'});
  assert.equal(result.data.merchant.displayName,'MealGo Cafe');
  assert.equal(result.data.branches[0].name,'Town');
  assert.deepEqual(calls.map(c=>c.params),[['owner-1'],['merchant-1']]);
});

test('merchant branch availability update checks branch ownership', async () => {
  const calls=[];
  const service=new OperationsService({async query(sql,params=[]){calls.push({sql,params});return [{id:'branch-1',isOpen:true}];}});
  const result=await service.setMerchantBranchOpen({id:'owner-1',role:'merchant'},'11111111-1111-4111-8111-111111111111',true);
  assert.equal(result.data.isOpen,true);
  assert.match(calls[0].sql,/merchant.owner_account_id = \$2/);
  assert.deepEqual(calls[0].params,['11111111-1111-4111-8111-111111111111','owner-1',true]);
});


test('rider profile returns only the authenticated rider profile', async () => {
  const calls=[];
  const service=new OperationsService({async query(sql,params=[]){calls.push({sql,params});return [{id:'rider-1',fullName:'Rider One',verificationStatus:'approved',isAvailable:true}];}});
  const result=await service.riderProfile({id:'rider-1',role:'rider'});
  assert.equal(result.data.verificationStatus,'approved');
  assert.deepEqual(calls[0].params,['rider-1']);
  assert.match(calls[0].sql,/account.id = \$1 AND account.role = 'rider'/);
});


test('admin audit log list uses a bounded limit and newest-first ordering', async () => {
  const calls=[];
  const service=new OperationsService({async query(sql,params=[]){calls.push({sql,params});return [{id:1,action:'merchant.verification_changed'}];}});
  const result=await service.adminAuditLogs(500);
  assert.equal(result.data[0].action,'merchant.verification_changed');
  assert.deepEqual(calls[0].params,[100]);
  assert.match(calls[0].sql,/ORDER BY log.created_at DESC/);
});


test('merchant branch hours require seven unique weekdays', async () => {
  const service = new OperationsService({ async transaction() { throw new Error('Database must not be called'); } });
  const user = { id: 'owner-1', role: 'merchant' };
  const branchId = '11111111-1111-4111-8111-111111111111';
  await assert.rejects(service.updateMerchantBranchHours(user, branchId, []), /seven weekdays/);
  const duplicate = Array.from({ length: 7 }, (_, i) => ({
    weekday: i === 6 ? 5 : i, opensAt: '08:00', closesAt: '22:00', isClosed: false,
  }));
  await assert.rejects(service.updateMerchantBranchHours(user, branchId, duplicate), /weekday 0–6/);
});

test('merchant branch hours replace the schedule only for an owned branch', async () => {
  const statements = [];
  const service = new OperationsService({
    async transaction(work) {
      return work({
        async query(sql, params = []) {
          statements.push({ sql, params });
          if (sql.includes('SELECT branch.id')) return { rows: [{ id: 'branch-1' }] };
          return { rows: [] };
        },
      });
    },
  });
  const hours = Array.from({ length: 7 }, (_, weekday) => ({
    weekday, opensAt: '08:00', closesAt: '22:00', isClosed: weekday === 0,
  }));
  const result = await service.updateMerchantBranchHours(
    { id: 'owner-1', role: 'merchant' }, '11111111-1111-4111-8111-111111111111', hours,
  );
  assert.equal(result.data.hours.length, 7);
  assert.equal(statements.filter((entry) => entry.sql.includes('INSERT INTO merchant_branch_hours')).length, 7);
  assert.ok(statements.some((entry) => entry.sql.includes('DELETE FROM merchant_branch_hours')));
});
