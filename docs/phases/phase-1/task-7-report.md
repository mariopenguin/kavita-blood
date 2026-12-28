# Task 7 report: preferences

## 7.1 Read
- `api/preferences.blood`: `GET /api/users/get-preferences` (signed in, read-only included), over
  `preferences_of`. A user with no preferences row gets an empty `204`, as observed in the original.
- Evidence: `api/preferences_tests.blood`, seen failing with `404 != 401`, then green. Comparison with
  the original is in 7.3.
