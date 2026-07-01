<p align="center">
  <strong>WakupCall API</strong><br/>
  The backend for social alarms that wake you up with someone’s voice.
</p>

<p align="center">
  Rails 8 · Ruby 3.4 · PostgreSQL · JWT · sealed surprise audio · silent decline
</p>

<p align="center">
  <a href="https://github.com/rafael-pissardo/wakupcall-api/actions/workflows/ci.yml"><img src="https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white" alt="CI" /></a>
  <a href="https://railway.app"><img src="https://img.shields.io/badge/deploy-Railway-0B0D0E?logo=railway&logoColor=white" alt="Railway" /></a>
  <img src="https://img.shields.io/badge/Rails-8.1-D30001?logo=rubyonrails&logoColor=white" alt="Rails" />
  <img src="https://img.shields.io/badge/Ruby-3.4.9-CC342D?logo=ruby&logoColor=white" alt="Ruby" />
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
| **Security-first** | Pundit + 404 on unauthorized access; refresh tokens hashed; signed blob URLs; Rack::Attack rate limits |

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
| Landing | `GET /` — public marketing page (pt-BR) |
| Android APK | `GET /download/android` — public APK download (redirects to object storage when bucket is configured) |

Set `LANDING_ANDROID_DOWNLOAD_URL` to override the landing CTA link. With `AWS_S3_BUCKET_NAME` configured, CTAs default to `/download/android`. Design spec: [docs/features/public-landing-page.md](docs/features/public-landing-page.md).

<details>
<summary><strong>Local setup without Docker</strong></summary>

Requirements: **Ruby 3.4.9**, PostgreSQL 16+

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

With Docker (recommended — matches CI):

