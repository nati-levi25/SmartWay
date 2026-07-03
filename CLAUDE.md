# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## Project Overview

NaviSmart is a commercial indoor navigation platform for enterprise venues — malls, hospitals, universities, and airports. The platform delivers real-time turn-by-turn indoor navigation, asset tracking, and venue analytics through a Flutter mobile app, a NestJS backend API, and a Next.js admin portal.

---

## Repository Structure

```
navismart/
├── mobile/          # Flutter app — iOS & Android
├── backend/         # NestJS API — REST + WebSocket
├── admin/           # Next.js admin portal
├── database/        # Migrations, seeds, schema definitions
├── infrastructure/  # Docker Compose, CI/CD, IaC scripts
├── scripts/         # Developer automation and tooling
├── docs/            # PRD, architecture, API spec, roadmap, ADRs
└── .claude/         # Agent definitions, slash commands, doc templates
```

---

## Tech Stack

| Layer          | Technology                                      |
|----------------|------------------------------------------------|
| Mobile         | Flutter 3.x (Dart) — iOS & Android            |
| Backend        | Node.js 20 LTS, NestJS 10, REST + WebSocket   |
| Admin Portal   | Next.js 14, TypeScript, Tailwind CSS           |
| Database       | PostgreSQL 16 + PostGIS extension              |
| Cache          | Redis 7                                        |
| Object Storage | S3-compatible (floor plan tiles, assets)       |
| Auth           | JWT + refresh tokens, OAuth2 (Google, Apple)   |
| Infra          | Docker, GitHub Actions, cloud-agnostic         |

---

## Sprint Status

**Current:** Sprint 0 complete — Foundation scaffolded, zero business logic.
**Next:** Sprint 1 — Auth module, Venues module, database schema (first migrations).

## Prerequisites

The following tools must be installed before running any local development commands:

| Tool | Version | Purpose |
|------|---------|---------|
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Latest stable | PostgreSQL + Redis local services |
| Node.js | 20 LTS | Backend and admin portal |
| Flutter SDK | 3.x | Mobile app |
| Dart SDK | Bundled with Flutter | Mobile app |

**Docker Desktop is required.** PostgreSQL and Redis run in Docker containers — there is no supported path to run them natively for local development.

---

## First-Time Local Setup

```bash
# 0. Ensure Docker Desktop is running before continuing

# 1. Copy env file
cp .env.example .env.development
# Edit .env.development — DATABASE_URL and REDIS_URL are pre-filled for Docker

# 2. Start infrastructure (PostgreSQL + Redis)
docker compose up -d postgres redis

# 3. Start backend
cd backend && npm install && npm run start:dev

# 4. Start admin portal (separate terminal)
cd admin && npm install && npm run dev

# 5. Run Flutter app (separate terminal, device/emulator required)
cd mobile && flutter pub get && flutter run
```

---

## Development Commands

### Backend (NestJS)
```bash
cd backend
npm install
npm run start:dev                              # dev server with hot reload on :3001
npm run build                                  # production build
npm run test                                   # unit tests
npm run test:e2e                               # end-to-end tests
npm run test:cov                               # coverage report
npm run lint                                   # ESLint + Prettier auto-fix
npm run lint:check                             # ESLint check (no fix — used in CI)
npm run format:check                           # Prettier check (no fix — used in CI)
npm run migration:generate -- --name=<name>   # generate TypeORM migration
npm run migration:run                          # apply pending migrations
npm run migration:revert                       # rollback last migration
```

### Mobile (Flutter)
```bash
cd mobile
flutter pub get
flutter run                          # run on connected device/emulator
flutter run --flavor staging         # run staging flavor
flutter test                         # unit + widget tests
flutter test integration_test/       # integration tests
flutter build apk --release          # Android release APK
flutter build appbundle --release    # Android App Bundle for Play Store
flutter build ios --release          # iOS release build
flutter analyze                      # static analysis (dart analyze)
dart format .                        # format all Dart code
```

### Admin Portal (Next.js)
```bash
cd admin
npm install
npm run dev          # dev server on localhost:3000
npm run build        # production build
npm run start        # serve production build
npm run lint         # ESLint
npm run test         # Jest + React Testing Library
npm run test:e2e     # Playwright end-to-end tests
```

### Database
```bash
cd database
npm run migrate      # apply pending migrations
npm run migrate:dry  # preview pending migrations (no changes)
npm run seed         # seed development data
npm run reset        # drop, migrate, and seed (dev only — never on prod)
```

### Infrastructure (Docker)
```bash
docker compose up -d                 # start all local services
docker compose up -d postgres redis  # start only data services
docker compose down                  # stop all services
docker compose logs -f backend       # stream backend logs
docker compose exec postgres psql -U smartway smartway_dev   # psql shell
```

### Running a Single Test
```bash
# Backend: run one test file
cd backend && npm test -- --testPathPattern=venue.service.spec.ts

# Backend: run tests matching a name pattern
cd backend && npm test -- --testNamePattern="VenueService"

# Flutter: run one test file
cd mobile && flutter test test/features/navigation/navigation_bloc_test.dart

# Admin: run one test file
cd admin && npm test -- --testPathPattern=VenueList
```

---

## Agent System

Use specialized agents in `.claude/agents/` for role-specific reasoning. Invoke with `/agent <name>` or reference in prompts.

