import {
  Body, Controller, ForbiddenException, Get, Param, Post, Query, Req, UseGuards,
} from '@nestjs/common';
import { AuthenticatedAccount, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CustomerOrdersQueryDto } from './orders-query.dto';
import { CreateCustomerOrderDto } from './create-order.dto';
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

  @Post()
  create(@Req() request: CustomerRequest, @Body() body: CreateCustomerOrderDto) {
    return this.orders.createForCustomer(this.customerId(request), body);
  }

  @Get()
  list(@Req() request: CustomerRequest, @Query() query: CustomerOrdersQueryDto) {
    return this.orders.listForCustomer(this.customerId(request), query.page, query.limit);
  }

  @Post(':orderId/cancel')
  cancel(@Req() request: CustomerRequest, @Param('orderId') orderId: string) {
    return this.orders.cancelForCustomer(this.customerId(request), orderId);
  }

  @Get(':orderId')
  detail(@Req() request: CustomerRequest, @Param('orderId') orderId: string) {
    return this.orders.getForCustomer(this.customerId(request), orderId);
  }
}
