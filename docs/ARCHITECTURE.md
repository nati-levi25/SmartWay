# NaviSmart — System Architecture

**Version:** 1.0
**Date:** 2026-07-02
**Author:** Software Architect
**Status:** Approved

---

## 1. System Overview

NaviSmart is a multi-tenant indoor navigation platform. Three surfaces (Flutter mobile app, Next.js admin portal, partner REST API) are served by a single NestJS backend and a shared PostgreSQL + PostGIS data layer.

```
┌──────────────────────────────────────────────────────────────────┐
│  Client Surfaces                                                 │
│  ┌────────────────┐  ┌─────────────────┐  ┌──────────────────┐  │
│  │  Flutter App   │  │  Admin Portal   │  │  Partner API     │  │
│  │  iOS / Android │  │  Next.js 14     │  │  REST / Webhooks │  │
│  └───────┬────────┘  └────────┬────────┘  └────────┬─────────┘  │
└──────────┼───────────────────┼─────────────────────┼────────────┘
           │ REST + WebSocket   │ REST                │ REST
           ▼                   ▼                     ▼
┌──────────────────────────────────────────────────────────────────┐
│  API Gateway                                                     │
│  TLS termination · Rate limiting · Request ID injection          │
└──────────────────────────┬───────────────────────────────────────┘
                           │
┌──────────────────────────▼───────────────────────────────────────┐
│  NestJS Backend — Modular Monolith                               │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌────────────┐  ┌──────────────┐  │
│  │   Auth   │  │  Venues  │  │ Navigation │  │  Analytics   │  │
│  └──────────┘  └──────────┘  └────────────┘  └──────────────┘  │
│  ┌──────────┐  ┌──────────┐  ┌────────────┐  ┌──────────────┐  │
│  │  Users   │  │   Maps   │  │   Assets   │  │ Integrations │  │
│  └──────────┘  └──────────┘  └────────────┘  └──────────────┘  │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐   │
│  │  Internal Event Bus (BullMQ / Redis Streams)             │   │
│  └───────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌──────────────────────┐  ┌─────────────────────────────────┐  │
│  │  WebSocket Gateway   │  │  Background Job Processors      │  │
│  │  (Socket.IO)         │  │  (BullMQ Workers)               │  │
│  └──────────────────────┘  └─────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
           │
┌──────────▼───────────────────────────────────────────────────────┐
│  Data Layer                                                      │
│  ┌────────────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  PostgreSQL 16     │  │   Redis 7    │  │  Object Storage  │  │
│  │  + PostGIS 3.4     │  │  Cache + PubSub│ │  (S3-compatible) │  │
│  │  Primary + Replica │  └──────────────┘  └──────────────────┘  │
│  └────────────────────┘                                          │
└──────────────────────────────────────────────────────────────────┘
```

---

## 2. Backend Module Architecture

The NestJS backend is a **modular monolith**: one deployable unit with clearly bounded internal modules. Module boundaries are enforced — modules communicate exclusively through public service interfaces. No module may import a repository or entity from another module.

### Module Responsibilities

| Module         | Responsibility                                                     |
|----------------|--------------------------------------------------------------------|
| `AuthModule`   | JWT issuance, refresh token rotation, OAuth2 callbacks, guards     |
| `UsersModule`  | User account CRUD, accessibility preferences, account deletion     |
| `VenuesModule` | Venue and floor CRUD, venue settings, tenant context               |
| `MapsModule`   | Floor plan version management, SVG upload, map bundle generation   |
| `NavigationModule` | Graph management, route computation, WebSocket gateway, session lifecycle |
| `SearchModule` | POI full-text search, natural language search (LLM integration)    |
| `AssetsModule` | Asset registration, beacon association, live asset tracking        |
| `AnalyticsModule` | Event ingestion, aggregation jobs, analytics query API          |
| `NotificationsModule` | Push notification dispatch (FCM/APNs), location trigger evaluation |
| `IntegrationsModule` | Webhook dispatch, partner API key management, external sync     |

### Inter-Module Communication

```
NavigationModule needs user preferences → calls UsersService.getPreferences(userId)
AnalyticsModule needs venue metadata → calls VenuesService.getVenueById(venueId)
NotificationsModule needs POI locations → calls MapsService.getPoisForVenue(venueId)
```

Forbidden patterns:
- `NavigationModule` importing `UsersRepository` directly
- Any module using raw SQL to query another module's tables
- Circular module imports

---

## 3. Navigation Architecture

### Graph Model

The indoor navigation graph is a weighted directed graph:

- **Nodes** represent navigable points: POIs, corridor intersections, elevator lobbies, stair landings, building entrances, emergency exits.
- **Edges** represent walkable connections between nodes with attributes: `distance_m`, `is_accessible`, `is_bidirectional`, `estimated_seconds`.
- **Multi-floor graphs** are connected by elevator and stair nodes: a node on floor N has edges to its counterpart on floors N-1 and N+1 with appropriate traversal time weights.

### Route Computation Flow

```
Client request: { fromPoiId, toPoiId, options: { accessibleOnly } }
         │
         ▼
NavigationService.computeRoute()
         │
         ├── Load graph from Redis cache (key: map:{venueId}:{version})
         │   └── On cache miss: load from DB → cache → proceed
         │
         ├── Select cost function based on options
         │   ├── default: shortest distance (Dijkstra's)
         │   └── accessibleOnly: filter edges where is_accessible=false
         │
         ├── Run Dijkstra's on the in-memory graph
         │
         ├── If no path: return ROUTE_UNREACHABLE error
         │
         └── Return: { segments[], instructions[], distance_m, estimated_seconds }
```

