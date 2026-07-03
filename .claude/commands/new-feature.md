# /new-feature

Scaffold and implement a complete new feature across all NaviSmart platform layers.

## Usage

```
/new-feature <feature-name>
```

Example: `/new-feature promotions-targeting`

---

## Step 1 — Define the Feature

Before writing any code, answer these questions:

1. **What problem does this solve?** Which user (end user, venue admin, venue staff) benefits and how?
2. **Which layers are affected?** Backend API, Flutter app, Admin portal, database — or a subset?
3. **What are the acceptance criteria?** State in user-story format: "Given X, when Y, then Z."
4. **Does this touch PII or location data?** If yes, tag @security-engineer for review.
5. **Does this require a new database table or schema change?** If yes, tag @database-architect.

If the feature is significant (new module, external integration, or architectural change), create a feature spec using `.claude/templates/feature.md` before proceeding.

---

## Step 2 — Database Layer (if applicable)

1. Design the schema using `.claude/templates` and the `database-architect` agent.
2. Generate the TypeORM migration:
   ```bash
   cd backend && npm run migration:generate -- --name=add-<feature-name>
   ```
3. Review the generated migration file — ensure:
   - Additive only (no destructive changes)
   - `down()` method correctly reverses the `up()` method
   - New tables follow the base schema (`id`, `created_at`, `updated_at`, `deleted_at`, `venue_id`)
   - Spatial columns use PostGIS geometry types
   - Indexes added for all foreign keys and any column used in query filters

---

## Step 3 — Backend (NestJS)

Create or extend the relevant NestJS module following the standard file structure:

```
src/<feature>/
├── dto/
│   ├── create-<feature>.dto.ts      # class-validator decorators on all fields
│   ├── update-<feature>.dto.ts
│   └── <feature>-response.dto.ts    # what the API returns (never the entity directly)
├── entities/
│   └── <feature>.entity.ts          # TypeORM entity extending BaseEntity
├── <feature>.module.ts
├── <feature>.controller.ts          # REST endpoints, @Roles(), @ApiTags()
├── <feature>.service.ts             # business logic only — no HTTP awareness
├── <feature>.repository.ts          # TypeORM queries only
└── __tests__/
    ├── <feature>.service.spec.ts    # unit tests
    └── <feature>.controller.e2e.ts  # integration tests
```

Checklist for each endpoint:
- [ ] Input validated via DTO with `class-validator`
- [ ] Response uses the standard envelope (`{ data, meta, error }`)
- [ ] `@Roles()` decorator specifies minimum role required
- [ ] Tenant isolation enforced — all queries filter by `venue_id` from `TenantContext`
- [ ] Rate limiting configured if the endpoint is high-traffic or sensitive
- [ ] OpenAPI decorators (`@ApiOperation`, `@ApiResponse`) present on all controller methods
- [ ] Update `docs/API_SPEC.md` with the new endpoint(s)

---

## Step 4 — Flutter App (if applicable)

Create the feature in `lib/features/<feature>/` following the BLoC architecture:

```
lib/features/<feature>/
├── bloc/
│   ├── <feature>_bloc.dart
│   ├── <feature>_event.dart
│   └── <feature>_state.dart
├── data/
│   ├── <feature>_repository.dart
│   └── <feature>_remote_data_source.dart
└── ui/
    ├── <feature>_screen.dart
    └── widgets/
```

Checklist:
- [ ] BLoC covers: loading state, success state, error state for every async operation
- [ ] Repository is the only place that calls the network layer (Dio)
- [ ] All strings are in `l10n/` — no hardcoded text
- [ ] Screen is reachable via a named GoRouter route
- [ ] Widget tests cover loading, success, and error states
- [ ] BLoC tests cover all event→state transitions

---

## Step 5 — Admin Portal (if applicable)

Create the feature in `admin/src/app/<feature>/` following Next.js app router conventions:

```
admin/src/app/<feature>/
├── page.tsx          # server component; data fetching
├── _components/      # feature-specific client components
│   └── <Feature>Form.tsx
└── actions.ts        # Next.js server actions for mutations
```

Checklist:
- [ ] Follows role-based access: admin portal is accessible to `VENUE_ADMIN` and `SUPER_ADMIN` only
- [ ] Server components for data fetching; client components only where interactivity is required
- [ ] Form validation mirrors backend DTO validation (don't rely solely on backend errors)
- [ ] Loading and error states handled with Suspense and error boundaries

---

## Step 6 — Quality Gates

Before marking the feature complete:

- [ ] All unit and integration tests pass (`npm test` in backend; `flutter test` in mobile)
- [ ] Coverage thresholds not violated (check with `npm run test:cov` and `flutter test --coverage`)
- [ ] `dart analyze` and `npm run lint` are clean
- [ ] API spec updated in `docs/API_SPEC.md`
- [ ] If schema changed: `docs/DATABASE_DESIGN.md` updated
- [ ] If new infrastructure required: `docs/DEPLOYMENT.md` updated
- [ ] Manual QA on staging for the happy path and key edge cases
- [ ] Security review completed if the feature touches auth, PII, or location data

---

## Step 7 — PR Checklist

PR title: `[scope] add <feature-name>` (e.g., `[backend] add promotions targeting endpoint`)

PR description must include:
- What the feature does (one paragraph)
- Which acceptance criteria it satisfies (link to the feature spec or PRD section)
- How to test it manually (step-by-step)
- Database migration notes (if applicable) — including rollback procedure
- Screenshots or screen recordings for any UI changes