```bash
docker compose run --rm -e RAILS_ENV=test api bundle exec rspec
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

The WakupCall Android debug build sends these when pointing at `10.0.2.2` or `localhost`. Production boot **fails** if `AUTH_DEV_MODE` is set while `RAILS_ENV=production`.

---

## API overview

All endpoints under `/api/v1`. JSON keys are **camelCase** in responses; request bodies may use snake_case.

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
| GET/PATCH/DELETE | `/me` | Profile read/update/soft-delete (`username` on PATCH) |
| POST/DELETE | `/me/avatar` | Upload/remove profile photo (JPEG, ≤2 MB) |
| GET | `/users/lookup?email=` | Resolve recipient by email (minimal profile, no email in response) |
| GET | `/users/search?q=&limit=` | Search users by `@username` prefix (minimal profile list) |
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
| POST | `/invitations/:id/accept` | Accept with token (recipient only) |
| POST | `/invitations/:id/decline` | Decline invitation |
| GET/POST/DELETE | `/wake_delivery_requests` | Schedule surprise delivery (`recipientId` or `recipientEmail`) |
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

See [`.env.example`](.env.example).

### Required in production

| Variable | Purpose |
|----------|---------|
| `DATABASE_URL` | PostgreSQL connection |
| `RAILS_MASTER_KEY` | Credentials decryption |
| `JWT_SECRET` | Signs access tokens (≥32 chars) |
| `REFRESH_TOKEN_PEPPER` | HMAC pepper for refresh token digests (≥16 chars) |
| `GOOGLE_CLIENT_ID` | Google ID token `aud` validation |
| `FACEBOOK_APP_ID` / `FACEBOOK_APP_SECRET` | Facebook token validation |

### Storage & push

| Variable | Purpose |
|----------|---------|
| `AWS_*` / `AWS_S3_*` | S3 or Railway Bucket for audio & avatars |
| `FCM_SERVICE_ACCOUNT_JSON` | Firebase Cloud Messaging (HTTP v1) |

### Email (invitations)

| Variable | Purpose |
|----------|---------|
| `MAILER_FROM` | Verified sender address (e.g. `hello@wakupcall.app`) |
| `SMTP_PASSWORD` | Resend API key (`re_...`) or SMTP password |
| `MAILER_DEFAULT_HOST` | Host used in mailer URLs (Railway web hostname) |
| `INVITE_LINK_BASE_URL` | Public HTTPS base for invite links in email (defaults to `MAILER_DEFAULT_HOST`) |
| `SMTP_ADDRESS` | Defaults to `smtp.resend.com` |
| `SMTP_USERNAME` | Defaults to `resend` |

Recommended provider on **Railway**: [Resend](https://resend.com) — no native email on Railway; Resend offers SMTP, good deliverability, and a free tier (100 emails/day). Verify your domain in Resend, then set the variables above on both **web** and **worker** services.

### Optional / environment-specific

| Variable | Purpose |
|----------|---------|
| `CORS_ORIGINS` | Comma-separated allowed origins — **leave unset in production** for mobile-only clients |
| `ALLOWED_HOSTS` | Comma-separated hostnames for DNS rebinding protection (e.g. `web-production-bdc13.up.railway.app`) |
| `INSTAGRAM_LOGIN_ENABLED` | `false` by default (stub only) |
| `AUTH_DEV_MODE` | `true` in local Docker only — **never** in production |
| `SENTRY_DSN` | Error tracking |
| `SOLID_QUEUE_IN_PUMA` | Run Solid Queue inside Puma when no separate worker |

</details>

<details>
<summary><strong>Security</strong></summary>

### Authentication & sessions

- Access tokens: JWT (HS256, 15 min TTL)
- Refresh tokens: stored as **SHA-256 digests** with pepper; rotated on each refresh
- Suspended/deleted users cannot refresh or use access tokens
- Social auth errors return a generic message; details are logged server-side
- `AUTH_DEV_MODE` hard-blocked in production at boot

### Authorization

- **Pundit** on all protected resources
- Unauthorized access returns **404** (not 403) to reduce enumeration
- Invitations: only the intended recipient can accept; wrong user → 404
- User lookup: bidirectional block check; response omits email
- IDOR coverage: `spec/requests/api/v1/authorization_spec.rb`

### Network & transport

- `force_ssl` in production
- `ALLOWED_HOSTS` enables Host header allowlisting when set
- **CORS disabled** in production unless `CORS_ORIGINS` lists explicit origins

### Rate limiting (Rack::Attack)

| Throttle | Limit | Scope |
|----------|-------|-------|
| `auth/ip` | 10/min | `/api/v1/auth/*` |
| `lookup/user` | 30/min | `GET /users/lookup` |
| `uploads/user` | 20/hour | Wake message audio uploads |
| `avatars/user` | 10/hour | `POST /me/avatar` |
| `events/user` | 120/min | `POST /app_events` |

### Data protection

- `raw_profile` from OAuth stored but **never serialized**
- Audio/avatar URLs are **time-limited signed blobs** (1 h) in API responses
- Sensitive params filtered from logs (`:token`, `:refresh_token`, etc.)
- Production boot fails on weak/missing `JWT_SECRET` or `REFRESH_TOKEN_PEPPER`

</details>

<details>
<summary><strong>Tech stack & architecture</strong></summary>

| Layer | Choice |
|-------|--------|
| Runtime | Ruby 3.4.9 |
| Framework | Rails 8.1 (API-only) |
| App server | Puma 8 |
| Database | PostgreSQL 16 + pgcrypto UUIDs |
| Auth | JWT + session refresh rotation |
| Authorization | Pundit |
| JSON | Alba (camelCase responses) |
| HTTP client | Faraday + googleauth |
| Storage | Active Storage → S3 / Railway Bucket |
| Jobs | Solid Queue |
| Rate limiting | Rack::Attack |
| Tests | RSpec, FactoryBot, Shoulda Matchers, WebMock |
| Lint / security | RuboCop (Omakase), Brakeman |

```
app/
├── controllers/api/v1/   # Thin HTTP layer
├── services/             # Business logic (Auth, Alarms, WakeDelivery, Sync)
├── policies/             # Pundit authorization
├── serializers/          # Alba JSON responses
└── jobs/                 # Push delivery, audio metadata, session purge

lib/
├── auth/                 # Session eligibility checks
├── storage/              # Signed blob URL builder
└── rack_attack/          # Throttle identity helpers
```

**Instagram login:** not available in the MVP. The endpoint exists for future Meta integration and returns a documented error when `INSTAGRAM_LOGIN_ENABLED=false`.

</details>

---

## CI/CD

| Workflow | Trigger | Jobs |
|----------|---------|------|
| [CI](.github/workflows/ci.yml) | PR + push to `main` | RuboCop, Brakeman, RSpec (PostgreSQL) |
| [Dependabot](.github/dependabot.yml) | Weekly | Bundler + GitHub Actions updates |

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

Examples: `fix: reject refresh for suspended users`, `feat: rate-limit user lookup`.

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

**Recommended production vars** (in addition to secrets from [`.env.example`](.env.example)):

```bash
ALLOWED_HOSTS=web-production-bdc13.up.railway.app
# CORS_ORIGINS — leave unset for mobile-only API
AUTH_DEV_MODE=false   # must not be true; boot fails anyway
```

If `solid_queue_ready_executions` keeps growing:

1. **worker → Deployments → Logs** — confirm Solid Queue boots (not Puma)
2. **worker** must share vars with **web**: `RAILS_ENV=production`, `RAILS_MASTER_KEY`, `DATABASE_URL=${{Postgres.DATABASE_URL}}`, etc.
3. Postgres: `SELECT name, last_heartbeat_at FROM solid_queue_processes ORDER BY last_heartbeat_at DESC;`

Deploy triggers on push to `main`. Migrations via `preDeployCommand` in `railway.toml`:

```bash
bundle exec rails db:prepare
bundle exec rails db:migrate:queue db:migrate:cache db:migrate:cable
```

Never set `AUTH_DEV_MODE=true` in production.

**Audio storage:** use a **Railway Bucket** (recommended) or external S3 — inject AWS SDK preset on web + worker, redeploy, confirm `ActiveStorage::AnalyzeJob` succeeds. Do not rely on local disk when web and worker run in separate containers.

</details>

---

## Related

- Android client: [wakupcall-android](https://github.com/rafael-pissardo/wakupcall-android)

---

## License

Proprietary — WakupCall.
