# SmartWay — API Specification

**Version:** v1
**Base URL:** `https://api.smartway.app/api/v1`
**Date:** 2026-07-02

All endpoints require `Content-Type: application/json`. All timestamps are ISO 8601 UTC. All IDs are UUIDs.

---

## Authentication

### Headers

```
Authorization: Bearer <access_token>
```

Access tokens are JWTs signed with RS256. They expire in 15 minutes. Use the refresh endpoint to obtain a new access token without re-authentication.

### Endpoints

#### POST /auth/register
Create a new user account.

**Auth:** None (public)

**Request:**
```json
{
  "email": "user@example.com",
  "password": "minimum 8 characters",
  "displayName": "Jane Smith",
  "locale": "en"
}
```

**Response 201:**
```json
{
  "data": {
    "accessToken": "eyJhbGci...",
    "refreshToken": "7f4e2b9c...",
    "user": { "id": "uuid", "email": "user@example.com", "role": "user" }
  }
}
```

**Errors:** `VALIDATION_ERROR` (400), `EMAIL_ALREADY_EXISTS` (409)

---

#### POST /auth/login
Authenticate with email and password.

**Auth:** None (public)

**Request:**
```json
{ "email": "user@example.com", "password": "..." }
```

**Response 200:**
```json
{
  "data": {
    "accessToken": "eyJhbGci...",
    "refreshToken": "7f4e2b9c...",
    "user": { "id": "uuid", "email": "user@example.com", "role": "user" }
  }
}
```

**Errors:** `INVALID_CREDENTIALS` (401), `ACCOUNT_LOCKED` (423) after 5 failed attempts

---

#### POST /auth/refresh
Exchange a refresh token for a new access token.

**Auth:** None (public)

**Request:**
```json
{ "refreshToken": "7f4e2b9c..." }
```

**Response 200:** Same shape as login response. The old refresh token is invalidated; a new one is issued.

**Errors:** `REFRESH_TOKEN_INVALID` (401), `REFRESH_TOKEN_EXPIRED` (401)

---

#### POST /auth/logout
Invalidate the current refresh token.

**Auth:** Required

**Request:**
```json
{ "refreshToken": "7f4e2b9c..." }
```

**Response:** 204 No Content

---

## Venues

#### GET /venues
List venues available to the authenticated user. For end users: returns publicly discoverable venues. For venue admins: returns their venue only. For super admins: returns all venues.

**Auth:** Required

**Query params:**
- `cursor` — pagination cursor
- `limit` — default 20, max 100
- `type` — filter by venue type: `mall | hospital | university | airport | other`
- `near[lat]`, `near[lng]`, `near[radius_m]` — filter venues within radius of coordinates

**Response 200:**
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "Grand Central Mall",
      "type": "mall",
      "address": { "street": "...", "city": "Tel Aviv", "country": "IL", "postalCode": "6100101" },
      "timezone": "Asia/Jerusalem",
      "isActive": true,
      "mapVersion": "sha256:abc123",
      "floorCount": 4,
      "createdAt": "2026-01-15T10:00:00Z"
    }
  ],
  "meta": { "cursor": "...", "hasMore": false, "total": 12 }
}
```

---

#### GET /venues/:venueId
Get detailed venue information including floor list.

**Auth:** Required

**Response 200:**
```json
{
  "data": {
    "id": "uuid",
    "name": "Grand Central Mall",
    "type": "mall",
    "address": { ... },
    "timezone": "Asia/Jerusalem",
    "settings": { "primaryColor": "#1A73E8", "features": { "promotions": true, "assetTracking": false } },
    "floors": [
      { "id": "uuid", "level": 0, "name": "Ground Floor", "isActive": true, "sortOrder": 0 },
      { "id": "uuid", "level": 1, "name": "Level 1", "isActive": true, "sortOrder": 1 }
    ],
    "mapVersion": "sha256:abc123",
    "isActive": true
  }
}
```

**Errors:** `VENUE_NOT_FOUND` (404)

---

## Maps

#### GET /venues/:venueId/map-bundle
Download the map bundle for a venue. The bundle includes navigation graph data and metadata for all floors.

**Auth:** Required

**Query params:**
- `version` — if provided and matches the current version, returns `304 Not Modified`

**Response 200:** Returns a JSON map bundle:
```json
{
  "data": {
    "venueId": "uuid",
    "version": "sha256:abc123",
    "generatedAt": "2026-07-01T08:00:00Z",
    "floors": [
      {
        "floorId": "uuid",
        "level": 0,
        "name": "Ground Floor",
        "svgUrl": "https://cdn.smartway.app/maps/uuid/floor-0/v3.svg",
        "bounds": { "minLat": 32.08, "maxLat": 32.09, "minLng": 34.77, "maxLng": 34.78 },
        "graph": {
          "nodes": [ { "id": "uuid", "type": "poi", "lat": 32.085, "lng": 34.775, "poiId": "uuid" } ],
          "edges": [ { "from": "uuid", "to": "uuid", "distance_m": 45.2, "accessible": true } ]
        }
      }
    ]
  }
}
```

**Errors:** `VENUE_NOT_FOUND` (404), `MAP_NOT_PUBLISHED` (422)

---

## Points of Interest

#### GET /venues/:venueId/pois
List all active POIs for a venue.

**Auth:** Required

**Query params:**
- `floorId` — filter to a specific floor
- `category` — filter by category: `store | restroom | elevator | stair | exit | info | parking | food | medical | atm | other`
- `search` — full-text search on POI name
- `near[lat]`, `near[lng]`, `near[radius_m]` — filter by proximity
- `accessibleOnly` — if `true`, return only POIs reachable via accessible paths

**Response 200:**
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "Starbucks",
      "nameI18n": { "ar": "ستاربكس", "he": "סטארבקס" },
      "category": "food",
      "floorId": "uuid",
      "floorLevel": 1,
      "location": { "lat": 32.0852, "lng": 34.7776 },
      "metadata": { "phone": "+972-3-000-0000", "openingHours": "08:00-22:00" },
      "isSearchable": true
    }
  ],
  "meta": { "cursor": null, "hasMore": false, "total": 128 }
}
```

