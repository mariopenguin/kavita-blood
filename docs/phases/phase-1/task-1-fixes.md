# Task 1, fix round 1

Work in /home/user/kavita-blood-worktrees/task-1 (branch task-1-fixes, at faa8a6f, which already holds tasks 1, 2 and 3a). Change only `server/src/config.blood`, `server/src/db/` and their tests. `main.blood` belongs to Task 3b right now: put new messages in a function it can call, and list in your report what 3b has to change.

## Commit A: the review's findings

1. **An empty database can be published** (`open.blood`, `create`). Closing discards checkpoint errors. Checkpoint explicitly with a truncating checkpoint and check its result; after closing, fail if `kavita.db.new-wal` or `-journal` still exists; run the same acceptance check on the new file before publishing it.
2. **The backup of a database in use can mix two moments** (`open.blood`, `back_up`). Read the 32-byte `-wal` header, or its absence, before copying the database and again after copying the `-wal`. If it changed, delete the copy and retry a few times with a short wait, then fail as `DbRefused.InUse`, not `Damaged`. Without WAL, compare size and modification time of the database and journal in the same way.
3. **Two first starts destroy each other's work.** Hold an exclusive lock on a lock file in the config folder for all of `prepare`, check again under it whether `kavita.db` exists, and publish without overwriting. A second server on the same folder must get a clear refusal or wait briefly, never damage anything.
4. **`appsettings.json` becomes world-readable.** Write it with the library call that is atomic, synced, creates 0600 and keeps existing permissions.
5. Minor, same commit: accept a UTF-8 BOM; report an unusable port by name instead of silently using 5000; refuse a `TokenKey` of the wrong type instead of replacing it (only missing, null, empty and the shipped key are replaced); write through a symlinked `appsettings.json`; keep `Damaged` for corruption and give resource limits and a full disk their own refusal; name the leftover log when a `-wal` exists without a database; sync the backup to disk.

Each numbered item gets a test that fails before the fix. For 2, a test may replace the copy step or the file between the two reads; do not rely on timing. For 1, simulate the failed checkpoint or the leftover file; do not need a full disk.

## Commit B: follow-up

6. **Pruning.** Only after the new backup is accepted, keep the newest 10 start-up backups. Match only names this server makes, `kavita_YYYYMMDD_HHMMSS[_n].db`, each with its `-wal`, `-shm` and `-journal`. Never touch any other file in `backups/`. Test with foreign files and near-miss names present.
7. **Resync.** At start, after the backup is accepted and under the same lock, set the rows Port, IpAddresses, CacheDirectory, BackupDirectory and CacheSize to the current values as the original's SeedSettings does, in one `sql.tx_write`, only for values that differ. This is the first write to a person's real database: test that nothing else in the file's content changes (compare every other row), and that no write happens when all values match.

Deferred, do not do: OIDC settings from disk.
