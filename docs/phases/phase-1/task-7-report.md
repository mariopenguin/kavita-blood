# Task 7 report: preferences

## 7.1 Read
- `api/preferences.blood`: `GET /api/users/get-preferences` (signed in, read-only included), over
  `preferences_of`. A user with no preferences row gets an empty `204`, as observed in the original.
- Evidence: `api/preferences_tests.blood`, seen failing with `404 != 401`, then green. Comparison with
  the original is in 7.3.

## 7.2 Save
`POST /api/users/update-preferences` (signed in, not read-only; a read-only user saves nothing and gets the
original's `400`). `api/preferences_body.blood` binds, validates and writes the body from one list of
properties; `api/dotnet_json.blood` writes text and floats as the original stores them;
`db/preferences.blood` reads and writes in one `tx_write`, for the caller only.

Taken from the running original:
- Answer: the body as understood, not read back. Only the social libraries are filtered in it.
- Saved: every setting except `aniListScrobblingEnabled` and `wantToReadSync` (answered, never stored).
  Ids in the body are ignored.
- Missing property: the DTO's default is saved (`promptForDownloadSize`, `colorScapeEnabled` true; numbers 0;
  objects their defaults; key binds none). `theme`, `locale`, `bookReaderHighlightSlots` are required.
  `null` is refused, or for the items of lists and for key bind lists kept as `null`.
- Clamped: only `promptForRereadsAfter` (below 0 is 0). The day counts take any `int`.
- Ignored when unknown: `locale` (the language files on both sides of the original, so not `pt-PT`/`pt_PT`).
  An unknown theme id, when it differs from the stored one, means the default theme.
- Filtered: social libraries and Kobo libraries to the user's; collections and reading lists to own or
  promoted. A managed collection above 0 that is not among them is a bare `400`.
- Validated: layout 0 or 1, theme provider 1 or 2, Kobo sync limit 25 to 100, key of a key bind not `null`.
- Numbers may come as strings for `int` and `float`, not for enums.
- Where the original answers `500` (no preferences row, `null` Kobo column, a `null` id list, a theme with a
  `null` name, a colour that is not finite) this answers an empty `500` and saves nothing.

Real-time notice (later phase): the original sends `UserUpdate` to the user after the commit; the place is
marked on `update_preferences_answer`.

`preferences_of` now accepts `null` where a save can leave it (slots, key bind lists and their items,
controller sequence) and writes colour alphas as .NET does; without this, sign-in failed after such a save.

## 7.3 Comparison
- `tools/compare/compare.py tests/scenarios/preferences.json` (built server, fresh original): 216/218. The
  two others are the original's `500`s, whose body is its stack trace.
- Same requests to both servers on copies of one database with a read-only user, a plain user, libraries,
  collections, reading lists and a second theme, comparing answers and the `AppUserPreferences` rows: it
  found that a theme with a `null` name saves nothing in the original (fixed, covered by a test); apart
  from that all equal, stored JSON byte for byte, except the body of the two `500`s.
- The original opened a database saved here and answered `get-preferences` with the same values.

Concerns:
- Answers (not stored text) keep the known `std.json` difference: characters such as emoji are written
  literally where ASP.NET escapes them.
- A `float` sent as a string with a plus sign or leading zeros is refused; the original takes it.

## Fixes 1 (7.4a)
- Key binds are found by name in a `std.SecureMap`, not by a search through all earlier ones.
- The path of a refusal is put together only when something is refused; before, a long target name was
  copied for every key bind under it.
- The properties of each class are built once per request, and the root is no longer copied whole each time
  one of its values is read.
- A `float` in a string is read as .NET parses it; out of range there is a `400`, not a `500`.
- Evidence (debug test build): 50,000 numbered keys took 23.6 s before and 0.39 s after. The timing and
  float tests were seen failing on the old code.
