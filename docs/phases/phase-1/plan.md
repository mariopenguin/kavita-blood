# Phase 1: database, users and login

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. One task at a time, each reviewed.

**Goal:** people can sign in to this server with accounts created by the original Kavita, and the original can open the database afterwards.

**Architecture:** one `http.Exchange` routes to one file per Kavita controller. Handlers call small query functions that need `sql.Db`. Every API answer is checked against the running original with `tools/compare`.

**Tech stack:** Blood 0.0.25; packages `http`, `jwt`, `sql`, `sql.sqlite`.

**Spec:** `docs/PLAN.md`

## Global Constraints

- Reference: Kavita `v0.9.2` (GPL-3.0; this project is a GPL-3.0 derivative and keeps the attribution in README.md).
- Same routes, status codes, JSON field names, JSON field order and error texts as the original. Never guess an answer: run the original (`tools/reference/start.sh`) and look.
- A trap ends the whole process. Never index, slice, divide or do unchecked arithmetic on values that come from a request, a file or the database. Use the forms that return an `Option` or fail.
- Values reach SQL only as `sql"... $x"` parameters.
- Every multi-statement write runs in `sql.tx_write`.
- Dates are stored as EF Core writes them: `YYYY-MM-DD HH:MM:SS.fffffff`, trailing zeros of the fraction removed, no fraction when zero. "Never" is `0001-01-01 00:00:00`.
- The database keeps the exact v0.9.2 schema. No table, column or index is added.
- Passwords, tokens and keys are never logged. Secrets are compared with `std.crypto.ct_eq`.
- Local time equals UTC in the test environment; use local time where Kavita writes a non-`Utc` column.
- `blood check`, `blood test` and `blood lint` pass with no new warning before every commit.

## Review Focus

- Two first-user registrations at once: exactly one admin exists afterwards.
- A token of a deleted user, or one issued before a password or role change: 401, no crash.
- A body that is empty, not JSON, not UTF-8, or has `null` for a required field: 400, no crash.
- A database of another Kavita version, or a damaged file: refused, file left byte-for-byte unchanged.
- A username or e-mail with other letter case or non-ASCII letters: found as the original finds it.

---

### Task 1: Configuration and database

**Files:** create `server/src/config.blood`, `server/src/db/schema.sql`, `server/src/db/open.blood`, `server/src/db/seed.blood`, `server/src/db/time.blood`, tests beside each, `tools/reference/dump-schema.py`; modify `server/src/main.blood`.

**Produces:**
- `kavita.Settings { token_key: str, port: u16, ip_addresses: str, base_url: str, cache_mb: i64 }`; `kavita.load_settings(dir: str) -> Settings`. Reads `<dir>/appsettings.json`, keeps unknown keys when rewriting, and replaces a missing `TokenKey`, or one starting with `super secret unguessable key`, with base64 of 256 random bytes without `/`.
- `kavita.db.prepare(dir: str)`: creates `<dir>/kavita.db` or validates and backs up the existing one. Fails with `DbRefused.WrongVersion { found: str }`, `.Damaged` or `.Io`.
- `kavita.db.stamp(t: std.time.Timestamp) -> str` (EF Core text) and `kavita.db.iso(stored: str) -> str` (JSON form: `T` separator, no zone).

- [ ] `dump-schema.py` writes `schema.sql` from a fresh reference database: tables, then indexes, then the `__EFMigrationsHistory` and `ManualMigrationHistory` rows.
- [ ] Tests for `stamp`/`iso`: whole second, 7-digit fraction, trailing zeros, year 1.
- [ ] Tests for settings: missing file is created, default key is replaced, a set key is kept, unknown keys survive.
- [ ] Tests for a new database: 86 tables, 148 indexes, 231 migrations, 9 roles, 43 settings, 1 theme, 28 fonts, 1 metadata row; `PRAGMA integrity_check` is `ok`. Install id, dates and folders are generated, not copied from the dump.
- [ ] Tests for an existing one: v0.9.2 is accepted and copied to `<dir>/backups/` first; last migration different is refused; truncated file is refused; refused files keep their bytes.
- [ ] `main` takes the config folder from `KAVITA_CONFIG` (default `config`), prepares the database, listens on the configured port.
- [ ] The original starts on a database this server created and logs no migration error.

### Task 2: Passwords and tokens

**Files:** create `server/src/auth/password.blood`, `server/src/auth/token.blood`, tests beside each.

**Produces:**
- `kavita.auth.hash_password(password: str) -> str`, `verify_password(stored: str, password: str) -> bool`.
- `kavita.auth.Session { user_id: i64, username: str, stamp: str, roles: Vec<str> }`; `issue(s: Session, key: str, now: i64) -> str`; `read(token: str, key: str, now: i64) -> Option<Session>`.
- `new_stamp() -> str` (32 characters of `A-Z2-7`), `new_api_key(len: u64) -> str`, `new_refresh_token() -> str`.

