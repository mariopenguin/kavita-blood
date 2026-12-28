# Task 4, fix round 1 for steps 4.1 to 4.5 (steps 4.5c and 4.5d)

**Step 4.5c**
1. **Important: blank values in Unicode whitespace** (`api/register.blood`, around line 107). A password or name made only of characters that .NET's `char.IsWhiteSpace` accepts is blank, and gets the original's "field is required" problem. Today eight U+00A0 make a valid admin password. One `is_blank` helper in its own file, for sign-in to use too. Check `std.text.is_whitespace` against the .NET set before relying on it. Tests: U+00A0, U+0085, U+2003, VT, FF, and a mix with one visible character, which is not blank.
2. **Important: NULL in a preferences column** (`api/preferences_dto.blood`, around lines 109 and 121). `ThemeId`, `CustomKeyBinds`, `BookReaderHighlightSlots`, `OpdsPreferences`, `SocialPreferences` and `KoboSyncPreferences` may be NULL in an existing database, and such a user must still get an answer. The review saw the original answer: default theme with `id: 0`, `{}`, `[]`, and `null` for the other three. Confirm all six with the original before copying them. One test per column.
3. **A registration that makes no admin** (`api/register.blood`, around line 85). After `create_user`, inside the same transaction, fail if there is still no admin. Test with the Admin role removed: no 200 and no rows left.
4. **Failure answers of `register`.** A failure inside this route gives the original's 400 "Something went wrong when registering user", and is still logged as the other routes do (route and kind of error only).

**Step 4.5d**
5. **Broken JSON** (`api/body.blood`, `api/json_scan.blood`): a property name with special characters is written `$['a b']` in the path, as the original does; a lone surrogate in a property name refuses the body; a bad literal inside a nested value quotes the rest of the text.
6. **An empty body is judged before the charset** (`api/body.blood`, around line 24).
7. **Tests**: the broken bodies in `body_tests.blood` compare the whole message with the original's, not only the status. Where a ruling below allows another text, the test says so.

**Rulings, not to be changed in this round**
- The texts for malformed numbers and for input that ends early may differ from the original; the status may not.
- The odd Content-Types the original tolerates (lists, a missing semicolon, `text/*+json`) stay 415.
- A long non-ASCII e-mail that the original's normalizer refuses is accepted here.
- Emoji, U+00A0, U+2028 and U+007F are sent as they are, not as `\uXXXX`: the values are equal once parsed.
