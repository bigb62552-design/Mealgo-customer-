import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { DatabaseModule } from '../database/database.module';
import { MerchantOperationsController, RiderOperationsController } from './operations.controller';
import { OperationsService } from './operations.service';

@Module({
  imports: [AuthModule, DatabaseModule],
  controllers: [MerchantOperationsController, RiderOperationsController],
  providers: [OperationsService],
})
export class OperationsModule {}
