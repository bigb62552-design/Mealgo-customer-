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
  total: string;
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

  async searchMeals(filters: MealSearch): Promise<{
    items: Omit<MealRecord, 'total'>[];
    page: number;
    limit: number;
    total: number;
  }> {
    const conditions = ['m.is_available = true', 'b.is_open = true'];
    const parameters: unknown[] = [];

    if (filters.query) {
      parameters.push(`%${filters.query}%`);
      conditions.push(`(m.name ILIKE $${parameters.length} OR COALESCE(m.description, '') ILIKE $${parameters.length} OR br.display_name ILIKE $${parameters.length})`);
    }
    if (filters.categoryId) {
      parameters.push(filters.categoryId);
      conditions.push(`m.category_id = $${parameters.length}`);
    }
    if (filters.branchId) {
      parameters.push(filters.branchId);
      conditions.push(`m.branch_id = $${parameters.length}`);
    }

    const where = conditions.join(' AND ');
    parameters.push(filters.limit, (filters.page - 1) * filters.limit);

    const rows = await this.database.query<MealRecord>(
      `SELECT
         m.id, m.name, m.description, m.image_url, m.price_tzs,
         m.category_id, c.name AS category_name,
         b.id AS branch_id, b.name AS branch_name,
         br.id AS merchant_id, br.display_name AS merchant_name,
         COUNT(*) OVER()::text AS total
       FROM meals m
       JOIN merchant_branches b ON b.id = m.branch_id
       JOIN merchants br ON br.id = b.merchant_id
       LEFT JOIN categories c ON c.id = m.category_id
       WHERE ${where}
       ORDER BY m.created_at DESC, m.name ASC
       LIMIT $${parameters.length - 1} OFFSET $${parameters.length}`,
      parameters,
    );

    const total = rows.length > 0 ? Number(rows[0].total) : 0;
    return {
      items: rows.map(({ total: _total, ...meal }) => meal),
      page: filters.page,
      limit: filters.limit,
      total,
    };
  }
}
