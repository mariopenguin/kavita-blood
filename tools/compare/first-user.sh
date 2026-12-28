#!/bin/sh
# Registers the first admin in the original, creates the same one here, and compares the rows.
# Usage: tools/compare/first-user.sh [PORT] (the original's port, default 5001)
set -eu
cd "$(dirname "$0")/../.."
PATH="$HOME/.blood/bin:$PATH"
port=${1:-5001}
work=$(mktemp -d)
reference=
stop() {
    if [ -n "$reference" ]; then
        kill "$reference" 2>/dev/null || true
        while kill -0 "$reference" 2>/dev/null; do sleep 0.1; done
        reference=
    fi
}
trap 'stop; rm -rf "$work"' EXIT

# The name and e-mail are those of the Blood test below; the letters outside ASCII are on purpose.
reference=$(tools/reference/start.sh "$port" | tail -1)
curl -fsS -m 30 -o /dev/null -H 'Content-Type: application/json' \
    -d '{"username":"Root.User","password":"Passw0rd!","email":"josé.straße.ǆ.ı@ñandú.com"}' \
    "http://127.0.0.1:$port/api/account/register"
stop

KAVITA_COMPARE_DIR="$work" blood test 'writes the first user for the comparison' -k 'first user for the comparison'
# The refresh token is written when someone signs in, not when the user is created.
tools/compare/rows.py .reference/v0.9.2/Kavita/config/kavita.db "$work/kavita.db" --skip AspNetUserTokens
