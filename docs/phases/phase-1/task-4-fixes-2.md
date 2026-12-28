# Task 4, fixes for steps 4.6 to 4.8

**Step 4.8c** (`api/login.blood`, `db/sign_ins.blood`)
1. **Important: password sign-in that the owner turned off.** When the `OidcConfiguration` setting (key 40) has `Enabled` and `DisablePasswordAuthentication` both true, a sign-in without an API key gets the original's 401 `password-authentication-disabled`, after the role check and without counting a failure (AccountController.Login). A setting that is missing or cannot be read as JSON does what the original does with it. Compare with the original.
2. **Important: `access_failed_count + 1` can overflow and end the process.** Saturate. Look for other unchecked arithmetic on values from the database or a request in the files of steps 4.1 to 4.8 and fix it too. Test with the largest and the smallest i64.
3. **A password or role changed during the check still signs in.** `settle_attempt` receives the hash that was checked; if the row now holds another one, the attempt is a wrong password. The right to sign in is judged on the re-read row as well.
4. **Test gap:** after a rehash, the token's `SecurityStamp` equals the row's.
5. **A failed rehash does not spoil a correct sign-in:** log it (route and kind) and go on with the old hash.
6. **A trace of failed sign-ins:** one log line with the outcome (wrong, locked, not allowed) and the address, never the name that was typed.

**Step 4.8d** (own step, after 4.11): sign-in must not stall the other requests.
- A password check takes about 58 ms on the only request thread, so some fifteen small requests a second stop the server for everyone. Run the checks on a few workers (`http.WorkerPool`, `WorkerLane.FromPool`) with a bounded queue; a full queue gets a quick refusal.
- In the same change: the clock in `api/key_access.blood` is read inside its lock, or subtracted without underflow, and everything else that assumed one thread is looked for and listed.
- Measured as in the review: `/api/health` answers within 50 ms while 50 sign-ins, 40 abandoned requests or 60 pipelined ones are waiting.
