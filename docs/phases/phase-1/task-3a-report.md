# Task 3a report: answers and messages

Status: DONE_WITH_CONCERNS. Branch `task-3a-answers`, commit `7214f70`. Not pushed or merged.

## Built

Namespace `kavita.api` (callers write `kavita.api.ok_json(..)`).

- `server/src/api/answer.blood`: `ok_json`, `ok_empty`, `text(status, message)`, `unauthorized`, `forbidden`, `not_found`, `validation`.
- `server/src/api/messages.blood`: `translate(key, locale)`, `translate_with(key, locale, args)`.
- `server/src/api/i18n/`: the 43 message files as source, plus `catalog.blood` (locale name to file).
- `tools/i18n.py`: regenerates `i18n/` from a Kavita checkout.
- `README.md`: one line naming the message files.
- Tests: `answer_tests.blood`, `messages_tests.blood`.

No change to `main.blood`, `config.blood`, `db/`, `auth/`, any manifest or the lock file.

## Signatures that differ from the brief

`not_found()` and `validation(errors)` are `needs { std.sys.Random }`, for `traceId`. Task 3b must declare it on the layer that calls them (`pub layer Api: http.Exchange needs { std.sys.Random }`; `std.sys.Host` in `main` already provides it). Tests provide `std.sys.Random.Fixed` or `.Live`.

## Embedding

Blood 0.0.25 has no file inclusion: `include_bytes`/`include_str` are unbound names, and `@include_bytes` as an attribute is refused `not_built_yet` (the name only survives in compiler comments). So each JSON file is a `.blood` file holding it verbatim in a raw string (`r##"..."##`). No separate `.json` copies are kept, to avoid storing the 725 KB twice. A script check confirmed all 43 bodies equal the originals.

Parsing: nothing is kept parsed. A lookup scans the one file with `std.json.Cursor`. Native build, 100000 calls: `translate(_, "en")` about 11 us, `"es"` about 17 us (two files scanned).

## Tests

Failing first (before any implementation):

    $ blood test server/src/api/messages_tests.blood     (same output for answer_tests.blood)
    refused request: [load] rejected unbound_name: ok_json is not bound ...
    [load] rejected unbound_name: ok_empty ... / text / unauthorized / forbidden ...

(The two files share a namespace, so either command loads both.)

Passing, final, on the committed tree:

    $ blood test
    ok listed=0 picked=29 executed=11 passed=29 failed=0 skipped=0 refused=0 cached=18
    $ blood check
    ok: check
    $ blood lint          (exit 1, see Concerns)
    8 x warning lint[unwired_export] on the new public functions
    plus the earlier native findings: 2 advice unmarked_copy, 1 warning silent_catch

The first full `blood test` had 7 native/spikes tests refused because the worktree had no `native/vendor`; I copied it from the main checkout (ignored by git).

## Comparison with the original

Captured from v0.9.2 on port 5013 (and the earlier `oracle/cap`): empty success (`reset-password` for an unknown user), 403 (non-admin on `/api/users`), `NotFound()` (series cover 999), validation (`confirm-email` with `{}`, malformed login bodies), plus `loginbad`, `noauth` and `get_account_roles`. A throwaway copy of the server with probe routes then served the helpers on 5013; status, content type, body shape and `Content-Length: 0` matched. Both processes were stopped.

## Behaviour found in the original

- A controller's `NotFound()` is problem JSON (`type`, `title`, `status`, `traceId`); an unknown route is an empty 404. `not_found()` is the first. `main.blood` already does the second.
- Validation field order is not the caller's: less nested first, then shorter name first, then alphabetical ignoring case (`Email`, `Token`, `Password`, `Username`). `validation` sorts; messages of one field keep the given order.
- **For Task 3b:** `X-Frame-Options` and `Content-Security-Policy` are missing from the original's bare 401 **and from its 403**. `on_send` currently adds them to everything.
- **For Task 3b:** a bad token is challenged with `WWW-Authenticate: Bearer error="invalid_token"`. `unauthorized()` gives plain `Bearer`; override with `.with_header(..)`.

