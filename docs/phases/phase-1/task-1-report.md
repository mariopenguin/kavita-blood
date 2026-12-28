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
