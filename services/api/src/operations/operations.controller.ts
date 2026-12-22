import { BadRequestException, Body, Controller, ForbiddenException, Get, Param, Patch, Post, Put, Query, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard, AuthenticatedAccount } from '../auth/jwt-auth.guard';
import { OperationsService } from './operations.service';
import { RiderLocationUpdateDto } from './rider-location.dto';

type RequestWithUser = { user: AuthenticatedAccount };

@Controller('merchant/me')
@UseGuards(JwtAuthGuard)
export class MerchantOperationsController {
  constructor(private readonly ops: OperationsService) {}
  private check(req: RequestWithUser) {
    if (req.user.role !== 'merchant') throw new ForbiddenException('Merchant account required');
    return req.user;
  }
  @Get('profile')
  profile(@Req() req: RequestWithUser) { return this.ops.merchantProfile(this.check(req)); }
  @Patch('profile')
  updateProfile(@Req() req: RequestWithUser, @Body() body: { displayName?: string; description?: string | null; logoUrl?: string | null }) {
    return this.ops.updateMerchantProfile(this.check(req), body);
  }
  @Get('branches/:branchId/hours')
  branchHours(@Req() req: RequestWithUser, @Param('branchId') id: string) {
    return this.ops.merchantBranchHours(this.check(req), id);
  }
  @Put('branches/:branchId/hours')
  updateBranchHours(@Req() req: RequestWithUser, @Param('branchId') id: string, @Body('hours') hours: Array<{weekday:number;opensAt:string;closesAt:string;isClosed:boolean}>) {
    return this.ops.updateMerchantBranchHours(this.check(req), id, hours);
  }
  @Patch('branches/:branchId/open')
  setBranchOpen(@Req() req: RequestWithUser, @Param('branchId') id: string, @Body('isOpen') isOpen: boolean) {
    return this.ops.setMerchantBranchOpen(this.check(req), id, isOpen);
  }
  @Get('branches')
  branches(@Req() req: RequestWithUser) { return this.ops.merchantBranches(this.check(req)); }
  @Get('meals')
  meals(@Req() req: RequestWithUser) { return this.ops.merchantMeals(this.check(req)); }
  @Post('meals')
  createMeal(@Req() req: RequestWithUser, @Body() body: { branchId: string; categoryId?: string | null; name: string; description?: string | null; imageUrl?: string | null; priceTzs: number }) {
    return this.ops.createMerchantMeal(this.check(req), body);
  }
  @Patch('meals/:mealId')
  updateMeal(@Req() req: RequestWithUser, @Param('mealId') id: string, @Body() body: { name?: string; description?: string | null; imageUrl?: string | null; priceTzs?: number; categoryId?: string | null }) {
    return this.ops.updateMerchantMeal(this.check(req), id, body);
  }
  @Patch('meals/:mealId/availability')
  mealAvailability(@Req() req: RequestWithUser, @Param('mealId') id: string, @Body('isAvailable') value: boolean) {
    if (typeof value !== 'boolean') throw new BadRequestException('isAvailable must be boolean');
    return this.ops.setMerchantMealAvailability(this.check(req), id, value);
  }
  @Get('packaging-requests')
  packagingRequests(@Req() req: RequestWithUser) {
    return this.ops.merchantPackagingRequests(this.check(req));
  }
  @Post('packaging-requests')
  createPackagingRequest(@Req() req: RequestWithUser, @Body() body: {
    branchId?: string | null; paperBagsQty: number; mealBoxesQty: number;
    drinkCupsQty: number; merchantNote?: string | null;
  }) {
    return this.ops.createMerchantPackagingRequest(this.check(req), body);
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
    if (req.user.role !== 'rider') throw new ForbiddenException('Rider account required');
    return req.user;
  }

