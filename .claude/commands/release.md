# /release

Execute the NaviSmart release process. This command guides the full release from staging verification to production deployment and app store submission.

## Usage

```
/release <version>
```

Example: `/release 1.3.0`

Versioning follows semantic versioning: `MAJOR.MINOR.PATCH`
- `MAJOR` — breaking changes or major architecture changes
- `MINOR` — new features, backward-compatible
- `PATCH` — bug fixes only

---

## Phase 1 — Pre-Release Verification (Day Before Release)

### Code Freeze
- [ ] Merge freeze announced in #engineering Slack — no non-critical merges to `main` after this point
- [ ] All planned PRs for this release are merged
- [ ] All open P0 and P1 bugs are resolved or explicitly deferred to the next release

### Staging Verification
Run the full QA checklist from `.claude/agents/qa-lead.md` against the staging environment:

- [ ] Full navigation flow: login → venue select → search → route → arrival
- [ ] Accessibility routing: elevator-only route on a multi-floor venue
- [ ] Multi-floor navigation: route spanning 3 floors
- [ ] Offline mode: cache map, go offline, verify route still works
- [ ] BLE positioning: beacon scan triggers position update
- [ ] Admin portal: publish a new POI and verify it appears in the app within 5 minutes
- [ ] Analytics: session data visible in the admin dashboard
- [ ] Push notification: location-triggered notification fires on a test device
- [ ] App cold start time measured on the reference mid-range device: must be < 3 seconds

### Version Bump
- [ ] Update `version` in `mobile/pubspec.yaml` (format: `1.3.0+<build_number>`)
- [ ] Update `version` in `backend/package.json`
- [ ] Update `version` in `admin/package.json`
- [ ] Commit: `git commit -m "chore: bump version to 1.3.0"`

### Release Notes
- [ ] Write release notes: one sentence per user-facing change
- [ ] Categorize: New Features / Improvements / Bug Fixes
- [ ] Prepare app store changelogs (max 4000 characters for App Store, 500 for Play Store)

---

## Phase 2 — Production Deployment (Release Day)

### Backend and Admin Deployment

1. Create the release tag:
   ```bash
   git tag -a v1.3.0 -m "Release 1.3.0"
   git push origin v1.3.0
   ```

2. The CI/CD pipeline (`deploy-production.yml`) is triggered automatically by the tag push.

3. **Manual approval required** — approve the deployment in GitHub Actions environment protection.

4. Monitor deployment:
   - Watch GitHub Actions for all steps to pass
   - Monitor Sentry for error rate spike (acceptable: < 0.5% 5xx in first 10 minutes)
   - Monitor API p99 latency (acceptable: < 500ms in first 10 minutes)
   - Check Slack #deployments for deployment success notification

5. Run post-deployment smoke tests:
   ```bash
   cd scripts && ./smoke-test.sh production
   ```

6. Verify health endpoint: `GET https://api.navismart.app/api/v1/health` returns `status: ok`.

### Database Migrations
Migrations run automatically as part of the deployment pipeline. If migrations fail:
- Deployment is aborted automatically
- Restore from the pre-deployment database snapshot
- Investigate and fix the migration before retrying

---

## Phase 3 — Mobile App Submission

### iOS (App Store)

1. Trigger the Codemagic iOS release build (or run Fastlane locally):
   ```bash
   cd mobile && fastlane ios release
   ```

2. The build is uploaded to TestFlight automatically.

3. Submit for App Store review in App Store Connect:
   - [ ] Verify version number and build number match `pubspec.yaml`
   - [ ] Verify release notes are filled in for all supported languages
   - [ ] Verify all screenshots are current (update if UI changed significantly)
   - [ ] Confirm privacy nutrition label is up to date
   - [ ] Confirm export compliance declaration
   - Submit for review

4. Expected review time: 1–3 business days. Monitor App Store Connect for review status.

### Android (Google Play)

1. Trigger the Codemagic Android release build:
   ```bash
   cd mobile && fastlane android release
   ```

2. The `.aab` file is uploaded to the Play Console Internal Testing track automatically.

3. Promote to Production in Play Console:
   - [ ] Verify the AAB was built from the correct git tag
   - [ ] Verify the data safety section is current
   - [ ] Set rollout percentage to 10% for first 24 hours (staged rollout)
   - [ ] Confirm release notes for all supported languages
   - Submit rollout

4. Monitor Android Vitals for crash rate in the first 24 hours. If crash rate > 1%, halt the rollout.

---

## Phase 4 — Post-Release Monitoring (48 Hours After Release)

- [ ] Monitor Sentry for new crash types introduced in this version
- [ ] Monitor API error rate dashboard — should return to baseline within 1 hour
- [ ] Check Play Console Android Vitals crash rate — target < 0.5%
- [ ] Check App Store crash data in Xcode Organizer after 24 hours
- [ ] Expand Android rollout to 50% after 24 hours if crash rate is clean
- [ ] Expand Android rollout to 100% after 48 hours if stable

---

## Rollback Procedure

### Backend Rollback
If a critical issue is discovered after deployment:
```bash
# Re-deploy the previous image tag
./scripts/rollback.sh backend v1.2.3

# If migration needs reverting:
cd backend && npm run migration:revert
# Then restore from pre-deployment database snapshot if data integrity is at risk
```

### Mobile Rollback
- **iOS:** In App Store Connect, release the previous version while the new version is pending or halt the release if already live (App Store has a halt feature).
- **Android:** In Play Console, halt the staged rollout and increase the rollout percentage back to 0%.

---

## Release Communication

After successful deployment:
- Post in #releases channel: version number, what changed, known issues
- Update the status page if there was any disruption during deployment
- Notify key venue contacts if this release contains fixes specific to their venue
