<p align="center">
  <strong>WakupCall API</strong><br/>
  The backend for social alarms that wake you up with someone’s voice.
</p>

<p align="center">
  Rails 8 · PostgreSQL · JWT · sealed surprise audio · silent decline
</p>

<p align="center">
  <a href="https://github.com/rafael-pissardo/wakupcall-api/actions/workflows/ci.yml"><img src="https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white" alt="CI" /></a>
  <a href="https://railway.app"><img src="https://img.shields.io/badge/deploy-Railway-0B0D0E?logo=railway&logoColor=white" alt="Railway" /></a>
  <img src="https://img.shields.io/badge/Rails-8-D30001?logo=rubyonrails&logoColor=white" alt="Rails" />
  <img src="https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white" alt="PostgreSQL" />
  <img src="https://img.shields.io/badge/API-%2Fapi%2Fv1-000000" alt="API v1" />
</p>

<p align="center">
  <a href="#-quick-start">Quick start</a> ·
  <a href="https://github.com/rafael-pissardo/wakupcall-android">Android app</a> ·
  <a href="#api-overview">Endpoints</a>
</p>

---

## How it works

1. **Sender** records a wake message and schedules a `WakeDeliveryRequest`
2. **Recipient** gets a push with sender name and time — **no audio preview**
3. **Accept** → API attaches **sealed** audio to their alarm; sync hides `audio_url` until `reveal_audio_at`
4. **Decline** → silent for the sender; status becomes `declined`

```mermaid
sequenceDiagram
  participant Sender
  participant API
  participant Recipient
  Sender->>API: POST wake_delivery_requests
  API->>Recipient: push (metadata only)
  alt Accept
    Recipient->>API: accept
    API->>Recipient: sealed alarm at scheduled_at
  else Decline
    Recipient->>API: decline (silent)
  end
```

---

## Highlights

| | |
|---|---|
| **Sealed audio** | Recipients see who and when — not the recording — until the alarm fires |
| **Silent decline** | Declining never notifies the sender |
| **Social auth** | Google & Facebook; Instagram stub behind feature flag |
| **Offline sync** | `GET /sync` consolidated payload for mobile clients |
| **Security-first** | Pundit + 404 on unauthorized access; refresh tokens hashed; Rack::Attack rate limits |

---

## Quick start

```bash
git clone git@github.com:rafael-pissardo/wakupcall-api.git
cd wakupcall-api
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

| | |
|---|---|
| Base URL | `http://localhost:3000/api/v1` |
| Health | `GET /api/v1/health` |

<details>
<summary><strong>Local setup without Docker</strong></summary>

Requirements: Ruby 3.3+, PostgreSQL 16+

```bash
bundle install
cp .env.example .env
bundle exec rails db:create db:migrate
bundle exec rails server
```

Tests:

```bash
bundle exec rspec
```

Background worker:

```bash
bundle exec rake solid_queue:start
```

</details>

---

## Dev auth (emulator / local)

When `AUTH_DEV_MODE=true` (default in `docker-compose.yml`, **never** in production), the API accepts fixed tokens — no real Google/Facebook needed:

| Token | Endpoint | Test user |
|-------|----------|-----------|
| `dev-google-token` | `POST /auth/google` (`id_token`) | `dev.google@wakupcall.test` |
| `dev-facebook-token` | `POST /auth/facebook` (`access_token`) | `dev.facebook@wakupcall.test` |
| `dev-instagram-token` | `POST /auth/instagram` | `dev.instagram@wakupcall.test` |

The WakupCall Android debug build sends these from the login buttons. Production boot **fails** if `AUTH_DEV_MODE` is set while `RAILS_ENV=production`.

---

## API overview

All endpoints under `/api/v1`.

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

---

<details>
<summary><strong>Environment variables</strong></summary>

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
| `AUTH_DEV_MODE` | `true` in local Docker only |

</details>

<details>
<summary><strong>Security</strong></summary>

- Unauthorized access to another user's resources returns **404** (not 403)
- `raw_profile` from social providers is stored but **never serialized**
- Refresh tokens stored as SHA-256 digests only
- Sensitive params filtered from logs
- Rate limits via Rack::Attack on auth, uploads, and events
- **Production boot fails** if `JWT_SECRET` (≥32 chars) or `REFRESH_TOKEN_PEPPER` (≥16 chars) are missing or use development defaults
- **CORS** disabled in production unless `CORS_ORIGINS` lists explicit origins (mobile apps use Bearer tokens and do not need CORS)
- IDOR coverage: `spec/requests/api/v1/authorization_spec.rb`

