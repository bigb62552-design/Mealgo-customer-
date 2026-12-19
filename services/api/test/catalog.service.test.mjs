import test from 'node:test';
import assert from 'node:assert/strict';
import { CatalogService } from '../dist/catalog/catalog.service.js';

test('catalog search returns page metadata and parameterizes filters', async () => {
  const calls = [];
  const database = {
    async query(sql, parameters = []) {
      calls.push({ sql, parameters });
      if (sql.includes('COUNT(*)')) return [{ total: '41' }];
      return [{ id: 'meal-1', name: 'Pilau', price_tzs: '8000' }];
    },
  };
  const catalog = new CatalogService(database);
  const result = await catalog.searchMeals({
    query: 'pilau',
    categoryId: '11111111-1111-4111-8111-111111111111',
    branchId: '22222222-2222-4222-8222-222222222222',
    page: 3,
    limit: 20,
  });

  assert.equal(calls.length, 2);
  assert.deepEqual(calls[0].parameters, [
    '%pilau%',
    '11111111-1111-4111-8111-111111111111',
    '22222222-2222-4222-8222-222222222222',
  ]);
  assert.deepEqual(calls[1].parameters, [
    '%pilau%',
    '11111111-1111-4111-8111-111111111111',
    '22222222-2222-4222-8222-222222222222',
    20,
    40,
  ]);
  assert.equal(result.page, 3);
  assert.equal(result.limit, 20);
  assert.equal(result.total, 41);
  assert.equal(result.totalPages, 3);
  assert.equal(result.items.length, 1);
  assert.match(calls[1].sql, /LIMIT \$4 OFFSET \$5/);
  assert.ok(!calls[1].sql.includes('pilau'));
});

test('catalog search supports category-only filters without placeholder gaps', async () => {
  const calls = [];
  const database = {
    async query(sql, parameters = []) {
      calls.push({ sql, parameters });
      return sql.includes('COUNT(*)') ? [{ total: '0' }] : [];
    },
  };
  const catalog = new CatalogService(database);
  const result = await catalog.searchMeals({
    categoryId: '11111111-1111-4111-8111-111111111111',
    page: 1,
    limit: 10,
  });

  assert.deepEqual(calls[0].parameters, ['11111111-1111-4111-8111-111111111111']);
  assert.deepEqual(calls[1].parameters, ['11111111-1111-4111-8111-111111111111', 10, 0]);
  assert.match(calls[1].sql, /m\.category_id = \$1/);
  assert.match(calls[1].sql, /LIMIT \$2 OFFSET \$3/);
  assert.equal(result.totalPages, 0);
  assert.deepEqual(result.items, []);
});

test('catalog categories and merchants use active availability filters', async () => {
  const calls = [];
  const database = {
    async query(sql, parameters = []) {
      calls.push({ sql, parameters });
      return [];
    },
  };
  const catalog = new CatalogService(database);
  await catalog.getCategories();
  await catalog.getMerchants(15);

  assert.match(calls[0].sql, /is_active = true/);
  assert.deepEqual(calls[0].parameters, []);
  assert.match(calls[1].sql, /b\.is_open = true/);
  assert.match(calls[1].sql, /m\.is_available = true/);
  assert.deepEqual(calls[1].parameters, [15]);
});
