import { MiddlewareConsumer, Module, NestModule, RequestMethod } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { RequestIdMiddleware } from './common/middleware/request-id.middleware';
import configuration from './config/configuration';
import { DatabaseModule } from './database/database.module';
import { HealthModule } from './health/health.module';
import { FloorsModule } from './modules/floors/floors.module';
import { NavigationModule } from './modules/navigation/navigation.module';
import { PoisModule } from './modules/pois/pois.module';
import { VenuesModule } from './modules/venues/venues.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      load: [configuration],
      // Resolution order (first file found wins):
      //   1. backend/.env.<NODE_ENV>   — developer-local backend overrides
      //   2. ../.env.<NODE_ENV>        — repository-root file (primary local dev path)
      //   3. backend/.env              — local generic fallback
      //   4. ../.env                   — repository-root generic fallback
      envFilePath: [
        `.env.${process.env.NODE_ENV ?? 'development'}`,
        `../.env.${process.env.NODE_ENV ?? 'development'}`,
        '.env',
        '../.env',
      ],
    }),
    DatabaseModule,
    HealthModule,
    VenuesModule,
    FloorsModule,
    PoisModule,
    NavigationModule,
  ],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    consumer.apply(RequestIdMiddleware).forRoutes({ path: '*', method: RequestMethod.ALL });
  }
}
