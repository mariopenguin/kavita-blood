# Task 3a: Answers and messages (first half of Task 3)

The binding rules are the "Global Constraints" section of docs/phases/phase-1/plan.md.

**Files:** create `server/src/api/answer.blood`, `server/src/api/messages.blood`, tests beside each, and the message files under `server/src/api/i18n/`.

**Produces:**
- `ok_json<T: std.Json>(value: T)`, `ok_empty()`, `text(status, message)`, `unauthorized()`, `forbidden()`, `not_found()`, `validation(errors: Vec<(str, str)>)` -> `http.Response`, each with the original's status, headers and body.
- `translate(key: str, locale: str) -> str` over the original's message files, with the original's fallback to English and then to the key itself, and its handling of numbered placeholders through `translate_with(key, locale, args: [str])`.

- [ ] Each answer is compared with one captured from the running original (status, content type, body).
- [ ] `validation` keeps the original's problem JSON: field order, `traceId` in W3C form, one list of messages per field.
- [ ] Tests for messages: known key, key missing in the locale but present in English, key missing everywhere, unknown locale, placeholder without a matching argument.
- [ ] The files are embedded in the binary if Blood allows it.

Not in this task: `caller.blood`, `routes.blood` and `main.blood`. They wait for the database (Task 3b).
