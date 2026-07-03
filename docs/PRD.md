# NaviSmart — Product Requirements Document

**Version:** 1.0
**Date:** 2026-07-02
**Status:** Approved

---

## 1. Executive Summary

NaviSmart is a commercial indoor navigation platform that enables real-time turn-by-turn wayfinding inside large venues — shopping malls, hospitals, universities, and airports. The platform consists of a consumer-facing mobile app (iOS and Android), a venue management admin portal, and a backend API that connects them.

The product addresses a universal problem: large venues are disorienting, and visitors regularly fail to find their destination, leading to lost sales, missed appointments, and poor visitor experience. NaviSmart gives venue operators a direct tool to improve visitor outcomes, increase dwell time in commercial venues, and reduce the load on physical information desks.

---

## 2. Problem Statement

### For Venue Visitors
Large indoor environments — a 200-store mall, a 1,200-bed hospital, a sprawling university campus — lack effective wayfinding. Static signage covers only major corridors and cannot account for individual destination needs. Visitors:
- Spend an average of 12 minutes searching for their destination in a large hospital (source: visitor experience studies)
- Leave a mall without visiting their intended store when they cannot find it
- Experience stress and anxiety when lost in high-stakes environments like hospitals

### For Venue Operators
Venue operators have no scalable solution for indoor wayfinding. Physical information desks are expensive, limited in hours, and unable to provide personalized routing. Existing digital solutions require proprietary hardware, are expensive to install and maintain, or lack the accuracy needed for real-world use. Operators lack:
- Data on how visitors move through their venue
- A way to update wayfinding information (new stores, temporary closures) in real time
- Analytics to optimize layouts and identify congestion points

---

## 3. Target Users

### Primary: Venue Visitors (End Users)
Shoppers, patients, students, and travelers using the NaviSmart mobile app to navigate indoors.

**Segments:**
- **Mall shoppers:** Motivated by finding stores, amenities, and promotions. Time-sensitive; do not want to read long instructions.
- **Hospital patients and visitors:** High anxiety, often unfamiliar with the venue, may have mobility limitations. Accuracy is critical; errors are costly.
- **University students and staff:** Repeat visitors who need first-time wayfinding for new buildings and classrooms, and quick access to specific rooms.
- **Airport travelers:** Time-critical, often stressed. Need fast, reliable wayfinding to gates, lounges, services.

### Secondary: Venue Administrators
Operations managers, facilities managers, and IT administrators who manage the venue's NaviSmart configuration via the admin portal.

**Responsibilities:**
- Upload and maintain floor plans
- Manage POIs (stores, offices, services)
- View analytics and footfall reports
- Create location-triggered promotions and alerts

