# Task 3b, fix round 1

Work in /home/user/kavita-blood-worktrees/task-3b (branch task-3b-routes, at 4dec56c). Do not touch `server/src/config.blood` or `server/src/db/`.

## Important

1. **Repeated credential headers** (`caller.blood`). Join repeated `Authorization` and `x-api-key` headers with a comma, as the original sees them, so that a second one makes the credential invalid. Skip empty values when joining, for headers and for the `apiKey` query alike. Tests: good then bad token, good then another person's token, good then Basic, two keys, an empty one before a good one.
2. **Access time of a key** (`caller.blood`). The write must not slow requests down or fail in silence.
   - Try it at most once a minute per key. Remember the last attempt in memory, whether it worked or not, in a structure with a fixed upper size.
   - Do not wait for a busy database: use the shortest busy wait Blood allows for this one write, and report what that is.
   - A failure is logged once per attempt through the same log line as other database failures, and the request still succeeds.
   - Test with another connection holding the write lock: the request answers quickly, a second one makes no new attempt, and the time is written once the lock is gone and the minute has passed (use a test clock).
3. **Logging can kill the process** (`routes.blood`). A closed stderr must never end the server. Ignore SIGPIPE at start-up, or write in a way that cannot raise it; cover every place that logs, the start-up lines too. Prove it on the built server with a dead reader.

## Minor, same commit

4. `main.blood`: a listen failure names the address and port (busy port, no IPv6).
5. On an `Anyone` route a failed credential lookup is logged and the caller counts as anonymous; it is not a 500.
6. Framing headers are left out because the access check refused the request, not because the status is 401 or 403.
7. `paths.blood`: refuse `{**name}` and `{name:constraint}` at start-up until they are supported. Split the patterns once at start-up instead of on every request.
8. `routes.blood`: wrap the overlong comment, and say there that a handler taking free text from a path must percent-decode it.

Failing tests first. One commit. `blood check`, `blood test` and `blood lint` in full before it.
