import { Module } from '@nestjs/common';
import { AccessTokenService } from './access-token.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';
import { OtpService } from './otp.service';
import { OtpChallengeService } from './otp-challenge.service';
import { OtpRateLimitService } from './otp-rate-limit.service';

@Module({
  providers: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService, OtpRateLimitService, OtpChallengeService],
  exports: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService, OtpRateLimitService, OtpChallengeService],
})
export class AuthModule {}
