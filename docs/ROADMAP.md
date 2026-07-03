# NaviSmart — Product Roadmap

**Version:** 1.0
**Date:** 2026-07-02
**Owner:** CTO / Product Lead
**Horizon:** 12 months (Q3 2026 — Q2 2027)

This roadmap reflects current planning. Timelines are targets, not commitments. Priorities shift based on commercial pipeline, customer feedback, and engineering capacity. The roadmap is reviewed at the start of each sprint and formally revised monthly.

---

## Strategic Pillars

1. **Navigate** — Best-in-class indoor routing accuracy and reliability across all supported venue types.
2. **Operate** — Give venue operators complete self-service control over their NaviSmart deployment.
3. **Engage** — Turn navigation sessions into commercial value through analytics, promotions, and integrations.
4. **Scale** — Build the infrastructure and partner ecosystem to support 100+ venues.

---

## Phase 1 — Foundation (Q3 2026)

**Goal:** Ship a production-quality navigation experience to the first 3 paying venues.

### Core Navigation
- [x] Flutter app: map display with pan, zoom, floor switching
- [x] Flutter app: POI search by name and category
- [x] Flutter app: turn-by-turn routing with step instructions
- [x] Flutter app: multi-floor navigation with elevator/stair transitions
- [x] Flutter app: offline navigation from cached map bundle
- [x] Backend: Dijkstra's pathfinding on pre-computed venue graph
- [x] Backend: graph pre-computation triggered on map publish
- [x] Backend: map versioning and cache invalidation

### Positioning
- [ ] Backend: WiFi fingerprint matching (weighted KNN)
- [ ] Flutter: BLE scan via platform channel
- [ ] Flutter: WiFi RSSI scan via platform channel
- [ ] Backend: Kalman filter sensor fusion
- [ ] Flutter: PDR (Pedestrian Dead Reckoning) with IMU
- [ ] Backend: floor detection from barometer + BLE RSSI

### Accessibility
- [ ] Accessibility routing mode (elevator-only, accessible paths)
- [ ] TalkBack / VoiceOver support for turn instructions
- [ ] High-contrast map mode

### Admin Portal
- [ ] Venue creation wizard
- [ ] Floor plan upload (SVG) and visual editor
- [ ] POI placement and management
- [ ] Navigation path drawing tool
- [ ] Map publish workflow with preview
- [ ] Basic analytics dashboard (sessions, top destinations, duration)

### Auth and Accounts
- [ ] Email + password registration and login
- [ ] Google OAuth2 (mobile)
- [ ] Apple Sign-In (iOS)
- [ ] Anonymous navigation sessions
- [ ] User accessibility preferences persist across sessions

### Infrastructure
- [ ] Docker Compose local development stack
- [ ] GitHub Actions CI (lint, test, coverage, security audit)
- [ ] Staging environment with automated deployment on `main`
- [ ] Production deployment pipeline with manual approval gate
- [ ] Sentry error tracking (backend + Flutter + admin)
- [ ] PostgreSQL automated backups

**Milestone:** 3 commercial venue deployments with documented accuracy > 3m at p90.

---

## Phase 2 — Engagement and Commerce (Q4 2026)

**Goal:** Give venue operators tools to drive commercial value from navigation sessions. Hit $200K ARR.

### Promotions and Targeting
- [ ] Sponsored POI creation (highlighted on map)
- [ ] Promotion scheduling (start/end date, active hours)
- [ ] Category-based targeting (show promotion to users searching for related categories)
- [ ] Proximity-triggered promotion (activate when user is within X meters)
- [ ] Promotion analytics (impressions, conversions to navigation)

### Push Notifications
- [ ] Location-triggered push notifications
- [ ] Geofence zone definition in admin portal
- [ ] User notification opt-in flow (mobile)
- [ ] FCM (Android) and APNs (iOS) integration
- [ ] Notification scheduling and frequency capping

### Advanced Analytics
- [ ] Footfall heatmap overlay on floor plan
- [ ] Zone dwell time analysis
- [ ] Daily/weekly/monthly trend reports
- [ ] Data export to CSV
- [ ] Tenant portal (read-only store-level analytics for retail tenants)

