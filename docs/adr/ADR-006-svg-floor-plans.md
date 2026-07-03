# ADR-006: Use SVG as the Floor Plan Format

**Status:** Accepted
**Date:** 2026-07-02
**Author:** Software Architect

---

## Context

The NaviSmart platform must serve indoor floor plan images to mobile clients and the admin portal. The format chosen affects rendering fidelity, file size, interactive capabilities, and the feasibility of linking map elements to backend POI data.

Candidates evaluated:

| Format | Type | Resolution-independent | Interactive | Editable in design tools |
|--------|------|------------------------|-------------|--------------------------|
| PNG / JPEG | Raster | No | No | Yes (Figma, Photoshop) |
| SVG | Vector | Yes | Yes | Yes (Figma, Illustrator, Inkscape) |
| Tiles (MVT/PNG tile pyramid) | Raster/Vector hybrid | Yes | Limited | Requires GIS tooling |
| PDF | Vector/Raster hybrid | Partially | No | Yes (Illustrator, CAD) |

---

## Decision

**Use SVG as the floor plan file format for Sprint 1 and Sprint 2.**

Floor plan SVGs are served as static assets from `backend/public/floor-plans/` with the URL prefix `/static/floor-plans/`. Each floor has exactly one active SVG. The SVG `viewBox` maps to the floor's WGS84 `bounds` polygon for coordinate transformation.

The `floors` table includes a `floor_plan_url TEXT` column (added in migration `20260702120000_create_venues_floors_pois.ts`) to store the served URL. This column is an interim measure for Sprint 1. In Sprint 2, it will be replaced by a `floor_plan_versions` table that tracks version history, S3 storage, hash-based cache busting, and publish/rollback workflows.

---

## Rationale

### 1. Vector format renders crisply at all zoom levels

Raster formats (PNG/JPEG) require multiple resolution variants or produce blurry output when zoomed. SVG scales to any zoom level or screen density without quality loss, which is essential for a navigation use case where users zoom in to find a specific store.

### 2. Element IDs enable POI linking

SVG elements carry `id` attributes (e.g., `id="starbucks"`, `id="main-entrance"`). The rendering client (Flutter or web browser) can highlight specific elements, animate a selected POI, and overlay navigation route paths on top of the floor plan by targeting elements by ID — without requiring a secondary data request.

### 3. Standard web toolchain

SVG is natively supported in web browsers and renderable in `flutter_map` (via `flutter_svg`). No proprietary SDK, tile server, or custom binary format is required. The admin portal can render SVG directly in `<img>` tags or inline for editing.

### 4. Editable in standard design tools

Venue managers and designers can create and modify floor plans in Figma, Adobe Illustrator, or Inkscape and export SVG directly. No GIS expertise or specialized tooling is required for initial venue onboarding.

### 5. Self-contained and cacheable

A single SVG file contains the full floor plan. It is served as a static file, trivially cacheable by CDN or service worker, and requires no tile stitching logic on the client.

---

## Trade-offs Accepted

| Trade-off | Mitigation |
|-----------|-----------|
| SVG performance degrades for extremely complex floor plans (>10,000 elements) | Venue floor plans are simplified architectural drawings, not full CAD exports. Complexity is bounded by design guidelines. |
| No built-in tile pyramid for progressive loading at different zoom levels | Acceptable for Sprint 1 — floors fit in a single SVG under 200 KB. Sprint 2 may introduce tiling for hospital/airport-scale venues. |
| SVG does not natively represent 3D or multi-level floor plans in one file | One SVG per floor level. Multi-floor navigation is handled at the routing layer, not the rendering layer. |
| Static file serving from NestJS is not suitable for production at scale | Sprint 1 uses `express.static`. Sprint 2 moves SVGs to S3/CDN with version-hashed URLs. |

---

## SVG Conventions

To ensure consistency and support future tooling:

1. Every POI room element carries an `id` matching the POI slug (e.g., `id="starbucks"`, `id="food-court"`).
2. The SVG `viewBox` is always `0 0 <width> <height>` (origin at top-left).
3. Coordinate mapping: `lon = bounds.minLon + (svgX / viewBoxWidth) × (bounds.maxLon - bounds.minLon)`, `lat = bounds.maxLat - (svgY / viewBoxHeight) × (bounds.maxLat - bounds.minLat)`.
4. The SVG includes a `<title>` element for accessibility.
5. Floor label, north compass, and scale bar are required elements.

---

## Consequences

- `floors.floor_plan_url` stores the path to the served SVG (e.g., `/static/floor-plans/navismart-demo-mall-ground.svg`).
- `main.ts` uses `NestExpressApplication` with `app.useStaticAssets(join(__dirname, '..', 'public'), { prefix: '/static' })`.
- Flutter clients fetch the SVG URL from the floors API response and render with `flutter_svg`.
- Migration `20260702120000_create_venues_floors_pois.ts` creates `floor_plan_url TEXT` on `floors`.
- Sprint 2 will introduce `floor_plan_versions` table and migrate `floor_plan_url` to reference the active version.
