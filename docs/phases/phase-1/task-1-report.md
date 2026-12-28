# Task 1 report: configuration and database

Status: DONE_WITH_CONCERNS. Commit: c4cfde5 (not pushed).

## Built
- `server/src/config.blood`: `kavita.Settings`, `kavita.load_settings(dir)`, `SettingsRefused { Io, Invalid, ShortKey }`.
  ShortKey is the coordinator's addition: a chosen TokenKey under 64 bytes is refused and the file left as it is.
  A missing, empty, non-text or shipped key is replaced. A file that is not a JSON object is never rewritten.
- `server/src/db/open.blood`: `kavita.db.prepare(dir)`, `DbRefused { WrongVersion { found }, Damaged, Io }`.
  An existing file is never opened in place: db, -wal and -journal are copied to `backups/kavita_YYYYMMDD_HHMMSS[_n].db`,
  the copy is checked (integrity_check, last migration), and deleted if refused. A new one is built as `kavita.db.new` and renamed.
  A -wal or -journal with no kavita.db is refused as Damaged.
- `server/src/db/seed.blood`: roles, 43 settings, Dark theme, 28 fonts, metadata row; history RanAt set to now.
- `server/src/db/time.blood`: `stamp`, `local_stamp`, `iso`, `NEVER`.
- `tools/reference/dump-schema.py` writes `db/schema.sql` and `db/schema_sql.blood`.
- `main.blood`: `KAVITA_CONFIG`, prepare, configured port, a message and exit 1 on refusal.
- `.gitignore`: `/config/`, so a run from the repository cannot commit a key.

Schema loading: Blood 0.0.25 has no include_str, so the script also generates a raw-string constant.
A test fails if it differs from schema.sql. History RanAt is a placeholder in the file, so no date of the dump is embedded.

## Tests
Red, before the implementation (`blood test FILE`):
- time: `[load] rejected unbound_name: stamp` (also iso, NEVER)
- config: `[load] rejected unbound_name: load_settings`
- db, with prepare stubbed to fail: `picked=9 executed=7 passed=1 failed=6 refused=2` (the two refusals were errors in the tests, then fixed)
- ShortKey: added before its implementation; the run failed to load (it also hit a syntax error in open.blood, so this red is weaker than the others)

Green, final:
    blood check   ok: check
    blood test    ok listed=0 picked=30 executed=23 passed=30 failed=0 skipped=0 refused=0 cached=7
    blood lint    one new warning (below); the rest are Phase 0's in native/
    blood build kavita.main   ok

## Manual checks
- Server from an empty folder: `GET /api/health` 200 `Ok`.
- Compared with the reference fresh database: schema identical; history, roles, theme, fonts, metadata rows equal
  (dates and GUIDs masked). ServerSetting differs only in folders, port, IpAddresses, InstallId, date and RowVersion
  (0 here, 2 on rows the original later updated). DataProtectionKeys is empty, as decided.
- Original on our config folder (copy of the app in /tmp/claude-0/s/019113292276/scratchpad/t1/refapp, port 5011): "Running Manual Migrations - complete",
  "Running Migrations - complete", "Database journal mode is Wal", health 200, `/api/admin/exists` false, no migration error.
  Its log differs from a run on its own fresh config only in the e-mail templates it downloads, listen address, job hour and request line.
  Log: /tmp/claude-0/s/019113292276/scratchpad/t1/original.log (the other: /tmp/claude-0/s/019113292276/scratchpad/t1/original-own.log).
- Our server accepts a copy of a database the original made, and one the original has run on after ours;
  in both the source kept its sha256 and a backup appeared.
- Short key: prints the message, exit 1, nothing else created.

## Concerns
1. `blood lint` warns `unwired_export` on `kavita.db.iso`: the brief asks for it with tests but nothing calls it until
   a later task. The only switch is rule-wide in blood-lint.json, so I left the warning. It goes once a route uses iso.
2. The server still listens on 127.0.0.1 only and ignores IpAddresses; the original listens on all addresses by default.
   The brief asked only for the port. Needs a decision before anyone uses it from another machine.
3. Every start copies the database to backups/ and nothing prunes them.
4. An existing database is not resynced: the original rewrites Port, IpAddresses, CacheDirectory, BackupDirectory and
   CacheSize (and adds missing settings) on each start.
5. integrity_check on every start was not timed on a large library.
6. Commit trailer says "Claude Sonnet 5.6", not the "Opus 5.6" in my task text: this session's attribution reminder says so
   and it is the model that wrote the code. Amend if the repository convention should win.
7. `stamp` cannot produce year 1 (Timestamp is i64 ns); "never" is the constant `NEVER`, tested through `iso`.

