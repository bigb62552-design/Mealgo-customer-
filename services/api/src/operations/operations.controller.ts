import { Body, Controller, Get, Param, Patch, Query, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard, AuthenticatedAccount } from '../auth/jwt-auth.guard';
import { OperationsService } from './operations.service';

type RequestWithUser = { user: AuthenticatedAccount };

@Controller('merchant/me')
@UseGuards(JwtAuthGuard)
export class MerchantOperationsController {
  constructor(private readonly ops: OperationsService) {}
  private check(req: RequestWithUser) {
    if (req.user.role !== 'merchant') throw new (require('@nestjs/common').ForbiddenException)('Merchant account required');
    return req.user;
  }
  @Get('orders')
  list(@Req() req: RequestWithUser, @Query('status') status?: string) {
    return this.ops.merchantOrders(this.check(req), status);
  }
  @Get('orders/:orderId')
  detail(@Req() req: RequestWithUser, @Param('orderId') id: string) {
    return this.ops.merchantOrderDetail(this.check(req), id);
  }
  @Patch('orders/:orderId/:action')
  transition(@Req() req: RequestWithUser, @Param('orderId') id: string, @Param('action') action: string) {
    return this.ops.merchantTransition(this.check(req), id, action);
  }
}

@Controller('rider/me')
@UseGuards(JwtAuthGuard)
export class RiderOperationsController {
  constructor(private readonly ops: OperationsService) {}
  private check(req: RequestWithUser) {
    if (req.user.role !== 'rider') throw new (require('@nestjs/common').ForbiddenException)('Rider account required');
    return req.user;
  }
  @Get('orders/available')
  available(@Req() req: RequestWithUser) { this.check(req); return this.ops.riderAvailableOrders(); }
  @Get('orders')
  mine(@Req() req: RequestWithUser) { return this.ops.riderMyOrders(this.check(req)); }
  @Patch('availability')
  availability(@Req() req: RequestWithUser, @Body('isAvailable') value: boolean) {
    if (typeof value !== 'boolean') throw new (require('@nestjs/common').BadRequestException)('isAvailable must be boolean');
    return this.ops.riderAvailability(this.check(req), value);
  }
  @Patch('orders/:orderId/claim')
  claim(@Req() req: RequestWithUser, @Param('orderId') id: string) { return this.ops.riderClaim(this.check(req), id); }
  @Patch('orders/:orderId/:action')
  step(@Req() req: RequestWithUser, @Param('orderId') id: string, @Param('action') action: string) {
    return this.ops.riderCompleteStep(this.check(req), id, action);
  }
}
