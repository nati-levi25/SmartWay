import 'reflect-metadata';
import { AppDataSource } from '../../data-source';

async function seed(): Promise<void> {
  console.log('Connecting to database...');
  await AppDataSource.initialize();
  console.log('Connected.');

  // Sprint 1: Add venue, floor, POI, and user seeds here.
  // Each seed function should be idempotent (safe to run multiple times).
  // Example:
  //   await seedVenues(AppDataSource);
  //   await seedUsers(AppDataSource);

  await AppDataSource.destroy();
  console.log('Seed complete.');
}

seed().catch((error: unknown) => {
  console.error('Seed failed:', error);
  process.exit(1);
});
