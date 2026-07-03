# NaviSmart — Deployment Guide

**Version:** 1.0
**Date:** 2026-07-02
**Owner:** DevOps Engineer

---

## Environments

| Environment | Purpose                          | Branch     | Deployment Trigger       |
|-------------|----------------------------------|------------|--------------------------|
| Development | Local developer machines         | Any        | Manual (`docker compose`)|
| Staging     | Pre-production testing           | `main`     | Automatic on push        |
| Production  | Live customer-facing platform    | Git tag    | Manual approval required |

---

## 1. Local Development Setup

### Prerequisites

- Docker Desktop 4.x+
- Node.js 20 LTS
- Flutter 3.x (`flutter --version` to verify)
- Dart 3.x (included with Flutter)
- Git

### First-Time Setup

```bash
# 1. Clone the repository
git clone git@github.com:your-org/navismart.git
cd navismart

# 2. Copy environment file
cp .env.example .env.development
# Edit .env.development and fill in required values (see section 3)

# 3. Start infrastructure services
docker compose up -d postgres redis

# 4. Wait for PostgreSQL to be healthy (first start downloads PostGIS image)
docker compose ps

# 5. Run backend setup
cd backend
npm install
npm run migration:run     # apply all migrations
npm run seed              # seed development data
npm run start:dev         # start with hot reload on port 3001

# 6. In a separate terminal, start the admin portal
cd admin
npm install
npm run dev               # start on port 3000

# 7. In a separate terminal, run the Flutter app
cd mobile
flutter pub get
flutter run               # select a connected device or emulator
```

### Verify Installation

- Backend health: `curl http://localhost:3001/api/v1/health`
- Admin portal: `http://localhost:3000`
- Flutter app: should display the venue selection screen

### Useful Local Commands

```bash
# View all running service logs
docker compose logs -f

# Open PostgreSQL shell
docker compose exec postgres psql -U smartway smartway_dev

# Reset local database (WARNING: destroys all local data)
cd database && npm run reset

# Flush Redis cache
docker compose exec redis redis-cli FLUSHDB

# Stop all services
docker compose down
```

---

## 2. Environment Configuration

All configuration is via environment variables. Never commit secrets.

### Env File Strategy

The backend resolves env files in priority order (first match wins):

| Priority | Path | Purpose |
|----------|------|---------|
| 1 | `backend/.env.<NODE_ENV>` | Developer-local backend-specific overrides |
| 2 | `.env.<NODE_ENV>` | **Primary local dev file** — copy from `.env.example` at repo root |
| 3 | `backend/.env` | Local generic fallback |
| 4 | `.env` | Repo-root generic fallback |

**Normal workflow:** copy `.env.example` to `.env.development` at the **repository root**. No file is needed inside `backend/` unless you want to override a specific variable for a single service.

Do not symlink or copy the root env file into `backend/`. The backend's `ConfigModule` resolves both `backend/`-relative and `../`-relative paths automatically.

### Required Variables

```bash
# ── Database ──────────────────────────────────────────────────────
DATABASE_URL=postgresql://smartway:<password>@<host>:5432/smartway_<env>
DATABASE_SSL=true                  # false for local dev

# ── Redis ─────────────────────────────────────────────────────────
REDIS_URL=redis://:<password>@<host>:6379

# ── Auth ──────────────────────────────────────────────────────────
JWT_PRIVATE_KEY="-----BEGIN RSA PRIVATE KEY-----\n..."
JWT_PUBLIC_KEY="-----BEGIN PUBLIC KEY-----\n..."
REFRESH_TOKEN_SECRET=<64 random hex bytes>

# ── Object Storage (S3-compatible) ────────────────────────────────
S3_BUCKET=navismart-floor-plans-<env>
S3_REGION=us-east-1
S3_ACCESS_KEY_ID=<key>
S3_SECRET_ACCESS_KEY=<secret>
S3_ENDPOINT=                       # empty for AWS; set for other providers

# ── Push Notifications ────────────────────────────────────────────
FCM_SERVER_KEY=<firebase server key>
APNS_KEY_ID=<10-char key ID>
APNS_TEAM_ID=<10-char team ID>
APNS_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."
APNS_ENVIRONMENT=production        # or 'sandbox' for staging

# ── Monitoring ────────────────────────────────────────────────────
SENTRY_DSN=https://...@sentry.io/...
LOG_LEVEL=info                     # debug | info | warn | error

# ── Application ───────────────────────────────────────────────────
NODE_ENV=production                # development | staging | production
PORT=3001
CORS_ORIGINS=https://admin.navismart.app,https://app.navismart.app
```

