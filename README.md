# WakupCall API

**WakupCall** is a social alarm backend that lets users wake up with personalized good morning audio messages from people they care about.

This repository is a **Rails 8 API-only** application backed by PostgreSQL (UUID primary keys), designed for the WakupCall Android client and future clients.

## Features

- Social authentication (Google, Facebook; Instagram stub behind feature flag)
- JWT access tokens (15 min) + rotating opaque refresh tokens
- Alarms with recurrence rules and wake message attachments
- **Wake delivery requests** — schedule a surprise good morning for someone else with authorization flow
- **Sealed audio** — recipients see sender name and scheduled time but no audio until the alarm fires
- **Silent decline** — declining a delivery request does not notify the sender
- Sync endpoint for offline-first mobile clients
- Pundit authorization (404 on unauthorized resource access)
- Active Storage for audio uploads (local dev, S3 in production)
- SolidQueue background jobs

## Tech stack

| Layer | Choice |
|-------|--------|
| Framework | Rails 8 API-only |
| Database | PostgreSQL + pgcrypto UUIDs |
| Auth | JWT + session refresh rotation |
| Authorization | Pundit |
| JSON | Alba |
| Jobs | SolidQueue |
| Tests | RSpec, FactoryBot, Shoulda Matchers, WebMock |

## Quick start (Docker)

```bash
cp .env.example .env
docker compose up --build
```

Or with revelo-cli:

```bash
revelo-cli docker up wakupcall-api
revelo-cli docker sh wakupcall-api
bundle exec rails db:prepare
bundle exec rails server -b 0.0.0.0 -p 3000
```

API base URL: `http://localhost:3000/api/v1`

Health check: `GET /api/v1/health`

## Local development (without Docker)

Requirements: Ruby 3.3+, PostgreSQL 16+

```bash
bundle install
cp .env.example .env
bundle exec rails db:create db:migrate
bundle exec rails server
```

Run tests:

```bash
bundle exec rspec
```

Run background worker:

```bash
bundle exec rake solid_queue:start
```

## Environment variables

See [`.env.example`](.env.example). Required for production:

| Variable | Purpose |
|----------|---------|
| `DATABASE_URL` | PostgreSQL connection |
| `JWT_SECRET` | Signs access tokens |
| `REFRESH_TOKEN_PEPPER` | HMAC pepper for refresh token digests |
| `GOOGLE_CLIENT_ID` | Google ID token validation |
| `FACEBOOK_APP_ID` / `FACEBOOK_APP_SECRET` | Facebook token validation |
| `CORS_ORIGINS` | Comma-separated allowed origins |
| `RAILS_MASTER_KEY` | Credentials decryption |
| `AWS_*` | S3 storage in production |
| `INSTAGRAM_LOGIN_ENABLED` | `false` by default (stub only) |
| `AUTH_DEV_MODE` | `true` in local Docker only — see Dev auth below |

### Dev auth (local / emulator)

When `AUTH_DEV_MODE=true` (default in `docker-compose.yml`, **never** in production), the API accepts fixed tokens for testing without Google/Facebook:

| Token | Endpoint | Test user |
|-------|----------|-----------|
| `dev-google-token` | `POST /auth/google` (`id_token`) | `dev.google@wakupcall.test` |
| `dev-facebook-token` | `POST /auth/facebook` (`access_token`) | `dev.facebook@wakupcall.test` |
| `dev-instagram-token` | `POST /auth/instagram` | `dev.instagram@wakupcall.test` |

The WakupCall Android debug build sends these tokens from the login buttons. Production boot **fails** if `AUTH_DEV_MODE` is set while `RAILS_ENV=production`.

## API overview

All endpoints are under `/api/v1`.

### Authentication

| Method | Path | Description |
|--------|------|-------------|
| POST | `/auth/google` | Exchange Google ID token |
| POST | `/auth/facebook` | Exchange Facebook access token |
| POST | `/auth/instagram` | Stub (403/501 when disabled) |
| POST | `/auth/refresh` | Rotate refresh token |
| DELETE | `/auth/logout` | Revoke session (`?all=true` revokes all) |

