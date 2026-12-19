import { Controller, ForbiddenException, Get, Param, Query, Req, UseGuards } from '@nestjs/common';
import { AuthenticatedAccount, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CustomerOrdersQueryDto } from './orders-query.dto';
import { OrdersService } from './orders.service';

type CustomerRequest = { user: AuthenticatedAccount };

@Controller('customers/me/orders')
@UseGuards(JwtAuthGuard)
export class OrdersController {
  constructor(private readonly orders: OrdersService) {}

  private customerId(request: CustomerRequest): string {
    if (request.user.role !== 'customer') {
      throw new ForbiddenException('Customer account required');
    }
    return request.user.id;
  }

  @Get()
  list(@Req() request: CustomerRequest, @Query() query: CustomerOrdersQueryDto) {
    return this.orders.listForCustomer(this.customerId(request), query.page, query.limit);
  }

  @Get(':orderId')
  detail(@Req() request: CustomerRequest, @Param('orderId') orderId: string) {
    return this.orders.getForCustomer(this.customerId(request), orderId);
  }
}
