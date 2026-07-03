# /review

Run a structured code review against NaviSmart's engineering standards. Use this before requesting a peer review or before merging a PR.

## Usage

```
/review [--focus <area>]
```

Where `<area>` is one of: `security`, `performance`, `architecture`, `tests`, `api`, `database`, `mobile`. Omit to run the full review.

---

## Review Checklist

### Architecture and Design

- [ ] Does the implementation stay within the module's responsibility? No business logic in controllers, no HTTP concerns in services.
- [ ] Are module boundaries respected? No module imports a repository from another module.
- [ ] Is the new code consistent with the patterns already established in the same module?
- [ ] If a new abstraction was introduced, is it justified? Could the problem be solved with existing patterns?
- [ ] Are there any circular dependencies between modules?

### API Design

- [ ] Endpoint follows URL convention: `/api/v1/<resource>` with plural, kebab-case names.
- [ ] All responses use the standard envelope: `{ data, meta, error }`.
- [ ] Error codes are SCREAMING_SNAKE_CASE and resource-scoped.
- [ ] Lists use cursor-based pagination.
- [ ] Every endpoint has a `@Roles()` decorator — no endpoint is public without explicit `@Public()`.
- [ ] All inputs validated via `class-validator` DTO.
- [ ] `docs/API_SPEC.md` has been updated.

### Database and Data Layer

- [ ] New tables follow base schema: `id`, `created_at`, `updated_at`, `deleted_at`, `venue_id`.
- [ ] Migration is additive — no destructive changes.
- [ ] `down()` method in migration correctly reverses the `up()`.
- [ ] Foreign keys have indexes.
- [ ] Columns used in query filters have appropriate indexes.
- [ ] Geospatial columns use PostGIS geometry types (not float lat/lng).
- [ ] Soft deletes used — no `DELETE FROM` in application code.
- [ ] `docs/DATABASE_DESIGN.md` updated if schema changed.

### Security

- [ ] No secrets, API keys, or credentials hardcoded anywhere.
- [ ] All user inputs are validated before processing.
- [ ] SQL/PostGIS queries use parameterized values — no string concatenation.
- [ ] Tenant isolation enforced: all queries filter by `venue_id` from `TenantContext`.
- [ ] If this feature touches PII or location data, was a security review performed?
- [ ] No internal error details or stack traces in API responses.

### Performance

- [ ] No N+1 queries (use `find({ relations: [...] })` or join, not `.map(() => service.find())`)
- [ ] Expensive operations (graph traversal, geospatial aggregations) run in background jobs, not in the request thread.
- [ ] New endpoints that will be high-traffic have caching considered (and documented if not implemented).
- [ ] No synchronous file I/O in request handlers.

### Testing

- [ ] New service methods have unit tests.
- [ ] New controller endpoints have integration tests.
- [ ] Coverage thresholds are not violated (run `npm run test:cov`).
- [ ] Tests cover: happy path, invalid input (validation error), missing resource (404), unauthorized access (403).
- [ ] No `it.only()` or `describe.only()` left in test files.
- [ ] No `sleep()`, real timers, or network calls in unit tests.

### Flutter-Specific (if applicable)

- [ ] BLoC covers loading, success, and error states for all async operations.
- [ ] No business logic in widget `build()` methods.
- [ ] All strings go through `AppLocalizations` — no hardcoded text.
- [ ] Navigation uses GoRouter named routes — no `Navigator.push()` directly.
- [ ] New screen is reachable from the router configuration.
- [ ] PII (user email, position) not logged in production log levels.
- [ ] Widget tests cover loading, success, and error states.

### Code Quality

- [ ] `npm run lint` clean in backend and admin.
- [ ] `dart analyze` clean in mobile.
- [ ] No commented-out code blocks.
- [ ] No `console.log()` / `print()` debugging statements left in.
- [ ] `TODO` comments include an issue number or are removed.
- [ ] No functions longer than 50 lines (if violated, consider splitting).

### Documentation

- [ ] PR description explains what the change does and why.
- [ ] Manual testing steps are documented in the PR.
- [ ] If architecture changed, an ADR is linked or created.

---

## How to Report Review Findings

Rate each finding by severity:

| Rating   | Meaning                                                     |
|----------|-------------------------------------------------------------|
| BLOCKER  | Must be fixed before merge — correctness, security, or data integrity issue |
| MAJOR    | Should be fixed before merge — significant quality issue     |
| MINOR    | Improvement that can be done in a follow-up ticket          |
| NOTE     | Observation or question, no action required                 |

Format: `[BLOCKER] <file>:<line> — <description of the issue and how to fix it>`
