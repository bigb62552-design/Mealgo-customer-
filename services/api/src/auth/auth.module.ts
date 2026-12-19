import { Module } from '@nestjs/common';
import { AccessTokenService } from './access-token.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';
import { OtpService } from './otp.service';

@Module({
  providers: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService],
  exports: [AccessTokenService, JwtAuthGuard, RolesGuard, OtpService],
})
export class AuthModule {}
