# Rules for an implementing agent

Project: a GPL-3.0 port of the GPL-3.0 book server Kavita v0.9.2 to the Blood language. `server/` is package `kavita`. Your prompt names your worktree, your steps and your ports.

**Requirements** are the file your prompt names plus "Global Constraints" in docs/phases/phase-1/plan.md. Decisions already made are in docs/phases/phase-1/ledger.md. What exists, with Blood quirks: docs/phases/phase-1/task-*-report.md; read the parts your work touches.

**Material, read only**
- Original source: /home/user/kavita-blood/.reference/src/kavita. The original running: `tools/reference/start.sh PORT`, with your own port only. It prints the pid; stop only that pid. To try odd database contents, stop it, change a copy with Python's sqlite3, start it on the copy.
- Blood: `export PATH=$HOME/.blood/bin:$PATH`; /root/.blood/toolchains/v0.0.25/share/skill/SKILL.md and its references; `blood show --sig NAME`; library source in /home/user/kavita-blood/.reference/src/blood. Do not write Blood from memory.
- A failed index, slice or overflow ends the whole server. Never do those on data from a request or the database.
  Cutting text by position also ends it when the cut falls inside a character: `é` in a header did exactly that. Every value from outside gets a test with `é`, a raw 0xFF byte, an empty text and a very long one. Work on a list never searches the whole list for each item.

**Saving**
- The session can stop at any moment and only saved work survives. A step is about ten minutes of work; split one that grows and add a line for the rest in docs/PROGRESS.md.
- Tests first, seen failing. Each step ends green, with its box ticked in docs/PROGRESS.md and your report updated in the same commit (short: what was built, evidence, quirks, concerns).
- Never run a full `blood test` or `blood build` of your own outside a turn: one takes up to 7 GB, and the system kills them when two overlap. Between saves run only your files (`blood test PATH`); build the server as `flock /home/user/kavita-blood/.git/step.lock blood build ...`, and never call step.sh inside that lock. "Killed" means memory: run it again.
- Save with `tools/step.sh -m "Message" -m "Trailers"` from your worktree. It checks, tests, commits, merges into the development branch and pushes; it is the only way you push. It waits its turn, which can take 10 minutes or more: run it in the background if your timeout is shorter, and wait for its result.
- Exit 3 means committed but not merged. Run `git merge claude/exciting-allen-vpty7j` in your worktree, resolve keeping both sides, rerun check and tests, and try again. If it still fails, stop and report.
- Commit messages end with the attribution lines your session gives you.

**Limits**
- Handlers go in their own files; api/routes.blood only gets the rows and arms it needs.
- Nothing from a password, token, key or body is logged. SQL values only as parameters.
- Compare new answers with the original (status, body, content type) and keep the scenarios for tools/compare in a file of your own under tests/scenarios.
- Never edit /home/user/price-tracker, or /home/user/kavita-blood directly (a change left there blocks every save). Temporary files go in a folder of your own under /tmp/claude-0/s/019113292276/scratchpad.
- The machine has 4 cores shared with other agents: use one, and put timeouts on commands.
- No pull requests, no touching `main`, no switching branches, no subagents, no weakening a test to get green. If something is unclear or impossible in Blood 0.0.25, save what is green and report NEEDS_CONTEXT or BLOCKED.

**Reply** in under 12 lines: status (DONE, DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED), steps saved with commit hashes, a one-line test summary, how many answers equal the original's, concerns.