## Deliberate differences

- Unknown locale: the original throws (`Language xx does not exist`, a 500); here it answers in English, as the brief's fallback asks.
- A placeholder with no argument, when some arguments are given: the original throws; here it stays as written. With no arguments both return the text as written.
- `{0,5}` / `{0:X}` forms are left as written (no message file uses them).
- `traceId` is always fresh; the original reuses the trace id of an incoming `traceparent` header.
- `Server`, `Vary` and chunked framing are not reproduced.
- Not verified: ASP.NET escapes characters outside the BMP (emoji) as `\uXXXX` pairs in JSON; `std.json.encode` most likely writes them literally. Same JSON value, different bytes. This would matter to `ok_json` with such names.

## Self-review

- Nothing from a request is indexed or sliced without a guard; a hostile `locale` only reaches a `match`.
- One test I added late did not compile (`[str; 9]` has no `std.Json`) and my chained command committed it anyway. Fixed, gate rerun, and the unpushed commit amended.

## Concerns

1. `blood lint` has 8 new `unwired_export` warnings, which the "no new warning" constraint forbids. They exist only because wiring is Task 3b; Blood has no per-item suppression and I did not disable the rule. They should vanish as 3b calls each function (`main.plain` can then become `kavita.api.text`; I left it).
2. `plain` in `main.blood` is now redundant with `text`.

## Blood quirks for later tasks

- No file inclusion. `const` is not allowed inside a function (use `let`).
- A `str` passes where `[u8]` is expected (`std.json.Cursor.new(s)`); there is no `s.bytes()`.
- Lower case is `s.lower()`. A fixed array `[str; N]` has no `std.Json`; bind it as `Vec<str>`.
- Randomness is `std.sys.Random.bytes(n)` (`needs { std.sys.Random }`, fails `std.os.Errno`); `std.sys.Random.Fixed` gives the same bytes on every call.
- A fresh worktree lacks `native/vendor`, so a full `blood test` refuses the native tests until it is there.

## Commit trailer

The task asked for `Co-Authored-By: Claude Opus 5.6`. The session's system attribution rule names `Claude Sonnet 5.6`, the model that did this work, and only the user's own instructions override it, so the commit says Sonnet 5.6. The `Claude-Session` line is as requested. Change it if the user wants otherwise.

## Review follow-up: reachability test (commit `58490d5`)

"every message file is reachable" only called `catalog_has`, so a missing `catalog_lookup` arm went unnoticed. Replaced by:

- "every message file is reachable through the lookup": one real message for each of 40 locales through `translate`, with a value different from English and from every other file (except `en` itself), so a missing or crossed arm cannot pass through the fallback.
- "the files the original ships with no message answer in English": `hr`, `lt` and `sl` are `{}` in v0.9.2, so they have no key to look up. For these three a removed arm cannot be observed, and makes no difference to any answer.

`catalog_has` is removed from `tools/i18n.py` and `catalog.blood` was regenerated.

With the `"de"` arm deleted from `catalog.blood`:

    $ blood test server/src/api/messages_tests.blood
    fail cases=1: blood failure: assert failed in kavita:kavita.api.every message file is reachable through the lookup
    "Search" != "Suche"
    listed=0 picked=10 executed=10 passed=9 failed=1 skipped=0 refused=0

Arm restored (43 arms):

    ok listed=0 picked=10 executed=0 passed=10 failed=0 skipped=0 refused=0 cached=10

Gate:

    $ blood check   -> ok: check
    $ blood test    -> ok listed=0 picked=30 executed=10 passed=30 failed=0 skipped=0 refused=0 cached=20
    $ blood lint    -> exit 1: the 8 accepted unwired_export warnings and the 3 earlier native findings, nothing new
