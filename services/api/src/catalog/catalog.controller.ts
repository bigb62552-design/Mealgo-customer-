import { Controller, Get, Query } from '@nestjs/common';
import { CatalogService, MealSearch } from './catalog.service';
import { MealQueryDto, MerchantQueryDto } from './catalog-query.dto';

@Controller()
export class CatalogController {
  constructor(private readonly catalog: CatalogService) {}

  @Get('categories')
  async categories() {
    return { data: await this.catalog.getCategories() };
  }

  @Get('merchants')
  async merchants(@Query() params: MerchantQueryDto) {
    return { data: await this.catalog.getMerchants(params.limit) };
  }

  @Get('meals')
  async meals(@Query() params: MealQueryDto) {
    const filters: MealSearch = {
      query: params.query?.trim() || undefined,
      categoryId: params.categoryId,
      branchId: params.branchId,
      page: params.page,
      limit: params.limit,
    };
    return { data: await this.catalog.searchMeals(filters) };
  }
}
