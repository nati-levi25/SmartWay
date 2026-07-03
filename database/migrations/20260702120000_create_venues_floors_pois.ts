import { MigrationInterface, QueryRunner } from 'typeorm';

export class CreateVenuesFloorsPois20260702120000 implements MigrationInterface {
  name = 'CreateVenuesFloorsPois20260702120000';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`CREATE EXTENSION IF NOT EXISTS postgis`);

    await queryRunner.query(`
      CREATE TYPE venue_type AS ENUM ('mall', 'hospital', 'university', 'airport', 'other')
    `);

    await queryRunner.query(`
      CREATE TYPE poi_category AS ENUM (
        'store', 'restroom', 'elevator', 'stair', 'exit', 'entrance',
        'info', 'parking', 'food', 'medical', 'atm', 'prayer_room', 'other'
      )
    `);

    await queryRunner.query(`
      CREATE TABLE venues (
        id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        name        TEXT NOT NULL,
        type        venue_type NOT NULL,
        address     JSONB NOT NULL,
        timezone    TEXT NOT NULL,
        bounds      GEOMETRY(Polygon, 4326),
        settings    JSONB NOT NULL DEFAULT '{}',
        is_active   BOOLEAN NOT NULL DEFAULT true,
        created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        deleted_at  TIMESTAMPTZ
      )
    `);

    await queryRunner.query(
      `CREATE INDEX idx_venues_is_active ON venues (is_active) WHERE deleted_at IS NULL`,
    );
    await queryRunner.query(`CREATE INDEX idx_venues_bounds ON venues USING GIST (bounds)`);

    await queryRunner.query(`
      CREATE TABLE floors (
        id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        venue_id       UUID NOT NULL REFERENCES venues(id),
        level          SMALLINT NOT NULL,
        name           TEXT NOT NULL,
        name_i18n      JSONB NOT NULL DEFAULT '{}',
        bounds         GEOMETRY(Polygon, 4326),
        altitude_m     NUMERIC(6, 2),
        floor_plan_url TEXT,
        is_active      BOOLEAN NOT NULL DEFAULT true,
        sort_order     SMALLINT NOT NULL DEFAULT 0,
        created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        deleted_at     TIMESTAMPTZ,
        UNIQUE (venue_id, level)
      )
    `);

    await queryRunner.query(
      `CREATE INDEX idx_floors_venue_id ON floors (venue_id) WHERE is_active = true AND deleted_at IS NULL`,
    );

    await queryRunner.query(`
      CREATE TABLE pois (
        id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        venue_id      UUID NOT NULL REFERENCES venues(id),
        floor_id      UUID NOT NULL REFERENCES floors(id),
        name          TEXT NOT NULL,
        name_i18n     JSONB NOT NULL DEFAULT '{}',
        category      poi_category NOT NULL,
        location      GEOMETRY(Point, 4326) NOT NULL,
        polygon       GEOMETRY(Polygon, 4326),
        metadata      JSONB NOT NULL DEFAULT '{}',
        is_searchable BOOLEAN NOT NULL DEFAULT true,
        is_promoted   BOOLEAN NOT NULL DEFAULT false,
        sort_order    INT NOT NULL DEFAULT 0,
        created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        deleted_at    TIMESTAMPTZ
      )
    `);

    await queryRunner.query(
      `CREATE INDEX idx_pois_venue_id ON pois (venue_id) WHERE deleted_at IS NULL`,
    );
    await queryRunner.query(
      `CREATE INDEX idx_pois_floor_id ON pois (floor_id) WHERE deleted_at IS NULL`,
    );
    await queryRunner.query(`CREATE INDEX idx_pois_location ON pois USING GIST (location)`);
    await queryRunner.query(
      `CREATE INDEX idx_pois_category ON pois (venue_id, category) WHERE deleted_at IS NULL`,
    );
    await queryRunner.query(
      `CREATE INDEX idx_pois_search ON pois USING GIN (to_tsvector('english', name))`,
    );
    await queryRunner.query(
      `CREATE INDEX idx_pois_promoted ON pois (venue_id, is_promoted) WHERE is_promoted = true AND deleted_at IS NULL`,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_promoted`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_search`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_category`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_location`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_floor_id`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_pois_venue_id`);
    await queryRunner.query(`DROP TABLE IF EXISTS pois`);

    await queryRunner.query(`DROP INDEX IF EXISTS idx_floors_venue_id`);
    await queryRunner.query(`DROP TABLE IF EXISTS floors`);

    await queryRunner.query(`DROP INDEX IF EXISTS idx_venues_bounds`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_venues_is_active`);
    await queryRunner.query(`DROP TABLE IF EXISTS venues`);

    await queryRunner.query(`DROP TYPE IF EXISTS poi_category`);
    await queryRunner.query(`DROP TYPE IF EXISTS venue_type`);
  }
}
