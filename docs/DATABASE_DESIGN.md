# NaviSmart — Database Design

**Version:** 1.0
**Date:** 2026-07-02
**Author:** Database Architect
**Database:** PostgreSQL 16 + PostGIS 3.4

---

## Design Principles

- Every table has: `id UUID PRIMARY KEY DEFAULT gen_random_uuid()`, `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`, `updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
- All user data and venue resources use soft deletes: `deleted_at TIMESTAMPTZ` (NULL = active)
- All resource tables include `venue_id UUID NOT NULL` for tenant isolation
- Geospatial coordinates: `GEOMETRY(Point, 4326)` for points, `GEOMETRY(Polygon, 4326)` for boundaries, `GEOMETRY(LineString, 4326)` for paths
- Timestamps are always `TIMESTAMPTZ` (with timezone), stored in UTC
- JSONB used for flexible metadata, i18n strings, and settings — not for queryable fields
- Enums are defined as PostgreSQL `TYPE` to enforce valid values at the database level

---

## Enum Types

```sql
CREATE TYPE venue_type AS ENUM ('mall', 'hospital', 'university', 'airport', 'other');
CREATE TYPE user_role AS ENUM ('user', 'venue_staff', 'venue_admin', 'super_admin');
CREATE TYPE poi_category AS ENUM ('store', 'restroom', 'elevator', 'stair', 'exit', 'entrance', 'info', 'parking', 'food', 'medical', 'atm', 'prayer_room', 'other');
CREATE TYPE nav_node_type AS ENUM ('poi', 'intersection', 'elevator', 'stair', 'entrance', 'exit');
CREATE TYPE session_status AS ENUM ('active', 'completed', 'abandoned');
CREATE TYPE nav_event_type AS ENUM ('session_start', 'position_update', 'reroute', 'floor_change', 'poi_reached', 'session_end');
CREATE TYPE asset_type AS ENUM ('wheelchair', 'stretcher', 'iv_pole', 'equipment', 'other');
```

---

## Core Tables

### `venues`

```sql
CREATE TABLE venues (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name             TEXT NOT NULL,
  type             venue_type NOT NULL,
  address          JSONB NOT NULL,
    -- { "street": "...", "city": "...", "country": "IL", "postalCode": "..." }
  timezone         TEXT NOT NULL,              -- IANA: "Asia/Jerusalem"
  bounds           GEOMETRY(Polygon, 4326),    -- outer building boundary
  settings         JSONB NOT NULL DEFAULT '{}',
    -- { "primaryColor": "#1A73E8", "features": { "promotions": true, "assetTracking": false }, "supportedLocales": ["en", "ar", "he"] }
  is_active        BOOLEAN NOT NULL DEFAULT true,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at       TIMESTAMPTZ
);

CREATE INDEX idx_venues_is_active ON venues (is_active) WHERE deleted_at IS NULL;
CREATE INDEX idx_venues_bounds ON venues USING GIST (bounds);
```

### `floors`

```sql
CREATE TABLE floors (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id         UUID NOT NULL REFERENCES venues(id),
  level            SMALLINT NOT NULL,         -- 0=ground, negative=basement, positive=upper
  name             TEXT NOT NULL,             -- "Ground Floor", "Level 2"
  name_i18n        JSONB NOT NULL DEFAULT '{}',
  floor_plan_url   TEXT,                      -- Sprint 1 interim: path to static SVG ("/static/floor-plans/..."). Replaced by floor_plan_versions FK in Sprint 2.
  bounds           GEOMETRY(Polygon, 4326),   -- floor boundary polygon
  altitude_m       NUMERIC(6, 2),             -- altitude above sea level for barometer calibration
  is_active        BOOLEAN NOT NULL DEFAULT true,
  sort_order       SMALLINT NOT NULL DEFAULT 0,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at       TIMESTAMPTZ,
  UNIQUE (venue_id, level)
);

