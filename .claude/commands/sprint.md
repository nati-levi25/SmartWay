# /sprint

Sprint planning, task breakdown, and progress tracking for NaviSmart engineering.

## Usage

```
/sprint [plan|status|retro]
```

- `/sprint plan` — plan the upcoming sprint
- `/sprint status` — assess current sprint progress
- `/sprint retro` — run a sprint retrospective

---

## /sprint plan

### Step 1 — Sprint Framing

Before breaking down tasks, establish:

**Sprint goal:** One sentence describing the primary outcome for this sprint. Everything in the sprint should serve this goal. If a task doesn't serve the goal, it belongs in the backlog.

**Duration:** 2 weeks (standard). Start date, end date, and delivery date of any client-facing milestones.

**Team capacity:** Number of engineers × working days × estimated velocity. Account for planned leave, on-call rotations, and recurring overhead (1:1s, sprint ceremonies ≈ 20% of capacity).

---

### Step 2 — Feature Breakdown

For each feature or initiative in the sprint, break it into tasks using this structure:

**Task sizing:**
| Size | Story Points | Description                                         |
|------|-------------|-----------------------------------------------------|
| XS   | 1           | < 2 hours: config change, copy change, minor fix    |
| S    | 2           | Half-day: small feature addition, isolated change   |
| M    | 3           | 1 day: well-understood feature, single layer        |
| L    | 5           | 2–3 days: multi-layer feature, some unknowns        |
| XL   | 8           | > 3 days: MUST be split further before sprint starts|

**Task format:**
```
[SCOPE] Task title (size: M)
  Layer: backend / mobile / admin / database / infrastructure
  Depends on: (list task IDs that must complete first)
  Definition of Done:
    - Specific, testable criterion 1
    - Specific, testable criterion 2
    - Tests written and passing
    - Reviewed and merged to main
```

---

### Step 3 — Identify Risks and Dependencies

For each sprint:

**Technical risks** — tasks where the approach is unclear or unfamiliar:
- Flag these; assign a spike (1–2 hours of investigation) before the full task starts
- Spikes result in a written decision: approach confirmed, approach changed, or task deferred

**External dependencies** — tasks blocked on another team, vendor, or client:
- Identify the dependency, owner, and expected unblock date
- If not unblocked within 2 days of sprint start, descope the task

**Database migrations** — any sprint with schema changes:
- Migration must be merged and deployed to staging before the feature code lands
- Schedule migration deployment 2 days before the end of sprint to allow time for staging validation

---

### Step 4 — Sprint Backlog Template

```
Sprint N: [Sprint Goal]
Period: [Start Date] → [End Date]
Capacity: [X] points

━━━ IN SPRINT ━━━

Feature: [Feature Name]
  [ ] [BE-01] Design and create navigation_sessions migration (S)
  [ ] [BE-02] Implement NavigationSessionService.start() + tests (M)
  [ ] [BE-03] POST /api/v1/navigation/session endpoint (S)
  [ ] [FL-01] NavigationBloc: handle SessionStarted event (M)
  [ ] [FL-02] SessionStartScreen widget + tests (M)
  [ ] [QA-01] Integration test: full session lifecycle (M)

Bug Fixes:
  [ ] [BUG-01] Fix multi-floor routing hang (NAV-412) (S)

Tech Debt:
  [ ] [TD-01] Add missing indexes on nav_events.venue_id (XS)

━━━ DEFERRED ━━━
  (tasks that were considered but moved to next sprint — with reason)
```

---

## /sprint status

Run at mid-sprint (day 5 of a 2-week sprint).

### Questions to Answer

1. **Velocity check:** Points completed vs. points expected at this point in the sprint. On track?
2. **Blockers:** Any task stuck for > 1 day? What is the specific blocker and who owns unblocking it?
3. **Scope risk:** Any task that was sized M or L and is taking significantly longer than expected? Should it be split?
4. **Quality risk:** Are tests being written alongside code, or deferred? Deferred tests are a scope risk.
5. **Staging health:** Is staging updated with the sprint's merged work? Are there regressions?
6. **Sprint goal at risk?** If the primary sprint goal cannot be delivered, escalate now — not on the last day.

### Actions

- Blockers: assign an owner and a resolution deadline (24 hours)
- Oversized tasks: split immediately, return one part to backlog if needed
- Sprint goal at risk: notify stakeholders and present a revised minimum viable delivery

---

## /sprint retro

Run on the last day of the sprint (or the day after the last day).

### Format (20–30 minutes, async-first)

Each team member answers independently before the sync:

**Went well:** What should we protect and repeat next sprint?

**Improvement:** One specific process or technical issue that slowed us down — with a proposed fix.

**Shoutout:** Acknowledge a team member who unblocked, helped, or shipped something excellent.

### Outcomes (max 2 action items per retro)

Action items must be:
- Specific: "Add the migration `down()` check to CI" not "improve our migration process"
- Owned: assigned to a specific person
- Time-boxed: completed within the next sprint

Retro action items are tracked in the sprint backlog for the following sprint as `[PROCESS-XX]` tasks.

---

## Sprint Metrics to Track

| Metric                          | Target          | Source            |
|---------------------------------|-----------------|-------------------|
| Sprint velocity (points/sprint) | Consistent ±20% | Sprint tracking   |
| Carry-over rate                 | < 15% of points | Sprint tracking   |
| Bug escape rate (to production) | 0 P0/P1 per sprint | Sentry + QA   |
| Test coverage trend             | Non-declining   | CI coverage report|
| Staging deployment frequency    | Daily           | CI/CD logs        |
| PR cycle time (open → merge)    | < 48 hours      | GitHub analytics  |
