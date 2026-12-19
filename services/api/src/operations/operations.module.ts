import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { DatabaseModule } from '../database/database.module';
import { AdminOperationsController, CustomerTrackingController, MerchantOperationsController, RiderOperationsController } from './operations.controller';
import { OperationsService } from './operations.service';

@Module({
  imports: [AuthModule, DatabaseModule],
  controllers: [AdminOperationsController, CustomerTrackingController, MerchantOperationsController, RiderOperationsController],
  providers: [OperationsService],
})
export class OperationsModule {}