| Agent                  | Use For                                                          |
|------------------------|------------------------------------------------------------------|
| `cto`                  | Strategic decisions, build-vs-buy, product-tech alignment        |
| `software-architect`   | System design, cross-cutting concerns, ADRs                      |
| `flutter-lead`         | Mobile architecture, state management, platform specifics        |
| `backend-lead`         | NestJS patterns, API design, performance                         |
| `database-architect`   | Schema design, PostGIS, query optimization, migrations           |
| `security-engineer`    | Auth, authorization, PII, privacy compliance                     |
| `qa-lead`              | Test strategy, coverage, quality gates                           |
| `devops-engineer`      | Docker, CI/CD, deployments, monitoring                           |
| `ux-designer`          | Navigation UX, accessibility, admin portal flows                 |
| `ai-engineer`          | Pathfinding, indoor positioning, ML features                     |

---

## Custom Commands

| Command                | Purpose                                                |
|------------------------|--------------------------------------------------------|
| `/new-feature <name>`  | Scaffold a feature across all layers                   |
| `/review`              | Structured code review against project standards       |
| `/release <version>`   | Execute the full release checklist                     |
| `/bugfix <issue>`      | Structured bug investigation and fix workflow          |
| `/sprint`              | Sprint planning and task breakdown                     |

---

## Architecture Principles

**Modular Monolith:** The NestJS backend is organized as a modular monolith with strictly enforced module boundaries. No module may import a repository from another module. All inter-module communication goes through service interfaces and DTOs. Microservices are a future option, not the starting architecture.

**Graph-Based Navigation:** Venue floor plans are modeled as weighted directed graphs. Nodes represent POIs, intersections, and decision points. Edges represent walkable paths with weights encoding distance, accessibility status, and congestion. The pathfinding engine runs Dijkstra's with support for accessibility constraints.

**Immutable Map Versioning:** Floor plan data (SVG tiles, navigation graphs) is versioned. Clients cache by version hash. A map update bumps the version, invalidates the cache, and triggers a background pre-computation of all routing data.

**Event-Driven Analytics:** Navigation events (session start, position update, reroute, session end) are published to an internal event bus. Analytics processing is fully decoupled from the critical navigation path — analytics failures never affect routing.

**Offline-Capable Mobile:** The Flutter app must be capable of displaying a cached floor plan and resolving a route without network connectivity. Network is required only for position sync, live asset tracking, and analytics upload.

---

## Key Conventions

### API Design
- All endpoints follow `/api/v1/<resource>` — version prefix is mandatory
- Response envelope: `{ "data": ..., "meta": { ... }, "error": null }`
- Errors: `{ "data": null, "error": { "code": "VENUE_NOT_FOUND", "message": "..." } }`
- Lists use cursor-based pagination: `{ "data": [...], "meta": { "cursor": "...", "hasMore": true } }`
- All timestamps: ISO 8601 UTC (`2026-07-02T14:30:00Z`)
- Authenticated by default — endpoints explicitly annotated `@Public()` are the exception

### Database
- Every table has: `id UUID PRIMARY KEY DEFAULT gen_random_uuid()`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ`
- Soft deletes via `deleted_at TIMESTAMPTZ` — never hard-delete user data or navigation sessions
- All geospatial data stored as PostGIS `GEOMETRY(Point, 4326)` or `GEOMETRY(Polygon, 4326)`
- Migrations are strictly additive in production — no column renames or drops in a single migration
- Migration files are named: `YYYYMMDDHHMMSS_<description>.ts`

### Mobile (Flutter)
- State management: BLoC pattern (`flutter_bloc`) — no Provider or Riverpod
- Architecture: feature-first folder structure `lib/features/<feature>/{bloc,data,ui}/`
- Navigation: GoRouter with named routes only — no `Navigator.push` directly in widgets
- All UI strings go through `AppLocalizations` (ARB files in `l10n/`) — no hardcoded strings
- Map rendering: `flutter_map` package with custom tile layers for floor plan overlays

### Backend (NestJS)
- Module structure: `<module>/{dto,entities,guards,module,controller,service,repository}.ts`
- Validation: `class-validator` on all DTOs — never trust raw request body
- Guards: `JwtAuthGuard` applied globally; `RolesGuard` + `@Roles()` for authorization
- Database access via TypeORM repositories only — no raw SQL except in migrations and PostGIS queries
- Background jobs: Bull Queue (`@nestjs/bull`) with Redis — never block the request thread

### Security
- Secrets and environment config go in `.env` files — never committed to git
- All `.env` files are in `.gitignore`; `.env.example` is committed with empty values
- JWT access tokens expire in 15 minutes; refresh tokens expire in 30 days
- User location data is never stored beyond the active navigation session without explicit consent
- All PII fields in the database are noted in `docs/DATABASE_DESIGN.md` under "Privacy Notes"

---

## Documentation Rules

When making any of the following changes, update the corresponding doc:

| Change                        | Update                            |
|-------------------------------|-----------------------------------|
| New or modified API endpoint  | `docs/API_SPEC.md`                |
| Database schema change        | `docs/DATABASE_DESIGN.md`         |
| Significant architecture decision | Create ADR in `docs/`         |
| New infrastructure component  | `docs/DEPLOYMENT.md`              |
| New major feature             | `docs/ROADMAP.md` (if applicable) |

---

## Pull Request Requirements

- PR title format: `[scope] short description` — e.g., `[backend] add venue search endpoint`
- Every backend PR must include unit tests for new/changed service methods
- Every Flutter PR must include widget tests for new/changed UI components
- No PR merges with failing CI
- Database migration PRs require a rollback plan documented in the PR description
- Breaking API changes require a version bump and a migration notice in the PR
