# Runbook: Rollback a Deployment

**Use when:** A production deployment causes a P0/P1 issue and must be reversed immediately.

## Decision: Full Rollback vs. Hotfix

| Situation | Action |
|-----------|--------|
| Error introduced in this deployment | Full rollback (this runbook) |
| Data migration ran and cannot be easily reverted | Hotfix forward (do not rollback) |
| The deployment window was longer than 30 minutes | Hotfix forward (users may have data in new schema) |

**If in doubt: rollback.** It is faster and safer than a rushed hotfix.

## Backend Rollback

```bash
# 1. Find the previous working git SHA or version tag
git log --oneline -10

# 2. Pull the previous Docker image from the registry
docker pull your-registry/navismart-backend:<previous-sha>

# 3. Stop the current backend container
docker stop navismart_backend

# 4. Start with the previous image
docker run -d \
  --name navismart_backend \
  --env-file .env.production \
  -p 3001:3001 \
  your-registry/navismart-backend:<previous-sha>

# 5. Verify health
curl https://api.navismart.app/api/v1/health

# In cloud (ECS/Cloud Run): use the cloud console to redeploy the previous revision
```

## Database Migration Rollback

Only if the deployment included a migration and the migration is safe to revert:

```bash
# Verify the down() function is correct before running
# Review: database/migrations/<timestamp>_<name>.ts

cd backend && npm run migration:revert
```

**WARNING:** Never revert a migration if:
- New columns contain data written after the migration ran
- The migration dropped columns (data is gone)
- More than one migration was applied in this deployment (revert one at a time, carefully)

## Admin Portal Rollback

```bash
# In cloud: redeploy the previous admin image version
# Locally (for testing):
docker run -d \
  --name navismart_admin \
  -p 3000:3000 \
  your-registry/navismart-admin:<previous-sha>
```

## Mobile App Rollback

- **iOS:** In App Store Connect → select the current release → click "Remove from sale" or halt the release if pending
- **Android:** In Play Console → halt the staged rollout → set rollout to 0%

## After Rollback

- [ ] Confirm health endpoint returns `ok`
- [ ] Confirm error rate has dropped to baseline (< 0.1%)
- [ ] Notify Slack #deployments and #releases of the rollback
- [ ] Update status page
- [ ] Create a post-incident report within 24 hours
- [ ] Open a bug ticket for the root cause before the next deploy attempt
