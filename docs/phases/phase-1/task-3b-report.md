# Task 3b report: callers and routes

Status: DONE_WITH_CONCERNS. Branch `task-3b-routes`, commit `9a5529b`. Not pushed or merged.

## Built
- `server/src/api/routes.blood`: `Access`, `Action`, `Route`, `route_table()`, `add_routes`, `respond`.
- `server/src/api/caller.blood`: `Caller`, `identify(req, token_key)`, `is_admin()`, `is_read_only()`.
  `identify` takes the signing key as well as the request, and `fails { sql.Error }`.
- `server/src/api/answer.blood`: `json(status, value)`; `ok_json` calls it.
- `server/src/main.blood`: `Api(settings, table)`, the database opened once, `IpAddresses` honoured, `plain` removed.
- Tests beside each.

## Declaring a route
A row in `route_table`, a variant of `Action`, an arm in `run`:

    route(.Post, "/api/account/update", .AdminNotReadOnly, .UpdateAccount),
    ...
    .UpdateAccount => update_account(caller, req)?,

`Access`: `Anyone`, `SignedIn`, `Admin`, `NotReadOnly`, `AdminNotReadOnly`. An invalid mix cannot be written and a
row cannot omit it. `caller` is `.None` only on `Anyone` routes (where it is still filled in if a good credential
was sent). `run` has no `needs`/`fails` yet: the first handler that needs them adds them to `run`
(`needs { sql.Db, std.sys.Clock } fails { sql.Error }`, then `?` on the two `run(..)` calls), and for
`std.sys.Random` also to `respond` and `answer_route` (the `Api` layer already declares it).
Policies for Download, Change Password and Bookmark are not here; add a variant when a route needs one.

## Behaviour of the original (v0.9.2 on port 5013, captured)
- `Ok("some text")`: `text/plain; charset=utf-8`, the bare text, also with a browser's
  `Accept: application/json, text/plain, */*`. Only `Accept: application/json` alone gives a JSON string.
  **So answer a string with `text(200, s)`, never `ok_json(s)`.**
- Read-only refusal: `400`, `Content-Type: text/plain` (no charset), translated `permission-denied`, with the
  framing headers. A non-admin who is read-only on an admin route gets `403`.
- Bad API key: `401` with no `WWW-Authenticate` at all. A key wins over a token; `?apiKey=` (any casing) hides
  `x-api-key` even when empty, and an empty key falls back to the token.
- Roles of a bearer caller are the token's claims, not the database's (checked: a token claiming Admin for a
  stored Pleb gets 200). The database only decides Admin-or-Login and the stamp. Same here.
- Unknown path and wrong method: empty `404` (no `405`), with the framing headers. We now do the same.
- The `bearer` scheme name is case-insensitive.

## Tests
Failing first (`blood test server/src/api/routes_tests.blood`):

    [load] rejected unbound_name: json is not bound ... / identify ... / Route ... / unix_now ... / listen_address ...

Final, on the committed tree:

    blood test    ok listed=0 picked=96 executed=59 passed=96 failed=0 skipped=0 refused=0 cached=37
    blood check   ok: check
    blood lint    no new finding. Left: unwired_export for ok_json, ok_empty, not_found, validation, iso and the
                  auth functions Task 4 calls; the 3 earlier native findings

## Manual checks (built server, on a copy of a database the original made)
- health 200 with framing headers; unknown route empty 404; two requests reuse one connection.
- `/api/health` is the only real route and is open, so protected rules were checked with a throwaway build that had
  three extra rows (reverted, not committed): no token 401 `Bearer`; bad token `error="invalid_token"`; a token the
  original issued 200; plain user on admin 403; admin 200; the original's API key 200; unknown key bare 401.
- The used key got `LastAccessedAtUtc`.
- `IpAddresses` empty and `0.0.0.0,::` serve; two addresses exit 1 with the message; a busy port exits 1.
- One `verify_password`: about 59 ms in a release build, 600 to 800 ms in a dev one. The server is single-threaded,
  so every other request waits that long.

## Self-review
Fixed: the start-up line named `[::]` after falling back to IPv4; `silent_catch` and `needless_clone` findings;
`needs`/`fails` rows nothing used.

## Concerns
1. **Routing is stricter than the original.** It matches paths without regard to case and accepts a trailing slash
   (`/API/Health` 200, `/api/users/` 401); ours answers 404. Needs a decision before the web UI is pointed here.
2. `error_description` is not sent. The original adds it for an expired, not-yet-valid, exp-less or wrongly signed
   token (e.g. `error_description="The token expired at '12/28/2026 15:23:10'"`); `read` only returns `None`.
3. A database failure answers an empty 500 and logs nothing.
4. Dual-stack listening is untested: this kernel has no IPv6. The IPv4 fallback (errno 97/99) did run.
   The original also listens on every address in Docker whatever the setting says; not reproduced.
5. The server now listens on every address by default (as specified); it used to be loopback only.
6. Not done here: the original also reads an API key from an `{apiKey}` path segment (OPDS, later phases) and
   updates the user's `LastActive` on each request.
7. The key's access time is written at most every five minutes, as the original throttles it.

## Blood quirks for later tasks
- `sql.sqlite` fails `sql.Error.Usage` on `WHERE .. AND EXISTS (SELECT .. WHERE x.UserId = u.Id AND y IN ($a, $b))`
  against `AspNetUsers u`. The same test written as a join works.
- A slice `[T]` has no `get_view`; check the length, then index.
- `match move f()? { .A(x) => x }` moves a payload out.
- A private method (`priv fn T.m`) is not visible from a sibling file; free `priv fn` are.
- `let .Ok(v) = try f() else { .. }` avoids `silent_catch` for a catch-all.
- `std.sys.SocketAddr.parse_ip(text, port)` takes IPv4 or IPv6.

