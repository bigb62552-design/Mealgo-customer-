import { Injectable, NotFoundException } from '@nestjs/common';
import { DatabaseService } from '../database/database.service';

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

@Injectable()
export class OrdersService {
  constructor(private readonly db: DatabaseService) {}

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
    return {
      data: {
        items,
        page,
        limit,
        total,
        totalPages: total === 0 ? 0 : Math.ceil(total / limit),
      },
    };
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
                unit_price_tzs AS "unitPriceTzs", quantity,
                line_total_tzs AS "lineTotalTzs"
         FROM order_items WHERE order_id = $1 ORDER BY id ASC`,
        [orderId],
      ),
      this.db.query(
        `SELECT old_status AS "oldStatus", new_status AS "newStatus",
                note, created_at AS "createdAt"
         FROM order_status_history WHERE order_id = $1
         ORDER BY created_at ASC, id ASC`,
        [orderId],
      ),
    ]);
    return { data: { order: orders[0], items, statusHistory } };
  }
}