### Multi-Language Support
- [ ] Arabic (RTL) full support — mobile and admin
- [ ] Hebrew (RTL) full support — mobile and admin
- [ ] POI name translations stored per language in database
- [ ] Admin portal: translation management UI

### Performance and Reliability
- [ ] API read replica for analytics queries
- [ ] Redis cache for all high-frequency endpoints
- [ ] Load testing to 5,000 concurrent sessions
- [ ] Alerting and on-call runbooks

**Milestone:** 10 commercial venues. First enterprise contract renewal.

---

## Phase 3 — Enterprise and Integrations (Q1 2027)

**Goal:** Unlock hospital and university verticals with asset tracking and system integrations.

### Asset Tracking (Hospital Use Case)
- [ ] Asset registration with BLE beacon tag assignment
- [ ] Live asset location map in admin portal
- [ ] Asset search by type, floor, or last-seen time
- [ ] Asset not-seen alert (configurable timeout)
- [ ] Asset location history (past 30 days)

### Partner REST API
- [ ] Versioned API key authentication for partners
- [ ] Endpoints: venues, floors, POIs, analytics (aggregated)
- [ ] Webhook events: session.started, session.completed, poi.visited
- [ ] Partner developer documentation
- [ ] Rate limiting and API key management in admin portal

### Flutter SDK (White-Label)
- [ ] `navismart_sdk` package on pub.dev
- [ ] Embeddable navigation widget with custom branding
- [ ] SDK documentation and integration guide
- [ ] Sample partner app

### BLE Beacon Management
- [ ] Beacon registration (UUID, major, minor, floor zone)
- [ ] Signal quality reporting in admin portal
- [ ] Beacon battery status monitoring
- [ ] Integration with third-party beacon hardware (Estimote, Kontakt.io)

### System Integrations
- [ ] Hospital Information System (HIS) API integration (patient appointment → auto-route to department)
- [ ] Digital signage system integration (display real-time wayfinding on signage screens)
- [ ] CMS integration (pull tenant/store directory from existing venue CMS)

**Milestone:** First hospital contract signed. Partner SDK in use by at least 1 white-label partner.

---

## Phase 4 — Intelligence (Q2 2027)

**Goal:** Differentiate NaviSmart through ML-powered features that improve accuracy, relevance, and commercial performance.

### Natural Language Search
- [ ] LLM-powered query parsing (Claude Haiku for speed, Sonnet fallback)
- [ ] Intent extraction: category, spatial qualifier, constraint
- [ ] Voice input (speech-to-text → NL search)
- [ ] Search suggestion model based on venue-level query patterns

### Crowd Prediction
- [ ] Historical session density model per venue (Prophet / lightweight LSTM)
- [ ] 15-minute congestion prediction per floor zone
- [ ] Congestion-aware route alternatives ("Less crowded route available")
- [ ] Crowd prediction visible in admin analytics dashboard

### Route Personalization
- [ ] Per-user route preference model (based on past sessions)
- [ ] Accessibility preference learning (auto-suggest accessibility mode for eligible users)
- [ ] Time-of-day routing patterns (office hours vs. weekend routing differs)

### Anomaly Detection
- [ ] Dwell time anomaly alerts (crowd forming at emergency exit)
- [ ] Unusual traffic pattern detection (venue operations use case)
- [ ] Automated alert to venue operations via push or email

**Milestone:** Natural language search live in 3 languages. Personalization reducing average session reroute rate by 20%.

---

## Technical Roadmap (Cross-Phase)

| Milestone                                | Target         |
|------------------------------------------|----------------|
| Load testing to 10,000 concurrent sessions | Q4 2026     |
| SOC 2 Type I certification initiated     | Q4 2026        |
| Dedicated positioning service extraction | Q1 2027 (if needed) |
| TimescaleDB for analytics event store    | Q1 2027 (if needed) |
| Multi-region deployment (EU + US)        | Q2 2027        |
| SOC 2 Type II certification              | Q2 2027        |

---

## Parking Lot (Researching, Not Committed)

These items are being tracked but have no committed timeline:

- Real-time emergency evacuation routing (requires regulatory review)
- Outdoor + indoor combined routing (GPS handoff to indoor)
- AR navigation overlay (camera-based turn instructions)
- Paid parking integration (venue-specific, high complexity)
- Carbon footprint tracking (route optimization for sustainability)
