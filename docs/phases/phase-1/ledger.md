# SDD ledger — plan: docs/phases/phase-1/plan.md

Preflight:
| Pair / task | Shared | Finding |
|---|---|---|
| 1-3 | main.blood | 1 adds config+db start-up, 3 moves routes out; sequential, no conflict |
| 1-2 | none | clean |
| 2-3 | Session/read -> identify | names match |
| 2-4 | hash/verify/issue/refresh | names match |
| 3-4..7 | answer/caller/routes | names match |
| 4-6 | users.blood | 6 adds functions only |
| 5,6 | account routes | disjoint lists |
| 1 | dump has seed rows vs "generated" | Ruling: only the two history tables come from the dump; other seeds are code — install id and paths must differ per install — cheap to undo |
| 2 | refresh token format differs from ASP.NET | Ruling: own opaque format; PLAN.md accepts re-login after switching back — costs one login |
| 8 | touches PLAN.md | clean |

Ruling: the user asked for several agents in parallel when tasks are independent. This replaces the skill's "never parallel implementers". Each parallel task gets its own worktree and local branch; I merge into claude/exciting-allen-vpty7j one at a time after review, and rerun every check after each merge.
Ruling: Task 3 split into 3a (answers, messages; independent) and 3b (caller, routes; needs 1 and 2).
Waves: [1, 2, 3a] -> [3b] -> [4] -> [5, 6, 7] -> [8]
Task 1: in progress, main checkout, base 5021d6c, port 5011
Task 2: in progress, worktree task-2, base 5021d6c, port 5012
Task 3a: in progress, worktree task-3a, base 5021d6c, port 5013
Task 2: reported DONE_WITH_CONCERNS (12614a5). Ruling: accept older ASP.NET Identity v3 hashes (PRF 0 SHA-1, 1 SHA-256) if Blood has the primitives — phase goal is signing in with original accounts, and old accounts keep such hashes — small cost.
Ruling: unwired_export lint warnings are expected until 3b/4 call the functions; must be gone at the end of Task 4.
Note for 3b: start-up must refuse a TokenKey under 64 bytes (issue returns "").
Task 2: fix round 1 dispatched (older hashes). Task 1: told to refuse short TokenKey.
Task 3a: reported DONE_WITH_CONCERNS (7214f70); review 1 dispatched. Ruling: unknown locale -> English instead of an exception is accepted: safer, and the original only answers 500 there.
Notes for 3b: no XFO/CSP on bare 401 and 403; invalid token -> WWW-Authenticate: Bearer error="invalid_token"; Api layer needs Random; drop main.plain.
Task 2: fix round 1 done (f97e699), review 1 dispatched.
Ruling: rehash on sign-in goes to Task 4 (the original does it: an old-format hash is rewritten as PRF 2 / 100,000 after a correct password).
Ruling: Identity v2 hashes (marker 0x00) stay refused — Kavita has always run on Identity v3 — costs one password reset if wrong.
Task 3a: review 1 approved. Lint finding ruled: accepted until 3b/4 wire the functions. Minor test fix sent to implementer. Deferred minors: ModelState keys case-insensitive; U+2028/emoji escaped by ASP.NET but not by us (same JSON value).
Task 2: review 1 -> needs fixes (2 Important, both plan-mandated interface gaps; 4 Minor). Fix round 2 dispatched.
Ruling: issue/hash_password declare failures; new read_for_refresh (no lifetime check) and needs_rehash — the original refreshes with an expired token — small cost.
Notes for Task 4: refresh uses read_for_refresh PLUS a valid stored refresh token, both required, single use; rehash with needs_rehash after a correct password; unknown user and malformed hash must still do one full-cost verify (dummy PRF 2 hash) so the timing is alike.
Note for Task 5: reject KeyLength outside 8..32 before calling new_api_key.
Task 3a: complete (commits 5021d6c..58490d5, review clean, minor fixed and checked by controller); waiting to merge after Task 1
Task 2: fix round 2 done (5902a34), scoped re-review dispatched.
Task 2: complete (commits 5021d6c..387bfc8, re-review approved, 2 minors fixed by controller with tests); waiting to merge after Task 1. For 4's review: only refresh-token may call read_for_refresh.
Task 1: reported DONE_WITH_CONCERNS (c4cfde5); review 1 dispatched.
Merged 2 and 3a on top of 1 (faa8a6f): check ok, 85/85 tests; pushed. Worktrees and branches of 2 and 3a removed.
Ruling: IpAddresses goes to 3b (it owns main.blood) — the server must be reachable from the local network, as the original is.
Ruling: 3b starts while Task 1 is under review — 3b only uses load_settings/prepare/stamp; any fix to Task 1 stays inside config.blood and db/ — costs a small merge if wrong.
Ruling: Task 1 follow-up after review: keep only the newest start-up backups this server made, and resync port/folder settings at start as the original does.
User instruction: keep going like this, and merge finished work into main as it is completed. Applies to mariopenguin/kavita-blood. Merge to main only what is reviewed and passes check + test; fast-forward, never force; no pull request needed.
main <- 5021d6c (phase 0 and the phase 1 plan). Next: tasks 1, 2, 3a together once Task 1's review is clean.
Task 1: review 1 -> needs fixes (4 Important, 8 Minor; no case of a user database changed). Fix round 1 dispatched with task-1-fixes.md, worktree task-1. Deferred minor: OIDC from disk.
Ruling: keep 10 start-up backups — enough to go back several starts, bounded in size — a constant if wrong.
Task 3b: reported DONE_WITH_CONCERNS (9a5529b). Review 1 dispatched on that commit; in parallel the implementer adds commit 2 (path matching, error logging), to get a scoped re-review.
Ruling: paths match without regard to letter case and accept one trailing slash, as ASP.NET does; parameter values keep their case — reading apps call /api/Plugin/... — fixing it later would touch every route.
Ruling: a failed database call is logged to stderr with route and error kind, never with SQL values, tokens or keys.
Ruling: error_description is not reproduced — no client of Kavita reads it — one string if wrong.
Task 3b: commit 2 done (4dec56c), 106/106 tests; added to the running review.
Ruling: %2F inside a path parameter stays refused (400 by the HTTP package) — no Kavita route needs it — cheap to revisit.
Notes for later: a route with free text in its path must percent-decode it. Phase 4 (uploads) needs a per-route body limit: the route table must provide it, since the library router no longer knows the route.
Task 3b: review 1 (both commits) -> needs fixes (3 Important, no bypass found, 8 Minor). Fix round 1 dispatched with task-3b-fixes.md.
Ruling: LastAccessedAtUtc is written at most once a minute per key, without waiting for a lock — the server is single-threaded and the value is informative — a constant if wrong.
Ruling: IpAddresses of a wrong type is refused at start-up (added to Task 1's fix round, which owns config.blood).
Task 3b: fix round 1 done (994e8c0), 113/113 tests; scoped re-review next.
User instruction: the session may stop for lack of quota and resume hours later. So: small steps, state saved on GitHub at every step, progress in docs/PROGRESS.md. From Task 4 on, one agent gets one or a few numbered steps and runs tools/step.sh after each.
Ruling: steps are merged into the development branch before review, so that nothing is lost; main moves only when no reviewed-pending work is in what it would receive.
Ruling: this ledger, briefs and reports now live in docs/phases/phase-1/ (the .superpowers path is a link); review diffs stay out of git.
User instruction: check the quota every 10 minutes and stop when 10 % of the 5-hour window is left. Rule written in docs/PROGRESS.md, section "Cuota". Ruling: the weekly window follows the same rule, and nothing new starts from 80 % — several agents can spend a lot between two checks — wastes some quota if wrong.
Task 3b: complete (commits faa8a6f..994e8c0, scoped re-review approved). Deferred minors:
- key_access.blood: read the clock inside the lock, or subtract without underflow, before any worker thread exists (must be done with the first WorkerPool).
- A write on one database handle makes the next request on the other re-check the file (18 ms at 1 MB, 88 ms at 262 MB): remember it for the scanner in phase 3.
- sql.Error at start-up needs a clear message.
Task 1: fix round 1 done (49c71d7), merged with 3b in the development branch; scoped re-review running. 3b scoped re-review running.
Task 4: steps 4.1-4.4 dispatched, worktree task-4.
Task 1: re-review 1 of 49c71d7: 4 Important and 7 Minor resolved; 1 new Important (a restart loop prunes all older backups). Fix round 2: task-1-fixes-2.md, steps 1.8 and 1.9.
Ruling: identical copies are discarded and pruning runs last; a loop on a database that changes on every start can still rotate copies — acceptable, those copies differ — costs older backups if wrong.
Deferred minor: after the clock is set back, a new backup can be pruned before older ones with future dates.
Task 1: fix round 2 done (9299a66, 02b1744), 143/143 tests; scoped re-review running. Deferred minor: a full disk when the first appsettings.json is written still says 'cannot read or write'.
Task 1: re-review 2: the 7 items of round 2 done; 2 new Important in the diff (unreadable older backup refuses the start; kavita.db.new deleted unchecked). Fix round 3/5: task-1-fixes-3.md, step 1.11.
Ruling: the temporary database gets its own unlikely name instead of kavita.db.new, so that no file of the user's can be taken for ours — costs one rename in the code if wrong.
Ruling: the future-dated backups minor joins this round, same lines of code.
Task 4: steps 4.1-4.4 done (3728106, 48313f9, 6882ade, 81d8f73, a1e597a), 148/148 tests; not reviewed yet, the review is step 4.13. Steps 4.5-4.8 dispatched to the same agent.
For Task 6: the original's invite path looks e-mails up by lower(Email), not NormalizedEmail; check which accounts that makes different.
Task 1: fix round 3/5 done (3347cf1, 76a4437, d343e59, ad5a9ff), 161/161 tests; scoped re-review running (step 1.12).
Deferred minors: pruning trusts the backup's name pattern; without hard links the rename fallback could overwrite a kavita.db that the original creates in that instant.
Task 1: re-review 3: items 2 and 3 resolved, item 1 partly (a write-protected identical backup still refuses the start). Fix round 4/5: task-1-fixes-4.md, step 1.13.
Ruling: round 4 goes to a fresh implementer, still on Sonnet — the cause and the fix are fully specified, so the stuck-implementer escalation does not apply — costs round 5 if wrong.
Task 1: fix round 4/5 done (6fdffbe), 167/167 tests; scoped re-review running (step 1.14).
Lint on 98d2554: 3 known findings in native, 1 unwired_export (user_by_email, waits for Task 6).
Ruling: the development branch already holds sign-in steps next to Tasks 1-3, so main cannot take one without the other by fast-forward. Steps 4.1-4.5 are reviewed on their own now (4.5b); main then moves to the newest commit whose whole content is reviewed. From here on, review every four or five steps — costs a few more small reviews if wrong.
Task 1: complete (commits 5021d6c..6fdffbe, scoped re-review 4 approved). Deferred minors, for the final review of the phase:
- a kill while a backup is being copied leaves an unchecked copy under a normal backup name, which pruning counts; such copies can add up. Fix for both: copy under a temporary name, rename once accepted, clear leftovers under the lock.
Task 4: review of 4.1-4.5 (1e5fb05..d84c355): needs fixes, no Critical, 2 Important (Unicode blanks, NULL preference columns), 7 Minor. Fix round 1/5: task-4-fixes-1.md, steps 4.5c and 4.5d, fresh agent in worktree task-4-fixes while 4.6-4.8 go on.
Ruling: the four differences listed there under "Rulings" stay — no client of Kavita depends on them — costs small text changes if wrong.
Note: first-user.sh checks nothing in an ordinary test run; Task 8 must run it.
Plan for main: the fix branch starts from fe59f7a plus notes and holds no unreviewed sign-in code, so main can move to its last own commit once re-reviewed.
Correction: 4.6 (d15863d) was saved before the fix branch was made, so that branch (from 2e4b7f1) does hold unreviewed sign-in code. The re-review in 4.5e therefore covers 4.6 as well, and main moves after it.
Task 4: steps 4.5-4.8 done (ee4538e, d15863d, 590ec89, merged up to 7dbf380), 175/175 tests, 77/77 answers equal to the original. Review of 4.6-4.8 running on its own; steps 4.9-4.11 dispatched to a fresh agent in worktree task-4. main moves once that review and the one of the fixes (4.5e) are both clean.
Task 4: fix round 1/5 of steps 4.1-4.5 done (35dd12f, ad892f4, merged b423560), 190/190 tests; scoped re-review running (4.5e).
Ruling: left different from the original: order of the empty property name in the error list, text for a BOM-only body, path of a non-UTF-8 name, and keeping the admin when only the answer fails after the commit (the person can then sign in; the original deletes the user) — costs small changes if wrong.
Note: the original does not start with NULL highlight slots, so such a database is rare.
Task 4: review of 4.6-4.8 (d15863d..b98e1ec): needs fixes, no Critical, 3 Important, 4 Minor. Fix round 1/5: task-4-fixes-2.md. 4.8c now; 4.8d (workers) after 4.11, because it touches the same handlers.
Ruling: password sign-in turned off by the owner is respected although OIDC is not ported yet: opening an account the owner closed is worse than having to change the setting — costs a support question if wrong. API keys still sign in, as in the original.
Ruling: main may move before 4.8d, since nobody runs this server yet and the stall is written down; phase 1 does not close without 4.8d.
Task 4: steps 4.1-4.5 complete (1e5fb05..ad892f4, scoped re-review approved). main waits for 4.8c and its check, since the same history holds 4.6.
Deferred minors: json_scan.blood:117 quotes the rest of a bad body without a limit (cap it, 16 KB); a property name with both a lone surrogate and invalid UTF-8 is ignored, not refused (body.blood:137); two texts for `{"a":/x}` and for text after a root null.
Task 4: steps 4.9-4.11 done (79a77e0, d4142a0, 99e8896), 201/201 tests, 123/123 answers equal to the original. Not reviewed yet: one review covers them and 4.8c (4.8e + 4.11b), after which main moves.
Ruling: refresh tokens stay single use, and a locked account cannot renew with one, stricter than the original on purpose — if wrong, two browser tabs renewing at once could sign one of them out. Phase 2 must test that with the real web client, two tabs open, and allow a short grace period if it happens.
Note for the OIDC work: oidc-authenticated always answers false and the cookie rule of refresh-account assumes there is no single sign-on.
Task 4: step 4.8c done (e4f944b, 2f8e3f6, 4dd8442, saved head 9478c14), 205/205 tests. Combined review of 4.8c and 4.9-4.11 at 9478c14 (steps 4.8e and 4.11b).
Finding of fact: the original ignores the stored `Enabled` of the OIDC setting; sign-in with OIDC counts as on when `Authority` is not empty. The port follows the original.
For 4.8d: with workers, two first sign-ins at once on an old hash could count one as a wrong password; the HTTP package gives no peer address, so the refusal log uses the last X-Forwarded-For, which a client can forge without a proxy.
Task 4: 4.8c approved (all findings resolved at 9478c14). Review of 4.9-4.11: 1 Important, plan-mandated: one stored refresh token per user signs out every other device.
Ruling: the plan was wrong. Several sessions per user, each token still single use: task-4-fixes-3.md, step 4.11c. The earlier ruling about two tabs stays for phase 2.
Next, in this order: 4.11c, its check (4.11d), main; then 4.8d, 4.12, 4.13; then Tasks 5, 6 and 7 in parallel.
State: no agent running, no unsaved work. Worktree task-4 is free.
User instruction (28 Dec 2026, evening): from 23:00 the night's quota may be used up; after the weekly reset at 9:00 on 29 Dec nothing is spent until the user says so. Written in docs/PROGRESS.md, section "Cuota".
Night run, 28 Dec 23:08: four agents from 22e7ab7, each in its own worktree: task-4-11c (4.11c), task-4-8d (4.8d), task-5 (5.1-5.4), task-7 (7.1-7.3). Reference ports 5015, 5014, 5016, 5017.
Ruling: these run at once instead of one after the other, since they share only the route table. main can still move to the one commit of task-4-11c made before its merge: its history holds only reviewed work and itself — costs waiting for the other reviews if wrong.
Task 4: 4.11c done (e04ab57, single commit on 22e7ab7), 209/209 tests; scoped re-review running (4.11d). If approved, main moves to e04ab57.
Task 4: 4.11c approved at e04ab57 (4.11d). Two minors, both given to task 6: MAX_SESSIONS 20 -> 100 (again when Plugin/authenticate is ported), and delete the token row on a stamp change.
Memory: a full `blood test` takes up to 6 GB of 16, and several at once got killed. step.sh now takes its turn before testing and tests once, on the merged result. Agents run only their own test files between saves.
main <- e04ab57 (29 Dec 00:11): tasks 1, 2, 3 and 4 up to 4.11c, 209/209 tests on that exact commit. Still open in task 4: 4.8d, 4.12, 4.13.
Memory, measured: a full `blood test` peaks at 7.2 GB in one process, also with BLOOD_JOBS=2, so only one full run at a time.
Night run: 4.11c saved (0f80ecc). Task 6 agent A started from it, worktree task-6a, ports 5015 and 5011, brief task-6-brief.md. Agent B starts when tasks 5 or 7 finish. Ruling: the flaky lockout test is fixed by agent A, by measuring the clock around the request.
Task 7: 7.1-7.3 saved (c558aac, 34254af, 6caeb0b), 216/218 answers equal; review running (7.4). Task 6 agent B started, worktree task-6b, ports 5017 and 5018.
Task 7 review at 6caeb0b: 1 Important (one body stalls the server), fixes in task-7-fixes-1.md (7.4a). Deferred minors: "GoTo," and U+00A0 in key bind names, İ in a theme's selector, 400 texts for bodies cut off inside a number, escape or after a comma (json_scan), utf-16 charset answers 415 instead of 500.
Task 5: 5.1-5.4 saved (b053cd2, 420e99a, d3ffac7, b5b55cd), 116/116 answers equal; review running (5.5). To do before phase 1 closes: db/resync.blood must refresh BaseUrl (setting 9) from appsettings.json at start, as the original does.
Task 5 review at b5b55cd: 1 Critical (a non-ASCII X-Forwarded header ends the server), fixes in task-5-fixes-1.md (5.5a, and 5.5b, a search for the same mistake everywhere).
Ruling: forwarded headers are believed from any address, since Blood 0.0.25 gives no peer address; the original only believes loopback and KnownProxies. Only the sender sees the result — revisit if a forwarded value is ever stored or shown to someone else.
Deferred minors: no limit on key names (as the original), repeated authKeyId in 400 texts, rare date forms, first and last hours of the calendar.
Quota, 29 Dec 01:08: 95 % of the 5-hour window, which resets at 04:00 Madrid; the agents will be cut off before that. Weekly 77 %, resets at 09:00.
On resuming: agents at work were task-4-8d (4.8d), task-5 (5.5a, 5.5b), task-6a (6.2 onwards), task-6b (6.9 onwards), task-7 (7.4a). Continue each one by message if this session still has them. If the machine is new, start each step again from the development branch with the patch in docs/wip, which is unfinished and untested. Delete docs/wip once the work is saved properly.
29 Dec 04:08: quota renewed (0 % of 5 h, 77 % weekly, both reset at 09:00). All five agents continued by message from where they stopped. docs/wip can go at the next save of these notes.
Task 5: 5.5a (a9c1135) and 5.5b (c89d41f) saved, 251/251; re-review running. login.blood sender() copies the rest of X-Forwarded-For at every comma: given to the 4.8d agent.
Seen in a browser with the original's web client: refresh-account runs at every page load, so a limit on stored sessions signs out idle devices.
Ruling: refresh tokens become signed, with a session and a generation; only renewed sessions take a place (task-4-fixes-4.md, step 4.11e) — the earlier limit of 100 goes away — costs one more review if wrong. main stays at e04ab57, which has the limit of 20, until this is approved.
Task 5: approved at c89d41f (05:15), nothing left in it; ten places attacked, none ended the server. main waits for 7.4a and 4.11e and their reviews.
Task 6 agent B done: 6.8 8acb5d7, 6.9 7c435f5, 6.10 17672d8, 6.11 97c0fed, 70/70 answers equal, 253/253 tests; security review running.
Ruling, provisional: forgot-password and confirm-email reveal whether an address or name exists, as the original does — kept, because the web client shows those answers; the user is asked in the morning. Links are never logged, so without a mail server an admin resets the password instead.
Quota 05:31: 76 % of 5 h, 87 % weekly, both reset at 09:00.
Task 4: 4.8d done (2459071, b4cfa03, 60a00bd), worst /api/health 4462 -> 29 ms under 50 sign-ins, account 123/123; review by the finder running.
Task 4: 4.11e done (b77b0e2), signed refresh tokens, 257/257, 123/123 and 11/11 equal; review by the same reviewer after 4.8d.
Task 6 agent B: approved at 97c0fed, no Critical or Important. 6.11 was judged from code and tests only: run tests/scenarios/invites.json on a later build (part of 8.2).
Minors to fix with 6.13: a pending link made by the original is handed out though it cannot work here (invites.blood:133: answer manual-setup-fail); query readers twice (invites.blood:148 and query.blood).
For later phases: forgot-password may only mail links built from the HostName setting, never from request headers (phase 9); clear-oidc-link must delete the single sign-on cookie (when single sign-on exists).
## Handover, 29 Dec 05:45 (quota 90 % of 5 h, both windows reset at 09:00)
After 09:00 nothing starts until the user says so, even if a stored message asks to continue.
Running when this was written: task-6a (6.6, 6.7 saving), task-7 (7.4a saving), reviewer of 4.8d and 4.11e.
Then, in this order:
1. Reviews still missing: 4.8d and 4.11e (diffs review-4e-r1.diff, review-4f-r1.diff), 7.4a (is the stall gone: 90,000 key binds), task 6 agent A 6.1-6.7 (security review: roles, last admin, deleting, passwords, sessions).
2. 6.12, 6.13 and the two minors of agent B.
3. 4.12, 8.1 and 8.2 on one build: every scenario file in tests/scenarios, first-user.sh, stall.sh, and the round trip with the original.
4. 8.3 whole review, then main to that commit, after a full test run on it alone.
5. Phase 2: docs/phases/phase-2/plan.md.
main is at e04ab57. Everything after it waits for the reviews above.
Task 4: 4.8d approved at 60a00bd and 4.11e at b77b0e2 (05:55), Minors only.
Ruling: a steady flood of sign-ins for unknown names can close sign-in, since each costs as much as a real one so that names cannot be guessed by time; people already signed in do not notice. Kept; the installation guide (phase 11) advises a rate limit on /api/account/login in the reverse proxy for a server open to the internet.
Ruling: a used refresh token works again if its session is dropped from the 500 or the row is damaged; it still needs a valid stamp and an age under 30 days.
Task 7: 7.4a in 1d33f99, 50,000 key binds 23.6 s -> 0.39 s; re-review by the same reviewer started 05:50.
Task 7: approved at 1d33f99 (05:58): 90,000 key binds 23.1 s -> 0.09 s, 2,682 bodies compared, only known differences.
