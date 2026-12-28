# Task 4, fix for steps 4.9 to 4.11 (step 4.11c)

**Important: signing in on a second device signs the first one out** (`db/refresh_tokens.blood`, around lines 13 to 32). One token is stored per user, and every sign-in and every `refresh-account` replaces it. The web client renews every ten minutes and signs out on a 401, so a phone and a computer cannot both stay signed in. The original keeps both. The plan was wrong here, not the code.

- `Value` in AspNetUserTokens holds several entries `<issued>:<SHA-256>`, one per session, in the same row and the same schema.
- Sign-in, registration and `refresh-account` add an entry. A renewal replaces only its own, in the same transaction, so that a token still works once.
- Every write drops expired and unreadable entries. At most 20 stay; the oldest goes first.
- A value with a single entry, as stored until now, still reads. A value of any length or content never ends the process.
- A new security stamp still ends every session, as before.
- Tests, seen failing first: two devices renew in turns, several times each; `refresh-account` leaves the other session alone; one token used twice, also at once, succeeds once and leaves the other sessions alone; the 21st session drops the oldest; expired entries go; damaged values are refused. `refresh_tokens_tests.blood` and `refresh_tests.blood` assert the old behaviour in one place each: change those.
- Compare with the original: device A renews after device B signed in, and an old pair renews after `refresh-account` (both 200 there).
