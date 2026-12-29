# Task 5 report: API keys

## 5.1 auth-keys, opds-url, kobo-sync-url
- `api/auth_keys.blood`; the list is `auth_keys_of` of the user's JSON. Another user's key id, an unknown
  one and none are the original's problem-JSON 404; a value that is no `int` is its 400 (`0x1F`, `#10`,
  surrounding white space and trailing NULs are numbers, as there).
- The address is `HostName` (setting 20) or `scheme://Host`, then `BaseUrl` (setting 9).
  `X-Forwarded-Proto` and `-Host` count, last entry, as observed in the original from the same machine.
- Difference: the original believes those headers only from a proxy it knows (loopback by default); the
  HTTP package does not say who is connected, so they always count. They only change the address answered
  to the caller that sent them.
- Concern: `db/resync.blood` does not bring setting 9 up to date from `appsettings.json`; the original's
  does at each start (observed).
- `blood test server/src/api/auth_keys_tests.blood`: 2/2 (red first: unbound names).

## 5.2 create-auth-key and DELETE auth-key
- `api/key_body.blood` (the DTO as ASP.NET binds it: missing `name`, `keyLength` 0 when absent and read
  from a string too, faults listed with the query's), `api/key_dates.blood` (.NET ticks, years 1 to 9999).
  A length outside 8 to 32 is refused before `new_api_key`.
- Name taken (any letter case, per user) is judged before the date. Another read-only refusal comes before
  anything. Delete: only the caller's keys with provider 0; `opds` and `image-only` (provider 1), others'
  and unknown ids are the empty-handed `BadRequest()`. `Kobo Sync` is provider 0 and can be deleted.
- Expiry: ISO 8601 and `M/d/yyyy` as the original reads them (the web client sends `yyyy-MM-dd`).
  Differences: .NET also reads forms such as `March 5, 2031`, `12:30` or an RFC 1123 date, which are the
  500 of an unreadable date here; the 500 carries the original's `message` with `"details":null`.
- Phase 2: `AuthKeyUpdate` after create and `AuthKeyDeleted` after delete, to the user (marked in the code).
- `blood test server/src/api/auth_keys_tests.blood`: 5/5 (first run refused: did not check).

## 5.3 rotate-auth-key and rotate-all-keys
- Rotating keeps id, name, creation date and last access; a key that expires gets now plus its first
  lifetime (so an expired one with a past date stays expired when it was made that way). The body's name
  and date are not used, but the body must still pass the checks of `create-auth-key`.
- Another user's id, an unknown one or none: `BadRequest()`, nothing changed.
- `rotate-all-keys` is open to read-only users, ignores any body, and keeps each key's length held within
  8 to 32. A new date past year 9999 is the original's 500 (message checked against it) and changes nothing.
- Phase 2: the original sends `AuthKeyUpdate` after rotating one key, and nothing after rotating all
  (marked in the code). The original also drops its cache of key lookups; there is none here.
- Neither server logs anything of its own for these routes.
- `blood test server/src/api/auth_keys_tests.blood`: 6/6 (first run 5/6: the test's own empty bearer).

## 5.4 Comparator
- `tests/scenarios/keys.json` (one admin, both servers fresh): 116/116 equal, the original on 5016 and the
  built server on 5013. `details` of the unreadable-date 500 is ignored (a .NET stack trace there).
- `tools/compare/compare.py` now masks the key at the end of an `api/opds/` or `Kobo/` address, so the rest
  of the address is compared.
- Not covered by it: two users and a read-only one (their accounts need the invite routes of task 6), the
  `HostName` and `BaseUrl` settings, and the exact date forms (masked as `<time>`). Those are in
  `auth_keys_tests.blood`, with answers taken from the original by hand.
- The original opened the database the scenario left here, signed the admin in and listed its 16 keys.

## Fixes 1
### 5.5a
- Critical: `forwarded` sliced a header by byte and `é` ended the server. It now looks only at bytes; both
  headers are tried with `é`, U+FFFD (what a raw 0xFF becomes), empty and long values in real requests.
- Forwarded hosts follow the original, probed character by character: `A-Za-z0-9!$&'()-._~` or `[` two or
  more of hex, `:`, `.` `]`, then optionally `:digits`; one pair of quotes is removed. Anything else
  falls back to `Host`. A scheme is letters, digits, `+-.`.
- Difference: the original answers 400 to a header that is not UTF-8; here it counts as absent.
- A zoned expiry date is answered with the offset of that date.
- `rotate-all-keys` no longer reads names; a new key is compared only with names of its length.
- `BaseUrl` (setting 9) is brought up to date at every start (this replaces the concern of 5.1).
- Red first: the trap at `forwarded`, the offset, a damaged name (500), the base URL. Green: keys 9/9,
  startup and open tests 36/36.

### Real requests (5.5a)
The built server got `é`, raw 0xFF, empty, quoted, malformed and 6000-byte values in both forwarding headers
(address `http://inner:1` every time, server alive), and the same values in `Authorization`, `X-Api-Key`,
`Cookie`, `X-Forwarded-For`, `Host`, `Content-Type` and the query (200, 400, 401, 404 or 414, never a
stop). Comparator: 116/116 equal.

### 5.5b
Searched `server/` and `native/` (tests aside) for slices, indexes, `.byte(`, conversions and arithmetic.
No other place was found that a bad value can stop, so no code changed.

| Place | Value from | Why it is safe |
|---|---|---|
| `api/auth_keys.blood` `forwarded`, `is_host`, `is_scheme` | headers | fixed in 5.5a: bytes only; the two cuts are next to `"` |
| `api/auth_keys.blood` `without_end_slashes` | settings in the database | cuts before a `/` or at the end |
| `api/auth_keys.blood` `int32_of` | query | indexes below the length; stops above the 32-bit limit |
| `api/auth_keys.blood` `renewed_expiry`, key lengths | database, body | dates within years 1-9999; lengths checked or clamped before `to_u64` |
| `api/key_dates.blood` reader, ticks, `timestamp_of` | body, database | `peek` checks the end; at most 4 digits a number; clamped |
| `api/key_body.blood`, `invite_body.blood`, `body.blood`, `json_scan.blood` | body | offsets come from the scanner and are checked against the length; depth 32; integers bounded while read |
| `api/preferences_body.blood` slices, `int32`, `camel`, `path_in` | body, constants | scanner offsets; size stops growing; cuts after ASCII |
| `api/caller.blood` `header_values`, `presented_token`, `is_auth_key`, `key_owner` | headers, clock | spans checked; cut after 7 ASCII bytes; length first |
| `api/refresh.blood` `has_cookie`, `api/login.blood` `sender` | headers | cuts next to `=` or `,` |
| `api/paths.blood`, `query.blood`, `routes.blood` | path, query | escapes checked for length; indexes below the length |
| `api/register.blood`, `db/users_credentials.blood` | body | bytes only; `len - 1` only after `ends_with` |
| `api/messages.blood` | catalog, locale in the database | every index checked; a missing argument stays as text |
| `api/dotnet_json.blood` | database, body (floats) | exponent capped; counts checked before conversion; `answer.blood` hex digits index 0-15 |
| `api/link_url.blood` | database | bytes; hex digits index 0-15 |
| `auth/password.blood` | hash in the database | lengths checked before every offset |
| `auth/secret.blood`, `link_token.blood`, `token.blood` | database, request | cuts next to `:`; part count checked; `checked_add`, `saturating_add` |
| `db/time.blood`, `seed.blood` | clock, random | fixed widths |
| `db/sign_ins.blood`, `invites.blood` | database | `saturating_add`; `min(...)` on row versions |
| `db/resync.blood` `RowVersion + 1` | database | SQLite turns an overflow into a real; nothing stops |
| `db/refresh_tokens.blood` | database | slice starts within the list; at most 100 entries |
| `db/backup.blood` | file names and sizes | part counts checked; subtractions guarded |
| `config.blood`, `main.blood` | settings file, environment | 3 bytes checked before the BOM; port range before `to_u16`; index after counting |
| `native` archive and PDF, `csrc` | files; not yet called by the server | name and chunk lengths bounded; a NaN, infinite or negative scale and absurd page widths do not trap (new test) |

Not crashes, but time that grows with the square of what one request sends, both in files others are changing
(reported, not edited):
- `server/src/api/login.blood:132` `sender` copies the rest of `X-Forwarded-For` at every comma.
- `server/src/api/preferences_body.blood:441` `bind_dict` searches all entries for each key binding.
