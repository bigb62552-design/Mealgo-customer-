import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { randomBytes, randomInt, randomUUID, scryptSync } from 'node:crypto';
import { DatabaseService } from '../database/database.service';
import { CreateCustomerOrderDto } from './create-order.dto';

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

@Injectable()
export class OrdersService {
  constructor(private readonly db: DatabaseService) {}

  async createForCustomer(customerId: string, input: CreateCustomerOrderDto) {
    if (!UUID_PATTERN.test(input.branchId)) throw new BadRequestException('Invalid branch');
    const quantities = new Map<string, number>();
    for (const item of input.items) {
      if (!UUID_PATTERN.test(item.mealId) || !Number.isInteger(item.quantity) || item.quantity < 1 || item.quantity > 99) {
        throw new BadRequestException('Invalid order item');
      }
      quantities.set(item.mealId, (quantities.get(item.mealId) ?? 0) + item.quantity);
    }
    if ([...quantities.values()].some((quantity) => quantity > 99)) {
      throw new BadRequestException('Combined meal quantity cannot exceed 99');
    }

    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [customerId]);
      const meals = await client.query<{ id: string; name: string; price_tzs: string; branch_id: string }>(
        "SELECT m.id, m.name, m.price_tzs::text, m.branch_id " +
        "FROM meals m JOIN merchant_branches b ON b.id = m.branch_id " +
        "JOIN merchants merchant ON merchant.id = b.merchant_id " +
        "WHERE m.id = ANY($1::uuid[]) AND m.branch_id = $2 " +
        "AND m.is_available = true AND b.is_open = true AND merchant.verification_status = 'approved' FOR SHARE OF m, b",
        [[...quantities.keys()], input.branchId],
      );
      const mealRows = meals.rows;
      if (mealRows.length !== quantities.size) {
        throw new BadRequestException('One or more meals are unavailable at this branch');
      }

      const subtotal = mealRows.reduce(
        (sum, meal) => sum + BigInt(meal.price_tzs) * BigInt(quantities.get(meal.id)!),
        0n,
      );
      const deliveryFee = Number(process.env.DEFAULT_DELIVERY_FEE_TZS ?? '0');
      if (!Number.isSafeInteger(deliveryFee) || deliveryFee < 0) {
        throw new Error('DEFAULT_DELIVERY_FEE_TZS must be a non-negative integer');
      }
      const total = subtotal + BigInt(deliveryFee);
      const orderId = randomUUID();
      const deliveryPin = randomInt(100000, 1000000).toString();
      const deliveryPinSalt = randomBytes(16).toString('hex');
      const deliveryPinHash = deliveryPinSalt + ':' + scryptSync(deliveryPin, deliveryPinSalt, 64).toString('hex');
      const orderNumber = 'MG-' + randomUUID().replace(/-/g, '').slice(0, 20).toUpperCase();
      const addressSnapshot = {
        recipientName: input.deliveryAddress.recipientName.trim(),
        recipientPhone: input.deliveryAddress.recipientPhone.trim(),
        addressText: input.deliveryAddress.addressText.trim(),
        landmark: input.deliveryAddress.landmark?.trim() || null,
      };

      const created = await client.query(
        "INSERT INTO orders (id, order_number, customer_id, branch_id, status, " +
        "delivery_address_snapshot, subtotal_tzs, delivery_fee_tzs, discount_tzs, tax_tzs, total_tzs, customer_note, delivery_pin_hash) " +
        "VALUES ($1, $2, $3, $4, 'pending_confirmation', $5::jsonb, $6, $7, 0, 0, $8, $9, $10) " +
        'RETURNING id, order_number AS "orderNumber", status, subtotal_tzs AS "subtotalTzs", ' +
        'delivery_fee_tzs AS "deliveryFeeTzs", total_tzs AS "totalTzs", created_at AS "createdAt"',
        [orderId, orderNumber, customerId, input.branchId, JSON.stringify(addressSnapshot),
          subtotal.toString(), deliveryFee, total.toString(), input.customerNote?.trim() || null, deliveryPinHash],
      );