### User & devices

| Method | Path | Description |
|--------|------|-------------|
| GET/PATCH/DELETE | `/me` | Profile read/update/soft-delete |
| GET/POST/PATCH/DELETE | `/devices` | Push device registration |
| GET/DELETE | `/sessions` | List/revoke active sessions |

### Alarms & messages

| Method | Path | Description |
|--------|------|-------------|
| CRUD | `/alarms` | User-owned alarms |
| POST | `/alarms/:id/enable` | Enable alarm |
| POST | `/alarms/:id/disable` | Disable alarm |
| GET/POST/DELETE | `/alarms/:alarm_id/messages` | Attach/detach wake messages |
| CRUD | `/wake_messages` | Owned audio messages |
| POST | `/wake_messages/:id/audio` | Upload/replace audio |

### Social & surprise delivery

| Method | Path | Description |
|--------|------|-------------|
| GET/POST | `/invitations` | Invite by email |
| POST | `/invitations/:id/accept` | Accept with token |
| POST | `/invitations/:id/decline` | Decline invitation |
| GET/POST/DELETE | `/wake_delivery_requests` | Schedule surprise delivery |
| POST | `/wake_delivery_requests/:id/accept` | Recipient accepts (sealed audio) |
| POST | `/wake_delivery_requests/:id/decline` | Silent decline |
| GET/POST | `/alarm_shares` | Share alarm with sender |

### Sync & telemetry

| Method | Path | Description |
|--------|------|-------------|
| GET | `/sync` | Consolidated payload for mobile sync |
| POST | `/app_events` | Analytics events |
| POST | `/alarm_occurrences` | Report local alarm trigger |
| POST | `/alarm_occurrences/:id/acknowledgements` | Post-wake feedback |

### Safety

| Method | Path | Description |
|--------|------|-------------|
| POST/DELETE | `/blocked_users` | Block/unblock users |
| POST | `/reports` | Report content/users |

## Wake delivery request flow

1. **Sender** records a wake message and creates a `WakeDeliveryRequest` with `scheduled_at` and `recipient_id`.
2. **Recipient** receives a push notification with sender name and time — **no audio preview**.
3. **Accept** — API creates/updates recipient alarm with a **sealed** `AlarmMessage`; sync omits `audio_url` until `reveal_audio_at`.
4. **Decline** — status becomes `declined`; **no notification** is sent to the sender.

## Security notes

- Unauthorized access to another user's resources returns **404** (not 403).
- `raw_profile` from social providers is stored but **never serialized**.
- Refresh tokens are stored as SHA-256 digests only.
- Sensitive params are filtered from logs.
- Rate limits via Rack::Attack on auth, uploads, and events.
- **Production boot fails** if `JWT_SECRET` (≥32 chars) or `REFRESH_TOKEN_PEPPER` (≥16 chars) are missing or use development defaults.
- **CORS** is disabled in production unless `CORS_ORIGINS` lists explicit origins (mobile apps use Bearer tokens and do not need CORS).
- IDOR coverage: `spec/requests/api/v1/authorization_spec.rb`.

## CI/CD

### GitHub Actions

| Workflow | Trigger | Jobs |
|----------|---------|------|
| [CI](.github/workflows/ci.yml) | PR + push `main` | RuboCop, Brakeman, RSpec (PostgreSQL) |

Optional: enable **branch protection** on `main` requiring the **CI** workflow to pass before merge.

### Deploy to production

