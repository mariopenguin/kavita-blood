# Task 1, fix round 3 (step 1.11)

1. **Important: an unreadable older backup stops the server from starting** (`db/backup.blood`, the comparison). Any error while comparing means "not the same": keep the new copy and go on. Test with a layer that refuses to open the older backup.
2. **Important: `kavita.db.new` is deleted without knowing that it is ours** (`db/open.blood`).
   - Beside an existing `kavita.db`, delete the leftover only when it is the same file (equal `file_id`), which is what a crash after the hard link leaves.
   - The server's temporary file gets a name nobody would choose for their own: `.kavita-blood-starting.db`. A file called `kavita.db.new` is then never touched, with or without a `kavita.db`.
   - Tests: a damaged `kavita.db` beside a healthy `kavita.db.new` leaves both as they were; a real leftover (hard link) is removed; a half-written temporary file without `kavita.db` does not block a first start.
3. **Backups dated in the future defeat the "identical copy" rule**, because only the newest by name is compared. Compare with every backup of the same size, newest first, and stop at the first identical one. Test: one future-dated backup, nine older ones and ten starts on an unchanged database delete none.
