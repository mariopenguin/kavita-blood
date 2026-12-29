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