Every push to `main` triggers a **Railway** deploy (web + worker). There is no semver tagging in this repo — **Android app releases** (`v*` tags and APK builds) live in [wakupcall-android](https://github.com/rafael-pissardo/wakupcall-android).

Coordinate breaking API changes with a **major** Android release (`feat!:` / `BREAKING CHANGE:`) when client behavior must change.

### Pull request conventions

Use [Conventional Commits](https://www.conventionalcommits.org/) in PR titles (squash merge) so changes are easy to scan and align with the Android release workflow:

| Prefix | Meaning | Android release impact |
|--------|---------|--------------------------|
| `fix:` | Bug fix | patch (`1.0.1`) when the Android repo ships |
| `feat:` | Backward-compatible feature | minor (`1.1.0`) |
| `feat!:` or `BREAKING CHANGE:` in body | Breaking change | major (`2.0.0`) — update mobile clients |
| `chore:`, `docs:`, `test:`, `refactor:` | No user-facing release | no Android tag from that merge alone |

Examples: `fix: reject expired refresh tokens`, `feat: add wake_delivery_requests filter`.

The PR template (`.github/pull_request_template.md`) repeats these rules.

### Production (Railway)

Production runs on [Railway](https://railway.app) — **not** Heroku. The WakupCall Android release build points at:

`https://web-production-bdc13.up.railway.app`

| Service | Role | Start command |
|---------|------|---------------|
| **web** | HTTP API (Puma) | `bin/railway-start` → Puma (see [`railway.toml`](railway.toml)) |
| **worker** | Solid Queue (push, audio metadata, etc.) | `bin/railway-start` → `rake solid_queue:start` when `RAILWAY_SERVICE_NAME=worker` |
| **Postgres** | Primary DB + Solid Queue/Cache/Cable DBs | — |

Both services share the same repo and [`railway.toml`](railway.toml); [`bin/railway-start`](bin/railway-start) picks the process from `RAILWAY_SERVICE_NAME` (injected by Railway). Name the worker service **`worker`** exactly.

If `solid_queue_ready_executions` keeps growing:

1. Open **worker → Deployments → Logs** and confirm Solid Queue supervisor/workers boot (not Puma).
2. Ensure **worker** has the same vars as **web**: `RAILS_ENV=production`, `RAILS_MASTER_KEY`, `DATABASE_URL=${{Postgres.DATABASE_URL}}`, etc.
3. In Postgres: `SELECT name, last_heartbeat_at FROM solid_queue_processes ORDER BY last_heartbeat_at DESC;` — should show recent heartbeats from the worker.

Deploy is triggered by Railway’s GitHub integration on push to `main`. Migrations run via `preDeployCommand` in `railway.toml`:

```bash
bundle exec rails db:prepare
bundle exec rails db:migrate:queue db:migrate:cache db:migrate:cable
```

Configure production env vars on Railway (same as [`.env.example`](.env.example)): `DATABASE_URL`, `JWT_SECRET`, `REFRESH_TOKEN_PEPPER`, `GOOGLE_CLIENT_ID`, `FCM_SERVICE_ACCOUNT_JSON`, `RAILS_MASTER_KEY`, etc. Never set `AUTH_DEV_MODE=true` in production.

For durable audio storage, use a **Railway Bucket** (recommended) or external S3:

1. Create a Bucket on the project canvas (+ New → Bucket).
2. On **web** and **worker** services → Variables → inject bucket credentials using the **AWS SDK** preset (sets `AWS_S3_BUCKET_NAME`, `AWS_ENDPOINT_URL`, etc.).
3. Redeploy both services. Upload an audio file and confirm `ActiveStorage::AnalyzeJob` completes without `FileNotFoundError`.

Alternatively, set `AWS_BUCKET` + `AWS_*` for standard AWS S3. Do not rely on disk (`:railway` / `:local`) when web and worker run in separate containers.

## Architecture

```
app/
├── controllers/api/v1/   # Thin HTTP layer
├── services/             # Business logic (Auth, Alarms, WakeDelivery, Sync)
├── policies/             # Pundit authorization
├── serializers/          # Alba JSON responses
└── jobs/                 # Audio metadata, session purge, push stub
```

## Instagram login

Consumer Instagram login is **not available** in the MVP. The endpoint exists for future Meta integration and returns a documented error when `INSTAGRAM_LOGIN_ENABLED=false`.

## License

Proprietary — WakupCall.