### Real-Time Position Flow

```
Flutter app scans BLE/WiFi → sends to POST /api/v1/positioning/locate
         │
         ▼
PositioningService
  ├── Load fingerprint database for venue+floor from cache
  ├── Run weighted KNN matching (k=3)
  ├── Apply Kalman filter with PDR input from client IMU
  └── Return corrected position { lat, lng, floorId, accuracy_m }
         │
         ▼
Flutter app: update NavigationBloc with new position
  ├── Re-render user dot on map
  ├── Check if position deviates > 5m from route → trigger reroute
  └── Send position:update via WebSocket for asset tracking / admin view
```

---

## 4. Data Architecture

### PostgreSQL + PostGIS

PostgreSQL 16 with the PostGIS 3.4 extension is the primary data store. PostGIS provides:
- `GEOMETRY` types for storing coordinates, polygons, and paths
- Spatial indexes (GiST) for proximity queries
- Functions like `ST_DWithin`, `ST_Distance`, `ST_Contains` for geospatial operations

All indoor coordinates are stored as WGS84 (SRID 4326) geometry even though they are technically indoor positions. This allows standard geospatial tooling to work without modification.

A read replica is used for analytics queries to prevent heavy aggregation queries from impacting navigation API latency.

### Redis

Redis serves two roles:

**Cache:** Map bundles (navigation graph + metadata), POI lists, JWT payload cache, search result cache. Cache-aside pattern — all cache misses fall back to PostgreSQL.

**Pub/Sub and Job Queue:** BullMQ uses Redis as its backing store for background job queues. The WebSocket gateway uses Redis pub/sub for broadcasting position updates across multiple backend replicas.

### Object Storage (S3-Compatible)

Floor plan SVG files and pre-processed tile bundles are stored in object storage. Files are immutable once published — each map version has a unique path. CDN caching is applied at the object storage level.

---

## 5. Authentication Architecture

```
Login flow:
  POST /auth/login
    → validate credentials
    → issue access_token (JWT RS256, 15min)
    → issue refresh_token (opaque UUID, stored hashed, 30d)
    → return both tokens to client

Token refresh:
  POST /auth/refresh { refreshToken }
    → validate refresh_token exists and not expired
    → invalidate old refresh_token (rotation)
    → issue new access_token + new refresh_token
    → if refresh_token already used: invalidate entire session family (theft detection)

Request authentication:
  Authorization: Bearer <access_token>
    → JwtAuthGuard verifies signature and expiry
    → Extracts { sub, role, venueId, jti } from claims
    → Injects into request context
    → TenantInterceptor reads venueId → injects TenantContext

OAuth2 (Google, Apple):
  → Verify ID token with provider's public key
  → Look up or create user by provider sub
  → Issue NaviSmart access_token + refresh_token (same flow as above)
```

---

## 6. Multi-Tenancy

Every resource in the system belongs to a venue (tenant). Isolation is enforced at three levels:

1. **JWT claims:** `venue_id` is embedded in the JWT for staff and admin roles. The backend trusts this claim for tenant filtering — no tenant lookup required per request.

2. **Service layer:** All service methods that operate on tenant-scoped resources accept a `TenantContext` parameter (injected by `TenantInterceptor`) and filter all database queries by `venue_id`. This is the primary isolation boundary.

3. **Database:** All resource tables include a `venue_id` foreign key column. A CI lint rule enforces that any migration adding a resource table includes `venue_id`. A PostgreSQL role with row-level security is considered for a future hardening phase.

Super admins (`role = SUPER_ADMIN`) have cross-tenant access. Their actions are logged to an append-only audit log.

---

## 7. Scalability Considerations

### Current Architecture Limits

The modular monolith with a single PostgreSQL primary handles the load target of 10,000 concurrent sessions comfortably. PostgreSQL read replica handles analytics query load without impacting navigation API latency.

### Planned Evolution Paths

When load exceeds the modular monolith's capacity, the most likely extraction candidates in priority order are:

1. **Positioning service** — CPU-intensive (KNN, Kalman filter) and stateless; easy to extract as a separate service
2. **Analytics pipeline** — high-write volume from event ingestion; a time-series database (TimescaleDB) or stream processor (Kafka) may be warranted at scale
3. **WebSocket gateway** — stateful; benefits from a dedicated service with a Redis-backed message bus already in place

No extraction should occur before we have load data from real production traffic. Premature decomposition increases operational overhead without delivering scale benefits.

---

## 8. Architecture Decision Records

ADRs for significant decisions are stored in `docs/adr/`. Current ADRs:

| ADR     | Decision                                     | Status   |
|---------|----------------------------------------------|----------|
| ADR-001 | Use modular monolith over microservices      | Accepted |
| ADR-002 | Use Dijkstra's over A* for pathfinding       | Accepted |
| ADR-003 | Store indoor coordinates as WGS84 PostGIS    | Accepted |
| ADR-004 | Use BullMQ over direct Redis pub/sub for jobs| Accepted |
| ADR-005 | BLoC pattern for Flutter state management    | Accepted |
| ADR-006 | Use SVG as the floor plan file format        | Accepted |
