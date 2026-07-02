# Feature Specification: [Feature Name]

**Feature ID:** FEAT-[NNN]
**Author:** [Name]
**Date:** [YYYY-MM-DD]
**Sprint Target:** Sprint [N]
**Status:** Scoping | Ready for Dev | In Progress | Complete

---

## One-Line Summary

[A single sentence that describes what this feature does and for whom.]

---

## Why We Are Building This

[Two to three sentences on the business or user need driving this feature. Reference the PRD section or customer feedback ticket if applicable. This should answer "why now" and "what happens if we don't build it."]

---

## Acceptance Criteria

[These are the conditions that must be true for the feature to be considered complete. Written in Given/When/Then format. Signed off by product before dev starts.]

**AC-01:** [Title]
> Given [precondition],
> When [action],
> Then [observable outcome].

**AC-02:** [Title]
> Given [...]
> When [...]
> Then [...]

**AC-03 (accessibility):**
> Given a user with accessibility mode enabled,
> When [action],
> Then [accessible behavior].

---

## Scope

### In Scope
- [Specific behavior or capability that is part of this feature]
- [Another in-scope item]

### Out of Scope
- [Something that might seem related but is explicitly not part of this feature]
- [Reason for exclusion or deferral]

---

## Technical Design

### Layers Affected

| Layer        | Change Type                    | Owner       |
|--------------|--------------------------------|-------------|
| Database     | [New table / Column add / None]| [Name]      |
| Backend API  | [New endpoints / Modified / None] | [Name]   |
| Flutter App  | [New screen / Modified flow / None] | [Name] |
| Admin Portal | [New page / Modified / None]   | [Name]      |
| Infra        | [Config change / None]         | [Name]      |

### Data Model

[If this feature requires database changes, summarize them here. Link to the migration file when created.]

```sql
-- Example: new table or column
ALTER TABLE pois ADD COLUMN is_promoted BOOLEAN NOT NULL DEFAULT false;
CREATE INDEX idx_pois_promoted ON pois (venue_id) WHERE is_promoted = true;
```

### API Endpoints

[If this feature requires new or changed API endpoints, list them here. Full spec in `docs/API_SPEC.md`.]

| Method | Endpoint                          | Purpose                    |
|--------|-----------------------------------|----------------------------|
| GET    | `/api/v1/venues/:id/promotions`   | List active promotions     |
| POST   | `/api/v1/venues/:id/promotions`   | Create a new promotion     |

### Key Implementation Notes

[Any constraints, non-obvious decisions, or gotchas the implementing engineer needs to know before they start.]

- [e.g., This feature requires PostGIS `ST_DWithin` for proximity calculation — use the `::geography` cast for meter-accurate distance]
- [e.g., The admin portal for this feature is gated by the `PROMOTIONS` feature flag in `venue.settings.features`]
- [e.g., Cache invalidation: whenever a promotion is created or updated, invalidate the `pois:${venueId}` Redis cache key]

---

## Test Plan

| Scenario                              | Test Type    | Who       |
|---------------------------------------|--------------|-----------|
| Happy path: [describe]                | Integration  | BE Lead   |
| Invalid input: [describe]             | Unit         | BE Lead   |
| Tenant isolation: cross-venue request | Integration  | BE Lead   |
| Flutter: loading state               | Widget       | FL Lead   |
| Flutter: error state                 | Widget       | FL Lead   |
| Flutter: empty state                 | Widget       | FL Lead   |
| E2E: full flow on staging            | Manual / E2E | QA Lead   |

---

## Definition of Done

- [ ] All acceptance criteria met and verified by product owner
- [ ] All scenarios in the test plan have automated tests
- [ ] Coverage thresholds not violated
- [ ] `docs/API_SPEC.md` updated (if API changed)
- [ ] `docs/DATABASE_DESIGN.md` updated (if schema changed)
- [ ] Lint and static analysis clean
- [ ] Reviewed and approved by at least one other engineer
- [ ] Deployed to staging and manually verified
- [ ] Feature flag configured (if applicable)
- [ ] Release notes entry written

---

## Open Questions

[Track unresolved questions here until answered. Remove answered questions.]

- [ ] **[Question]** — assigned to [Name], needed by [date]
- [ ] **[Question]** — assigned to [Name], needed by [date]

---

## Related

- PRD: `docs/PRD.md` § [section]
- ADR: [ADR-XXX if an architecture decision was made for this feature]
- Design: [Figma link or design doc]
- Ticket: [Issue tracker link]
