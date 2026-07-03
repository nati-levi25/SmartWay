# ADR-003: Store Indoor Coordinates as WGS84 (SRID 4326) via PostGIS

**Status:** Accepted
**Date:** 2026-07-02
**Author:** Software Architect

---

## Context

Indoor navigation requires associating every POI, navigation node, and floor boundary with a coordinate system. Two broad approaches exist:

**Option A — Local/custom coordinate system:** Assign each floor plan an arbitrary pixel or meter-based origin (e.g., `(0, 0)` at the bottom-left corner). All coordinates are relative offsets. Commonly used by gaming engines and CAD tools.

**Option B — WGS84 global coordinates via PostGIS:** Store all geometry as real-world latitude/longitude using SRID 4326, the same coordinate reference system used by GPS. PostGIS `GEOMETRY(Point, 4326)` and `GEOMETRY(Polygon, 4326)` types are used.

---

## Decision

**Store all indoor spatial data as WGS84 (SRID 4326) geometry in PostGIS.**

Every POI location, floor boundary, venue boundary, navigation node, and path geometry is a real-world WGS84 coordinate. Floors share the same global coordinate space — no per-floor origin or transformation matrix is needed.

---

## Rationale

### 1. Standard geospatial tooling works without modification

PostGIS spatial functions (`ST_DWithin`, `ST_Distance`, `ST_Contains`, `ST_AsGeoJSON`, GiST indexes) all operate natively on SRID 4326. Proximity queries such as "find venues near me" or "find the nearest accessible exit" are single SQL expressions with no coordinate transformation step.

### 2. GPS integration is trivial

When a device receives a GPS fix outdoors (entering or leaving the venue) and transitions to indoor positioning, no coordinate system handoff is required. The GPS `(lat, lng)` maps directly to the indoor coordinate space.

### 3. Map overlays are standard

Rendering a floor plan SVG overlaid on a basemap (Mapbox, MapLibre, OpenStreetMap) requires only the `bounds` polygon. No homography or affine transform is needed per device, per floor, or per zoom level.

### 4. Multi-floor buildings share one coordinate space

Navigation across floors — routing from floor 0 to floor 2 — requires no coordinate-space merge. All floor graphs are expressed in the same reference frame and can be queried together.

### 5. Data portability

GeoJSON, a standard JSON serialization of WGS84 geometry, is the universal interchange format for geospatial data. All API responses that include geometry serialize via `ST_AsGeoJSON()`, producing RFC 7946-compliant output consumable by any GIS tool, mapping SDK, or partner.

---

## Trade-offs Accepted

| Trade-off | Mitigation |
|-----------|-----------|
| Decimal-degree precision for indoor use (±1 cm at sub-meter level) is lower than a local coordinate system with integer pixel coordinates | Sub-meter precision is achievable with `NUMERIC(10,7)` stored coordinates. Indoor navigation at human walking scale does not require sub-centimeter precision. |
| Venue mapping requires surveyors or GPS-tagged reference points during initial setup | One-time calibration per venue. GPS reference points (venue entrance, known landmarks) are collected during site survey and used to georectify the SVG floor plan. |
| Arbitrary local coordinates allow easier artist/CAD workflows | Floor plan SVGs are authored in local coordinates. A per-floor `bounds` polygon provides the affine transform to WGS84 at render time. |

---

## Consequences

- All entity geometry columns use `GEOMETRY(Point, 4326)` or `GEOMETRY(Polygon, 4326)`.
- All spatial indexes are GiST indexes on these columns.
- TypeORM entities declare geometry columns with `{ type: 'geometry', spatialFeatureType: 'Point', srid: 4326 }`.
- All raw SQL reads use `ST_AsGeoJSON(column)::json` to return RFC 7946 GeoJSON.
- API responses include geometry as GeoJSON objects, not raw coordinate pairs.
- The demo venue (NaviSmart Demo Mall) is placed at real-world coordinates near Tel Aviv, Israel (32.0740°N, 34.7921°E).
