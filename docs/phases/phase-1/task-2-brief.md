### Task 2: Passwords and tokens

**Files:** create `server/src/auth/password.blood`, `server/src/auth/token.blood`, tests beside each.

**Produces:**
- `kavita.auth.hash_password(password: str) -> str`, `verify_password(stored: str, password: str) -> bool`.
- `kavita.auth.Session { user_id: i64, username: str, stamp: str, roles: Vec<str> }`; `issue(s: Session, key: str, now: i64) -> str`; `read(token: str, key: str, now: i64) -> Option<Session>`.
- `new_stamp() -> str` (32 characters of `A-Z2-7`), `new_api_key(len: u64) -> str`, `new_refresh_token() -> str`.

- [ ] Password format: byte `0x01`, then big-endian `u32` PRF (2), iterations (100000), salt length (16), salt, 32-byte PBKDF2-HMAC-SHA512 key; all in base64.
- [ ] Tests: a hash written by Kavita verifies; wrong password, empty text, bad base64, truncated bytes, an iteration count over 1,000,000 and a salt length past the end are all `false`.
- [ ] Token: HS512; claims in Kavita's order `name`, `nameid`, `SecurityStamp`, `role` (text for one role, list for several), `nbf`, `exp` (3 days), `iat`.
- [ ] Tests: a token issued by Kavita is read; expired, other key, `alg: none`, HS256 and malformed ones are `None`.
- [ ] Refresh tokens are 64 random bytes in base64, stored as the SHA-256 of the value with the issue time, valid once, 30 days.

