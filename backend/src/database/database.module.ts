import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigService } from '@nestjs/config';

@Module({
  imports: [
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: 'postgres',
        url: config.get<string>('database.url'),
        ssl: config.get<boolean>('database.ssl') ? { rejectUnauthorized: false } : false,
        entities: [__dirname + '/../modules/**/*.entity.{ts,js}'],
        migrations: [__dirname + '/../../database/migrations/*.{ts,js}'],
        migrationsTableName: 'typeorm_migrations',
        synchronize: false,
        logging: ['error', 'warn'],
      }),
    }),
  ],
  exports: [TypeOrmModule],
})
export class DatabaseModule {}
