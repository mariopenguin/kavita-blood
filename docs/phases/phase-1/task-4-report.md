# Task 4 report

## 4.1 Users and roles
- `db/users.blood`: `UserRow`, `user_by_name`, `user_by_email`, `user_by_id`, `roles_of`.
- `db/names.blood`: `normalized`, the form of the `Normalized*` columns. Oracle (register with a non-ASCII
  e-mail): simple upper case, one for one, no NFC composing; `ı` and `ſ` stay (never non-ASCII to ASCII).
  User names are ASCII only (Identity's allowed characters).
- Concerns: the reference runs with `DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1`; a .NET with ICU would also apply
  NFC to decomposed input. The original's `GetUserByEmailAsync` (used by invite, task 6) compares
  `lower(Email)` instead of `NormalizedEmail`; `user_by_email` uses the normalized column, as asked.

## 4.2 Creating a user
- `db/create_user.blood`: `create_user(name, email, password_hash, roles) -> i64`; `db/defaults.blood`: the
  original's preferences, streams, keys and scrobble accounts. Values were read from the original's rows.
- It runs `sql.tx_write` itself; inside a caller's transaction under `sql.InTx` it becomes a savepoint, so 4.5
  can check for an admin first. It confirms the e-mail; invites (task 6) will need that as a choice.
  The refresh token is not its job (4.9).

## Blood quirks
- `sql.sqlite` fails `sql.Error.Usage` on a scalar subquery inside `VALUES (...)`, even `(SELECT 1)`; read
  the value first.
- `$$` in a string literal is one `$`.
- A test cannot call `panic`; `try f()` with two failure types needs `let x: Option<T> = try f()`.

## 4.3 Rows compared with the original
- `tools/compare/first-user.sh [PORT]` registers in the original, writes the same user here (the env-gated test
  in `db/first_user_tests.blood`) and runs `tools/compare/rows.py ORIGINAL.db OURS.db` over `AspNetUsers` and
  every table with a `UserId`/`AppUserId` column. Result: equal (7 tables, 17 rows); `AspNetUserTokens` is
  left out until sign-in writes it (4.9). A changed default (rereads 31) was reported.
- Task 8 can call `rows.py` on any two databases. After 4.5 the script can register here over HTTP instead.

## 4.4 The user's JSON
- `api/user_dto.blood`: `user_dto(user: UserRow, tokens: Option<Tokens>, form: DateForm) -> UserDto`, to send
  with `ok_json`. `api/preferences_dto.blood`: `preferences_of(user_id)` and the stored JSON types (task 7).
- `GET account` passes `.None` tokens; login and refresh pass `.Some`; all use `.Stored`. `register` alone uses
  `.JustCreated { offset: kavita.db.local_offset(now) }`: `created` gets the offset, the UTC dates `Z`.
- Evidence: the captured sign-in body is reproduced byte for byte, and the register one's date forms.
  Scrobble providers are not part of this answer.
- `UserRow.cover_image` became `cover_image_file_id`, which is what `hasCoverImage` means.
- Differences from the original: a user with no `opds` key gets `"apiKey":null` (the original throws); damaged
  preference JSON is an error for the route to turn into its 500.

## More Blood quirks
- `@std.Json(rename: "a", alias: "A")` reads either name and writes the first; field defaults apply to
  missing names. `raw: true` keeps a number's text. An `f32` 1.0 is written `1.0`.
- `.Some(x)` inside a tuple in a `match` arm has no expected type; `Option.map` closures take `{ move v => .. }`.
- `format_civil` has no `%z`; use `std.sys.Clock.zone_offset`.

## Lint
`blood lint`: the only new warnings are `unwired_export` for `create_user`, `user_by_*` and `user_dto`,
which the routes of 4.5 onwards use (`user_by_email` waits for task 6).

## 4.5a Request bodies
- `api/body.blood`: `read_fields(req, dto, param, names)` returns the text fields or the original's refusal
  (415; 400 with `""`, `$`, `$.name` keys). `api/json_scan.blood`: a strict walk that knows where and why
  text stops being JSON, 32 containers deep. `answer.blood` gained `unsupported_media_type`.
- Not copied: a `charset=utf-16` body is a 415 here (the original transcodes it).
- Quirk: `Cursor.as_str` turns a lone surrogate into U+FFFD; `Pull.with_surrogates(.., .Reject)` refuses it.

## 4.5 admin/exists and register
- `api/register.blood` (handlers), `api/session_answer.blood` (user with fresh tokens, for login too),
  `kavita.db.admin_exists`. `routes.blood`: two actions, three rows' worth of `.Anyone`, and `Failed`
  for a handler's non-database failures (500, logged without anything the caller sent).
- The admin and the name are looked up in the transaction that creates; the password is hashed before it.
  Test: 20 rounds of two simultaneous registrations on separate connections, always one admin.
- `tests/scenarios/account.json` against the original: 54/54 equal (built server). Token, key and
  trace values are masked by shape.
- Until 4.9 the refresh token in the answer is a fresh one that nothing stores.

## Fix round 1 (4.5c, 4.5d)
4.5c:
- `api/blank.blood`: `is_blank`, for sign-in too. `std.text.is_whitespace` has exactly .NET's
  `char.IsWhiteSpace` set (tested per character). The original calls U+00A0, U+0085, U+2003, VT and FF blank.
- Preferences, original run with each column `NULL`: `ThemeId` gives the default theme with `id: 0`;
  `CustomKeyBinds` `{}`; `BookReaderHighlightSlots` `[]`; `OpdsPreferences`, `SocialPreferences` and
  `KoboSyncPreferences` `null`. The columns were set while it ran: it does not start with `NULL` slots.
- Admin role removed, original: 400 `Something went wrong when registering user`, no rows. Ours the same,
  through a query that fails `NotFound` inside the transaction (log: `database Error.NotFound`).
- That answer covers what follows the look for an admin, as the original's `try` does.

4.5d:
- The original quotes the rest of the body for every bad literal, at any depth.
- Names holding any of `. '/"[]()\`, `\t \n \r \b \f`, U+0085, U+2028 or U+2029 are written `$['name']`;
  a lone surrogate refuses only in a top-level name, at the end of the colon. `field_order` now splits on `[`.
- A body of no bytes is judged after the media type and before the charset.
- `body_tests.blood` compares whole messages; only `{"a"` keeps another text (input ends early).
- Seen and left as they are: the original lists `$.` (empty name) before `registerDto`; it answers a body
  of only a byte-order mark with "no JSON tokens" (we say it is required); it shows U+FFFD in the path of a
  name that is not UTF-8 (we write `$.`); and it deletes the new admin if building the answer fails.

Commands, from the worktree:
- `blood test`: 170/170 before the round; the whole suite runs again in `tools/step.sh`.
- 4.5c: `blood test` of the new and touched test files, red 10/10, then 19/19; `blood check` ok.
- 4.5d: `blood test server/src/api/body_tests.blood`, red 5/12, then 12/12; 42/42 with the answer and
  register tests; `blood check` ok; `blood lint` no new warning.
- `tools/reference/start.sh 5015` on a copy of `.reference` in the worktree.

## 4.6 login
- `api/login.blood`, `db/sign_ins.blood` (key owner, reset of the failure count),
  `auth/password_check.blood`: the check is a service (`PasswordCheck`, layer `Pbkdf2Check` in `main`),
  so a test records which hashes each request checked. Unknown name and unusable stored hash check
  `UNMATCHABLE_HASH`; a failed check of a cheaper old hash is followed by one of it, so every refusal
  does exactly one full-cost check.
- As the original, a user without the `Login` role is told the account is disabled before any check, and
  a stored hash of garbage, which the original answers with a 500, is a wrong password here.
- The refresh token is a fresh one that nothing stores until 4.9.
- Scenarios against the original: 68/68 equal; the built server logged nothing but its address.
- Quirk: a service's `default` layer does not satisfy the `needs` of a layer in a `provide`.

## 4.7 lockout
- `db/sign_ins.blood`: `settle_attempt` reads and writes the row in one write transaction. Five failures
  set `LockoutEnd` ten minutes ahead, zero the count and renew the security stamp; every attempt on a
  locked account renews it again and is answered "locked out" without a password check. An attempt that
  was checking while another locked the account is told the same, right password or not.
- With `LockoutEnabled` 0 the date is written but never obeyed, as the original. API keys ignore lockout.
- Tests: two threads on their own connections lose no count in 20 rounds. Original: 77/77 equal.
- A blank name or password at login is not refused (the original binds it and answers 401), so login has
  no blank check for the review's `is_blank` to replace.

## 4.8 rehash
- After a sign-in by password, a hash that `needs_rehash` is replaced, only where the stored one is still
  the one checked, and the security stamp changes with it (observed in the original). No comparator
  scenario: an old hash cannot be planted through the API. Original observed by editing its database.
- Concern: the original also accepts Identity v2 hashes (first byte 0), which `verify_password` refuses.
  Kavita never writes them (its hasher's default is v3), so it was left alone.

## 4.9 Refresh tokens
- `db/refresh_tokens.blood`: `store_refresh_token`, `use_refresh_token` (check and replace in one write
  transaction). `session_answer` stores the token it answers, so login and register do; one row per user in
  `AspNetUserTokens` (`RefreshTokenProvider`/`RefreshToken`), value `<issued>:<SHA-256>`, 30 days.
- Tests: once only, wrong/expired/foreign/`NULL` refused, two threads on one token in 20 rounds give one winner.
- Original: it opened a database this server wrote, signed the same user in and replaced our value with its own.
- Difference: the original does not compare the presented token with the stored one, so there an old token
  keeps working (observed: a second use answers 200). Here it is single use. The original's tokens are not
  accepted here.

## 4.10 refresh-token and refresh-account
- `api/refresh.blood` (handlers), `db/renew.blood` (`renew_session`: user, role, lock, stamp and token judged
  and replaced in one write transaction). `session_answer` now shares `access_token` and `account_json`.
- `refresh-token` (anyone): `{"token","refreshToken"}`; every refusal is the original's
  `401 {"message":"Invalid token"}` and consumes nothing. Only this route calls `read_for_refresh`.
- `refresh-account` (signed in, token or API key, no refresh token needed): the user with a new, stored
  pair; with the `.AspNetCore.Cookies` cookie, null tokens and the stored one kept.
- Comparator: 101/101 equal. One field ignored: after `refresh-account` by API key the original has not yet
  written `lastAccessedAtUtc` (it does so in a background job).
- Differences: a locked account cannot renew (the original allows it with a token an API-key sign-in got
  during the lockout); a reused refresh token is refused (see 4.9).

## Fixes for 4.6 to 4.8 (4.8c)
- `password-authentication-disabled`: the original ignores the stored `Enabled`; OpenID Connect is on when
  `Authority` is not empty. With `DisablePasswordAuthentication`, after the role check and before lockout
  and password; API keys still work. No row or `null`: passwords work. Unreadable JSON or a wrong type: 500
  for every sign-in of a known user with the role, API key too (only the two fields read are type checked here).
- The original rewrites `Authority` from `appsettings.json` at each start; this server only reads the row.
- Failure count saturates; `RowVersion + 1` in SQL saturates too. No other unchecked arithmetic on stored or
  request values was found in the files of 4.1 to 4.8.
- A hash changed during the check is a wrong password; the role is judged again on the re-read row.
- A failed rehash and each refusal leave one log line. The HTTP package does not give the peer's address:
  the line has the last `X-Forwarded-For` address, which a client with no proxy in front can forge.

Commands, from the worktree:
- Oracle: `tools/reference/start.sh 5015` on a copy of `.reference`, setting 40 edited with Python's sqlite3.
- `blood test server/src/api/login_review_tests.blood`: red 3/3 then green (items 1, 2); red 3/7, then 10/10
  with `sign_ins_tests.blood` (items 3 to 6; the stamp test of item 4 was seen red by changing the code).
- `blood lint`: nothing new in the touched files. `tools/step.sh` runs check and the whole suite.

## 4.11 Read-only account routes
- `api/account.blood`: `GET account` (no tokens), `roles`, `email-confirmed`, `is-email-valid` (signed in,
  token or key) and `oidc-authenticated` (anyone, always `false`).
- `is-email-valid` is .NET's rule: one `@`, neither first nor last, no line break.
- Comparator: 123/123 equal.
- Concern: `oidc-authenticated` and the cookie rule of `refresh-account` assume no single sign-on.

## Several sessions (4.11c)
- `AspNetUserTokens.Value` holds one `<issued>:<SHA-256>` per session, joined by `;`, oldest first, in the
  same row. A single entry, as stored until now, reads as before.
- Sign-in, registration and `refresh-account` add one; a renewal replaces only its own, in the write
  transaction that checks it. Every write drops expired and unreadable entries and keeps the newest 20.
- Quirk: the SQL driver fails `sql.Error` on TEXT that is not UTF-8, which would have failed every sign-in
  of that user. The value is read as a blob and decoded here; if it does not decode it holds no session.
- Seen failing first: two devices renewing in turns (API and db), `refresh-account` leaving the other
  session, the 21st session, expiry, damaged values. The two-at-once test already existed and still passes.
- Compare: `tools/compare/compare.py tests/scenarios/sessions.json` with the original on 5015 and this
  server on 5011: 11/11 equal, every step 200 on both.
- `login_tests.blood` also asserted the old behaviour (the last token only); it now asserts both entries.
- A new security stamp still refuses every renewal. The old entries stay in the row, unusable without an
  access token of the new stamp, until they expire or are pushed out.

## Password checks in workers (4.8d)

### What Blood 0.0.25 offers
Read: `docs/guide/concurrency.md` and `traps.md`, `pkg/http/server/worker.blood`, `exchange.blood`,
`worker_tests.blood`, `examples/llm-gateway`.
- The only thing that can leave the reactor thread is a whole request: a route with
  `BodyPlan.Worker` goes to a `WorkerHandler`, on the threads of a `WorkerPool`, and what it returns is
  the answer. The reactor then only runs `on_send`, which can change the head and not the body.
- There is no way to suspend a handler, run a piece of it elsewhere and resume it: `Exchange.handle`
  must return the outcome. A `PasswordCheck` layer that waited for a worker would block the reactor
  just the same. So sign-in and registration move to the workers whole (the second choice).
- `WorkerHandler` is a `shareable service`: the compiler refuses a layer of it that needs `sql.Db`
  (tried: `layer_service_mismatch`). Each job opens its own connection.
- The bound is `OffloadOptions.max_in_flight` (queued, running and not yet written). Over it the
  library answers `503`, `text/plain`, `Service Unavailable`, and runs `on_send`.
- A trap on a worker ends the whole process (status 101), as on the reactor: the client's connection
  closes. `handle` cannot fail, so every failure has to become an answer.

### 4.8d-1 What assumed one thread
- `key_access.admit` subtracted a stored time from a clock read before the lock: a trap when another
  thread got there first. It now compares first.
- Two first sign-ins at once on an old hash: the one that settled after the other's rehash counted as
  a wrong password. `settle_attempt` now says `Changed` for a match with a hash the row no longer has,
  writing nothing, and `password_attempt` checks again (at most twice more).
- Failure count and lockout: read and written in one `BEGIN IMMEDIATE` transaction, and tested with two
  threads (4.7). Nothing to change. A check already running when the account locks is answered
  "locked out".
- Rehash: the update is conditional on the hash that was checked, so a second one writes nothing.
- First admin: looked for in the writing transaction, tested with two threads (4.5). Nothing to change.
- Refresh tokens: added inside a write transaction since 4.11c, so of two sign-ins at once both stay.
- The rest of sign-in and registration keeps no state between requests; log lines are one write each.
- Left: a sign-in can read the user just before another's rehash renews the security stamp, and its
  access token is then refused at once; the client renews it as it would any refused token.

Tests (seen failing: `integer_overflow` in `admit`, `401 != 200`): one in `key_access_tests.blood`,
one in `login_review_tests.blood`.

### 4.8d-2 Passwords on worker threads
**To send a route to the workers:** add its `Action` to the `Worker` arm of `add_routes`
(`api/routes.blood`), and its path to the list in the test "only the routes that hash or check a
password go to the workers". Nothing else: the worker runs the same `respond` as the server thread.

- On the workers: `register`, `login`, `confirm-email`, `confirm-password-reset` (moved with
  4.8d-3, when it reached the development branch). Later password changes must be added.
- `password_workers.blood`: up to four threads (three on four cores), room for 64 requests queued,
  running or unwritten. Each job opens its own connection, `trusted`, which skips SQLite's walk of
  the whole file that start-up has already done.
- One handle that waits for other writers, also for noting a key's access: the `busy_ms: 0` one of
  the server thread has no purpose here. The once-a-minute memory of failed notes lasts one request.
- A full queue gets the library's `503 Service Unavailable` with `Retry-After: 1`. The web client
  treats it as an ordinary error: the interceptor's default case shows its generic toast and the
  sign-in form shows the body. It does not sign anyone out, as a `401` would.
- A client that hangs up while waiting: its request is still worked on, the answer is discarded and
  the place is free again. A locked database: `500` after five seconds. A trap ends the process.

Tests (`password_workers_tests.blood`, through a real server; seen failing: two sign-ins at once both
`200` where one place existed, and `confirm-email` answered on the server thread).

Against the original with these workers: `account.json` 123/123, `sessions.json` 11/11,
`invites.json` 34/34 equal. One sign-in on an idle server takes some 105 ms, 73 ms before: the
connection opened for it.

Concerns
- 64 requests that nobody waits for delay or refuse real sign-ins for about two seconds; a steady
  flood keeps sign-in closed. Other requests are not affected.
- The server thread can wait in SQLite's busy handler while a worker writes (milliseconds).

### 4.8d-3 Measured
`tools/compare/stall.sh [PORT] [BINARY]`, about 20 s plus the build. Worst `/api/health`, 4 cores:

| | before | after |
|---|---|---|
| idle | 6.8 ms | 5.9 ms |
| 50 sign-ins at once | 4462.0 ms | 28.8 ms |
| 40 clients that hung up | 3492.4 ms | 16.1 ms |
| 60 pipelined sign-ins | 5774.7 ms | 8.7 ms |

All sign-ins answered 200. "After" is the build with the reset route on the workers.
`confirm-password-reset` against the original: `tests/scenarios/password-reset.json`, 6/6 equal
(refusals only: a good token cannot be read without e-mail).

Also: `sender` (`api/login.blood`) copied the rest of `X-Forwarded-For` at every comma. It now makes
one pass; the test gives it 8192 commas under an allocation budget (seen failing).

## Signed refresh tokens (4.11e)
Replaces the list of hashes of 4.11c.
- `auth/refresh_token.blood`: `<session>.<generation>.<user>.<issued>.<mac>`, HMAC-SHA-256 with the token key
  over a label, the four fields and the security stamp. Opening a session writes nothing.
- `db/refresh_tokens.blood`: a renewal checks and stores `<session>:<generation>:<issued>` in one write
  transaction; a session with no entry is accepted. Expired and unreadable entries go at each write, and the
  least recently renewed beyond 500. No old form is read.
- Seen failing first: 300 `refresh-account` calls wrote rows. Then: ten uses at once (one wins), old
  generation, each field changed, other user, stamp or key, other tokens in its place, expiry, damaged and
  not UTF-8 values, hostile tokens up to 1 MB, the largest generation (cannot be renewed).
- Compare (original on 5016, this server on 5013): `sessions.json` 11/11, `account.json` 123/123. The
  original, started on a copy of our database with entries in it, signed in and renewed (200, 200).
- Concern: a session dropped from the 500 entries accepts an older generation again while that token is
  under 30 days old, as the requirements allow. The same after `forget_sessions` cannot happen: the stamp
  has changed.
