import { Module } from '@nestjs/common';
import { AccessTokenService } from './access-token.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';
import { OtpService } from './otp.service';
import { OtpChallengeService } from './otp-challenge.service';
import { OtpRateLimitService } from './otp-rate-limit.service';
import { AuthController } from './auth.controller';
import { SmsDeliveryService } from './sms-delivery.service';

@Module({
  controllers: [AuthController],
  providers: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService, OtpRateLimitService, OtpChallengeService, SmsDeliveryService],
  exports: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService, OtpRateLimitService, OtpChallengeService],
})
export class AuthModule {}
