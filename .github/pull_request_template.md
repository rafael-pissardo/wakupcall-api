## Description

<!-- What changed and why -->

## Conventional Commits (PR title)

Use one of these prefixes in the **PR title** (required with squash merge):

| Prefix | Meaning | Android release (when shipped) |
|--------|---------|--------------------------------|
| `fix:` | Bug fix | patch (`1.0.0` → `1.0.1`) |
| `feat:` | Backward-compatible feature | minor (`1.0.0` → `1.1.0`) |
| `feat!:` or `BREAKING CHANGE:` in body | Breaking change | major (`1.0.0` → `2.0.0`) — update mobile clients |

Examples:

- `fix: reject expired refresh tokens`
- `feat: add filter to wake_delivery_requests index`
- `feat!: remove deprecated /auth/instagram stub`

PRs titled only with `chore:`, `docs:`, `test:`, or `refactor:` do not trigger an Android app release by themselves.

Merging to `main` deploys to **Railway** (web + worker) automatically after CI passes.

## Test plan

- [ ] `bundle exec rspec` passes locally
- [ ] Manual API check (curl/Postman) if applicable
- [ ] Android client verified against this API change (if client-facing)
