# Task 4: Register, sign in and session

The binding rules are the "Global Constraints" and "Task 4" sections of plan.md in this folder. The steps are 4.1 to 4.12 in docs/PROGRESS.md; one agent does the range it is given, in order.

**How a step ends:** tests written first and passing, its box ticked in docs/PROGRESS.md, then `tools/step.sh -m "..." -m "<trailers>"`. It checks, commits and saves to the development branch. Exit 3 means committed but not saved: stop and report. Never start the next step with unsaved work.

**Decisions from earlier reviews**
- 4.2: `create_user` runs in one write transaction and returns the id. Default streams, side navigation, reading profile, keys, highlight slots, scrobble providers and preferences are the original's (class Defaults, AccountService.SeedUser, AppUserBuilder).
- 4.3: compare every table row with what the original writes for its first admin, column by column, except ids, dates and secrets. Keep the comparison as a script in tools/compare/, to be reused in Task 8.
- 4.5: registration checks for an existing admin inside its write transaction.
- 4.6: an unknown user, a malformed stored hash and a wrong password give the same answer and take one full-cost password check (use a fixed dummy hash, PRF 2 with 100,000 iterations).
- 4.7: 5 failures lock the account for 10 minutes; a correct sign-in resets the count. A locked account answers as the original does.
- 4.8: after a correct password, `needs_rehash` decides whether the hash is replaced.
- 4.9: the refresh token is stored in AspNetUserTokens (provider `RefreshTokenProvider`, name `RefreshToken`) as `kavita.auth` encodes it. Using it replaces it in the same transaction, so that a second use fails.
- 4.10: only the refresh route may call `read_for_refresh`, and it needs all of: a valid stored refresh token, the user's current stamp, and an account that may still sign in.
- Usernames and e-mails are looked up through the normalized columns; check how the original upper-cases non-ASCII letters.
- A body that is empty, not JSON, not UTF-8 or has `null` in a required field gives the original's 400.
- Passwords, tokens and keys are never logged.
