import { Module } from '@nestjs/common';
import { HealthController } from './health/health.controller';
import { DatabaseModule } from './database/database.module';
import { CatalogModule } from './catalog/catalog.module';

@Module({
  imports: [DatabaseModule, CatalogModule],
  controllers: [HealthController],
})
export class AppModule {}
