import { Injectable } from '@nestjs/common';
import { DatabaseService } from '../database/database.service';

export interface CategoryRecord {
  id: string;
  name: string;
  image_url: string | null;
  sort_order: number;
}

export interface MealRecord {
  id: string;
  name: string;
  description: string | null;
  image_url: string | null;
  price_tzs: string;
  category_id: string | null;
  category_name: string | null;
  branch_id: string;
  branch_name: string;
  merchant_id: string;
  merchant_name: string;
}

export interface MerchantSummary {
  id: string;
  display_name: string;
  logo_url: string | null;
  branch_count: string;
  meal_count: string;
}

export interface MealSearch {
  query?: string;
  categoryId?: string;
  branchId?: string;
  page: number;
  limit: number;
}

@Injectable()
export class CatalogService {
  constructor(private readonly database: DatabaseService) {}

  async getCategories(): Promise<CategoryRecord[]> {
    return this.database.query<CategoryRecord>(
      `SELECT id, name, image_url, sort_order
       FROM categories
       WHERE is_active = true
       ORDER BY sort_order ASC, name ASC`,
    );
  }

  async getMerchants(limit: number): Promise<MerchantSummary[]> {
    return this.database.query<MerchantSummary>(
      `SELECT
         br.id,
         br.display_name,
         br.logo_url,
         COUNT(DISTINCT b.id)::text AS branch_count,
         COUNT(m.id)::text AS meal_count
       FROM merchants br
       JOIN merchant_branches b ON b.merchant_id = br.id AND b.is_open = true
       LEFT JOIN meals m ON m.branch_id = b.id AND m.is_available = true
       GROUP BY br.id, br.display_name, br.logo_url
       WHERE br.verification_status = 'approved'
       HAVING COUNT(m.id) > 0
       ORDER BY br.display_name ASC
       LIMIT $1`,
      [limit],
    );
  }

  async searchMeals(filters: MealSearch): Promise<{
    items: MealRecord[];
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  }> {
    const conditions = ['m.is_available = true', 'b.is_open = true', "br.verification_status = 'approved'"];
    const filterParameters: unknown[] = [];

    if (filters.query) {
      filterParameters.push(`%${filters.query}%`);
      conditions.push(`(m.name ILIKE $1 OR COALESCE(m.description, '') ILIKE $1 OR br.display_name ILIKE $1)`);
    }
    if (filters.categoryId) {
      filterParameters.push(filters.categoryId);
      conditions.push(`m.category_id = $${filterParameters.length}`);
    }
    if (filters.branchId) {
      filterParameters.push(filters.branchId);
      conditions.push(`m.branch_id = $${filterParameters.length}`);
    }

    const where = conditions.join(' AND ');
    const countRows = await this.database.query<{ total: string }>(
      `SELECT COUNT(*)::text AS total
       FROM meals m
       JOIN merchant_branches b ON b.id = m.branch_id
       JOIN merchants br ON br.id = b.merchant_id
       WHERE ${where}`,
      filterParameters,
    );
    const total = Number(countRows[0]?.total ?? 0);

    const pageParameters = [...filterParameters, filters.limit, (filters.page - 1) * filters.limit];
    const items = await this.database.query<MealRecord>(
      `SELECT
         m.id, m.name, m.description, m.image_url, m.price_tzs,
         m.category_id, c.name AS category_name,
         b.id AS branch_id, b.name AS branch_name,
         br.id AS merchant_id, br.display_name AS merchant_name
       FROM meals m
       JOIN merchant_branches b ON b.id = m.branch_id
       JOIN merchants br ON br.id = b.merchant_id
       LEFT JOIN categories c ON c.id = m.category_id
       WHERE ${where}
       ORDER BY m.created_at DESC, m.name ASC
       LIMIT $${pageParameters.length - 1} OFFSET $${pageParameters.length}`,
      pageParameters,
    );

    return {
      items,
      page: filters.page,
      limit: filters.limit,
      total,
      totalPages: total === 0 ? 0 : Math.ceil(total / filters.limit),
    };
  }
}