- [ ] Password format: byte `0x01`, then big-endian `u32` PRF (2), iterations (100000), salt length (16), salt, 32-byte PBKDF2-HMAC-SHA512 key; all in base64.
- [ ] Tests: a hash written by Kavita verifies; wrong password, empty text, bad base64, truncated bytes, an iteration count over 1,000,000 and a salt length past the end are all `false`.
- [ ] Token: HS512; claims in Kavita's order `name`, `nameid`, `SecurityStamp`, `role` (text for one role, list for several), `nbf`, `exp` (3 days), `iat`.
- [ ] Tests: a token issued by Kavita is read; expired, other key, `alg: none`, HS256 and malformed ones are `None`.
- [ ] Refresh tokens are 64 random bytes in base64, stored as the SHA-256 of the value with the issue time, valid once, 30 days.

### Task 3: Request plumbing

**Files:** create `server/src/api/answer.blood`, `server/src/api/caller.blood`, `server/src/api/routes.blood`, tests beside each; modify `server/src/main.blood`.

**Produces:**
- `ok_json<T: std.Json>(value: T)`, `ok_empty()`, `text(status, message)`, `unauthorized()`, `forbidden()`, `not_found()`, `validation(errors: Vec<(str, str)>)` -> `http.Response`, each with the original's headers and body.
- `Caller { user_id: i64, username: str, roles: Vec<str> }`; `identify(req) -> Option<Caller>` by bearer token (stamp must match the database; role `Admin` or `Login` required) or API key (`x-api-key` header, `apiKey` query); `caller.is_admin()`, `caller.is_read_only()`.
- `translate(key: str, locale: str) -> str` over the original's message files.

- [ ] Every route is declared once with its access rule (`Anyone`, `SignedIn`, `Admin`, `NotReadOnly`), and the rule is enforced before the handler runs.
- [ ] Table test: each rule against no token, plain user, read-only user and admin.
- [ ] Expired API keys are refused; a used one gets its `LastAccessedAtUtc` updated.

### Task 4: Register, sign in and session

**Files:** create `server/src/api/account.blood`, `server/src/db/users.blood`, tests; add `tests/scenarios/account.json`.

**Produces:** `UserRow`, `user_by_name`, `user_by_id`, `roles_of`, `create_user(name, email, password_hash, roles)` (with the default streams, reading profile, keys, preferences and highlight slots the original gives a new user), `user_dto`.

- [ ] Routes: `GET /api/admin/exists`; `/api/account` `GET`, `register`, `login`, `refresh-token`, `refresh-account`, `roles`, `oidc-authenticated`, `email-confirmed`, `is-email-valid`.
- [ ] Five failures lock the account for ten minutes. An unknown user and a wrong password answer the same and take the same work.
- [ ] Registration checks for an admin inside its write transaction.
- [ ] Every table row written for the first user equals the original's, apart from ids, dates and secrets.

### Task 5: API keys

**Files:** create `server/src/api/auth_keys.blood`, tests, `tests/scenarios/auth-keys.json`.

- [ ] Routes: `auth-keys`, `rotate-auth-key`, `rotate-all-keys`, `create-auth-key`, `DELETE auth-key`, `opds-url`, `kobo-sync-url`.
- [ ] A person cannot read, rotate or delete another person's key.

### Task 6: Managing people

**Files:** create `server/src/api/users.blood`, `server/src/api/invites.blood`, tests, `tests/scenarios/users.json`.

- [ ] Routes: the other `/api/account` ones (`reset-password`, `update*`, `invite*`, `confirm-*`, `forgot-password`, `resend-confirmation-email`, `clear-oidc-link`) and `/api/users` except the Kobo ones, which belong to phase 9.
- [ ] Changing a password or roles gives a new security stamp and removes the refresh token.
- [ ] The first admin cannot be deleted. E-mail is never sent; the answer carries the link, as the original does without a mail server.

### Task 7: Preferences

**Files:** create `server/src/api/preferences.blood`, tests, `tests/scenarios/preferences.json`.

- [ ] `get-preferences` and `update-preferences`, with the original's limits and defaults.

### Task 8: Round trip

**Files:** create `tools/compare/round-trip.sh`; modify `docs/PLAN.md`.

- [ ] Create two people in the original; sign in here as both; change one's password and preferences here; open the same file in the original and sign in with the new password.
- [ ] All scenarios of the phase are equal. Mark phase 1 as done in the plan.
