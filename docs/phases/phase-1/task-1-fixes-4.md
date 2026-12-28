# Task 1, fix round 4 (step 1.13)

**Important: a readable but write-protected older backup stops the server for good** (`db/backup.blood` around line 32, `db/resync.blood` around line 42).

- Cause: the comparison finds an older backup identical and discards the new copy. `up_to_date` then opens that older backup read-write, which fails when it belongs to another user or is write-protected. The database is healthy and the failure repeats on every start.
- Fix: read the settings rows from the new copy, and discard that copy only afterwards. After this, no older backup is ever opened for writing; comparing opens it read-only.
- The order stays: nothing is written to `kavita.db` before an accepted backup, or an identical older one, exists. Pruning stays last. A new copy that is discarded leaves no side files.
- Tests, seen failing first: with a layer that refuses to open an older backup read-write, a start with an identical older backup succeeds; the same start leaves that backup's bytes, and any side files beside it, untouched; a start that needs a resync still keeps an accepted backup from before the change.
- Add the indirect case (opening a backup read-write can fold in and remove its side files) to the audit table in task-1-report.md, as closed by this fix.
