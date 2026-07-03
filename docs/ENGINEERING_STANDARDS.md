# NaviSmart — Engineering Standards

**Version:** 1.0
**Date:** 2026-07-02
**Scope:** All NaviSmart engineering teams — backend, mobile, admin, infrastructure

These standards are non-negotiable. They exist to keep three concurrent codebases (NestJS, Flutter, Next.js) consistent, reviewable, and maintainable as the team grows. "We were in a hurry" is not an exception.

---

## 1. Code Quality

### Non-Negotiable Rules

1. **No code merges without passing CI.** CI is the gate. "It works on my machine" is not a valid merge justification.
2. **No secrets in source code.** Not even in comments. Not even temporarily. Use `.env` files, secrets managers, or environment variables exclusively.
3. **Coverage thresholds are enforced.** CI fails if thresholds drop. Do not disable tests to make CI pass.
4. **Linting is not optional.** `eslint`, `dart analyze`, and `prettier` must be clean. Fix the root cause, do not use disable comments unless absolutely necessary (and document why).
5. **Every pull request is reviewed by at least one other engineer.** Self-merges are not permitted on `main`.

### File and Naming Conventions

| Context     | Convention                         | Example                              |
|-------------|------------------------------------|--------------------------------------|
| TypeScript files | kebab-case                    | `venue.service.ts`, `app.module.ts`  |
| TypeScript classes | PascalCase                  | `VenueService`, `AllExceptionsFilter`|
| TypeScript functions/vars | camelCase            | `findVenueById`, `venueId`           |
| Dart files  | snake_case                         | `venue_bloc.dart`, `app_router.dart` |
| Dart classes | PascalCase                        | `VenueBloc`, `NavigationState`       |
| Dart variables/functions | camelCase               | `venueId`, `computeRoute`            |
| SQL / DB columns | snake_case                    | `venue_id`, `created_at`             |
| Environment variables | SCREAMING_SNAKE_CASE        | `DATABASE_URL`, `JWT_PRIVATE_KEY`    |
| API error codes | SCREAMING_SNAKE_CASE          | `VENUE_NOT_FOUND`, `ROUTE_UNREACHABLE`|
| Git branches | `feat/`, `fix/`, `chore/`, `docs/` | `feat/venue-search`, `fix/nav-hang`  |

---

## 2. Git Workflow

### Branch Strategy

- `main` — production-ready at all times; protected branch
- `feat/<name>` — new feature development; branches from `main`
- `fix/<name>` — bug fixes; branches from `main`
- `chore/<name>` — dependency updates, config changes; branches from `main`
- `docs/<name>` — documentation only; branches from `main`

**Never commit directly to `main`.** Every change goes through a pull request.

### Commit Messages

Format: `<type>(<scope>): <short description>`

| Type     | When to use                                                |
|----------|------------------------------------------------------------|
| `feat`   | New feature or capability                                  |
| `fix`    | Bug fix                                                    |
| `chore`  | Maintenance: dependency updates, build changes, config     |
| `docs`   | Documentation changes only                                 |
| `test`   | Adding or fixing tests                                     |
| `refactor` | Code change that is neither a feature nor a bug fix     |
| `perf`   | Performance improvement                                    |
| `ci`     | CI/CD configuration changes                               |

Examples:
```
feat(navigation): add accessibility-only routing cost function
fix(auth): rotate refresh token family on replay detection
chore(backend): upgrade typeorm to 0.3.20
docs(api): add /venues/:id/pois endpoint to API spec
test(navigation): add unreachable destination edge case
```

- Subject line: imperative mood, lowercase, no period, max 72 characters
- Body (optional): explain WHY, not what — the diff already shows what changed
- Breaking changes: prefix with `BREAKING CHANGE:` in the footer

### Pull Request Standards

**Title format:** Same as commit message format: `feat(backend): add venue search endpoint`

**Description must include:**
- What the change does (one paragraph)
- Which acceptance criteria it satisfies (link to user story or feature spec)
- How to test it manually (step by step)
- Database migration notes (if any), including rollback procedure
- Screenshots or screen recordings for all UI changes

**PR size:** A PR that touches more than 400 lines of production code (excluding generated files, migrations, and test files) must be split. Large PRs are routinely rejected at review.