      for (const meal of mealRows) {
        const quantity = quantities.get(meal.id)!;
        const lineTotal = BigInt(meal.price_tzs) * BigInt(quantity);
        await client.query(
          'INSERT INTO order_items (order_id, meal_id, meal_name_snapshot, unit_price_tzs, quantity, line_total_tzs) ' +
          'VALUES ($1, $2, $3, $4, $5, $6)',
          [orderId, meal.id, meal.name, meal.price_tzs, quantity, lineTotal.toString()],
        );
      }
      return { data: { order: created.rows[0], deliveryPin, items: mealRows.map((meal) => ({
        mealId: meal.id, mealName: meal.name, unitPriceTzs: meal.price_tzs,
        quantity: quantities.get(meal.id),
        lineTotalTzs: (BigInt(meal.price_tzs) * BigInt(quantities.get(meal.id)!)).toString(),
      })) } };
    });
  }

  async listForCustomer(customerId: string, page: number, limit: number) {
    const offset = (page - 1) * limit;
    const [items, count] = await Promise.all([
      this.db.query(
        `SELECT o.id, o.order_number AS "orderNumber", o.status,
                o.total_tzs AS "totalTzs", o.created_at AS "createdAt",
                m.display_name AS "merchantName", b.name AS "branchName",
                COUNT(oi.id)::int AS "itemCount"
         FROM orders o
         JOIN merchant_branches b ON b.id = o.branch_id
         JOIN merchants m ON m.id = b.merchant_id
         LEFT JOIN order_items oi ON oi.order_id = o.id
         WHERE o.customer_id = $1
         GROUP BY o.id, m.display_name, b.name
         ORDER BY o.created_at DESC, o.id DESC
         LIMIT $2 OFFSET $3`,
        [customerId, limit, offset],
      ),
      this.db.query<{ total: string }>(
        'SELECT COUNT(*)::text AS total FROM orders WHERE customer_id = $1',
        [customerId],
      ),
    ]);
    const total = Number(count[0]?.total ?? 0);
    return { data: { items, page, limit, total, totalPages: total === 0 ? 0 : Math.ceil(total / limit) } };
  }

  async getForCustomer(customerId: string, orderId: string) {
    if (!UUID_PATTERN.test(orderId)) throw new NotFoundException('Order not found');
    const orders = await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.delivery_address_snapshot AS "deliveryAddress",
              o.subtotal_tzs AS "subtotalTzs", o.delivery_fee_tzs AS "deliveryFeeTzs",
              o.discount_tzs AS "discountTzs", o.tax_tzs AS "taxTzs",
              o.total_tzs AS "totalTzs", o.customer_note AS "customerNote",
              o.scheduled_for AS "scheduledFor", o.created_at AS "createdAt",
              m.display_name AS "merchantName", b.name AS "branchName"
       FROM orders o
       JOIN merchant_branches b ON b.id = o.branch_id
       JOIN merchants m ON m.id = b.merchant_id
       WHERE o.customer_id = $1 AND o.id = $2::uuid`,
      [customerId, orderId],
    );
    if (!orders[0]) throw new NotFoundException('Order not found');
    const [items, statusHistory] = await Promise.all([
      this.db.query(
        `SELECT id, meal_id AS "mealId", meal_name_snapshot AS "mealName",
                unit_price_tzs AS "unitPriceTzs", quantity, line_total_tzs AS "lineTotalTzs"
         FROM order_items WHERE order_id = $1 ORDER BY id ASC`,
        [orderId],
      ),
      this.db.query(
        `SELECT old_status AS "oldStatus", new_status AS "newStatus", note, created_at AS "createdAt"
         FROM order_status_history WHERE order_id = $1 ORDER BY created_at ASC, id ASC`,
        [orderId],
      ),
    ]);
    return { data: { order: orders[0], items, statusHistory } };
  }

  async cancelForCustomer(customerId: string, orderId: string) {
    if (!UUID_PATTERN.test(orderId)) throw new NotFoundException('Order not found');

    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [customerId]);
      const result = await client.query<{ id: string; status: string }>(
        'SELECT id, status FROM orders WHERE id = $1::uuid AND customer_id = $2 FOR UPDATE',
        [orderId, customerId],
      );
      const order = result.rows[0];
      if (!order) throw new NotFoundException('Order not found');

      // Customers may cancel only before the merchant starts preparing the order.
      if (!['pending_confirmation', 'confirmed'].includes(order.status)) {
        throw new ConflictException('This order can no longer be cancelled');
      }

      const updated = await client.query(
        "UPDATE orders SET status = 'cancelled' WHERE id = $1::uuid " +
        'RETURNING id, order_number AS "orderNumber", status, updated_at AS "updatedAt"',
        [orderId],
      );
      return { data: { order: updated.rows[0], cancellation: 'cancelled' } };
    });
  }

}
