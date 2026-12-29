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

## 6.2 Profile and access
- `profile-info`, `has-profile-shared`, `has-reading-progress`, `has-library-access`
  (`api/users.blood`, `db/users_privacy.blood`).
- As the original: a profile is told to its owner and, when shared, to others, admins included;
  the refusal is an empty `400 text/plain`. A `userId` that is no number is a `500` there (with a
  stack trace in the body) and an empty `500` here.
- Concern: no test reads a page before asking `has-reading-progress`; its true answer is untested.

## 6.3 Delete a user
- `DELETE /api/users/delete-user` (`db/users_delete.blood`, `db/users_admins.blood`): the row of
  AspNetUsers goes and the foreign keys take the rest; the user's likes leave others' annotations.
- Compared with the original: a user with a row in nearly every table that hangs from an account,
  deleted in both on copies of one database; all 39 changed tables are equal (timestamps aside).
- Deviation (brief): the first admin and the only confirmed admin are refused, `400`
  "Could not delete the user" (`generic-user-delete`). The original lets the first admin delete
  themselves.