### Secrets Management (Staging and Production)

Secrets are stored in the cloud provider's secret manager (e.g., AWS Secrets Manager) and injected at container startup. The CI/CD pipeline fetches secrets at deploy time using the deployment role's IAM permissions — secrets are never stored in GitHub Actions environment variables.

---

## 3. Staging Deployment

Staging deploys automatically when code is merged to `main`.

### Pipeline Steps (`deploy-staging.yml`)

1. Run full test suite (unit + integration + lint)
2. Build backend Docker image, tag with `staging-<git-sha>`
3. Build admin portal Docker image, tag with `staging-<git-sha>`
4. Push images to container registry
5. Run database migrations against staging database
6. Deploy backend (rolling update — zero downtime)
7. Deploy admin portal (rolling update)
8. Run smoke test suite against staging API
9. Post result to `#deployments` Slack channel

### Staging URLs

- API: `https://api.staging.navismart.app`
- Admin portal: `https://admin.staging.navismart.app`
- Health check: `https://api.staging.navismart.app/api/v1/health`

---

## 4. Production Deployment

Production deploys from a Git release tag. All production deploys require:
1. A tag from the `main` branch
2. A human to approve in the GitHub Actions environment protection gate
3. The tagged commit to have passed the full CI suite

### Creating a Release

```bash
# Ensure main is clean and tests pass
git checkout main && git pull

# Create an annotated tag
git tag -a v1.3.0 -m "Release 1.3.0 — Add promotions and advanced analytics"
git push origin v1.3.0
```

The `deploy-production.yml` pipeline triggers automatically on the tag push.

### Pipeline Steps (`deploy-production.yml`)

1. Verify tag was created from `main` branch
2. Pull the already-built and tested image for this git SHA
3. **STOP: Manual approval required** (GitHub environment protection rule)
4. Take a snapshot of the production database (pre-deployment backup)
5. Run database migrations against production
6. Deploy backend (rolling update with health check gate — new container must pass health check before old one stops)
7. Deploy admin portal (rolling update)
8. Run production smoke tests
9. Trigger mobile app builds (Codemagic) for TestFlight + Play Internal Track
10. Post deployment summary to `#releases` channel

### Zero-Downtime Deployment

Backend containers use a rolling update strategy:
- New container starts and serves a `/api/v1/health` check
- Load balancer only routes traffic to the new container after 3 consecutive healthy responses (10-second interval)
- The old container receives a `SIGTERM` and has 30 seconds to drain active connections before forced termination
- At least 1 healthy container is always running during the rollout

---

## 5. Database Migrations

Migrations run automatically as the first step of every deployment.

### Running Migrations Manually

```bash
# Apply pending migrations
cd backend && npm run migration:run

# Preview what would run (dry run)
npm run migration:dry

# Rollback the last applied migration
npm run migration:revert

# Generate a new migration from entity changes
npm run migration:generate -- --name=add_poi_promotions
```

### Migration Safety Rules

- **Never** run migrations against production without a pre-migration database snapshot
- Migrations that add NOT NULL columns to existing tables must include a DEFAULT value
- Migrations that add indexes to large tables must use `CREATE INDEX CONCURRENTLY`
- Migrations that backfill data must run the backfill in batches (1,000 rows/iteration) to avoid table locks

### If a Production Migration Fails

