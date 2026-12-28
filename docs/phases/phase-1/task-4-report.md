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
