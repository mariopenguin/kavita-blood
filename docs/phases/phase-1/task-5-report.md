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
