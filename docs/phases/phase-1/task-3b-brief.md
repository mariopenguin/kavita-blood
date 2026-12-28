# Task 3b: Callers and routes (second half of Task 3)

The binding rules are the "Global Constraints" section of docs/phases/phase-1/plan.md.

**Files:** create `server/src/api/caller.blood`, `server/src/api/routes.blood`, tests beside each; modify `server/src/main.blood`, and `server/src/api/answer.blood` only to add a JSON answer with a status other than 200.

**Consumes:** `kavita.auth.read` (Task 2), the database and settings (Task 1), the answers and messages (Task 3a).

**Produces:**
- `Caller { user_id: i64, username: str, roles: Vec<str> }`; `identify(req) -> Option<Caller>` by bearer token (the stamp must match the database; role `Admin` or `Login` required) or API key (`x-api-key` header, `apiKey` query); `caller.is_admin()`, `caller.is_read_only()`.
- One table where every route is declared once with its access rule: `Anyone`, `SignedIn`, `Admin`, `NotReadOnly`. Rules combine as in the original (a route can need both `Admin` and `NotReadOnly`). The rule is enforced before the handler runs, and a route without a rule cannot be declared.
- `json(status, value)` for answers such as the original's 400 with a list of errors.

- [ ] Table test: each rule against no token, plain user, read-only user and admin.
- [ ] A token whose user was deleted, whose stamp changed, or whose user has neither `Admin` nor `Login`: refused without a trap.
- [ ] Expired API keys are refused; a used one gets its `LastAccessedAtUtc` updated.
- [ ] No token answers 401 `WWW-Authenticate: Bearer`; a bad one adds `error="invalid_token"`. The original sends no `X-Frame-Options` or `Content-Security-Policy` on bare 401 and 403.
- [ ] `main.plain` is removed in favour of `text`.
- [ ] Capture what the original sends for `Ok("some text")` before anyone uses `ok_json` with a `str`; record it in the report.
- [ ] Two requests in a row on one connection work, and a slow password check does not have to be solved here: measure one and record the time.

Added after Task 1:
- [ ] `main` listens as the original does: an empty `IpAddresses` or the default `0.0.0.0,::` means every address; one IPv4 address means that one; anything Blood cannot do (several addresses) ends start-up with a clear message instead of listening somewhere else.
- [ ] `Api` gets the settings and the open database once at start-up. Requests never open the database file themselves.