1. The deployment pipeline aborts automatically — no container restart occurs
2. Investigate the error in the migration job logs
3. If data is at risk: restore from the pre-deployment snapshot taken in Step 4
4. Fix the migration
5. Test against a copy of the production database snapshot
6. Redeploy with the fixed migration

---

## 6. Rollback Procedure

### Backend / Admin Portal Rollback

```bash
# Re-deploy a previous image (replace with the previous git SHA)
./scripts/rollback.sh backend v1.2.3-sha

# Confirm the rollback deployed successfully
curl https://api.navismart.app/api/v1/health
```

### Database Rollback

```bash
# Revert the last applied migration
cd backend && npm run migration:revert

# For a multi-step rollback, run migration:revert once per migration to undo
# If data integrity is compromised: restore from the pre-deployment snapshot
```

### Mobile App Rollback

- **iOS:** In App Store Connect → select the previous version → set it as the current release (while the new version is halted or pending removal)
- **Android:** In Google Play Console → Releases → halt the current staged rollout → set rollout percentage to 0%

---

## 7. Health Checks and Monitoring

### Health Endpoint

`GET /api/v1/health` returns:
```json
{
  "status": "ok",
  "version": "1.3.0",
  "database": "ok",
  "redis": "ok",
  "uptime_seconds": 86400
}
```

Returns `503` with the failing component identified if database or Redis is unreachable.

### Key Dashboards

- API error rate and latency: infrastructure monitoring dashboard (Grafana or cloud-native)
- Application errors: Sentry project — `navismart-backend`
- Flutter crashes: Sentry project — `navismart-mobile`
- Admin portal errors: Sentry project — `navismart-admin`

### Alerts

P0 alerts (PagerDuty — on-call engineer): API error rate > 1%, API p99 latency > 500ms, WebSocket connection drop rate > 5%, database connection pool > 80%.

P1 alerts (Slack `#ops-alerts`): Redis memory > 70%, failed background jobs > 10/5min, disk > 80%.

---

## 8. Disaster Recovery

### Recovery Objectives

- **RTO (Recovery Time Objective):** < 2 hours for full service restoration from backup
- **RPO (Recovery Point Objective):** < 24 hours from automated daily backup; < 1 hour with WAL archiving

### Database Recovery Steps

```bash
# 1. Identify the target restore point (backup name or PITR timestamp)
# 2. Create a new database instance from the snapshot (via cloud console or CLI)
# 3. Verify the restored data integrity:
psql <restored-db-url> -c "SELECT COUNT(*) FROM venues; SELECT COUNT(*) FROM navigation_sessions;"

# 4. Update DATABASE_URL in secrets manager to point to the restored instance
# 5. Redeploy the backend (triggers a connection pool refresh)
# 6. Run any migrations that were applied after the backup point
```

### Monthly Restore Drill

A restore drill is performed monthly: restore the most recent backup to a separate database, verify row counts and data integrity, measure restore time, and update this document with actual RTO from the drill.

---

## 9. SSL / TLS

All traffic between clients and the API gateway is TLS 1.2 minimum. TLS certificates are managed by the cloud provider's Certificate Manager (auto-renewed). The API gateway enforces HTTPS and redirects port 80 to 443. Certificate expiry is monitored with a 30-day warning alert.

---

## 10. Mobile App Build and Distribution

### iOS (Codemagic + TestFlight)

Triggered automatically on production deployment. Build uses the `release` workflow in `codemagic.yaml`:
- Signs with the Distribution certificate and provisioning profile stored in Codemagic
- Uploads to TestFlight for internal testing
- After manual approval, submits to App Store Review via the release command

### Android (Codemagic + Play Internal Track)

Triggered automatically on production deployment:
- Signs with the upload keystore stored in Codemagic secrets
- Uploads `.aab` to Play Console Internal Testing track
- After validation, promoted manually to Production with staged rollout (10% → 50% → 100%)

### Over-the-Air Updates (Future)

Hotfix patches that do not change native code or app bundle structure can be delivered without a full store submission. This is tracked as a Phase 3 infrastructure item.