## Blood quirks for later tasks
- A catch arm cannot bind a whole error type as `sql.Error e`. Use `_ =>`, or return a value and fail outside the try.
- `provide { std.sys.Fs, std.sys.Stdio, ... }` in a test was refused; `provide { std.sys.Host }` works.
- TempDir is linear: clone `t.path()`, then `defer std.r#test.TempDir.close_quiet(move t)` before any `?`.
- Test working directory is the workspace root.
- Lint flags `let _ = try ..` and empty catch arms; `x() ?? ()` passes.
- `sql.exec_script` accepts a script with its own BEGIN/COMMIT; inside `sql.tx_write` call helpers under
  `provide { sql.InTx(tx.id()) }`.

## Fix round (branch task-1-fixes, worktree kavita-blood-worktrees/task-1)

Commits:

- `51cb5b2` items 1-5 and the IpAddresses check (it was already in when the request for separate commits arrived).
- `cb996f4` item 6, pruning.
- `49c71d7` item 7, resync.

`blood check`, `blood test` and `blood lint` were run in full before each. At the last commit: check ok;
test `picked=102 executed=65 passed=102 failed=0 refused=0 cached=37`; lint shows the same output as at
`51cb5b2`; `blood build` ok. A worktree has no `native/vendor`, and Blood refuses a symlinked one, so a
copy was used for the runs and removed afterwards.

### Evidence per item (tests seen failing first, then passing)

1. Publication: an explicit truncating checkpoint whose result is checked; `publish` refuses a leftover
   `-wal` or `-journal`, runs the acceptance check, syncs, then hard-links (never replaces). Tests "a new
   file is published only if it is whole..." and "a checkpoint that did not finish...". The checkpoint
   failure is simulated on the status value, not provoked in SQLite.
2. Backup: the log header (or size and time of database and journal) is compared before and after the
   copy; 5 tries, 200 ms apart, then `InUse`. Test "a database that changes while it is copied..." uses a
   layer that edits the source during the copy; red run: `"accepted" != "in use"`.
3. Two first starts: lock on `<dir>/.kavita.db.lock` for the whole preparation, 10 s wait, existence
   checked under it. Test "a second start on a folder being prepared...". Two real processes started
   together on an empty folder: one database, one backup, the second then failed only on the port.
4. `std.sys.Fs.write`: new file 0600, existing permissions kept. Test on 0600 and 0640.
5. BOM, `BadPort`, `BadKey`, `BadAddresses`, symlinked settings file, `Full` / `TooLarge` / `Damaged`
   apart, leftover log named, backup synced: one test each. `sql` reports damage, a full disk and limits
   as one error, so the acceptance check now asks `bsqlite` directly (new direct dependency).
6. Pruning: 10 kept counting the new one, which survives a clock set back; only exact names; a refused
   database prunes nothing. Tests in `db/startup_tests.blood`.
7. Resync: the accepted backup is read first, so a matching database is never opened for writing (tested
   byte for byte with a database in rollback-journal mode); otherwise one `sql.tx_write`, `RowVersion`
   bumped as Kavita does. The test compares every schema statement and row. On a copy of the original's
   fresh database only rows 1, 4, 5 and 21 changed; the reference file's hash was unchanged.

One earlier test fixture changed: "rows still in the write-ahead log..." now gives the copied database
folder rows that match its new folder, so that its byte-for-byte assertions still hold.

### What Task 3b must do in main.blood

My only edit there: the `try { start(dir)? } catch {...}` block and `priv fn start` are gone, replaced by

```blood
let settings = match kavita.db.open_config(dir) {
    .Ok(settings) => settings,
    .Err(message) => {
        std.sys.Stdio.eprintln(message)
        return 1
    }
}
let port = settings.port
```

- Keep that shape. `open_config` returns the messages for every `DbRefused` and `SettingsRefused`; main
  should not call `load_settings` itself, and `kavita.db.prepare` is now private.
- `server/package.blood` gained `Dep { name: "bsqlite", ... }`, `workspace.blood` lost the
  `sql.sqlite -> bsqlite` grant (Blood refuses both at once), and `package.lock` changed by one line.
- Not done here, as it is main's: a server that loses the race for the port ends with
  `blood failure: std.sys.IoError`, not a readable message.

### Concerns

- As the original does, a start now writes `IpAddresses` as `''` when appsettings.json has none, and
  resets the backup folder row to `<config>/backups`.
- On a filesystem without hard links, publication falls back to a rename, guarded only by the lock.

## Fix round 2

### Step 1.8 (items 1-3): a restart loop keeps the older backups

- A new accepted copy that repeats the newest backup (database, log and journal, compared 64 KiB at a
  time) is discarded, and the resync reads the older one instead. Pruning happens last, after the
  settings are accepted and the resync succeeded, and only when a copy was added.
- Red, `blood test server/src/db/startup_tests.blood` with a stub `same_database`:
  `picked=7 executed=7 passed=4 failed=3` (the restart loop, the add-and-prune case, the comparison).
- Green, `blood test server/src/db/startup_tests.blood server/src/db/open_tests.blood`:
  `picked=23 passed=23 failed=0`. `blood check` ok; `tools/step.sh` ran the full suite before committing.
