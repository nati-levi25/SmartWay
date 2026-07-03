# /bugfix

Structured workflow for investigating, fixing, and verifying a bug in NaviSmart. This command prevents the common trap of jumping to a fix before understanding the root cause.

## Usage

```
/bugfix <issue-id-or-description>
```

Example: `/bugfix NAV-412` or `/bugfix "route computation hangs on multi-floor venues"`

---

## Phase 1 — Triage

Before touching any code, answer:

**1. Severity — what is the impact?**
- P0: Navigation gives wrong directions or app crashes on core flow → work immediately
- P1: Feature broken but workaround exists → fix in current sprint
- P2: Degraded experience, feature still works → schedule in next sprint
- P3: Visual bug or edge case → backlog

**2. Scope — who is affected?**
- All users globally? All users on a specific venue? Specific device type or OS version? Specific account?

**3. Reproducibility — how reliably does it occur?**
- Always / Sometimes (%) / Only under specific conditions (describe them)

**4. When did it start?**
- Check git log and Sentry for the first occurrence. Did a recent deployment correlate?
  ```bash
  git log --since="2026-06-01" --oneline | head -20
  ```

---

## Phase 2 — Root Cause Investigation

### Backend Issues

1. Check Sentry for the error trace and request context:
   - Request ID (in `meta.requestId` in the response)
   - User ID and venue ID from the JWT claims
   - Exact timestamp

2. Reproduce locally:
   ```bash
   cd backend && npm run start:dev
   # Replay the failing request with the exact parameters from Sentry
   ```

3. Write a failing test that reproduces the bug before fixing it:
   ```bash
   # In the relevant __tests__/ file, add:
   it('should handle X when Y', async () => {
     // reproduce the exact scenario
   });
   # Confirm the test fails
   npm test -- --testPathPattern=<module>
   ```

4. Identify the root cause — not just the symptom. Ask:
   - Is this a logic error, a missing validation, a race condition, or an incorrect assumption about input data?
   - Is this a data issue (bad data in the database) or a code issue?
   - Is there a similar bug elsewhere in the codebase with the same root cause?

### Flutter App Issues

1. Reproduce on a real device with the same OS version as the reporter (use the Sentry session data to identify the device).

2. Enable verbose logging:
   ```dart
   // Temporarily in debug build
   BlocOverrides.runZoned(() => runApp(const App()), blocObserver: AppBlocObserver());
   ```

3. Check if the bug is in:
   - The BLoC (wrong state transition, missing event handler)
   - The repository (incorrect API call, parsing error)
   - The UI (widget receiving unexpected state, layout overflow)
   - The local cache (stale map data, Hive read/write issue)

4. Write a failing widget test or BLoC test before fixing.

### Database Issues

1. Identify the failing query from backend logs (structured logs include the SQL in debug mode).
2. Run the query against a copy of staging data:
   ```bash
   docker compose exec postgres psql -U smartway smartway_dev
   ```
3. Check for: missing index causing slow query, incorrect JOIN condition, timezone handling issue, soft-delete filter missing.

---

## Phase 3 — Fix

1. **Fix only the root cause** — do not refactor surrounding code in the same PR. Scope creep in bug fixes introduces new risk.

2. **Make the failing test pass** — the test written in Phase 2 must now pass.

3. **Check for the same bug in adjacent code** — if the same pattern exists elsewhere, fix all instances in the same PR.

4. **If the bug was in navigation logic** — run the full pathfinding correctness test suite:
   ```bash
   cd backend && npm test -- --testPathPattern=navigation
   ```

5. **If the fix changes database behavior** — check if a data migration is needed to correct existing bad data.

---

## Phase 4 — Verification

- [ ] The specific failing test now passes
- [ ] Full test suite passes (`npm test` / `flutter test`)
- [ ] Lint is clean
- [ ] Manually verified on staging with the exact reproduction steps from Phase 1
- [ ] If P0/P1: verified on a real device, not just emulator
- [ ] Sentry alert resolved or suppressed pending deployment

---

## Phase 5 — PR

PR title: `[fix][scope] short description of what was fixed`

Example: `[fix][navigation] multi-floor route hangs when origin and destination are on the same floor`

PR description must include:
- **Root cause:** What was wrong and why
- **Fix:** What was changed
- **Verification:** How to reproduce the bug and confirm the fix
- **Regression risk:** What other areas could be affected by this change

For P0 fixes:
- Request expedited review from at least two engineers
- Tag the PR with `hotfix` label
- After merge, deploy to production immediately following the emergency deployment procedure in `docs/DEPLOYMENT.md#emergency-deployment`

---

## Phase 6 — Post-Fix

- [ ] If P0 or P1: write a post-incident note (what happened, root cause, fix, prevention) — add to `docs/incident-reports/`
- [ ] Add a regression test to the QA release checklist if this bug category isn't already covered
- [ ] If the bug was caused by a gap in test coverage: open a follow-up ticket to increase coverage in that module
- [ ] Close the original bug report and link to the fix PR