## Setup notes
The worktree did not exist when I started; it appeared a moment later and all work was done in it.
I copied `native/vendor` into it (ignored by git). The original ran from a copy in my scratchpad and was stopped.

## Second commit `4dec56c`: path matching and logging (concerns 1 and 3 above)

The two points the coordinator called concerns 1 and 4 are settled; the database-failure one is concern 3 above.

**Matching** is in `server/src/api/paths.blood`; a new route needs nothing extra. The library's router is now given
a lowercased pattern per route only so that it refuses collisions at start-up; `respond` does the matching.
Path parameters reach `run` as `params: Vec<str>` in order, **not** through `req.param`.

Original (raw requests on port 5013), and what we do:
- ASCII case ignored; one trailing slash taken; two are `404`. Same.
- `.`, `..`, `%2e` segments removed, and escapes decoded, before matching (`/api/%68ealth` is health). Same.
- `//api/x`, `/api%2Fx`, `/api\x` give the web page, not the route. We refuse (`404`, `400`, `400`). `/api//x` is `404` in both.
- HEAD and OPTIONS on a GET route are `404`. Same.
- An encoded slash inside a parameter is accepted by the original; the library here answers `400` to any `%2F`
  before a route sees it. Refused.
- `%00` is `400` there and `404` here; `/api/health%2F` is `404` there and `400` here.

**Parameters are not percent-decoded** ("bytes unchanged", as asked). The original decodes them, so `%41` reaches its
handler as `A`. A later route taking names or other free text in a path must decode, or this should be changed.

**Logging**: `GET /api/item/{id}: database Error.NotFound`, built only from the table and `sql.Error`'s variant.

A later per-route `BodyPlan` (streamed uploads) cannot come from the library's router any more, since it does not
see the request's real spelling. Bodies are buffered as before (tested).

Failing first:

    blood test server/src/api/routes_tests.blood   [load] rejected unbound_name: find_route
    then, with the first matcher:                  "Method.Get ..." log line, and `%2F` answered 400 by the library

Final:

    blood test    ok listed=0 picked=106 executed=69 passed=106 failed=0 skipped=0 refused=0 cached=37
    blood check   ok: check
    blood lint    no new finding (same unwired_export and native warnings as before)

The built server was replayed with the captured health spellings: no spelling is served by us that the original
does not serve.

## Fix round 1 (994e8c0)

Red first: the new tests did not load (`unbound_name: KeyAccessLog`, `KeyAccess`, `Attempt`). Behaviour red was shown on a server built from 4dec56c for item 3, and by mutation for item 2.
Final: `blood check` ok; `blood test` picked=113 passed=113 failed=0; `blood lint` only the unwired_export and native findings that existed before.

1. Repeated headers. `header_values` (caller.blood) reads every `Authorization` / `x-api-key` line, drops empty ones and joins with ",". The `apiKey` query does the same; a query that names `apiKey` still hides the header. Test "a second credential spoils the first, and an empty one does not count": good+bad token, good+another user's, good+Basic, the same token twice, two keys (header and query), empty before and after. Built server: two `x-api-key` lines leave the key unnoted; an empty one before a good one notes it.
2. Access time. New `key_access.blood`: service `KeyAccess`, layer `KeyAccessLog`, a mutex-guarded list of at most 1024 (key row id, monotonic time) pairs; full of recent keys means no new write rather than evicting one. The attempt is remembered before the write. The UPDATE is tried only when the stored time is over five minutes old (the original's rule, now read by the SELECT).
   - Busy wait: `busy_ms: 0`, a single attempt with no timed retry (documented by `sql.sqlite.Open`). It is a property of the connection, so `main` opens a second handle used only for this write. A transient overlap of two writes on that handle would also count as a failed attempt.
   - Test "a locked database neither delays nor fails a request with a key" (test clock): 200, one "GET /signed-in: database Error.Busy" line, no second attempt, nothing written within the minute, written after 61 s. Mutation (waiting handle instead): fails with 5027706201 ns >= 2 s.
   - Built server with another process holding `BEGIN IMMEDIATE`: 200 in 0.001 s, one log line for two requests.
3. SIGPIPE. `std.sys.Process.ignore_sigpipe()` is the first thing `main` does, so it covers every write. A failed `eprintln` is dropped by std. Proof with a dead reader on stderr:
   - 4dec56c: request that logs -> connection dropped, exit -13; reader dead at start-up -> exit -13.
   - now: request that logs -> 200, server alive; reader dead at start-up -> serving.
   No unit test: it is process-wide state of the built binary.
4. Listen failure: "cannot listen on 127.0.0.1:5013: Address already in use"; with every address, "... 0.0.0.0:5013 ..." (the IPv4 fallback); `::` here, "cannot listen on [::]:5013: Address family not supported by protocol". Exit 1. Test for the busy port in main_tests (uses port 47613).
5. Anyone route: a failed lookup is logged and the caller is anonymous. Test with `AspNetUserRoles` dropped: 200 and one line.
6. Framing: the 401 and 403 refusals of the access check carry an internal `X-Kavita-Refused` header; `add_framing` removes it and adds nothing. Tests: a 401/403 without the mark is framed; the mark never reaches a client.
7. Patterns: `add_routes` fails with `InvalidPattern` unless each segment is a literal or a whole `{name}` (so also `*rest`, `file.{ext}`, `{id?}`). Routes keep their split segments, made once by `route()`.
8. Comment on `run` wrapped, and says a free-text parameter must be percent-decoded.

For later tasks: `identify` is now `identify(req, token_key, route_label)` and needs `std.sys.Stdio` and `KeyAccess`; anything that provides `Api` must also provide `KeyAccessLog` (tests can give it the same database).
