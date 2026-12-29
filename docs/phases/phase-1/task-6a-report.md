# Task 6a report: users

## The flaky lockout test
The test reads the clock before and after the fifth wrong password and requires the end of the lock
to fall between those two moments plus ten minutes. `blood test server/src/api/login_tests.blood`: 6/6.

## Refresh tokens
- A new security stamp deletes the user's row in `AspNetUserTokens` in the same transaction.
  `renew_security_stamp` and `replace_password_hash` moved to `db/users_credentials.blood`.
- A user keeps 100 sessions (was 20).

## Shared with invitations and passwords (agent B)
`db/users_credentials.blood`:
- `password_fits(password) -> bool`: 6 to 256 characters, counted as .NET does.
- `name_problem(name) -> Option<str>`: `invalid-username` or `username-taken`, the original's message keys.
- `set_password(user_id, hash, end_sessions)`: stores a hash; with `end_sessions`, new stamp and no sessions.
- `renew_security_stamp(user_id)`: new stamp and no sessions, in one transaction (joins the caller's).

## 6.1 The list and the names
- `GET users` (admin; `includePending`) and `GET users/names`: `api/users.blood`, `db/users_list.blood`,
  `api/query.blood` (query parameters as ASP.NET binds them).
- The original's projection fills only id, name, type, last scan and folders of each library; the rest are
  the defaults of its class. Roles come in the order they were given, not by role id.
