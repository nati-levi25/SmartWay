import 'reflect-metadata';
import { AppDataSource } from '../data-source';

async function reset(): Promise<void> {
  const env = process.env.NODE_ENV;
  if (env === 'production' || env === 'staging') {
    console.error(`reset is not allowed in ${env} environment.`);
    process.exit(1);
  }

  console.log('Connecting...');
  await AppDataSource.initialize();

  console.log('Dropping all tables...');
  await AppDataSource.dropDatabase();

  console.log('Running migrations...');
  await AppDataSource.runMigrations();

  await AppDataSource.destroy();
  console.log('Reset complete. Run npm run seed to populate development data.');
}

reset().catch((error: unknown) => {
  console.error('Reset failed:', error);
  process.exit(1);
});