### Tertiary: Retail Tenants and Venue Partners
Store managers and event organizers within a venue who access tenant-specific analytics (their store's visitor count, dwell time) via a limited portal view.

---

## 4. Goals and Success Metrics

### Product Goals

| Goal | Metric | Target |
|------|--------|--------|
| Navigation accuracy | Position error (meters) at 90th percentile | < 3 meters |
| Navigation completion | % of started sessions that reach the destination | > 88% |
| Time to first route | Time from app open to first route displayed | < 10 seconds |
| Admin productivity | Time to publish a floor plan update | < 30 minutes |
| Venue adoption | Venues active on the platform | 10 by end of Q4 2026 |

### Business Goals

| Goal | Metric | Target |
|------|--------|--------|
| Revenue | Annual Recurring Revenue | $500K by end of 2026 |
| Retention | Venue contract renewal rate | > 85% |
| Expansion | Average contract expansion (upsell) | 30% in year 2 |

---

## 5. Feature Requirements

### Phase 1 — Core Navigation (Q3 2026)

**P1.1 — Venue Map Display**
The app displays an interactive floor plan for the user's current venue. Users can pan, zoom, and switch between floors. The map loads from cache after the first download.

**P1.2 — POI Directory and Search**
Users can search for any point of interest within the venue by name or category. Search supports partial matches, category browsing ("restrooms", "ATMs"), and returns results ranked by proximity.

**P1.3 — Turn-by-Turn Navigation**
Given an origin (user's detected position or manually placed pin) and a destination POI, the system computes the shortest or fastest route and displays it as a highlighted path on the floor plan. Route instructions are displayed as step-by-step cards at the bottom of the screen ("Turn left at the fountain", "Take elevator to Floor 3").

**P1.4 — Multi-Floor Navigation**
Routes that cross floors include elevator or stair transitions. The floor view transitions automatically when the user changes floors. Floor change instructions are explicit and prominent.

**P1.5 — Indoor Positioning**
The app estimates the user's position using available signals: BLE beacons, WiFi RSSI fingerprinting, and device IMU (Pedestrian Dead Reckoning). Position accuracy target: < 3 meters at the 90th percentile.

**P1.6 — Offline Navigation**
After the initial map download, the app must display the floor plan and compute routes without network connectivity. Position syncing and analytics upload are queued and transmitted when connectivity is restored.

**P1.7 — User Accounts and Sessions**
Users can navigate without creating an account (anonymous mode). Accounts enable navigation history, saved places, and accessibility preferences. Anonymous sessions are not associated with an identity.

**P1.8 — Accessibility Routing**
Users can enable an accessibility mode that restricts routes to accessible paths: elevators instead of stairs, wider corridors. The accessibility preference persists across sessions for logged-in users.

**P1.9 — Admin Portal: Venue Setup**
Venue administrators can create a venue, upload floor plans (SVG format), place POIs on the map via drag-and-drop, draw navigation paths, and publish the map. Publication triggers an automatic graph pre-computation.

**P1.10 — Admin Portal: Basic Analytics**
Administrators can view: session count per day, top 10 most-visited destinations, average session duration, and device platform breakdown.

---

### Phase 2 — Engagement and Commerce (Q4 2026)

**P2.1 — Promotions and Sponsored POIs**
Venue operators and individual tenants can create time-limited promotions that appear as highlighted POIs on the map or as banners in search results. Promotion targeting is by proximity or by category.

**P2.2 — Location-Triggered Push Notifications**
Venue operators can define geofenced zones within the venue and configure push notifications to fire when a user enters the zone. Notifications require user opt-in.

**P2.3 — Advanced Analytics: Heatmaps and Funnel Analysis**
The admin portal displays footfall heatmaps overlaid on the floor plan, showing dwell time by zone. Funnel analysis tracks the route from entrance to a specific destination.

**P2.4 — Tenant Portal**
Individual retail tenants (store managers) receive a limited read-only portal view showing their store's visitor count, average dwell time, and peak hours. Data is aggregated — no individual user data is visible.

**P2.5 — Multi-Language Support**
The mobile app and admin portal support English, Arabic (RTL), and Hebrew (RTL) at launch. POI names are stored with per-language translations.

---

### Phase 3 — Enterprise and Integrations (Q1 2027)

**P3.1 — Asset Tracking (Hospital Use Case)**
Hospital administrators can register mobile assets (wheelchairs, IV poles, medical equipment) with BLE beacon tags. The admin portal shows a live map of asset locations. Asset last-seen time and floor are stored.

**P3.2 — Partner REST API**
NaviSmart exposes a versioned REST API for venue management systems, hospital information systems, and CMS platforms to query venue data, POIs, and aggregated analytics.

**P3.3 — Flutter SDK for White-Label Partners**
A documented Flutter package (`navismart_sdk`) published to pub.dev allows partners to embed NaviSmart navigation in their own apps with custom branding.

**P3.4 — BLE Beacon Management**
The admin portal includes a beacon management interface: register beacons (UUID, major, minor), assign to floor zones, and view signal quality reports.

---

### Phase 4 — Intelligence (Q2 2027)

**P4.1 — Natural Language Search**
Users can type or speak queries in natural language: "Where is the nearest pharmacy?", "How do I get to the pediatric ward?". The backend uses an LLM to parse intent and map it to a structured POI search.

**P4.2 — Crowd Prediction**
Based on historical session data, the system predicts congestion levels per venue zone by 15-minute time windows. Predicted congestion influences route suggestions ("Take the less crowded route via Floor 2").

**P4.3 — Route Personalization**
For repeat users, the pathfinding engine adjusts edge weights based on past routing preferences, accessibility settings, and time-of-day patterns (e.g., some users prefer open areas over narrow corridors).

---

## 6. Non-Functional Requirements

### Performance
- API endpoints: p99 latency < 200ms for navigation queries; < 500ms for analytics queries
- Map download: full venue map bundle (SVG + graph) < 5MB; download < 3 seconds on 4G
- Pathfinding: route computation < 200ms on device for any in-venue route
- App cold launch to interactive: < 3 seconds on a mid-range device (2GB RAM)

### Availability
- API availability: 99.9% monthly uptime (excluding planned maintenance)
- Planned maintenance windows: off-peak hours (02:00–04:00 UTC), announced 48 hours in advance

### Scalability
- Support up to 10,000 concurrent active navigation sessions across all venues
- Support venues with up to 5,000 navigation graph nodes per floor

### Security and Privacy
- User location data treated as PII — never retained beyond the active session without explicit consent
- All API traffic over TLS 1.2 minimum
- JWT access tokens expire in 15 minutes; refresh tokens in 30 days with rotation
- GDPR-compliant: right to deletion, right to export, consent management

### Accessibility
- Mobile app: WCAG 2.1 AA compliance
- Admin portal: WCAG 2.1 AA compliance
- Navigation instructions usable with screen readers (TalkBack, VoiceOver)

---

## 7. Out of Scope (v1)

- Outdoor routing or integration with GPS navigation
- Real-time emergency evacuation routing (future regulatory-track feature)
- Paid parking reservation or ticket purchasing
- In-app food ordering or e-commerce
- Support for venues smaller than 5,000 square meters
