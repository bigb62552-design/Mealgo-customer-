import { Module } from '@nestjs/common';
import { AccessTokenService } from './access-token.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { RolesGuard } from './roles.guard';

@Module({
  providers: [AccessTokenService, JwtAuthGuard, RolesGuard],
  exports: [AccessTokenService, JwtAuthGuard, RolesGuard],
})
export class AuthModule {}
