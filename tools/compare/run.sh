#!/bin/sh
# Builds this server, starts it beside the original Kavita, and compares them.
# Usage: tools/compare/run.sh tests/scenarios/NAME.json
set -eu
cd "$(dirname "$0")/../.."
mkdir -p .reference
blood build kavita.main -o .reference/kavita-blood
reference=$(tools/reference/start.sh 5001)
# In an empty folder, since this server keeps its data next to where it is started.
work=$(mktemp -d)
root=$PWD
(cd "$work" && exec "$root/.reference/kavita-blood") > .reference/blood.log 2>&1 &
blood=$!
stop() {
    kill "$reference" "$blood" 2>/dev/null || true
    while kill -0 "$reference" 2>/dev/null; do sleep 0.1; done
    rm -rf "$work"
}
trap stop EXIT
for _ in $(seq 40); do
    if curl -fs -o /dev/null http://127.0.0.1:5000/api/health; then break; fi
    sleep 0.1
done
tools/compare/compare.py "$1" http://127.0.0.1:5001 http://127.0.0.1:5000