**Review SLA:** Reviews must be completed within 48 hours of PR creation. If blocked, the author escalates to the lead.

---

## 3. Backend Standards (NestJS)

### Module Structure

Every NestJS module follows this exact layout:

```
src/modules/<module>/
├── dto/
│   ├── create-<resource>.dto.ts     # class-validator decorators on ALL fields
│   ├── update-<resource>.dto.ts     # PartialType of create DTO
│   └── <resource>-response.dto.ts   # never expose entity directly
├── entities/
│   └── <resource>.entity.ts         # TypeORM entity extends BaseEntity
├── <module>.module.ts
├── <module>.controller.ts           # HTTP only — no business logic
├── <module>.service.ts              # business logic only — no HTTP context
├── <module>.repository.ts           # TypeORM queries only
└── __tests__/
    ├── <module>.service.spec.ts
    └── <module>.controller.e2e.ts
```

### Rules

- Controllers handle HTTP — they receive a DTO, call a service, and return a response DTO. No business logic in controllers.
- Services handle business logic — they call repositories and other services. No TypeORM `QueryBuilder` in services.
- Repositories handle database access — they call TypeORM APIs. No business logic.
- No module may import a repository or entity from another module. Communicate via service interfaces only.
- All endpoints require `@Roles()` decorator. Endpoints without it will be caught by a CI lint rule and flagged.
- The `ValidationPipe` is global with `whitelist: true` — unknown properties are stripped automatically.

### Response Envelope

Every API response uses this shape:

```typescript
// Success
{ data: T, meta: { requestId: string, timestamp: string }, error: null }

// Error
{ data: null, meta: { requestId: string, timestamp: string }, error: { code: string, message: string, details: unknown } }
```

The `ResponseInterceptor` applies this automatically. Do not manually construct this shape in controllers.

### Testing Requirements

- Service unit tests: mock the repository, test each method's happy path and all error branches
- Controller e2e tests: use `supertest` against a real test database (not mocked)
- Coverage: services ≥ 80%, controllers ≥ 70%
- No `Date.now()` or `Math.random()` in tests — use deterministic fixtures
- No `sleep()` or real timers in tests

---

## 4. Flutter Standards

### Architecture

- **State management:** BLoC pattern exclusively via `flutter_bloc`. No Provider, Riverpod, or GetX.
- **Dependency injection:** `get_it` + `injectable`. Configure in `lib/core/di/injection.dart`.
- **Routing:** GoRouter with named routes only. Route constants in `AppRoutes` class.
- **HTTP:** Dio with interceptors for auth token injection and refresh.
- **Localization:** All user-visible strings in ARB files (`l10n/`). Zero hardcoded strings.

### Feature Folder Structure

```
lib/features/<feature>/
├── bloc/
│   ├── <feature>_bloc.dart      # extends Bloc<Event, State>
│   ├── <feature>_event.dart     # sealed class + subclasses
│   └── <feature>_state.dart     # sealed class + subclasses
├── data/
│   ├── <feature>_repository.dart          # interface
│   ├── <feature>_repository_impl.dart     # implementation
│   └── <feature>_remote_data_source.dart  # Dio calls only
└── ui/
    ├── <feature>_screen.dart
    └── widgets/
        └── <feature>_widget.dart
```

### Rules

- Widget `build()` methods contain zero business logic. They respond to BLoC state only.
- `BlocBuilder` for reactive UI updates. `BlocListener` for side effects (navigation, snackbars).
- Navigation triggered by `BlocListener` → `context.go()`. Never `Navigator.push()` directly.
- Every `async` operation in a BLoC emits a loading state before the result/error state.
- All BLoC event handlers `add` — never call BLoC methods directly from UI.
- PII (user position, email) logged only in `debug` build mode, never in release.

### Testing Requirements

- Every BLoC: `blocTest` covers all event → state transitions
- Every repository: unit tests with a mocked data source (`mocktail`)
- Every screen: widget tests covering loading, success, and error states
- Integration tests: full navigation flow in `integration_test/`
- Coverage: BLoCs ≥ 85%, repositories ≥ 75%

---

## 5. Admin Portal Standards (Next.js)

### Architecture

