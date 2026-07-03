import 'reflect-metadata';
import { DataSource } from 'typeorm';
import { AppDataSource } from '../../data-source';

const VENUE_ID = 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901';
const FLOOR_ID = 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012';

const VENUE_BOUNDS = JSON.stringify({
  type: 'Polygon',
  coordinates: [
    [
      [34.79104, 32.07333],
      [34.79316, 32.07333],
      [34.79316, 32.07468],
      [34.79104, 32.07468],
      [34.79104, 32.07333],
    ],
  ],
});

interface PoiSeed {
  name: string;
  category: string;
  lon: number;
  lat: number;
  metadata?: Record<string, unknown>;
  sortOrder: number;
}

const POIS: PoiSeed[] = [
  {
    name: 'Main Entrance',
    category: 'entrance',
    lon: 34.7921,
    lat: 32.07338,
    sortOrder: 1,
  },
  {
    name: 'North Exit',
    category: 'exit',
    lon: 34.7921,
    lat: 32.07463,
    sortOrder: 2,
  },
  {
    name: 'Information Desk',
    category: 'info',
    lon: 34.7921,
    lat: 32.07401,
    metadata: {
      phone: '+972-3-555-0100',
      openingHours: 'Sun–Thu 09:00–22:00, Fri 09:00–15:00, Sat 10:00–22:00',
    },
    sortOrder: 3,
  },
  {
    name: 'Food Court',
    category: 'food',
    lon: 34.7921,
    lat: 32.07444,
    metadata: { description: 'Open-plan dining with 8 food stalls. Seating for 200.' },
    sortOrder: 4,
  },
  {
    name: 'Starbucks',
    category: 'food',
    lon: 34.79132,
    lat: 32.07401,
    metadata: {
      phone: '+972-3-555-0200',
      openingHours: 'Daily 07:30–22:00',
      website: 'https://www.starbucks.co.il',
    },
    sortOrder: 5,
  },
  {
    name: 'City Pharmacy',
    category: 'medical',
    lon: 34.79287,
    lat: 32.07401,
    metadata: {
      phone: '+972-3-555-0300',
      openingHours: 'Sun–Thu 08:00–22:00, Fri 08:00–15:00, Sat Closed',
    },
    sortOrder: 6,
  },
  {
    name: 'iZone Electronics',
    category: 'store',
    lon: 34.79287,
    lat: 32.07375,
    metadata: {
      phone: '+972-3-555-0400',
      openingHours: 'Sun–Thu 10:00–22:00, Fri 10:00–15:00, Sat 10:00–22:00',
    },
    sortOrder: 7,
  },
  {
    name: 'Mode Fashion',
    category: 'store',
    lon: 34.79132,
    lat: 32.0737,
    metadata: {
      phone: '+972-3-555-0500',
      openingHours: 'Sun–Thu 10:00–22:00, Fri 10:00–15:00, Sat 10:00–22:00',
    },
    sortOrder: 8,
  },
  {
    name: 'Restrooms (West)',
    category: 'restroom',
    lon: 34.79117,
    lat: 32.07401,
    sortOrder: 9,
  },
  {
    name: 'Restrooms (East)',
    category: 'restroom',
    lon: 34.79303,
    lat: 32.07401,
    sortOrder: 10,
  },
  {
    name: 'ATM',
    category: 'atm',
    lon: 34.79179,
    lat: 32.07355,
    metadata: { provider: 'Bank Leumi', currency: 'ILS' },
    sortOrder: 11,
  },
  {
    name: 'Elevator',
    category: 'elevator',
    lon: 34.7925,
    lat: 32.07401,
    metadata: { capacity: 8, accessibleHeight: true },
    sortOrder: 12,
  },
];

async function seedVenue(dataSource: DataSource): Promise<void> {
  await dataSource.query(
    `INSERT INTO venues (id, name, type, address, timezone, bounds, settings, is_active, created_at, updated_at)
     VALUES ($1, $2, $3, $4::jsonb, $5, ST_GeomFromGeoJSON($6), $7::jsonb, true, NOW(), NOW())`,
    [
      VENUE_ID,
      'NaviSmart Demo Mall',
      'mall',
      JSON.stringify({
        street: '5 Rothschild Blvd',
        city: 'Tel Aviv',
        country: 'IL',
        postalCode: '6688227',
      }),
      'Asia/Jerusalem',
      VENUE_BOUNDS,
      JSON.stringify({
        primaryColor: '#1A73E8',
        features: { promotions: false, assetTracking: false },
        supportedLocales: ['en', 'he'],
      }),
    ],
  );
}

async function seedFloor(dataSource: DataSource): Promise<void> {
  await dataSource.query(
    `INSERT INTO floors (id, venue_id, level, name, name_i18n, floor_plan_url, is_active, sort_order, created_at, updated_at)
     VALUES ($1, $2, 0, $3, $4::jsonb, $5, true, 0, NOW(), NOW())`,
    [
      FLOOR_ID,
      VENUE_ID,
      'Ground Floor',
      JSON.stringify({ he: 'קומת קרקע' }),
      '/static/floor-plans/navismart-demo-mall-ground.svg',
    ],
  );
}

async function seedPois(dataSource: DataSource): Promise<void> {
  for (const poi of POIS) {
    const pointGeoJson = JSON.stringify({
      type: 'Point',
      coordinates: [poi.lon, poi.lat],
    });

    await dataSource.query(
      `INSERT INTO pois (id, venue_id, floor_id, name, category, location, metadata, is_searchable, is_promoted, sort_order, created_at, updated_at)
       VALUES (gen_random_uuid(), $1, $2, $3, $4, ST_GeomFromGeoJSON($5), $6::jsonb, true, false, $7, NOW(), NOW())`,
      [
        VENUE_ID,
        FLOOR_ID,
        poi.name,
        poi.category,
        pointGeoJson,
        JSON.stringify(poi.metadata ?? {}),
        poi.sortOrder,
      ],
    );
  }
}

async function seed(): Promise<void> {
  process.stdout.write('Connecting to database...\n');
  await AppDataSource.initialize();
  process.stdout.write('Connected.\n');

  const venueExists = await AppDataSource.query<{ exists: boolean }[]>(
    `SELECT EXISTS(SELECT 1 FROM venues WHERE id = $1) AS exists`,
    [VENUE_ID],
  );

  if (venueExists[0].exists) {
    process.stdout.write('Seed data already present — skipping.\n');
    await AppDataSource.destroy();
    return;
  }

  process.stdout.write('Seeding venue...\n');
  await seedVenue(AppDataSource);

  process.stdout.write('Seeding floor...\n');
  await seedFloor(AppDataSource);

  process.stdout.write(`Seeding ${POIS.length} POIs...\n`);
  await seedPois(AppDataSource);

  await AppDataSource.destroy();
  process.stdout.write(`Seed complete: 1 venue, 1 floor, ${POIS.length} POIs.\n`);
}

seed().catch((error: unknown) => {
  process.stderr.write(`Seed failed: ${String(error)}\n`);
  process.exit(1);
});
