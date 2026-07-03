# Runbook: Database Recovery

**Use when:** Production database is unresponsive, data corruption is detected, or you need to restore from backup.

## Step 1 — Assess the Situation

```bash
# Check if the database process is alive
pg_isready -h <DB_HOST> -U smartway -d smartway_prod

# Check connection count (may indicate connection pool exhaustion)
psql $DATABASE_URL -c "SELECT count(*) FROM pg_stat_activity;"

# Check for long-running queries or locks
psql $DATABASE_URL -c "SELECT pid, now() - pg_stat_activity.query_start AS duration, query, state FROM pg_stat_activity WHERE state != 'idle' ORDER BY duration DESC LIMIT 20;"
```

## Step 2 — If Database Is Unresponsive

1. Check cloud provider status page for the managed database service
2. Check database CPU, memory, and disk metrics in the monitoring dashboard
3. If disk is full: contact cloud support immediately — do not attempt to delete data without a backup
4. If memory/CPU spike: identify the offending query from `pg_stat_activity` and terminate it:
   ```sql
   SELECT pg_terminate_backend(<pid>);
   ```

## Step 3 — Restore from Backup

```bash
# 1. List available backups (via cloud console or CLI)
# AWS RDS: aws rds describe-db-snapshots --db-instance-identifier navismart-prod
# GCP: gcloud sql backups list --instance=navismart-prod

# 2. Create a new DB instance from the snapshot
# Do NOT restore onto the existing production instance — restore to a new instance first

# 3. Verify the restored instance
psql <restored-db-url> -c "SELECT COUNT(*) FROM venues; SELECT COUNT(*) FROM navigation_sessions;"

# 4. Compare row counts with the last known good counts from monitoring

# 5. Update DATABASE_URL in the secrets manager to point to the restored instance

# 6. Restart backend containers to pick up the new connection
docker compose restart backend
# or in cloud: redeploy the backend service

# 7. Run any migrations that were applied after the backup point
cd backend && npm run migration:run
```

## Step 4 — Point-in-Time Recovery (PITR)

If WAL archiving is enabled (it should be in production):
```bash
# Restore to a specific timestamp (e.g., 5 minutes before the incident)
# This is done via the cloud provider console — specify the restore time
# Target time: <INCIDENT_TIME minus 5 minutes>
```

## Step 5 — After Recovery

- [ ] Verify all services are healthy: `GET /api/v1/health`
- [ ] Run a sample navigation session to confirm data integrity
- [ ] Check Sentry for errors related to the outage period
- [ ] Write a post-incident report in `docs/incident-reports/`
- [ ] Review whether backup frequency/retention is adequate
