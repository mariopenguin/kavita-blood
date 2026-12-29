# Task 5, fixes 1

From the security review at b5b55cd. Tests first, seen failing. Two steps, saved one after the other.

## 5.5a
1. **Critical: a header ends the server.** `forwarded` in api/auth_keys.blood cuts text inside a multi-byte character. `X-Forwarded-Host` or `X-Forwarded-Proto` with `é` or a raw 0xFF byte stops the process. Such a header counts as absent. Test both headers with both values, in a real request.
2. **Malformed forwarded hosts** (`a:b`, `[::1`, `:80`, `a:80:90`) fall back to `Host`, as in the original: a name or a closed `[...]`, then optionally `:` and digits. A quoted `"q"` is used as `q`.
3. **Offset of the expiry date** in the answer: use the zone's offset on that date, not today's (`TZ=America/New_York`, `2031-07-05T10:00:00+02:00` answers `-04:00`).
4. `rotate-all-keys` does not read `Name`, which it does not need. Creating a key compares only names of equal length.
5. **BaseUrl at start:** db/resync.blood refreshes setting 9 from appsettings.json as the original does.

## 5.5b: the same mistake elsewhere
Go through every place in server/ and native/ (tests aside) that cuts text or bytes by position, indexes a list, or converts or adds numbers without a check, and decide whether a request, the database, a file or a setting can reach it with a bad value. List them in the report in a table: place, where the value comes from, why it is safe or what you changed. Fix the unsafe ones, each with a test that sends the bad value. For text that is walked byte by byte, prefer working on bytes or one shared helper that returns an option.
Files that other agents are changing now (login.blood, main.blood, key_access.blood, preferences_body.blood, users*, invites*, db/sign_ins.blood): only report, with file and line, and do not edit.
