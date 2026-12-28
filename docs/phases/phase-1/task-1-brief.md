### Task 1: Configuration and database

**Files:** create `server/src/config.blood`, `server/src/db/schema.sql`, `server/src/db/open.blood`, `server/src/db/seed.blood`, `server/src/db/time.blood`, tests beside each, `tools/reference/dump-schema.py`; modify `server/src/main.blood`.

**Produces:**
- `kavita.Settings { token_key: str, port: u16, ip_addresses: str, base_url: str, cache_mb: i64 }`; `kavita.load_settings(dir: str) -> Settings`. Reads `<dir>/appsettings.json`, keeps unknown keys when rewriting, and replaces a missing `TokenKey`, or one starting with `super secret unguessable key`, with base64 of 256 random bytes without `/`.
- `kavita.db.prepare(dir: str)`: creates `<dir>/kavita.db` or validates and backs up the existing one. Fails with `DbRefused.WrongVersion { found: str }`, `.Damaged` or `.Io`.
- `kavita.db.stamp(t: std.time.Timestamp) -> str` (EF Core text) and `kavita.db.iso(stored: str) -> str` (JSON form: `T` separator, no zone).

- [ ] `dump-schema.py` writes `schema.sql` from a fresh reference database: tables, then indexes, then the `__EFMigrationsHistory` and `ManualMigrationHistory` rows.
- [ ] Tests for `stamp`/`iso`: whole second, 7-digit fraction, trailing zeros, year 1.
- [ ] Tests for settings: missing file is created, default key is replaced, a set key is kept, unknown keys survive.
- [ ] Tests for a new database: 86 tables, 148 indexes, 231 migrations, 9 roles, 43 settings, 1 theme, 28 fonts, 1 metadata row; `PRAGMA integrity_check` is `ok`. Install id, dates and folders are generated, not copied from the dump.
- [ ] Tests for an existing one: v0.9.2 is accepted and copied to `<dir>/backups/` first; last migration different is refused; truncated file is refused; refused files keep their bytes.
- [ ] `main` takes the config folder from `KAVITA_CONFIG` (default `config`), prepares the database, listens on the configured port.
- [ ] The original starts on a database this server created and logs no migration error.