---

#### GET /venues/:venueId/pois/:poiId
Get a single POI.

**Auth:** Required

**Response 200:** Single POI object (same shape as list item)

**Errors:** `POI_NOT_FOUND` (404)

---

## Navigation

#### POST /navigation/route
Compute a route between two points in a venue.

**Auth:** Required

**Request:**
```json
{
  "venueId": "uuid",
  "from": {
    "type": "poi",
    "poiId": "uuid"
  },
  "to": {
    "type": "poi",
    "poiId": "uuid"
  },
  "options": {
    "accessibleOnly": false,
    "optimize": "distance"
  }
}
```

`from` and `to` can be:
- `{ "type": "poi", "poiId": "uuid" }` — route from/to a POI
- `{ "type": "coordinates", "lat": 32.085, "lng": 34.775, "floorId": "uuid" }` — route from/to coordinates

**Response 200:**
```json
{
  "data": {
    "distance_m": 234.5,
    "estimated_seconds": 195,
    "isAccessible": false,
    "segments": [
      {
        "floorId": "uuid",
        "floorLevel": 0,
        "floorName": "Ground Floor",
        "path": [ { "lat": 32.085, "lng": 34.775 }, { "lat": 32.086, "lng": 34.776 } ],
        "instructions": [
          { "type": "start", "text": "Start at Starbucks" },
          { "type": "turn_left", "text": "Turn left at the fountain", "distance_m": 45 },
          { "type": "elevator", "text": "Take elevator to Level 1", "targetFloorId": "uuid" },
          { "type": "arrive", "text": "You have arrived at Zara" }
        ]
      }
    ]
  }
}
```

**Errors:** `VENUE_NOT_FOUND` (404), `POI_NOT_FOUND` (404), `ROUTE_UNREACHABLE` (422), `MAP_NOT_PUBLISHED` (422)

---

#### POST /navigation/sessions
Start a navigation session. Required for analytics and personalization.

**Auth:** Required (or anonymous with session token)

**Request:**
```json
{
  "venueId": "uuid",
  "originPoiId": "uuid",
  "destinationPoiId": "uuid",
  "routeSnapshot": { /* route object from /navigation/route */ }
}
```

**Response 201:**
```json
{
  "data": { "sessionId": "uuid", "startedAt": "2026-07-02T14:30:00Z" }
}
```

---

#### PATCH /navigation/sessions/:sessionId
Update session status (end session or mark abandoned).

**Auth:** Required

**Request:**
```json
{ "status": "completed" }
```

`status` must be `completed` or `abandoned`.

**Response 200:** Updated session object.

---

## Positioning

#### POST /positioning/locate
Submit sensor scan data to receive a corrected indoor position.

**Auth:** Required

**Request:**
```json
{
  "venueId": "uuid",
  "bleScan": [
    { "uuid": "12345678-...", "major": 1, "minor": 5, "rssi": -65 }
  ],
  "wifiScan": [
    { "bssid": "00:11:22:33:44:55", "rssi": -72 }
  ],
  "barometerHpa": 1013.2,
  "imu": { "stepsSinceLast": 3, "headingDeg": 245 }
}
```