- **App router** (Next.js 14) — `app/` directory structure
- **Server components** for data fetching; client components only where interactivity is required
- **Server actions** for form mutations
- **Styling:** Tailwind CSS; no inline `style` props except for truly dynamic values
- **State:** React Server Components + URL state (`useSearchParams`) first; `useState`/`useReducer` for local UI only

### Rules

- Import order: external → internal absolute (`@/`) → relative
- All forms use server actions with validation that mirrors backend DTO constraints
- Error boundaries at the page and layout level
- Loading skeletons for all async server components (`loading.tsx` files)
- No `any` TypeScript type without a comment explaining why it is unavoidable

### Testing Requirements

- Unit tests (Jest + React Testing Library) for all client components
- E2E tests (Playwright) for critical admin flows: login, venue creation, map publish
- Coverage: components ≥ 70%

---

## 6. Database Standards

### Schema Rules

1. Every table has: `id UUID PRIMARY KEY DEFAULT gen_random_uuid()`, `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`, `updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
2. Every resource table has `venue_id UUID NOT NULL` for tenant isolation
3. Soft deletes only: `deleted_at TIMESTAMPTZ` — never `DELETE FROM` in application code
4. Geospatial coordinates: `GEOMETRY(Point, 4326)` — never float lat/lng columns
5. JSONB for flexible metadata and i18n strings; not for queryable fields

### Migration Rules

1. Every migration file has a `down()` method that precisely reverses `up()`. This is enforced in CI.
2. Migrations are additive — no column drops or renames in a single migration touching live data
3. NOT NULL columns added to existing tables must include a DEFAULT value
4. Index creation on large tables uses `CREATE INDEX CONCURRENTLY` to avoid table locks
5. Large backfills run as background jobs — never inline in a migration

---

## 7. Security Standards

### Mandatory Practices

1. **No secrets in source control.** `.env` files are gitignored. `.env.example` is committed with empty values.
2. **JWT tokens on mobile stored in `flutter_secure_storage`** — never in SharedPreferences or Hive.
3. **All API inputs validated** via `class-validator` before processing. Never trust raw request bodies.
4. **SQL queries parameterized** — no string concatenation. TypeORM parameterizes by default; raw PostGIS queries must use `$1, $2` placeholders.
5. **PII fields documented** in `docs/DATABASE_DESIGN.md` with their retention policy.
6. **Dependency audits** run in CI — `npm audit` and `flutter pub outdated`. High/critical vulnerabilities block merge.

### Security Review Required For

Any PR that does the following must be tagged with `needs-security-review`:
- Adds or modifies auth/authorization flow
- Adds a new table with PII columns
- Adds a `@Public()` endpoint
- Changes JWT signing, expiry, or refresh token logic
- Adds a new external API integration
- Changes how location data is stored or retained

---

## 8. Environment Management

### Three Environments

| Environment  | Branch / Trigger  | Database      | Debug Logging |
|--------------|-------------------|---------------|---------------|
| Development  | Local             | Local Docker  | Verbose       |
| Staging      | `main` push       | Managed (dev) | Info          |
| Production   | Git tag `v*`      | Managed (prod)| Error only    |

### Environment Variable Policy

- `.env.example` is the source of truth for what variables exist (committed, values empty)
- `.env.development` for local dev values (gitignored)
- Staging and production: secrets injected from cloud secrets manager at runtime
- **Never** put production credentials in CI/CD environment variables directly

---

## 9. Incident Response Standards

- P0 bugs (wrong navigation, crash on core flow): respond within 1 hour, fix within 4 hours
- P1 bugs (feature broken, auth issues): fix within 24 hours
- All P0/P1 incidents get a post-incident note in `docs/incident-reports/`
- Runbooks for common incidents live in `infrastructure/runbooks/`
- On-call rotation must be documented and every engineer must read all runbooks before their first shift

---

## 10. Documentation Standards

When you change code, update the corresponding documentation:

| Change                           | Update Required                        |
|----------------------------------|----------------------------------------|
| New or changed API endpoint      | `docs/API_SPEC.md`                     |
| Database schema change           | `docs/DATABASE_DESIGN.md`              |
| Significant architectural change | New ADR in `docs/adr/`                 |
| New infrastructure component     | `docs/DEPLOYMENT.md`                   |
| New engineer joining the project | Onboarding checklist review + update   |

Documentation debt is technical debt. "I'll document it later" means it never gets documented.
