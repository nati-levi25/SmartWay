import 'reflect-metadata';
import { DataSource } from 'typeorm';
import { AppDataSource } from '../../data-source';
import { buildDemoGraph, DEMO_POI_IDS, NavNodeType } from './graph-builder';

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
  id: string;
  name: string;
  category: string;
  lon: number;
  lat: number;
  metadata?: Record<string, unknown>;
  sortOrder: number;
}

const POIS: PoiSeed[] = [
  {
    id: DEMO_POI_IDS.MAIN_ENTRANCE,
    name: 'Main Entrance',
    category: 'entrance',
    lon: 34.79210,
    lat: 32.07338,
    sortOrder: 1,
  },
  {
    id: DEMO_POI_IDS.NORTH_EXIT,
    name: 'North Exit',
    category: 'exit',
    lon: 34.79210,
    lat: 32.07463,
    sortOrder: 2,
  },
  {
    id: DEMO_POI_IDS.INFO_DESK,
    name: 'Information Desk',
    category: 'info',
    lon: 34.79210,
    lat: 32.07401,
    metadata: {
      phone: '+972-3-555-0100',
      openingHours: 'Sun–Thu 09:00–22:00, Fri 09:00–15:00, Sat 10:00–22:00',
    },
    sortOrder: 3,
  },
  {
    id: DEMO_POI_IDS.FOOD_COURT,
    name: 'Food Court',
    category: 'food',
    lon: 34.79210,
    lat: 32.07444,
    metadata: { description: 'Open-plan dining with 8 food stalls. Seating for 200.' },
    sortOrder: 4,
  },
  {
    id: DEMO_POI_IDS.STARBUCKS,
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
    id: DEMO_POI_IDS.CITY_PHARMACY,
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
    id: DEMO_POI_IDS.IZONE,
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
    id: DEMO_POI_IDS.MODE_FASHION,
    name: 'Mode Fashion',
    category: 'store',
    lon: 34.79132,
    lat: 32.07370,
    metadata: {
      phone: '+972-3-555-0500',
      openingHours: 'Sun–Thu 10:00–22:00, Fri 10:00–15:00, Sat 10:00–22:00',
    },
    sortOrder: 8,
  },
  {
    id: DEMO_POI_IDS.RESTROOMS_WEST,
    name: 'Restrooms (West)',
    category: 'restroom',
    lon: 34.79117,
    lat: 32.07401,
    sortOrder: 9,
  },
  {
    id: DEMO_POI_IDS.RESTROOMS_EAST,
    name: 'Restrooms (East)',
    category: 'restroom',
    lon: 34.79303,
    lat: 32.07401,
    sortOrder: 10,
  },
  {
    id: DEMO_POI_IDS.ATM,
    name: 'ATM',
    category: 'atm',
    lon: 34.79179,
    lat: 32.07355,
    metadata: { provider: 'Bank Leumi', currency: 'ILS' },
    sortOrder: 11,
  },
  {
    id: DEMO_POI_IDS.ELEVATOR,
    name: 'Elevator',
    category: 'elevator',
    lon: 34.79250,
    lat: 32.07401,
    metadata: { capacity: 8, accessibleHeight: true },
    sortOrder: 12,
  },
];

async function clearDemoData(dataSource: DataSource): Promise<void> {
  await dataSource.query(`DELETE FROM navigation_edges WHERE floor_id = $1`, [FLOOR_ID]);
  await dataSource.query(`DELETE FROM navigation_nodes WHERE floor_id = $1`, [FLOOR_ID]);
  await dataSource.query(`DELETE FROM pois WHERE venue_id = $1`, [VENUE_ID]);
  await dataSource.query(`DELETE FROM floors WHERE venue_id = $1`, [VENUE_ID]);
  await dataSource.query(`DELETE FROM venues WHERE id = $1`, [VENUE_ID]);
}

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
    const pointGeoJson = JSON.stringify({ type: 'Point', coordinates: [poi.lon, poi.lat] });
    await dataSource.query(
      `INSERT INTO pois (id, venue_id, floor_id, name, category, location, metadata, is_searchable, is_promoted, sort_order, created_at, updated_at)
       VALUES ($1, $2, $3, $4, $5, ST_GeomFromGeoJSON($6), $7::jsonb, true, false, $8, NOW(), NOW())`,
      [
        poi.id,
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

async function seedNavigationGraph(dataSource: DataSource): Promise<void> {
  const graph = buildDemoGraph(FLOOR_ID);

  for (const node of graph.nodes) {
    await dataSource.query(
      `INSERT INTO navigation_nodes
         (id, floor_id, node_type, poi_id, label, lat, lng, is_origin, is_accessible, metadata, created_at, updated_at)
       VALUES ($1, $2, $3::nav_node_type, $4, $5, $6, $7, $8, $9, $10::jsonb, NOW(), NOW())`,
      [
        node.id,
        graph.floorId,
        node.nodeType as NavNodeType,
        node.poiId,
        node.label,
        node.lat,
        node.lng,
        node.isOrigin,
        node.isAccessible,
        JSON.stringify({}),
      ],
    );
  }

  for (const edge of graph.edges) {
    await dataSource.query(
      `INSERT INTO navigation_edges
         (floor_id, from_node_id, to_node_id, distance_meters, is_bidirectional, is_accessible, metadata, created_at, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7::jsonb, NOW(), NOW())`,
      [
        graph.floorId,
        edge.fromNodeId,
        edge.toNodeId,
        edge.distanceMeters,
        edge.isBidirectional,
        edge.isAccessible,
        JSON.stringify({}),
      ],
    );
  }
}

async function seed(): Promise<void> {
  process.stdout.write('Connecting to database...\n');
  await AppDataSource.initialize();
  process.stdout.write('Connected.\n');

  process.stdout.write('Clearing existing demo data...\n');
  await clearDemoData(AppDataSource);

  process.stdout.write('Seeding venue...\n');
  await seedVenue(AppDataSource);

  process.stdout.write('Seeding floor...\n');
  await seedFloor(AppDataSource);

  process.stdout.write(`Seeding ${POIS.length} POIs...\n`);
  await seedPois(AppDataSource);

  const graph = buildDemoGraph(FLOOR_ID);
  process.stdout.write(
    `Seeding navigation graph: ${graph.nodes.length} nodes, ${graph.edges.length} edges...\n`,
  );
  await seedNavigationGraph(AppDataSource);

  await AppDataSource.destroy();
  process.stdout.write(
    `Seed complete: 1 venue, 1 floor, ${POIS.length} POIs, ${graph.nodes.length} nodes, ${graph.edges.length} edges.\n`,
  );
}

seed().catch((error: unknown) => {
  process.stderr.write(`Seed failed: ${String(error)}\n`);
  process.exit(1);
});