CREATE INDEX idx_floors_venue_id ON floors (venue_id) WHERE is_active = true;
```

> **Sprint 1 Note:** `floor_plan_url` is a temporary column added for Sprint 1. It stores a direct path to a statically-served SVG file. In Sprint 2, when `floor_plan_versions` is introduced to support versioned map bundles, `floor_plan_url` will be migrated to reference the active version record and will be dropped from this table in a separate additive migration cycle.

---

## User Tables

### `users`

```sql
CREATE TABLE users (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email                 TEXT UNIQUE,              -- NULL for anonymous/guest users
  password_hash         TEXT,                     -- Argon2id; NULL for OAuth-only users
  role                  user_role NOT NULL DEFAULT 'user',
  venue_id              UUID REFERENCES venues(id), -- NULL for end users; set for staff/admin
  display_name          TEXT,
  locale                TEXT NOT NULL DEFAULT 'en',
  accessibility_prefs   JSONB NOT NULL DEFAULT '{}',
    -- { "elevatorOnly": false, "wheelchairAccessible": false }
  oauth_providers       JSONB NOT NULL DEFAULT '{}',
    -- { "google": "sub_value", "apple": "sub_value" }
  last_seen_at          TIMESTAMPTZ,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at            TIMESTAMPTZ
);

CREATE INDEX idx_users_email ON users (email) WHERE email IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX idx_users_venue_id ON users (venue_id, role) WHERE venue_id IS NOT NULL AND deleted_at IS NULL;
```

**Privacy Notes:** `email`, `display_name`, and `oauth_providers` are PII. These fields must be nulled on account deletion within 30 days of the deletion request. `password_hash` is not PII but must be cleared at deletion.

### `refresh_tokens`

```sql
CREATE TABLE refresh_tokens (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES users(id),
  token_hash   TEXT NOT NULL UNIQUE,      -- SHA-256 of the opaque token string
  family_id    UUID NOT NULL,             -- all tokens in one login chain share a family_id; replay detected by family
  expires_at   TIMESTAMPTZ NOT NULL,
  used_at      TIMESTAMPTZ,              -- NULL = not yet used
  revoked_at   TIMESTAMPTZ,              -- NULL = not revoked
  user_agent   TEXT,
  ip_address   INET,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens (user_id);
CREATE INDEX idx_refresh_tokens_token_hash ON refresh_tokens (token_hash);
```

---

## Map Tables

### `floor_plan_versions`

```sql
CREATE TABLE floor_plan_versions (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  floor_id      UUID NOT NULL REFERENCES floors(id),
  venue_id      UUID NOT NULL REFERENCES venues(id),
  version_hash  TEXT NOT NULL,           -- SHA-256 of the SVG bundle content
  file_url      TEXT NOT NULL,           -- S3 object URL; immutable once written
  is_active     BOOLEAN NOT NULL DEFAULT false,
  published_at  TIMESTAMPTZ,
  published_by  UUID REFERENCES users(id),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_floor_plan_versions_floor ON floor_plan_versions (floor_id) WHERE is_active = true;
```

### `pois` (Points of Interest)

```sql
CREATE TABLE pois (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id       UUID NOT NULL REFERENCES venues(id),
  floor_id       UUID NOT NULL REFERENCES floors(id),
  name           TEXT NOT NULL,
  name_i18n      JSONB NOT NULL DEFAULT '{}',
    -- { "ar": "...", "he": "..." }
  category       poi_category NOT NULL,
  location       GEOMETRY(Point, 4326) NOT NULL,   -- centroid point for routing
  polygon        GEOMETRY(Polygon, 4326),           -- store footprint (optional)
  metadata       JSONB NOT NULL DEFAULT '{}',
    -- { "phone": "...", "openingHours": "...", "website": "...", "tenantId": "..." }
  is_searchable  BOOLEAN NOT NULL DEFAULT true,
  is_promoted    BOOLEAN NOT NULL DEFAULT false,
  sort_order     INT NOT NULL DEFAULT 0,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at     TIMESTAMPTZ
);

CREATE INDEX idx_pois_venue_id ON pois (venue_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_pois_floor_id ON pois (floor_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_pois_location ON pois USING GIST (location);
CREATE INDEX idx_pois_category ON pois (venue_id, category) WHERE deleted_at IS NULL;
CREATE INDEX idx_pois_search ON pois USING GIN (to_tsvector('english', name));
CREATE INDEX idx_pois_promoted ON pois (venue_id, is_promoted) WHERE is_promoted = true AND deleted_at IS NULL;
```

---

## Navigation Graph Tables

### `navigation_graphs`

```sql
CREATE TABLE navigation_graphs (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id      UUID NOT NULL REFERENCES venues(id),
  floor_id      UUID NOT NULL REFERENCES floors(id),
  version_hash  TEXT NOT NULL,
  is_active     BOOLEAN NOT NULL DEFAULT false,
  computed_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  graph_data    JSONB NOT NULL             -- serialized adjacency list (cached also in Redis)
);

CREATE INDEX idx_nav_graphs_floor ON navigation_graphs (floor_id) WHERE is_active = true;
```

### `nav_nodes`

```sql
CREATE TABLE nav_nodes (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  graph_id      UUID NOT NULL REFERENCES navigation_graphs(id),
  floor_id      UUID NOT NULL REFERENCES floors(id),
  venue_id      UUID NOT NULL REFERENCES venues(id),
  node_type     nav_node_type NOT NULL,
  poi_id        UUID REFERENCES pois(id),    -- non-null when node_type = 'poi'
  position      GEOMETRY(Point, 4326) NOT NULL,
  is_accessible BOOLEAN NOT NULL DEFAULT true
);

CREATE INDEX idx_nav_nodes_graph ON nav_nodes (graph_id);
CREATE INDEX idx_nav_nodes_position ON nav_nodes USING GIST (position);
```

### `nav_edges`

```sql
CREATE TABLE nav_edges (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  graph_id         UUID NOT NULL REFERENCES navigation_graphs(id),
  from_node_id     UUID NOT NULL REFERENCES nav_nodes(id),
  to_node_id       UUID NOT NULL REFERENCES nav_nodes(id),
  distance_m       NUMERIC(8, 2) NOT NULL,
  estimated_seconds SMALLINT NOT NULL,       -- walking time estimate
  is_accessible    BOOLEAN NOT NULL DEFAULT true,
  is_bidirectional BOOLEAN NOT NULL DEFAULT true,
  path_geometry    GEOMETRY(LineString, 4326)   -- visual path for map overlay
);

CREATE INDEX idx_nav_edges_graph ON nav_edges (graph_id);
CREATE INDEX idx_nav_edges_from_node ON nav_edges (from_node_id);
```

---

## Navigation Session Tables

### `navigation_sessions`

```sql
CREATE TABLE navigation_sessions (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id          UUID REFERENCES users(id),    -- NULL for anonymous sessions
  venue_id         UUID NOT NULL REFERENCES venues(id),
  start_floor_id   UUID REFERENCES floors(id),
  end_floor_id     UUID REFERENCES floors(id),
  origin_poi_id    UUID REFERENCES pois(id),
  dest_poi_id      UUID REFERENCES pois(id),
  status           session_status NOT NULL DEFAULT 'active',
  route_snapshot   JSONB,                         -- copy of the route at session start
  distance_m       NUMERIC(8, 2),                 -- actual route distance
  started_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ended_at         TIMESTAMPTZ
);

CREATE INDEX idx_sessions_venue ON navigation_sessions (venue_id, started_at DESC);
CREATE INDEX idx_sessions_user ON navigation_sessions (user_id, started_at DESC) WHERE user_id IS NOT NULL;
CREATE INDEX idx_sessions_status ON navigation_sessions (venue_id, status) WHERE status = 'active';
```

### `navigation_events`

High-volume table. Partitioned by month for retention management and query performance.

```sql
CREATE TABLE navigation_events (
  id           UUID NOT NULL DEFAULT gen_random_uuid(),
  session_id   UUID NOT NULL REFERENCES navigation_sessions(id),
  venue_id     UUID NOT NULL,
  event_type   nav_event_type NOT NULL,
  floor_id     UUID REFERENCES floors(id),
  position     GEOMETRY(Point, 4326),      -- floor-level accuracy only after 24h
  event_data   JSONB NOT NULL DEFAULT '{}',
  occurred_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (id, occurred_at)
) PARTITION BY RANGE (occurred_at);

CREATE TABLE navigation_events_2026_07 PARTITION OF navigation_events
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

CREATE INDEX idx_nav_events_session ON navigation_events (session_id, occurred_at);
CREATE INDEX idx_nav_events_venue_time ON navigation_events (venue_id, occurred_at DESC);
CREATE INDEX idx_nav_events_position ON navigation_events USING GIST (position) WHERE position IS NOT NULL;
```

**Data Retention:** Raw position coordinates purged after 30 days. Sessions anonymized (`user_id = NULL`) after 90 days.

---

## Asset Tracking Tables

### `assets`

```sql
CREATE TABLE assets (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id        UUID NOT NULL REFERENCES venues(id),
  name            TEXT NOT NULL,
  asset_type      asset_type NOT NULL,
  beacon_uuid     TEXT,           -- BLE beacon UUID assigned to this asset
  beacon_major    SMALLINT,
  beacon_minor    SMALLINT,
  last_position   GEOMETRY(Point, 4326),
  last_floor_id   UUID REFERENCES floors(id),
  last_seen_at    TIMESTAMPTZ,
  metadata        JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_assets_venue ON assets (venue_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_assets_beacon ON assets (beacon_uuid, beacon_major, beacon_minor) WHERE beacon_uuid IS NOT NULL;
CREATE INDEX idx_assets_position ON assets USING GIST (last_position) WHERE last_position IS NOT NULL;
```

---

## Analytics Tables

### `analytics_daily_summaries`

Pre-aggregated to avoid expensive ad-hoc queries on `navigation_events`:

```sql
CREATE TABLE analytics_daily_summaries (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id              UUID NOT NULL REFERENCES venues(id),
  floor_id              UUID REFERENCES floors(id),  -- NULL = venue-level summary
  date                  DATE NOT NULL,
  total_sessions        INT NOT NULL DEFAULT 0,
  completed_sessions    INT NOT NULL DEFAULT 0,
  anonymous_sessions    INT NOT NULL DEFAULT 0,
  total_duration_sec    BIGINT NOT NULL DEFAULT 0,
  total_reroutes        INT NOT NULL DEFAULT 0,
  ios_sessions          INT NOT NULL DEFAULT 0,
  android_sessions      INT NOT NULL DEFAULT 0,
  UNIQUE (venue_id, floor_id, date)
);

CREATE INDEX idx_analytics_venue_date ON analytics_daily_summaries (venue_id, date DESC);
```

### `analytics_poi_stats`

```sql
CREATE TABLE analytics_poi_stats (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  poi_id            UUID NOT NULL REFERENCES pois(id),
  venue_id          UUID NOT NULL REFERENCES venues(id),
  date              DATE NOT NULL,
  destination_count INT NOT NULL DEFAULT 0,    -- times set as destination
  arrival_count     INT NOT NULL DEFAULT 0,    -- times actually reached
  avg_dwell_seconds INT,
  UNIQUE (poi_id, date)
);

CREATE INDEX idx_poi_stats_venue_date ON analytics_poi_stats (venue_id, date DESC);
```

---

## Migration Strategy

### Naming Convention
`YYYYMMDDHHMMSS_<verb>_<description>.ts`

Examples:
- `20260702120000_create_venues_floors_pois.ts`
- `20260715090000_add_pois_full_text_search_index.ts`
- `20260801140000_add_analytics_daily_summaries.ts`

### Applied Migrations

| File | Sprint | Tables Created |
|------|--------|----------------|
| `20260702120000_create_venues_floors_pois.ts` | 1A | `venues`, `floors`, `pois` |

### Rules
1. Migrations are additive. Dropping a column requires: add new → backfill → app stop referencing old → drop old (separate migration, separate deploy).
2. Every migration file has a `down()` that precisely reverses the `up()`. This is checked in CI.
3. NOT NULL columns added to existing tables must have a DEFAULT value.
4. Large data backfills run as background jobs — not inline in the migration.
5. Index creation on large tables uses `CREATE INDEX CONCURRENTLY` to avoid table locks.
