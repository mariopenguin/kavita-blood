# Task 4, fixes 4 (step 4.11e): refresh tokens that need no place in a list

Seen with the original's web client in a browser: it calls `refresh-account` at every page load, and renews every 10 minutes while a page is open. Each call opens a session with us, so 100 page loads on one device sign out an idle one, and the list of 100 is rewritten each time. The original has no such limit.

**New form.** A refresh token is `<session>.<generation>.<user>.<issued>.<mac>`: `session` is 32 random letters and digits, `generation` starts at 0, and `mac` is HMAC-SHA-256 with the server's token key over a fixed label ("kavita refresh v1"), the other fields and the user's current security stamp. The label keeps it apart from access tokens and link tokens.
- **Opening a session** (sign-in, registration, refresh-account) writes nothing to the database.
- **Renewing:** the mac is checked first, in constant time, then user, lifetime (as today) and the access token's user (as today). Then, in one write transaction, the stored generation of that session is looked up: if there is one, the token's must be equal to it; if there is none, the token is accepted. The new token has the same session, generation + 1 and a new issue time, and `<session>:<generation>:<issued>` is stored. So only sessions that were renewed at least once take a place, one each.
- **Single use stays:** of several simultaneous uses of one token exactly one succeeds, and an older one is refused.
- **Limits:** expired and unreadable entries are dropped at each write, and beyond 500 the oldest. A session that was dropped still renews.
- **A new stamp** ends everything through the mac; `forget_sessions` stays, so that the row does not outlive its use.
- Generations are parsed and added with checks. Stored values may be damaged, not UTF-8 or huge: never a trap.
- Remove what this replaces (entries kept as hashes, MAX_SESSIONS). Nothing has been released, so no old form is read; a value left by the original counts as empty, and the original must still open the database.

**Tests:** 300 calls to refresh-account, after which an idle first session still renews; nothing written by opening a session; ten simultaneous uses, one success; an older generation refused; tokens changed in each field refused; a token of another user, of another key or made before a stamp change refused; an access token or link token in its place refused; expired; damaged stored values; hostile tokens (empty, `é`, 0xFF, 1 MB, ten thousand dots, generation at the largest number).
Compare with the original again: tests/scenarios/sessions.json and account.json.
