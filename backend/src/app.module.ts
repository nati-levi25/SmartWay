import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { HealthModule } from './health/health.module';
import configuration from './config/configuration';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      load: [configuration],
      envFilePath: [`.env.${process.env.NODE_ENV}`, '.env'],
    }),
    HealthModule,
    // Domain modules are registered in Sprint 1+
    // AuthModule, VenuesModule, MapsModule, NavigationModule, ...
  ],
})
export class AppModule {}
