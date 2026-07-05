import { MigrationInterface, QueryRunner } from 'typeorm';

export class CreateNavigationGraph20260703120000 implements MigrationInterface {
  name = 'CreateNavigationGraph20260703120000';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      CREATE TYPE nav_node_type AS ENUM (
        'entrance', 'exit', 'shop', 'junction',
        'restroom', 'atm', 'elevator', 'escalator', 'stairs'
      )
    `);

    await queryRunner.query(`
      CREATE TABLE navigation_nodes (
        id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        floor_id      UUID NOT NULL REFERENCES floors(id),
        node_type     nav_node_type NOT NULL,
        poi_id        UUID REFERENCES pois(id),
        label         VARCHAR(255),
        lat           DOUBLE PRECISION NOT NULL,
        lng           DOUBLE PRECISION NOT NULL,
        is_origin     BOOLEAN NOT NULL DEFAULT false,
        is_accessible BOOLEAN NOT NULL DEFAULT true,
        metadata      JSONB NOT NULL DEFAULT '{}',
        created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )
    `);

    await queryRunner.query(`CREATE INDEX idx_nav_nodes_floor_id ON navigation_nodes (floor_id)`);
    await queryRunner.query(
      `CREATE INDEX idx_nav_nodes_floor_origins ON navigation_nodes (floor_id, is_origin) WHERE is_origin = true`,
    );
    await queryRunner.query(
      `CREATE INDEX idx_nav_nodes_poi_id ON navigation_nodes (poi_id) WHERE poi_id IS NOT NULL`,
    );

    await queryRunner.query(`
      CREATE TABLE navigation_edges (
        id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        floor_id         UUID NOT NULL REFERENCES floors(id),
        from_node_id     UUID NOT NULL REFERENCES navigation_nodes(id),
        to_node_id       UUID NOT NULL REFERENCES navigation_nodes(id),
        distance_meters  DOUBLE PRECISION NOT NULL CHECK (distance_meters > 0),
        is_bidirectional BOOLEAN NOT NULL DEFAULT true,
        is_accessible    BOOLEAN NOT NULL DEFAULT true,
        metadata         JSONB NOT NULL DEFAULT '{}',
        created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
      )
    `);

    await queryRunner.query(`CREATE INDEX idx_nav_edges_floor_id ON navigation_edges (floor_id)`);
    await queryRunner.query(
      `CREATE INDEX idx_nav_edges_from_node ON navigation_edges (from_node_id)`,
    );
    await queryRunner.query(`CREATE INDEX idx_nav_edges_to_node ON navigation_edges (to_node_id)`);
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_edges_to_node`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_edges_from_node`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_edges_floor_id`);
    await queryRunner.query(`DROP TABLE IF EXISTS navigation_edges`);

    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_nodes_poi_id`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_nodes_floor_origins`);
    await queryRunner.query(`DROP INDEX IF EXISTS idx_nav_nodes_floor_id`);
    await queryRunner.query(`DROP TABLE IF EXISTS navigation_nodes`);

    await queryRunner.query(`DROP TYPE IF EXISTS nav_node_type`);
  }
}
