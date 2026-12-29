# Phase 2: the original web client works

**Goal:** the unchanged web client of Kavita v0.9.2 opens in a browser against this server; signing in, the empty home page and every settings page work without errors.

**Evidence:** calls.json lists the 55 or so API routes that the client uses on those pages, recorded in a browser against the original with `node tools/web/walk.js`. The phase is done when the same walk against this server gives the same routes and status codes, and no error in the console that the original does not give too.

The Global Constraints and Review Focus of docs/phases/phase-1/plan.md and docs/phases/agent-rules.md hold here too.

## Decisions
- The web files come from the original's release (`wwwroot`), whose checksum tools/reference/start.sh already checks. They are not copied into this repository. The server reads them from a folder set in the configuration.
- Real time goes over Server-Sent Events, which phase 0 proved with the official client: `negotiate` offers only that transport.
- Routes whose data arrives in a later phase (series, collections, reading lists, statistics) answer now what the original answers with an empty server, from the real tables where that is simple. The report lists each one, so that the later phase replaces it.
- Kavita+ routes answer as the original does without a licence. No request leaves the server.
- Routes that need the internet in the original (changelog, theme browser, version check) answer as the original does when it cannot reach it.

## Tasks

### Task 1: Serving the web client (2.1 to 2.4)
Files `server/src/web/*.blood`. Static files with the original's types, `Cache-Control`, `X-Robots-Tag`, ETag and ranges; `index.html` for every other path outside `/api` and `/hubs`; the base address written into `index.html`; compression chosen from `Accept-Encoding`, with the compressed forms kept in memory within a limit.
Review: paths that leave the folder (`..`, encoded, backslash, NUL, links), files that grow or vanish while being read, many slow readers at once.

### Task 2: Server settings (2.5 to 2.8)
Files `server/src/api/settings*.blood`, `db/settings*.blood`. `GET` and `POST /api/settings` with every field and check of the original, and the small routes next to it (`calls.json`, names starting with `/api/settings`). The client posts the settings back just by opening some pages, so an unchanged post must change nothing.
Review: secrets in answers (mail password, OIDC secret), a normal user, values that would lock everybody out.

### Task 3: Themes, fonts, languages (2.9 to 2.11)
`/api/theme*`, `/api/font*`, `/api/locale`, `/api/metadata/age-ratings`, `/api/metadata/all-languages`. Uploads of themes and fonts check size, name and type.

### Task 4: Server information, devices and tasks (2.12 to 2.14)
`/api/server/*`, `/api/device*`, `/api/admin/exists`, `/api/plugin/version`, `/api/email/all`, `/api/activity/current`, `/api/stats/device/*`.

### Task 5: Home, side bar and empty lists (2.15 to 2.17)
`/api/stream/*` whole (reading, ordering, hiding), and the empty answers of series, collections, reading lists, libraries, remap rules, scrobbling and licence.

### Task 6: Real time (2.18 to 2.20)
Files `server/src/realtime/*.blood`: negotiation, connection, keep-alive, reconnection, who is connected, and sending to one user, to the admins or to all. Then the notices that phase 1 left marked: `AuthKeyUpdate`, `AuthKeyDeleted`, `UserUpdate`.
Review: a token in the address must not reach a log, a closed browser frees its place, a slow one holds nobody up, a limit per user.

### Task 7: In the browser (2.21 to 2.23)
The walk against this server. Two tabs that renew their session at the same moment: neither may be signed out (ledger of phase 1). A comparison of pictures of the main pages. Whole review and `main`.

## Order
Tasks 1 to 4 do not depend on each other. 5 comes after 2, 6 after 1, and 7 last.
