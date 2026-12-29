# Task 6: Managing people

Requirements: "Task 6" and "Global Constraints" in plan.md, and steps 6.1 to 6.13 in docs/PROGRESS.md. Two agents:
- **A, users:** 6.1 to 6.7. `api/users.blood`, `db/users*.blood`, scenarios in tests/scenarios/users.json, report task-6a-report.md.
- **B, invitations:** 6.8 to 6.11. `api/invites.blood`, scenarios in tests/scenarios/invites.json, report task-6b-report.md.
6.12 and 6.13 come after both.

**Decisions from earlier reviews**
- A new security stamp ends every session, so whoever changes the stamp also deletes the user's row in AspNetUserTokens, in the same transaction. Agent A does this first, for `renew_security_stamp` and `replace_password_hash` in db/sign_ins.blood too (a rehash at sign-in deletes the old row before the new token is stored).
- `MAX_SESSIONS` in db/refresh_tokens.blood goes from 20 to 100 (agent A): programs that sign in with an API key fill it quickly.
- Find out from the original which changes renew the stamp (password, roles, name, e-mail, age limit) and do the same.
- The first admin cannot be deleted, and nobody can take away the last admin. Check what the original does for each, and with someone deleting or demoting themselves.
- Deleting a user removes everything the original removes and nothing of anyone else's. Compare all tables before and after with the original.
- Changing one's own password needs the old one; an admin changes another person's without it. A wrong old password: same answer as the original, and check whether it counts as a failed sign-in.
- The original's invite path looks e-mails up by `lower(Email)`, not by NormalizedEmail. Find out which accounts that makes different, and follow it.
- Tokens for invitations, e-mail confirmation and password resets: random, single use, limited to one purpose and one user, with the original's lifetime, and useless after a stamp change. Stored tokens of the original need not work here, but the original must still open the database.
- `forgot-password` answers the same for a known and an unknown address, unless the original does not; if it does not, report it instead of deciding.
- E-mail is never sent; the answer carries the link where the original does that without a mail server. Never log the link.
- Every admin route refuses an ordinary user and a read-only admin exactly as the original does.
- Two admins changing the same user at once: one consistent result, no lost rows.
- First, on its own commit (agent A): the test "the fifth wrong password locks the account for ten minutes" in api/login_tests.blood allows 2 s for the password check and fails on a busy machine. Read the clock before and after the request and assert that the lock ends between before + 600 s and after + 600 s; do not just widen the margin.