- One earlier test changed: "a v0.9.2 database is copied to backups and left alone" now changes a row
  between its two re-starts, since identical copies are no longer kept twice.

### Step 1.9 (items 4-7): full disk, leftover file, open failure, README

- Red, `blood test server/src/db/open_tests.blood server/src/main_tests.blood`: create said `"io" != "full"`,
  resync `"io" != "full"`, the leftover `kavita.db.new` stayed, and the unopenable database ended in
  `returned error sql.Error`.
- Green, full `blood test`: `picked=137 passed=137 failed=0`; `blood check` ok; lint as before
  (only `kavita.db.iso` among `db/` and `main`); `blood build` ok.
- `sql` reports a full disk like damage, so `db/space.blood` watches the writes. SQLite writes to the
  native descriptor, so the watch also withholds `native_fd`, only while creating or resyncing.
- `main` now calls `serve`, which turns every failure into a message; `main` no longer has a `fails` row.
- Manual: with another process holding an exclusive lock, the built server prints
  `cannot open <dir>/kavita.db: Error.Busy. Stop whatever else is using it, ...` and exits 1.
- Not covered: a disk already full when the first `appsettings.json` is written still says
  "cannot read or write".

## Fix round 3 (step 1.11)

### Item 1: an unreadable older backup

Any error while comparing counts as "not the same". Red, `blood test server/src/db/startup_tests.blood`:
`"cannot read or write in ..." != "ok"` (`picked=8 passed=7 failed=1`). Green: `tools/step.sh` ran check and
the full suite before committing.

### Item 2: kavita.db.new is nobody's temporary file

The server now builds in `.kavita-blood-starting.db`, so `kavita.db.new` is never touched. Beside a
`kavita.db`, the temporary file is removed only when `file_id` says it is the same file. Red,
`blood test server/src/db/open_tests.blood`: `picked=21 passed=19 failed=2` (the person's `kavita.db.new`
was gone, and the leftover under the new name stayed). Green: full suite in `tools/step.sh`.

### Item 3: backups dated in the future

The new copy is compared with every backup, newest first, stopping at the first identical one (the
size is checked before any byte is read). Red, `blood test server/src/db/startup_tests.blood`, the
future-dated backup test failed because a start added a copy and pruned. Green: full suite in
`tools/step.sh`.

### Every place in db/ that removes or replaces a file

| Place | What | Only the server's own? |
|---|---|---|
| `backup.back_up`: `discard(copy)`, the copy itself | a backup name chosen this start | Was not quite: an orphan `-wal`, `-shm` or `-journal` at that name was overwritten or removed. Fixed: the name must be free with all four suffixes (red: the planted side file was gone). |
| `backup.prune` | start-up backups and their side files | By name only (`kavita_YYYYMMDD_HHMMSS[_n].db`): a file a person gave exactly such a name counts as ours. |
| `open.remove_second_name` | `.kavita-blood-starting.db` beside a database | Only when it is the same file. |
| `open.create`: `discard(fresh)` | `.kavita-blood-starting.db` and side files, no database | A name of this server's own. |
| `open.publish`: after the link, `discard(fresh)` | the same | Same. |
| `open.publish`: rename fallback | `.kavita-blood-starting.db` onto `kavita.db` | Reached only when the hard link fails and `kavita.db` does not exist. On a filesystem without hard links, a process that ignores the lock (the original Kavita) could create it between the check and the rename. |
| `resync` | rows of `kavita.db` | Writes in place, five rows, after the accepted backup. |

A `kavita.db` that is a symlink to nowhere is refused and stays a link (test added; it already passed).
`config.blood`, outside `db/`, replaces `appsettings.json` by design.

## Fix round 4 (step 1.13)

A start whose database matched an older backup discarded the new copy and then read the settings rows
from the older one, opened read-write. A backup owned by another user or write-protected stopped every
start. The rows are now read from this start's own copy, which is discarded when the start ends,
successful or not, if an older one already held the same. Comparing opens older backups read-only, and
nothing opens them for writing.

- Red, `blood test server/src/db/startup_tests.blood` with a layer that refuses to open an older backup
  other than to read it: `picked=14 passed=11 failed=3` (the write-protected backup, the older backup
  and its `-shm` left as they were, the resync).
- Green, `blood test server/src/db/startup_tests.blood server/src/db/open_tests.blood`:
  `picked=35 passed=35 failed=0`; `blood check` ok; `tools/step.sh` ran the full suite before committing.
- Real run: `blood build kavita.main`, run as `nobody` (with `CAP_DAC_READ_SEARCH` only to reach the
  folder) on port 5011. Two starts to make a backup, which was then given to root with mode 0644; two
  more starts both listened, and the backup stayed the only one, byte for byte.

One more row for the table of step 1.11, an indirect removal:

| Place | What | Only the server's own? |
|---|---|---|
| `resync.up_to_date`: `bsqlite.Database.open_rw` | opening a backup read-write can fold in and remove its side files | Closed by this fix: only this start's own copy is opened. |
