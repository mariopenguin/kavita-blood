# Task 7, fixes 1 (step 7.4a)

From the review at 6caeb0b. Tests first, seen failing.

1. **Important: one body under 1 MB stalls the server for 20 s.** `bind_dict` in api/preferences_body.blood compares every key bind with all earlier ones, and numeric keys are not limited. Keep a map from target to its place in the list; the order and "the last one wins" stay the same. Test: 50,000 different numeric keys; the answer equals the original's, and the work grows with the number of keys, not its square. Measure 90,000 keys (982 KB) before and after: the original takes 0.7 s. Look for the same pattern (a search through a list for each item of a list) in the rest of the task's files, and in json_scan.blood.
2. **Lists of small objects.** `fields(kind)` is rebuilt for every object, on reading and again on writing. Build each kind once per request. Measure 330,000 `{}` highlight slots before and after (2.8 s and 389 MB; the original takes 0.9 s).
3. **A float sent as a string:** `"1e39"` and `"1e400"` answer 500; the original gives 400. Accept `"+0.5"`, `"00.5"`, `"05"`, `".5"` and `"5."` as the original does.

Left for later, in the ledger: `"GoTo,"` and U+00A0 in key bind names, `İ` in a theme's selector, texts of 400 answers for truncated bodies.
