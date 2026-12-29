# Task 6, agent B: invitations and links (steps 6.8 to 6.11)

## Tokens in links

**The original.** Invitation, e-mail change and password reset tokens are ASP.NET data
protection tokens: encrypted, holding the time, the user, the security stamp and a purpose,
good for one day. Nothing but a new stamp makes one useless. An invitation and an e-mail change
share one purpose, the new address is not part of the token, and `confirm-email-update` finds
its user by comparing the token with `AspNetUsers.ConfirmationToken` in SQL.

**Here** (`server/src/auth/link_token.blood`):
- `<purpose>.<user id>.<issued>.<32 random letters and digits>.<SHA-256 of stamp and new address>`,
  only characters a URL keeps as they are.
- Kept whole in `AspNetUsers.ConfirmationToken`; no new table or column, the original still opens
  the file. A token is accepted only if it equals the stored one (`std.crypto.ct_eq`), so no
  signing key is needed and the parts it states can be believed.
- One purpose (invitation, e-mail change, password reset), one user, one day.
- Single use and void after a stamp change: using a token changes the stamp.
- The user is found by id or e-mail, never by comparing tokens in SQL.

**Differences from the original, all stricter**
- A newer link replaces the older one (the column holds one).
- An invitation token does not confirm an e-mail change, nor the other way round. In the original
  the holder of an e-mail change link can also set the account's password with `confirm-email`.
- An e-mail change token holds only for the address it was made for. In the original whoever has
  the link can set any address.

**For agent A (`update/email`)**: store
`kavita.auth.new_link_token(.EmailChange, user_id, stamp, new_email, now)` in `ConfirmationToken`,
with the user's current stamp; `confirm-email-update` accepts nothing else.

## 6.8 Invite and see the link

`api/invites.blood`, `api/invite_body.blood`, `api/link_url.blood`, `db/invites.blood`.
34/34 answers of `tests/scenarios/invites.json` equal (compare.py now masks a link's token and can
save it with a `~regex`). The invited user's rows are those of a registration without a password,
unconfirmed, plus library access and side-bar entries.

- A configured mail server is ignored: the link is always answered, `emailSent` false.
- The address is looked up as `lower(Email)`: a stored upper-case letter outside ASCII is never
  found by e-mail. Followed.
- A database error during an invitation is a `500`, not the original's "issue inviting" `400`.

## 6.9 Confirm an invitation and an e-mail change

`api/confirm.blood`. Both routes are `Anyone`. Nothing is written and no session given unless the
presented token is the stored one and holds; it is judged before the password is hashed (a
stranger cannot make the server hash) and again in the write transaction (single use). A new stamp
also ends the user's sessions. Tests send `é`, a raw 0xFF byte, empty and very long values.

**Password hashing in a request:** `confirm-email` (`api/confirm.blood`, `hashed`).

**Unsafe in the original, followed, to be decided:** for an address with an account,
`confirm-email` judges the user name before the token, so a stranger without a token learns that
the address has an account and whether a user name is taken (`username-taken`); an unknown
address answers `Invalid email confirmation`.

## 6.10 Forgotten password

`api/reset.blood`. `forgot-password` and `confirm-password-reset` are `Anyone`; the reset needs the
stored token, neither signs anyone in. Tests send `é`, `%FF`, a raw 0xFF byte, empty and very long
values.

**Password hashing in a request:** `confirm-password-reset` (after the token has been judged).

**To be decided**
- `forgot-password` tells a known address from an unknown one, as the original does without a mail
  server: unknown gets the generic text, known gets `Email is not enabled`, `not permitted` or
  `must confirm your email`. Followed, not decided here.
- The reset link is only ever logged by the original, and links are not logged here, so on this
  server nobody can obtain it: a forgotten password means an admin sets a new one.
- A stranger can overwrite a user's pending e-mail change link by asking for a reset (one column;
  the original does the same).
- A configured mail server is ignored here too.
- The original limits this route to one request in ten minutes in its code, but the running server
  did not enforce it; no limit here.

## 6.11 Resend and unlink

`api/resend.blood`. `resend-confirmation-email` is for a writing admin, `clear-oidc-link` for the
caller alone. `confirm-password-reset` now runs on the password workers with `confirm-email` (both
hash). A user who already has a password gets an e-mail change link, which cannot set one.

`tests/scenarios/invites.json`: 70/70 answers equal to the original (6.8 to 6.11). Not comparable
over HTTP, so covered by tests only: the success of `confirm-password-reset` (the original only logs
the link) and of `confirm-email-update` (needs `update/email`, agent A's).

- An invitation sent again voids the earlier link; the original leaves both good.
- `invite-url` always names the `confirm-email` page, as the original; for a user whose stored link
  is an e-mail change that link does not work here.
- Raw bytes in headers were not tested (the test client takes text only).

## Password hashing in requests

`confirm-email` and `confirm-password-reset`, both after the token has been judged, both on the
password workers.
