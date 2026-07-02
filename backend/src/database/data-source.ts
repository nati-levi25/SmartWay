import 'reflect-metadata';
import { DataSource } from 'typeorm';
import * as dotenv from 'dotenv';
import * as path from 'path';

dotenv.config({ path: path.resolve(__dirname, '../../.env.development') });
dotenv.config({ path: path.resolve(__dirname, '../../.env') });

export const AppDataSource = new DataSource({
  type: 'postgres',
  url: process.env.DATABASE_URL,
  ssl: process.env.DATABASE_SSL === 'true' ? { rejectUnauthorized: false } : false,
  entities: [path.resolve(__dirname, '../modules/**/*.entity.{ts,js}')],
  migrations: [path.resolve(__dirname, '../../database/migrations/*.{ts,js}')],
  migrationsTableName: 'typeorm_migrations',
  logging: process.env.NODE_ENV === 'development' ? ['query', 'error'] : ['error'],
});
