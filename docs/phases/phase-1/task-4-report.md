# Task 4 report

## 4.1 Users and roles
- `db/users.blood`: `UserRow`, `user_by_name`, `user_by_email`, `user_by_id`, `roles_of`.
- `db/names.blood`: `normalized`, the form of the `Normalized*` columns. Oracle (register with a non-ASCII
  e-mail): simple upper case, one for one, no NFC composing; `ı` and `ſ` stay (never non-ASCII to ASCII).
  User names are ASCII only (Identity's allowed characters).
- Concerns: the reference runs with `DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1`; a .NET with ICU would also apply
  NFC to decomposed input. The original's `GetUserByEmailAsync` (used by invite, task 6) compares
  `lower(Email)` instead of `NormalizedEmail`; `user_by_email` uses the normalized column, as asked.
