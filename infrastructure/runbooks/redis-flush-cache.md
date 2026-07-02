# Runbook: Flush Redis Cache

**Use when:** Stale cache is causing incorrect data to be served and a targeted cache invalidation is not practical.

**Risk:** Flushing cache causes a thundering herd — all requests hit the database simultaneously. Do not flush during peak traffic hours unless the stale data is causing a production incident.

## Identify What Needs Clearing

Before flushing, try targeted invalidation:

```bash
# List all keys matching a pattern (e.g., all map bundles for a venue)
redis-cli -u $REDIS_URL KEYS "map:*"
redis-cli -u $REDIS_URL KEYS "pois:*"

# Delete a specific key
redis-cli -u $REDIS_URL DEL "map:<venueId>:<version>"

# Delete all keys matching a pattern (use with caution)
redis-cli -u $REDIS_URL KEYS "pois:*" | xargs redis-cli -u $REDIS_URL DEL
```

## Full Cache Flush (Last Resort)

```bash
# DANGER: This clears ALL cached data including active sessions
# Only run if targeted invalidation is not possible

# Check what is in Redis before flushing
redis-cli -u $REDIS_URL INFO keyspace
redis-cli -u $REDIS_URL DBSIZE

# Flush all data in database 0 (default)
redis-cli -u $REDIS_URL FLUSHDB

# Verify it is empty
redis-cli -u $REDIS_URL DBSIZE
# Expected: 0
```

**Note:** BullMQ job queues also live in Redis. A `FLUSHALL` will destroy queued and active jobs. Use `FLUSHDB` on the cache database only, and confirm the BullMQ database index is separate before running.

## After Flush

- [ ] Monitor database connection pool — expect a spike as cache is rebuilt
- [ ] Watch API p99 latency — expect a temporary spike (30–60 seconds) while cache warms
- [ ] Confirm navigation requests return correct data after cache rebuild
- [ ] If the cache caused the issue: identify why stale data was written and fix the invalidation logic