**Response 200:**
```json
{
  "data": {
    "lat": 32.0853,
    "lng": 34.7818,
    "floorId": "uuid",
    "floorLevel": 1,
    "accuracy_m": 3.2,
    "confidence": 0.87
  }
}
```

**Errors:** `VENUE_NOT_FOUND` (404), `POSITIONING_UNAVAILABLE` (503) if fingerprint data not yet collected for venue

---

## Search

#### GET /search
Search for POIs across a venue.

**Auth:** Required

**Query params:**
- `q` (required) — search query (text or natural language)
- `venueId` (required) — target venue
- `floorId` — limit to one floor
- `category` — limit to one category
- `near[lat]`, `near[lng]` — boost results near this position
- `limit` — default 10, max 50

**Response 200:**
```json
{
  "data": [
    {
      "poi": { /* full POI object */ },
      "score": 0.94,
      "distance_m": 45.2,
      "matchType": "name_exact"
    }
  ],
  "meta": { "query": "starbucks", "intentParsed": null, "total": 3 }
}
```

When the NL search engine is active and an intent was parsed:
```json
"meta": { "query": "nearest coffee shop", "intentParsed": { "category": "food", "subcategory": "coffee", "modifier": "nearest" } }
```

---

## Analytics (Admin Only)

#### GET /venues/:venueId/analytics/summary
**Auth:** `VENUE_ADMIN` or `SUPER_ADMIN`

**Query params:**
- `from` — ISO date (default: 30 days ago)
- `to` — ISO date (default: today)

**Response 200:**
```json
{
  "data": {
    "totalSessions": 14823,
    "completedSessions": 13204,
    "completionRate": 0.891,
    "averageDurationSeconds": 183,
    "topDestinations": [
      { "poiId": "uuid", "poiName": "Restrooms - Level 1", "sessionCount": 2841 }
    ],
    "sessionsByDay": [
      { "date": "2026-07-01", "count": 487 }
    ]
  }
}
```

---

## WebSocket (Real-Time)

**Namespace:** `/navigation`
**URL:** `wss://api.smartway.app/navigation`
**Auth:** Pass access token in `auth.token` during Socket.IO handshake.

### Client → Server Events

| Event               | Payload                                   | Description                          |
|---------------------|-------------------------------------------|--------------------------------------|
| `session:join`      | `{ sessionId, venueId }`                  | Join the session room                |
| `position:update`   | `{ lat, lng, floorId, accuracy }`         | Send position to server              |
| `session:heartbeat` | `{ sessionId }`                           | Keep session alive (every 30s)       |

### Server → Client Events

| Event               | Payload                                   | Description                          |
|---------------------|-------------------------------------------|--------------------------------------|
| `position:corrected`| `{ lat, lng, floorId, accuracy, confidence }` | Server-corrected position        |
| `route:recalculate` | `{ reason: 'deviation' | 'map_update' }` | Client should request a new route   |
| `venue:alert`       | `{ type, message, poiId? }`              | Venue-level alert to display        |
| `session:expired`   | `{ reason }`                             | Session timed out                   |

---

## Standard Error Codes

| Code                          | HTTP | Description                                    |
|-------------------------------|------|------------------------------------------------|
| `VALIDATION_ERROR`            | 400  | Input fails DTO validation                    |
| `UNAUTHORIZED`                | 401  | Missing, expired, or invalid access token     |
| `REFRESH_TOKEN_INVALID`       | 401  | Refresh token not found or already used       |
| `FORBIDDEN`                   | 403  | Insufficient role or wrong venue              |
| `VENUE_NOT_FOUND`             | 404  | Venue does not exist or access denied         |
| `POI_NOT_FOUND`               | 404  | POI does not exist in this venue              |
| `SESSION_NOT_FOUND`           | 404  | Navigation session not found                  |
| `EMAIL_ALREADY_EXISTS`        | 409  | Registration email already in use             |
| `ACCOUNT_LOCKED`              | 423  | Too many failed login attempts                |
| `ROUTE_UNREACHABLE`           | 422  | No path exists between origin and destination |
| `MAP_NOT_PUBLISHED`           | 422  | Venue map not yet published                   |
| `POSITIONING_UNAVAILABLE`     | 503  | Fingerprint data not available for this venue |
| `RATE_LIMIT_EXCEEDED`         | 429  | Request rate limit exceeded                   |
| `INTERNAL_ERROR`              | 500  | Unexpected server error                       |
