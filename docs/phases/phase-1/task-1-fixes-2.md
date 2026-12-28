# Task 1, fix round 2

**Important: a restart loop deletes every older backup.** Each start adds a copy and prunes the oldest, even when the start then fails (a bad setting, or a port already in use). Ten failed starts leave ten copies of the same state and none of the older ones.

1. If the new, accepted copy has the same bytes as the newest existing backup, discard the new copy and prune nothing. Compare in blocks, never whole files in memory.
2. Prune last, only after the settings are accepted and the resync has succeeded.
3. Tests: with nine older backups, ten starts with a refused setting delete none of them; ten starts on an unchanged database delete none of them; a start after a real change adds one copy and prunes to ten.

**Minor, in the same files**
4. A full disk while creating or resyncing says that there is no room left, as the backup already does.
5. A `kavita.db.new` left by a crash after the hard link is removed on the next start, only while holding the start-up lock and only when `kavita.db` exists.
6. A clear message, not `blood failure: sql.Error`, when `main` cannot open the database at start-up.
7. README.md: one line saying that the original Kavita must be stopped before this server opens its database.

Not in this round: backups dated in the future after the clock is set back (recorded in the ledger).

**Steps:** items 1 to 3 are PROGRESS step 1.8, items 4 to 7 are step 1.9. Save each with tools/step.sh.
