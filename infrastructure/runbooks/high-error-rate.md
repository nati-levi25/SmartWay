# Runbook: High API Error Rate

**Alert trigger:** API 5xx error rate > 1% over a 5-minute window

**PagerDuty severity:** P0 if > 5%, P1 if 1–5%

## Step 1 — Identify the Scope

```bash
# Which endpoints are erroring?
# Check Sentry: filter by last 15 minutes, group by URL pattern

# Check backend logs for the error pattern
docker compose logs backend --since 15m | grep '"level":"error"'
# or in cloud: filter log aggregation service for level=error

# What is the error rate trend? Rising, stable, or recovering?
# Check the monitoring dashboard: API error rate graph
```

## Step 2 — Common Causes and Fixes

### Database connection pool exhausted

**Symptoms:** `connection pool exhausted` errors, database health check failing

```bash
# Check connection count
psql $DATABASE_URL -c "SELECT count(*) FROM pg_stat_activity WHERE datname = 'smartway_prod';"

# If close to the pool limit (default: 10 per backend instance):
# Scale down active background jobs temporarily
# Or scale up the connection pool size in the TypeORM configuration
```

### Redis unavailable

**Symptoms:** Cache-related errors, BullMQ job failures

```bash
redis-cli -u $REDIS_URL ping
# If no response: check cloud Redis service health, restart if managed service allows
```

### Recent bad deployment

**Symptoms:** Errors started immediately after a deployment

```bash
# Roll back to the previous version immediately
./scripts/rollback.sh backend <previous-version-tag>
```

### Memory pressure / OOM

**Symptoms:** Container restarts, `JavaScript heap out of memory`

```bash
# Check container memory usage
docker stats navismart_backend

# Temporary fix: restart the container to clear memory
docker compose restart backend

# Root fix: investigate the memory leak in Sentry before next deploy
```

## Step 3 — Escalation

If the error rate does not drop within 20 minutes of investigation:
1. Page the backend lead
2. Consider rolling back the last deployment
3. Post a status update on the status page
4. Notify key venue contacts if their service is affected

## Step 4 — After Resolution

- [ ] Identify root cause
- [ ] Confirm error rate has returned to baseline
- [ ] Write post-incident report if outage lasted > 15 minutes
- [ ] Open a follow-up ticket for the root cause fix
