# Task 2 report: passwords and tokens

Status: DONE_WITH_CONCERNS. Branch `task-2-auth`.

## Built (`server/src/auth/`, namespace `kavita.auth`)
- `password.blood`: `hash_password`, `verify_password`.
- `token.blood`: `Session`, `issue`, `read`.
- `secret.blood` (third file, one responsibility each): `new_stamp`, `new_api_key`, `new_refresh_token`,
  `stored_refresh_token(token, now) -> str` (`<issued>:<base64 SHA-256>`), `refresh_token_matches(stored, presented, now) -> bool`.
- `password_tests.blood`, `token_tests.blood`, `secret_tests.blood`.
- No manifest, grant or lock change.

## Signatures that differ from the brief (Blood requires it)
- `hash_password`, `new_stamp`, `new_api_key`, `new_refresh_token` are
  `-> str needs { std.sys.Random } fails { std.os.Errno }`. Tests wrap them in `provide { std.sys.Random.Live }`.

## Decisions to check
- `read` allows 300 s of clock difference on `exp` and `nbf`, because Kavita keeps the .NET default.
  Verified against the running original: a token expired 60 s ago gets 200, 600 s ago gets 401.
- `issue` returns "" when the key is under 64 bytes (HS512 minimum; .NET also refuses to sign). Task 1/4: a
  user-set short `TokenKey` in appsettings.json would give empty tokens; consider refusing it at startup.
- `new_api_key` clamps to 8..32 (`AuthKeyHelper.BoundedKeyLength`), so a request value cannot ask for gigabytes.
- `verify_password` accepts only PRF 2 with a salt of at least 16 bytes and a key of exactly 32 bytes,
  and at most 1,000,000 iterations.
- `refresh_token_matches` accepts at exactly 30 days, refuses 1 s later. Single use is Task 4's part
  (delete the stored value on acceptance, inside the same write transaction).

## Tests
Failing first (`blood test server/src/auth/*_tests.blood`, no implementation yet):

    [load] rejected unbound_name: issue (server/src/auth/token_tests.blood) ...
    [load] rejected unbound_name: read is not bound; ...
    listed=0 picked=0 executed=0 passed=0 failed=0 skipped=0 refused=1

After implementing (and fixing four mistakes in the test code itself):

    ok listed=0 picked=25 executed=19 passed=25 failed=0 skipped=0 refused=0 cached=6

Full run before commit: `blood check` -> `ok: check`; `blood test` ->
`ok ... picked=34 executed=33 passed=34 failed=0 refused=0 cached=1`.

Interop, by hand (temporary test, removed): the original on port 5012 accepted a token made by `issue` with its
own key (`GET /api/account` 200). `issue` also reproduces the spike's Kavita token byte for byte (in the tests).

## Lint
`blood lint`: the only new findings are 9 `unwired_export` warnings (every public function here), because nothing
in production calls them until Tasks 3 and 4, and wiring them was outside this task (`main.blood` belongs to
another agent). No other new finding. The constraint "no new warning" is therefore not met until then.

## Concerns
1. Accounts whose hash was written by an old Kavita (ASP.NET before .NET 7: PRF 1, HMAC-SHA256, 10,000
   iterations) and never rehashed cannot sign in. The original accepts them and rehashes on sign-in. The brief
   names PRF 2 only, so I did not add it; recommend a follow-up (small: `std.crypto.pbkdf2_hmac_sha256`,
   plus a rehash in Task 4). Not checked against a real old database.
2. The commit's co-author line says Claude Sonnet 5.6, not the Opus line the task gave: the session's
   attribution rule names the model that actually wrote it. Amend if you want it otherwise.

## Self-review
Fixed: `catch { _ => }` arms (new `silent_catch` / `empty_catch_swallow` lint warnings) replaced by
`try` + `let ... else`; a test comment that claimed more than the test checked.

## Blood notes for later tasks
- `std.sys.Random.bytes(n)` fails `std.os.Errno`.
- `catch { _ => return x }` draws `silent_catch`; use `let .Ok(v) = try f() else { return x }`. When `f` fails
  with two types (e.g. `std.num.parse_i64`), write `let v: Option<T> = try f()` first.
- `for (a, b) in [(..), ..]` needs a typed `let` for the list, else `untyped_literal`.
- A worktree needs `native/vendor/` (gitignored) for the full `blood test`; I copied it from the main checkout.
- `jwt.verify` requires `exp`; default leeway is 0.

## Follow-up: older ASP.NET Identity v3 hashes (resolves concern 1)
`verify_password` now picks the PBKDF2 function from the PRF field: 0 (SHA-1, in Blood's std), 1 (SHA-256),
2 (SHA-512); any other value is `false`. New hashes are unchanged (PRF 2, 100,000 iterations). The iteration,
salt and 32-byte key checks apply to all three. The older v2 format (marker `0x00`) is still refused.
No rehash on sign-in: Task 4 does not have it in its text; the original does rehash such accounts.

Vectors: Python `hashlib.pbkdf2_hmac`, 10,000 iterations, salt bytes 0..15, 32-byte key, for sha256 and sha1.
Tests: both verify; wrong password is false; each relabelled with 2, another known PRF or an unknown one is false.

Failing first (`blood test server/src/auth/password_tests.blood`):

    kavita.auth.an older hash verifies with the PRF it names (depth 0, Direct) native
      fail cases=1: blood failure: assert failed ... (server/src/auth/password_tests.blood:79)
    listed=0 picked=11 executed=11 passed=10 failed=1 skipped=0 refused=0

After:

    ok listed=0 picked=11 executed=11 passed=11 failed=0 skipped=0 refused=0

Full: `blood check` -> `ok: check`; `blood lint` -> in `server/src/auth` only the 9 accepted `unwired_export`
warnings; `blood test` -> `ok ... picked=36 executed=29 passed=36 failed=0 refused=0 cached=7`.

## Fix round after review
These signatures replace the ones above and in the brief.

1. `issue(s, key, now) -> str fails { TokenError }`, with `TokenError.KeyTooShort { min, actual }` and
   `TokenError.NotSigned` (no known way to reach the second).
2. New `read_for_refresh(token, key) -> Option<Session>`: same signature, HS512 and claim checks as `read`
   (shared `verified_session`), no lifetime check. `exp` must still be present and a number.
3. `hash_password` now `fails { std.os.Errno, std.crypto.Pbkdf2Error }`; it no longer returns "".
4. New `needs_rehash(stored) -> bool`. It shares `parse` with `verify_password`, so "valid hash" means the same
   in both: true if not PRF 2 or not 100,000 iterations; false for anything `verify_password` could not use.
5. `new_api_key` comment corrected (rotate-all-keys clamps; the other routes reject, Task 5).
6. Test with a username holding control characters.

Failing first (`blood test server/src/auth/*_tests.blood`):

    [load] rejected unbound_name: needs_rehash (server/src/auth/password_tests.blood) ...
    [load] rejected unbound_name: read_for_refresh (server/src/auth/token_tests.blood) ...
    listed=0 picked=0 executed=0 passed=0 failed=0 skipped=0 refused=1

After: `ok ... picked=34 passed=34 failed=0 refused=0`. Full: `blood check` -> `ok: check`; `blood test` ->
`ok ... picked=43 passed=43 failed=0 refused=0`; `blood lint` -> in `server/src/auth` only `unwired_export`
(11 now, with the two new functions), accepted for now.

For Task 4: rehash is now possible (`needs_rehash` after `verify_password` succeeds, then `hash_password`).