</details>

<details>
<summary><strong>Tech stack & architecture</strong></summary>

| Layer | Choice |
|-------|--------|
| Framework | Rails 8 API-only |
| Database | PostgreSQL + pgcrypto UUIDs |
| Auth | JWT + session refresh rotation |
| Authorization | Pundit |
| JSON | Alba |
| Jobs | SolidQueue |
| Tests | RSpec, FactoryBot, Shoulda Matchers, WebMock |

```
app/
├── controllers/api/v1/   # Thin HTTP layer
├── services/             # Business logic (Auth, Alarms, WakeDelivery, Sync)
├── policies/             # Pundit authorization
├── serializers/          # Alba JSON responses
└── jobs/                 # Audio metadata, session purge, push stub
```

**Instagram login:** not available in the MVP. The endpoint exists for future Meta integration and returns a documented error when `INSTAGRAM_LOGIN_ENABLED=false`.

</details>

---

## CI/CD

| Workflow | Trigger | Jobs |
|----------|---------|------|
| [CI](.github/workflows/ci.yml) | PR + push to `main` | RuboCop, Brakeman, RSpec (PostgreSQL) |

Every push to `main` deploys to **Railway** (web + worker). Semver tags and APK builds live in [wakupcall-android](https://github.com/rafael-pissardo/wakupcall-android).

Coordinate breaking API changes with a **major** Android release (`feat!:` / `BREAKING CHANGE:`) when client behavior must change.

### Pull request conventions

Use [Conventional Commits](https://www.conventionalcommits.org/) in PR titles (squash merge):

| Prefix | Meaning | Android release impact |
|--------|---------|------------------------|
| `fix:` | Bug fix | patch when the Android repo ships |
| `feat:` | Backward-compatible feature | minor |
| `feat!:` or `BREAKING CHANGE:` in body | Breaking change | major — update mobile clients |
| `chore:`, `docs:`, `test:`, `refactor:` | No user-facing release | no Android tag from that merge alone |

Examples: `fix: reject expired refresh tokens`, `feat: add wake_delivery_requests filter`.

The [PR template](.github/pull_request_template.md) repeats these rules.

<details>
<summary><strong>Production (Railway)</strong></summary>

Production runs on [Railway](https://railway.app). The WakupCall Android release build points at:

`https://web-production-bdc13.up.railway.app`

| Service | Role | Start command |
|---------|------|---------------|
| **web** | HTTP API (Puma) | `bin/railway-start` → Puma (see [`railway.toml`](railway.toml)) |
| **worker** | Solid Queue (push, audio metadata, etc.) | `bin/railway-start` → `rake solid_queue:start` when `RAILWAY_SERVICE_NAME=worker` |
| **Postgres** | Primary DB + Solid Queue/Cache/Cable DBs | — |

Both services share [`railway.toml`](railway.toml); [`bin/railway-start`](bin/railway-start) picks the process from `RAILWAY_SERVICE_NAME`. Name the worker service **`worker`** exactly.

If `solid_queue_ready_executions` keeps growing:

1. **worker → Deployments → Logs** — confirm Solid Queue boots (not Puma)
2. **worker** must share vars with **web**: `RAILS_ENV=production`, `RAILS_MASTER_KEY`, `DATABASE_URL=${{Postgres.DATABASE_URL}}`, etc.
3. Postgres: `SELECT name, last_heartbeat_at FROM solid_queue_processes ORDER BY last_heartbeat_at DESC;`

Deploy triggers on push to `main`. Migrations via `preDeployCommand` in `railway.toml`:

```bash
bundle exec rails db:prepare
bundle exec rails db:migrate:queue db:migrate:cache db:migrate:cable
```

Configure production vars from [`.env.example`](.env.example). Never set `AUTH_DEV_MODE=true` in production.

**Audio storage:** use a **Railway Bucket** (recommended) or external S3 — inject AWS SDK preset on web + worker, redeploy, confirm `ActiveStorage::AnalyzeJob` succeeds. Do not rely on local disk when web and worker run in separate containers.

</details>

---

## Related

- Android client: [wakupcall-android](https://github.com/rafael-pissardo/wakupcall-android)

---

## License

Proprietary — WakupCall.
