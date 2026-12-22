import { ForbiddenException, Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { DatabaseService } from '../database/database.service';
import { scryptSync, timingSafeEqual } from 'node:crypto';
import { AuthenticatedAccount } from '../auth/jwt-auth.guard';

@Injectable()
export class OperationsService {
  constructor(private readonly db: DatabaseService) {}

  async merchantOrders(user: AuthenticatedAccount, status?: string) {
    const rows = await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.total_tzs AS "totalTzs", o.created_at AS "createdAt",
              o.delivery_address_snapshot AS "deliveryAddress",
              b.id AS "branchId", b.name AS "branchName",
              COUNT(oi.id)::int AS "itemCount"
       FROM orders o
       JOIN merchant_branches b ON b.id = o.branch_id
       JOIN merchants m ON m.id = b.merchant_id
       LEFT JOIN order_items oi ON oi.order_id = o.id
       WHERE m.owner_account_id = $1 AND ($2::text IS NULL OR o.status::text = $2)
       GROUP BY o.id, b.id, b.name
       ORDER BY o.created_at ASC LIMIT 100`,
      [user.id, status ?? null],
    );
    return { data: rows };
  }

  async merchantOrderDetail(user: AuthenticatedAccount, orderId: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) throw new NotFoundException('Order not found');
    const rows = await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.total_tzs AS "totalTzs", o.delivery_address_snapshot AS "deliveryAddress",
              o.customer_note AS "customerNote", b.name AS "branchName"
       FROM orders o JOIN merchant_branches b ON b.id = o.branch_id
       JOIN merchants m ON m.id = b.merchant_id
       WHERE m.owner_account_id = $1 AND o.id = $2::uuid`,
      [user.id, orderId],
    );
    if (!rows[0]) throw new NotFoundException('Order not found');
    const items = await this.db.query(
      'SELECT meal_name_snapshot AS "mealName", unit_price_tzs AS "unitPriceTzs", quantity, line_total_tzs AS "lineTotalTzs" FROM order_items WHERE order_id = $1',
      [orderId],
    );
    return { data: { order: rows[0], items } };
  }

  async merchantTransition(user: AuthenticatedAccount, orderId: string, action: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) throw new NotFoundException('Order not found');
    const transitions: Record<string, string> = {
      accept: 'accepted', prepare: 'preparing', ready: 'ready_for_pickup',
      reject: 'rejected', confirm: 'confirmed',
    };
    const next = transitions[action];
    if (!next) throw new BadRequestException('Unsupported merchant action');
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [user.id]);
      const result = await client.query(
        `UPDATE orders o SET status = $3::order_status
         FROM merchant_branches b, merchants m
         WHERE o.id = $1::uuid AND o.branch_id = b.id AND b.merchant_id = m.id
           AND m.owner_account_id = $2
           AND ((o.status = 'pending_confirmation' AND $3 IN ('confirmed','accepted','rejected'))
             OR (o.status = 'confirmed' AND $3 IN ('accepted','rejected'))
             OR (o.status = 'accepted' AND $3 = 'preparing')
             OR (o.status = 'preparing' AND $3 = 'ready_for_pickup'))
         RETURNING o.id, o.order_number AS "orderNumber", o.status`,
        [orderId, user.id, next],
      );
      if (!result.rows[0]) throw new BadRequestException('Order not found, not yours, or action is invalid for its current status');
      return { data: { order: result.rows[0] } };
    });
  }



  async merchantProfile(user: AuthenticatedAccount) {
    const merchants = await this.db.query(
      `SELECT id, display_name AS "displayName", description,
              logo_url AS "logoUrl", verification_status AS "verificationStatus"
       FROM merchants WHERE owner_account_id = $1 ORDER BY created_at ASC LIMIT 1`,
      [user.id],
    );
    if (!merchants[0]) throw new NotFoundException('Merchant profile not found');
    const branches = await this.db.query(
      `SELECT id, name, address_text AS "addressText", phone, is_open AS "isOpen"
       FROM merchant_branches WHERE merchant_id = $1 ORDER BY name`,
      [merchants[0].id],
    );
    return { data: { merchant: merchants[0], branches } };
  }

  async updateMerchantProfile(user: AuthenticatedAccount, input: {
    displayName?: string; description?: string | null; logoUrl?: string | null;
  }) {
    if (input.displayName !== undefined && (!input.displayName.trim() || input.displayName.trim().length > 160)) {
      throw new BadRequestException('Business name must be 1–160 characters');
    }
    if (input.description !== undefined && (input.description?.length ?? 0) > 2000) {
      throw new BadRequestException('Description cannot exceed 2000 characters');
    }
    if (input.logoUrl && !/^https:\/\//i.test(input.logoUrl.trim())) {
      throw new BadRequestException('logoUrl must use HTTPS');
    }
    const rows = await this.db.query(
      `UPDATE merchants SET
         display_name = COALESCE($2, display_name),
         description = CASE WHEN $3::boolean THEN $4 ELSE description END,
         logo_url = CASE WHEN $5::boolean THEN $6 ELSE logo_url END
       WHERE owner_account_id = $1
       RETURNING id, display_name AS "displayName", description,
                 logo_url AS "logoUrl", verification_status AS "verificationStatus"`,
      [user.id, input.displayName?.trim() ?? null, input.description !== undefined,
       input.description?.trim() ?? null, input.logoUrl !== undefined, input.logoUrl?.trim() ?? null],
    );
    if (!rows[0]) throw new NotFoundException('Merchant profile not found');
    return { data: rows[0] };
  }

  async setMerchantBranchOpen(user: AuthenticatedAccount, branchId: string, isOpen: boolean) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(branchId)) {
      throw new NotFoundException('Merchant branch not found');
    }
    if (typeof isOpen !== 'boolean') throw new BadRequestException('isOpen must be boolean');
    const rows = await this.db.query(
      `UPDATE merchant_branches branch SET is_open = $3
       FROM merchants merchant
       WHERE branch.id = $1::uuid AND branch.merchant_id = merchant.id
         AND merchant.owner_account_id = $2
       RETURNING branch.id, branch.name, branch.is_open AS "isOpen"`,
      [branchId, user.id, isOpen],
    );
    if (!rows[0]) throw new NotFoundException('Merchant branch not found');
    return { data: rows[0] };
  }


  async merchantBranchHours(user: AuthenticatedAccount, branchId: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(branchId)) {
      throw new NotFoundException('Merchant branch not found');
    }
    const owned = await this.db.query(
      `SELECT branch.id FROM merchant_branches branch
       JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE branch.id = $1::uuid AND merchant.owner_account_id = $2`,
      [branchId, user.id],
    );
    if (!owned[0]) throw new NotFoundException('Merchant branch not found');
    const hours = await this.db.query(
      `SELECT weekday, to_char(opens_at, 'HH24:MI') AS "opensAt",
              to_char(closes_at, 'HH24:MI') AS "closesAt", is_closed AS "isClosed"
       FROM merchant_branch_hours WHERE branch_id = $1::uuid ORDER BY weekday`,
      [branchId],
    );
    return { data: { branchId, hours } };
  }

  async updateMerchantBranchHours(user: AuthenticatedAccount, branchId: string, hours: Array<{
    weekday: number; opensAt: string; closesAt: string; isClosed: boolean;
  }>) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(branchId)) {
      throw new NotFoundException('Merchant branch not found');
    }
    if (!Array.isArray(hours) || hours.length !== 7) throw new BadRequestException('Provide opening hours for all seven weekdays');
    const seen = new Set<number>();
    for (const item of hours) {
      if (!Number.isInteger(item.weekday) || item.weekday < 0 || item.weekday > 6 || seen.has(item.weekday)) {
        throw new BadRequestException('Each weekday 0–6 must appear exactly once');
      }
      seen.add(item.weekday);
      if (typeof item.isClosed !== 'boolean' || !/^([01]\d|2[0-3]):[0-5]\d$/.test(item.opensAt) || !/^([01]\d|2[0-3]):[0-5]\d$/.test(item.closesAt)) {
        throw new BadRequestException('Opening and closing times must use HH:mm');
      }
      if (!item.isClosed && item.opensAt === item.closesAt) throw new BadRequestException('Opening and closing times cannot be equal');
    }
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [user.id]);
      const owned = await client.query(
        `SELECT branch.id FROM merchant_branches branch
         JOIN merchants merchant ON merchant.id = branch.merchant_id
         WHERE branch.id = $1::uuid AND merchant.owner_account_id = $2 FOR UPDATE`,
        [branchId, user.id],
      );
      if (!owned.rows[0]) throw new NotFoundException('Merchant branch not found');
      await client.query('DELETE FROM merchant_branch_hours WHERE branch_id = $1::uuid', [branchId]);
      for (const item of hours) {
        await client.query(
          `INSERT INTO merchant_branch_hours (branch_id, weekday, opens_at, closes_at, is_closed)
           VALUES ($1::uuid, $2, $3::time, $4::time, $5)`,
          [branchId, item.weekday, item.opensAt, item.closesAt, item.isClosed],
        );
      }
      return { data: { branchId, hours } };
    });
  }

  async merchantBranches(user: AuthenticatedAccount) {
    return { data: await this.db.query(
      `SELECT branch.id, branch.name
       FROM merchant_branches branch
       JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE merchant.owner_account_id = $1
       ORDER BY branch.name
       LIMIT 100`,
      [user.id],
    ) };
  }

  async merchantMeals(user: AuthenticatedAccount) {
    return { data: await this.db.query(
      `SELECT meal.id, meal.name, meal.description, meal.image_url AS "imageUrl",
              meal.price_tzs AS "priceTzs", meal.is_available AS "isAvailable",
              meal.category_id AS "categoryId", meal.branch_id AS "branchId",
              branch.name AS "branchName"
       FROM meals meal
       JOIN merchant_branches branch ON branch.id = meal.branch_id
       JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE merchant.owner_account_id = $1
       ORDER BY branch.name, meal.name
       LIMIT 500`,
      [user.id],
    ) };
  }

  async createMerchantMeal(user: AuthenticatedAccount, input: {
    branchId: string; categoryId?: string | null; name: string;
    description?: string | null; imageUrl?: string | null; priceTzs: number;
  }) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(input.branchId)) throw new BadRequestException('Valid branchId is required');
    const name = input.name?.trim();
    if (!name || name.length > 160) throw new BadRequestException('Meal name must be 1–160 characters');
    if (!Number.isSafeInteger(input.priceTzs) || input.priceTzs < 0) throw new BadRequestException('priceTzs must be a non-negative whole TZS amount');
    if (input.categoryId && !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(input.categoryId)) throw new BadRequestException('Invalid categoryId');
    const rows = await this.db.query(
      `INSERT INTO meals (branch_id, category_id, name, description, image_url, price_tzs)
       SELECT branch.id, $3::uuid, $4, $5, $6, $7
       FROM merchant_branches branch JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE branch.id = $1::uuid AND merchant.owner_account_id = $2
       RETURNING id, branch_id AS "branchId", category_id AS "categoryId",
                 name, description, image_url AS "imageUrl", price_tzs AS "priceTzs",
                 is_available AS "isAvailable"`,
      [input.branchId, user.id, input.categoryId ?? null, name, input.description?.trim() || null, input.imageUrl?.trim() || null, input.priceTzs],
    );
    if (!rows[0]) throw new NotFoundException('Merchant branch not found');
    return { data: rows[0] };
  }

  async updateMerchantMeal(user: AuthenticatedAccount, mealId: string, input: {
    name?: string; description?: string | null; imageUrl?: string | null; priceTzs?: number; categoryId?: string | null;
  }) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(mealId)) throw new NotFoundException('Meal not found');
    if (input.name !== undefined && (!input.name.trim() || input.name.trim().length > 160)) throw new BadRequestException('Meal name must be 1–160 characters');
    if (input.priceTzs !== undefined && (!Number.isSafeInteger(input.priceTzs) || input.priceTzs < 0)) throw new BadRequestException('priceTzs must be a non-negative whole TZS amount');
    if (input.categoryId && !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(input.categoryId)) throw new BadRequestException('Invalid categoryId');
    const rows = await this.db.query(
      `UPDATE meals meal SET
         name = COALESCE($3, meal.name),
         description = CASE WHEN $4::boolean THEN $5 ELSE meal.description END,
         image_url = CASE WHEN $6::boolean THEN $7 ELSE meal.image_url END,
         price_tzs = COALESCE($8, meal.price_tzs),
         category_id = CASE WHEN $9::boolean THEN $10::uuid ELSE meal.category_id END,
         updated_at = now()
       FROM merchant_branches branch JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE meal.id = $1::uuid AND meal.branch_id = branch.id AND merchant.owner_account_id = $2
       RETURNING meal.id, meal.name, meal.description, meal.image_url AS "imageUrl",
                 meal.price_tzs AS "priceTzs", meal.category_id AS "categoryId",
                 meal.is_available AS "isAvailable"`,
      [mealId, user.id, input.name?.trim() ?? null, input.description !== undefined, input.description?.trim() ?? null,
       input.imageUrl !== undefined, input.imageUrl?.trim() ?? null, input.priceTzs ?? null,
       input.categoryId !== undefined, input.categoryId ?? null],
    );
    if (!rows[0]) throw new NotFoundException('Meal not found');
    return { data: rows[0] };
  }

  async setMerchantMealAvailability(user: AuthenticatedAccount, mealId: string, available: boolean) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(mealId)) throw new NotFoundException('Meal not found');
    if (typeof available !== 'boolean') throw new BadRequestException('isAvailable must be boolean');
    const rows = await this.db.query(
      `UPDATE meals meal SET is_available = $3, updated_at = now()
       FROM merchant_branches branch JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE meal.id = $1::uuid AND meal.branch_id = branch.id AND merchant.owner_account_id = $2
       RETURNING meal.id, meal.is_available AS "isAvailable"`,
      [mealId, user.id, available],
    );
    if (!rows[0]) throw new NotFoundException('Meal not found');
    return { data: rows[0] };
  }


  async merchantPackagingRequests(user: AuthenticatedAccount) {
    return { data: await this.db.query(
      `SELECT request.id, request.status, request.paper_bags_qty AS "paperBagsQty",
              request.meal_boxes_qty AS "mealBoxesQty", request.drink_cups_qty AS "drinkCupsQty",
              request.merchant_note AS "merchantNote", request.created_at AS "createdAt",
              request.updated_at AS "updatedAt", branch.name AS "branchName"
       FROM merchant_packaging_requests request
       JOIN merchants merchant ON merchant.id = request.merchant_id
       LEFT JOIN merchant_branches branch ON branch.id = request.branch_id
       WHERE merchant.owner_account_id = $1
       ORDER BY request.created_at DESC LIMIT 100`,
      [user.id],
    ) };
  }

  async createMerchantPackagingRequest(user: AuthenticatedAccount, input: {
    branchId?: string | null; paperBagsQty: number; mealBoxesQty: number;
    drinkCupsQty: number; merchantNote?: string | null;
  }) {
    const quantities = [input.paperBagsQty, input.mealBoxesQty, input.drinkCupsQty];
    if (quantities.some((value) => !Number.isSafeInteger(value) || value < 0 || value > 10000)) {
      throw new BadRequestException('Packaging quantities must be whole numbers between 0 and 10000');
    }
    if (quantities.every((value) => value === 0)) {
      throw new BadRequestException('Select at least one packaging type');
    }
    if (input.branchId && !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(input.branchId)) {
      throw new BadRequestException('Invalid branchId');
    }
    const note = input.merchantNote?.trim() || null;
    if (note && note.length > 1000) throw new BadRequestException('Merchant note cannot exceed 1000 characters');
    const rows = await this.db.query(
      `INSERT INTO merchant_packaging_requests
         (merchant_id, branch_id, requested_by, paper_bags_qty, meal_boxes_qty, drink_cups_qty, merchant_note)
       SELECT merchant.id, branch.id, $1, $3, $4, $5, $6
       FROM merchants merchant
       LEFT JOIN merchant_branches branch
         ON branch.id = $2::uuid AND branch.merchant_id = merchant.id
       WHERE merchant.owner_account_id = $1 AND ($2::uuid IS NULL OR branch.id IS NOT NULL)
       RETURNING id, status, paper_bags_qty AS "paperBagsQty",
                 meal_boxes_qty AS "mealBoxesQty", drink_cups_qty AS "drinkCupsQty",
                 merchant_note AS "merchantNote", created_at AS "createdAt"`,
      [user.id, input.branchId ?? null, ...quantities, note],
    );
    if (!rows[0]) throw new NotFoundException('Merchant or selected branch not found');
    return { data: rows[0] };
  }


  async riderProfile(user: AuthenticatedAccount) {
    const rows = await this.db.query(
      `SELECT account.id, account.full_name AS "fullName", account.phone_e164 AS "phoneE164",
              profile.transport_type AS "transportType",
              profile.vehicle_registration AS "vehicleRegistration",
              profile.is_available AS "isAvailable",
              profile.verification_status AS "verificationStatus"
       FROM accounts account
       JOIN rider_profiles profile ON profile.account_id = account.id
       WHERE account.id = $1 AND account.role = 'rider'
       LIMIT 1`,
      [user.id],
    );
    if (!rows[0]) throw new NotFoundException('Rider profile not found');
    return { data: rows[0] };
  }

  async riderAvailableOrders(user: AuthenticatedAccount) {
    const profile = await this.db.query("SELECT account_id FROM rider_profiles WHERE account_id = $1 AND verification_status = 'approved' AND is_available = true", [user.id]);
    if (!profile[0]) throw new ForbiddenException('Approved and available rider profile required');
    return { data: await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status, o.total_tzs AS "totalTzs",
              b.name AS "branchName", b.address_text AS "pickupAddress"
       FROM orders o JOIN merchant_branches b ON b.id = o.branch_id
       WHERE o.status = 'ready_for_pickup'
       ORDER BY o.created_at ASC LIMIT 50`,
    ) };
  }

  async riderMyOrders(user: AuthenticatedAccount) {
    return { data: await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status, o.total_tzs AS "totalTzs",
              o.delivery_address_snapshot AS "deliveryAddress", b.name AS "branchName",
              b.address_text AS "pickupAddress"
       FROM orders o JOIN merchant_branches b ON b.id = o.branch_id
       WHERE o.rider_id = $1 AND o.status IN ('rider_assigned','picked_up')
       ORDER BY o.updated_at DESC LIMIT 50`,
      [user.id],
    ) };
  }

  async riderClaim(user: AuthenticatedAccount, orderId: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) throw new NotFoundException('Order not found');
    return this.db.transaction(async (client) => {
      const profile = await client.query(
        "SELECT account_id FROM rider_profiles WHERE account_id = $1 AND verification_status = 'approved' AND is_available = true FOR UPDATE",
        [user.id],
      );
      if (!profile.rows[0]) throw new ForbiddenException('Approved and available rider profile required');
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [user.id]);
      const result = await client.query(
        `UPDATE orders SET rider_id = $2, status = 'rider_assigned'
         WHERE id = $1::uuid AND status = 'ready_for_pickup' AND rider_id IS NULL
         RETURNING id, order_number AS "orderNumber", status`,
        [orderId, user.id],
      );
      if (!result.rows[0]) throw new BadRequestException('Order is no longer available');
      return { data: { order: result.rows[0] } };
    });
  }

  async riderCompleteStep(user: AuthenticatedAccount, orderId: string, action: string, deliveryPin?: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) throw new NotFoundException('Order not found');
    const next = action === 'pickup' ? 'picked_up' : action === 'deliver' ? 'delivered' : null;
    if (!next) throw new BadRequestException('Unsupported rider action');
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [user.id]);
      if (next === 'delivered') {
        if (!deliveryPin || !/^\d{6}$/.test(deliveryPin)) throw new BadRequestException('A valid 6-digit customer delivery PIN is required');
        const pinRows = await client.query(
          "SELECT delivery_pin_hash FROM orders WHERE id = $1::uuid AND rider_id = $2 AND status = 'picked_up' FOR UPDATE",
          [orderId, user.id],
        );
        const encoded = pinRows.rows[0]?.delivery_pin_hash as string | undefined;
        const parts = encoded?.split(':') ?? [];
        const salt = parts[0]; const expectedHex = parts[1];
        if (!salt || !expectedHex) throw new BadRequestException('Delivery PIN is not configured for this order');
        const actual = scryptSync(deliveryPin, salt, 64);
        const expected = Buffer.from(expectedHex, 'hex');
        if (actual.length !== expected.length || !timingSafeEqual(actual, expected)) throw new BadRequestException('Incorrect delivery PIN');
      }
      const result = await client.query(
        `UPDATE orders SET status = $3::order_status
         WHERE id = $1::uuid AND rider_id = $2
           AND (($3 = 'picked_up' AND status = 'rider_assigned')
             OR ($3 = 'delivered' AND status = 'picked_up'))
         RETURNING id, order_number AS "orderNumber", status`,
        [orderId, user.id, next],
      );
      if (!result.rows[0]) throw new BadRequestException('Order not assigned to you or invalid delivery step');
      return { data: { order: result.rows[0] } };
    });
  }

  async riderAvailability(user: AuthenticatedAccount, available: boolean) {
    const rows = await this.db.query(
      `UPDATE rider_profiles SET is_available = $2, updated_at = now()
       WHERE account_id = $1 AND verification_status = 'approved'
       RETURNING account_id AS "riderId", is_available AS "isAvailable"`,
      [user.id, available],
    );
    if (!rows[0]) throw new ForbiddenException('Approved rider profile required');
    return { data: rows[0] };
  }


  async adminPackagingRequests(status?: string) {
    const allowed = ['submitted', 'reviewing', 'approved', 'fulfilled', 'rejected', 'cancelled'];
    if (status && !allowed.includes(status)) throw new BadRequestException('Invalid packaging status');
    return { data: await this.db.query(
      `SELECT request.id, request.status, request.paper_bags_qty AS "paperBagsQty",
              request.meal_boxes_qty AS "mealBoxesQty", request.drink_cups_qty AS "drinkCupsQty",
              request.merchant_note AS "merchantNote", request.created_at AS "createdAt",
              merchant.display_name AS "merchantName", branch.name AS "branchName"
       FROM merchant_packaging_requests request
       JOIN merchants merchant ON merchant.id = request.merchant_id
       LEFT JOIN merchant_branches branch ON branch.id = request.branch_id
       WHERE ($1::varchar IS NULL OR request.status = $1)
       ORDER BY request.created_at ASC LIMIT 200`,
      [status ?? null],
    ) };
  }

  async adminUpdatePackagingRequest(adminId: string, requestId: string, status: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(requestId)) {
      throw new NotFoundException('Packaging request not found');
    }
    if (!['reviewing', 'approved', 'fulfilled', 'rejected'].includes(status)) {
      throw new BadRequestException('Unsupported packaging request status');
    }
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [adminId]);
      const result = await client.query(
        `UPDATE merchant_packaging_requests
         SET status = $2, reviewed_by = CASE WHEN $2 IN ('approved','rejected') THEN $3::uuid ELSE reviewed_by END,
             reviewed_at = CASE WHEN $2 IN ('approved','rejected') THEN now() ELSE reviewed_at END,
             updated_at = now()
         WHERE id = $1::uuid AND status NOT IN ('fulfilled','rejected','cancelled')
         RETURNING id, status, updated_at AS "updatedAt"`,
        [requestId, status, adminId],
      );
      if (!result.rows[0]) throw new NotFoundException('Open packaging request not found');
      await client.query(
        `INSERT INTO admin_audit_logs (actor_account_id, action, entity_type, entity_id, metadata)
         VALUES ($1, 'packaging_request.status_changed', 'merchant_packaging_request', $2, $3::jsonb)`,
        [adminId, requestId, JSON.stringify({ status })],
      );
      return { data: result.rows[0] };
    });
  }

  async riderDeliveryHistory(user: AuthenticatedAccount) {
    return { data: await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.total_tzs AS "orderTotalTzs", o.updated_at AS "completedAt",
              merchant.display_name AS "merchantName", branch.name AS "branchName"
       FROM orders o
       JOIN merchant_branches branch ON branch.id = o.branch_id
       JOIN merchants merchant ON merchant.id = branch.merchant_id
       WHERE o.rider_id = $1 AND o.status = 'delivered'
       ORDER BY o.updated_at DESC LIMIT 100`,
      [user.id],
    ) };
  }


  async adminFinanceSummary() {
    const rows = await this.db.query(
      `SELECT
         COUNT(*) FILTER (WHERE status = 'delivered')::int AS "deliveredOrders",
         COALESCE(SUM(total_tzs) FILTER (WHERE status = 'delivered'), 0)::text AS "grossDeliveredTzs",
         COALESCE(SUM(delivery_fee_tzs) FILTER (WHERE status = 'delivered'), 0)::text AS "deliveredFeesTzs",
         COUNT(*) FILTER (WHERE status NOT IN ('delivered','rejected','cancelled'))::int AS "openOrders",
         COUNT(*) FILTER (WHERE status = 'delivered' AND created_at >= date_trunc('day', now()))::int AS "deliveredToday",
         COALESCE(SUM(total_tzs) FILTER (WHERE status = 'delivered' AND created_at >= date_trunc('day', now())), 0)::text AS "grossDeliveredTodayTzs"
       FROM orders`,
    );
    return { data: rows[0] ?? {} };
  }

  async adminOverview() {
    const rows = await this.db.query(
      `SELECT
        (SELECT COUNT(*)::int FROM accounts WHERE role = 'customer') AS customers,
        (SELECT COUNT(*)::int FROM merchants) AS merchants,
        (SELECT COUNT(*)::int FROM rider_profiles) AS riders,
        (SELECT COUNT(*)::int FROM orders WHERE status NOT IN ('delivered','rejected','cancelled')) AS activeOrders,
        (SELECT COUNT(*)::int FROM orders WHERE created_at >= now() - interval '24 hours') AS ordersLast24Hours,
        (SELECT COALESCE(SUM(total_tzs),0)::text FROM orders WHERE status = 'delivered' AND created_at >= date_trunc('day', now())) AS deliveredValueToday`,
    );
    return { data: rows[0] ?? {} };
  }

  async adminOrders() {
    return { data: await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.total_tzs AS "totalTzs", o.created_at AS "createdAt",
              customer.full_name AS "customerName", merchant.display_name AS "merchantName",
              rider.full_name AS "riderName"
       FROM orders o
       JOIN accounts customer ON customer.id = o.customer_id
       JOIN merchant_branches b ON b.id = o.branch_id
       JOIN merchants merchant ON merchant.id = b.merchant_id
       LEFT JOIN accounts rider ON rider.id = o.rider_id
       ORDER BY o.created_at DESC LIMIT 200`,
    ) };
  }

  async adminOrderDetail(orderId: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) {
      throw new NotFoundException('Order not found');
    }
    const orders = await this.db.query(
      `SELECT o.id, o.order_number AS "orderNumber", o.status,
              o.delivery_address_snapshot AS "deliveryAddress",
              o.subtotal_tzs AS "subtotalTzs", o.delivery_fee_tzs AS "deliveryFeeTzs",
              o.discount_tzs AS "discountTzs", o.tax_tzs AS "taxTzs",
              o.total_tzs AS "totalTzs", o.customer_note AS "customerNote",
              o.scheduled_for AS "scheduledFor", o.created_at AS "createdAt",
              o.updated_at AS "updatedAt",
              customer.full_name AS "customerName", customer.phone_e164 AS "customerPhone",
              merchant.display_name AS "merchantName", branch.name AS "branchName",
              rider.full_name AS "riderName", rider.phone_e164 AS "riderPhone"
       FROM orders o
       JOIN accounts customer ON customer.id = o.customer_id
       JOIN merchant_branches branch ON branch.id = o.branch_id
       JOIN merchants merchant ON merchant.id = branch.merchant_id
       LEFT JOIN accounts rider ON rider.id = o.rider_id
       WHERE o.id = $1::uuid`,
      [orderId],
    );
    if (!orders[0]) throw new NotFoundException('Order not found');
    const [items, statusHistory, payments] = await Promise.all([
      this.db.query(
        `SELECT id, meal_name_snapshot AS "mealName",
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
      this.db.query(
        `SELECT id, method, status, amount_tzs AS "amountTzs",
                provider, provider_reference AS "providerReference",
                paid_at AS "paidAt", created_at AS "createdAt"
         FROM payments WHERE order_id = $1 ORDER BY created_at DESC`,
        [orderId],
      ),
    ]);
    return { data: { order: orders[0], items, statusHistory, payments } };
  }

  async adminPendingVerifications() {
    const [merchants, riders] = await Promise.all([
      this.db.query(
        `SELECT m.id, m.display_name AS "displayName", a.phone_e164 AS phone,
                m.verification_status AS "verificationStatus", m.created_at AS "createdAt"
         FROM merchants m JOIN accounts a ON a.id = m.owner_account_id
         WHERE m.verification_status = 'pending'
         ORDER BY m.created_at ASC LIMIT 100`,
      ),
      this.db.query(
        `SELECT rp.account_id AS id, a.full_name AS "fullName", a.phone_e164 AS phone,
                rp.transport_type AS "transportType", rp.vehicle_registration AS "vehicleRegistration",
                rp.verification_status AS "verificationStatus", rp.created_at AS "createdAt"
         FROM rider_profiles rp JOIN accounts a ON a.id = rp.account_id
         WHERE rp.verification_status = 'pending'
         ORDER BY rp.created_at ASC LIMIT 100`,
      ),
    ]);
    return { data: { merchants, riders } };
  }

  async adminReviewMerchant(adminId: string, merchantId: string, decision: string) {
    if (!['approved', 'rejected', 'pending'].includes(decision)) throw new BadRequestException('Invalid verification status');
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [adminId]);
      const result = await client.query(
        `UPDATE merchants SET verification_status = $2
         WHERE id = $1::uuid RETURNING id, display_name AS "displayName", verification_status AS "verificationStatus"`,
        [merchantId, decision],
      );
      if (!result.rows[0]) throw new NotFoundException('Merchant not found');
      await client.query(
        `INSERT INTO admin_audit_logs (actor_account_id, action, entity_type, entity_id, metadata)
         VALUES ($1, 'merchant.verification_changed', 'merchant', $2, $3::jsonb)`,
        [adminId, merchantId, JSON.stringify({ decision })],
      );
      return { data: result.rows[0] };
    });
  }

  async adminReviewRider(adminId: string, riderId: string, decision: string) {
    if (!['approved', 'rejected', 'pending'].includes(decision)) throw new BadRequestException('Invalid verification status');
    return this.db.transaction(async (client) => {
      await client.query("SELECT set_config('mealgo.actor_id', $1, true)", [adminId]);
      const result = await client.query(
        `UPDATE rider_profiles SET verification_status = $2, is_available = CASE WHEN $2 = 'approved' THEN is_available ELSE false END
         WHERE account_id = $1::uuid RETURNING account_id AS "riderId", verification_status AS "verificationStatus"`,
        [riderId, decision],
      );
      if (!result.rows[0]) throw new NotFoundException('Rider profile not found');
      await client.query(
        `INSERT INTO admin_audit_logs (actor_account_id, action, entity_type, entity_id, metadata)
         VALUES ($1, 'rider.verification_changed', 'rider', $2, $3::jsonb)`,
        [adminId, riderId, JSON.stringify({ decision })],
      );
      return { data: result.rows[0] };
    });
  }

  async adminAuditLogs(limit = 50) {
    const safeLimit = Number.isInteger(limit) ? Math.min(Math.max(limit, 1), 100) : 50;
    return { data: await this.db.query(
      `SELECT log.id, log.action, log.entity_type AS "entityType",
              log.entity_id AS "entityId", log.metadata, log.created_at AS "createdAt",
              actor.full_name AS "actorName", actor.phone_e164 AS "actorPhone"
       FROM admin_audit_logs log
       LEFT JOIN accounts actor ON actor.id = log.actor_account_id
       ORDER BY log.created_at DESC, log.id DESC LIMIT $1`,
      [safeLimit],
    ) };
  }

  async riderLocationUpdate(user: AuthenticatedAccount, input: { orderId: string; latitude: number; longitude: number; accuracyMeters?: number }) {
    const rows = await this.db.query(
      `INSERT INTO rider_location_updates (rider_id, order_id, latitude, longitude, accuracy_meters)
       SELECT $1, o.id, $3, $4, $5 FROM orders o
       WHERE o.id = $2::uuid AND o.rider_id = $1 AND o.status IN ('rider_assigned','picked_up')
       RETURNING order_id AS "orderId", latitude, longitude, accuracy_meters AS "accuracyMeters", recorded_at AS "recordedAt"`,
      [user.id, input.orderId, input.latitude, input.longitude, input.accuracyMeters ?? null],
    );
    if (!rows[0]) throw new ForbiddenException('Location can only be shared for your active assigned delivery');
    return { data: rows[0] };
  }

  async customerTrackOrder(customerId: string, orderId: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(orderId)) throw new NotFoundException('Trackable order not found');
    const rows = await this.db.query(
      `SELECT o.id AS "orderId", o.status, l.latitude, l.longitude,
              l.accuracy_meters AS "accuracyMeters", l.recorded_at AS "recordedAt"
       FROM orders o
       LEFT JOIN LATERAL (
         SELECT latitude, longitude, accuracy_meters, recorded_at
         FROM rider_location_updates WHERE order_id = o.id
         ORDER BY recorded_at DESC LIMIT 1
       ) l ON true
       WHERE o.id = $1::uuid AND o.customer_id = $2
         AND o.status IN ('rider_assigned','picked_up','delivered')`,
      [orderId, customerId],
    );
    if (!rows[0]) throw new NotFoundException('Trackable order not found');
    return { data: rows[0] };
  }

}
