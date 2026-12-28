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