  @Get('profile')
  profile(@Req() req: RequestWithUser) { return this.ops.riderProfile(this.check(req)); }
  @Get('history')
  history(@Req() req: RequestWithUser) { return this.ops.riderDeliveryHistory(this.check(req)); }
  @Get('orders/available')
  available(@Req() req: RequestWithUser) { this.check(req); return this.ops.riderAvailableOrders(req.user); }
  @Get('orders')
  mine(@Req() req: RequestWithUser) { return this.ops.riderMyOrders(this.check(req)); }
  @Patch('availability')
  availability(@Req() req: RequestWithUser, @Body('isAvailable') value: boolean) {
    if (typeof value !== 'boolean') throw new BadRequestException('isAvailable must be boolean');
    return this.ops.riderAvailability(this.check(req), value);
  }
  @Patch('location')
  location(@Req() req: RequestWithUser, @Body() body: RiderLocationUpdateDto) { return this.ops.riderLocationUpdate(this.check(req), body); }
  @Patch('orders/:orderId/claim')
  claim(@Req() req: RequestWithUser, @Param('orderId') id: string) { return this.ops.riderClaim(this.check(req), id); }
  @Patch('orders/:orderId/:action')
  step(@Req() req: RequestWithUser, @Param('orderId') id: string, @Param('action') action: string, @Body('deliveryPin') deliveryPin?: string) {
    return this.ops.riderCompleteStep(this.check(req), id, action, deliveryPin);
  }
}


@Controller('customers/me/orders')
@UseGuards(JwtAuthGuard)
export class CustomerTrackingController {
  constructor(private readonly ops: OperationsService) {}
  @Get(':orderId/tracking')
  track(@Req() req: RequestWithUser, @Param('orderId') orderId: string) {
    if (req.user.role !== 'customer') throw new ForbiddenException('Customer account required');
    return this.ops.customerTrackOrder(req.user.id, orderId);
  }
}

@Controller('admin/me')
@UseGuards(JwtAuthGuard)
export class AdminOperationsController {
  constructor(private readonly ops: OperationsService) {}
  private check(req: RequestWithUser) {
    if (req.user.role !== 'admin') throw new ForbiddenException('Admin account required');
    return req.user;
  }

  @Get('packaging-requests')
  packagingRequests(@Req() req: RequestWithUser, @Query('status') status?: string) {
    this.check(req);
    return this.ops.adminPackagingRequests(status);
  }
  @Patch('packaging-requests/:requestId')
  updatePackagingRequest(@Req() req: RequestWithUser, @Param('requestId') id: string, @Body('status') status: string) {
    const admin = this.check(req);
    return this.ops.adminUpdatePackagingRequest(admin.id, id, status);
  }
  @Get('audit-logs')
  auditLogs(@Req() req: RequestWithUser, @Query('limit') limit?: string) {
    this.check(req);
    return this.ops.adminAuditLogs(limit === undefined ? 50 : Number(limit));
  }
  @Get('finance/summary')
  financeSummary(@Req() req: RequestWithUser) {
    this.check(req);
    return this.ops.adminFinanceSummary();
  }
  @Get('overview')
  overview(@Req() req: RequestWithUser) { this.check(req); return this.ops.adminOverview(); }
  @Get('orders')
  orders(@Req() req: RequestWithUser) { this.check(req); return this.ops.adminOrders(); }
  @Get('orders/:orderId')
  orderDetail(@Req() req: RequestWithUser, @Param('orderId') id: string) {
    this.check(req);
    return this.ops.adminOrderDetail(id);
  }

  @Get('verifications/pending')
  pendingVerifications(@Req() req: RequestWithUser) {
    this.check(req);
    return this.ops.adminPendingVerifications();
  }
  @Patch('merchants/:merchantId/verification')
  reviewMerchant(@Req() req: RequestWithUser, @Param('merchantId') id: string, @Body('status') status: string) {
    this.check(req); return this.ops.adminReviewMerchant(this.check(req).id, id, status);
  }
  @Patch('riders/:riderId/verification')
  reviewRider(@Req() req: RequestWithUser, @Param('riderId') id: string, @Body('status') status: string) {
    return this.ops.adminReviewRider(this.check(req).id, id, status);
  }
}
