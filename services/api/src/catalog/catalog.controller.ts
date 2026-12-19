import { BadRequestException, Controller, Get, Query } from '@nestjs/common';
import { CatalogService, MealSearch } from './catalog.service';

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

function optionalUuid(value: string | undefined, field: string): string | undefined {
  if (value === undefined || value.trim() === '') return undefined;
  if (!UUID_PATTERN.test(value)) {
    throw new BadRequestException(`${field} must be a valid UUID`);
  }
  return value;
}

function positiveInteger(value: string | undefined, fallback: number, field: string): number {
  if (value === undefined) return fallback;
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || parsed < 1) {
    throw new BadRequestException(`${field} must be a positive integer`);
  }
  return parsed;
}

@Controller()
export class CatalogController {
  constructor(private readonly catalog: CatalogService) {}

  @Get('categories')
  async categories() {
    return { data: await this.catalog.getCategories() };
  }

  @Get('merchants')
  async merchants(@Query('limit') limitValue?: string) {
    const limit = Math.min(positiveInteger(limitValue, 20, 'limit'), 50);
    return { data: await this.catalog.getMerchants(limit) };
  }

  @Get('meals')
  async meals(
    @Query('query') query?: string,
    @Query('categoryId') categoryId?: string,
    @Query('branchId') branchId?: string,
    @Query('page') pageValue?: string,
    @Query('limit') limitValue?: string,
  ) {
    const page = positiveInteger(pageValue, 1, 'page');
    const requestedLimit = positiveInteger(limitValue, 20, 'limit');
    const limit = Math.min(requestedLimit, 50);
    const filters: MealSearch = {
      query: query?.trim().slice(0, 100) || undefined,
      categoryId: optionalUuid(categoryId, 'categoryId'),
      branchId: optionalUuid(branchId, 'branchId'),
      page,
      limit,
    };
    return { data: await this.catalog.searchMeals(filters) };
  }
}
