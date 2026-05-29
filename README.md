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

## CI/CD (GitHub Actions)

| Workflow | Trigger | Jobs |
|----------|---------|------|
| [CI](.github/workflows/ci.yml) | PR + push `main` | RuboCop, Brakeman, RSpec (PostgreSQL) |
| [Deploy](.github/workflows/deploy.yml) | push `main`, manual | Heroku deploy |

### Secrets for deploy (repository settings)

| Secret | Description |
|--------|-------------|
| `HEROKU_API_KEY` | Heroku account API key |
| `HEROKU_APP_NAME` | App name (e.g. `wakupcall-api`) |
| `HEROKU_EMAIL` | Heroku account email |

Configure Heroku config vars (`JWT_SECRET`, `DATABASE_URL`, `AWS_*`, etc.) on the app before the first deploy.

Optional: enable **branch protection** on `main` requiring the **CI** workflow to pass before merge.

## Heroku deployment

Manual deploy (alternative to GitHub Actions):

```bash
heroku create wakupcall-api
heroku addons:create heroku-postgresql
git push heroku main
```

The `Procfile` runs web + SolidQueue worker. `bin/release` runs migrations.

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
