#!/bin/sh
# Fetches the sources the port is written from, at fixed versions, into .reference/src/.
set -eu
dir=$(cd "$(dirname "$0")/../.." && pwd)/.reference/src
mkdir -p "$dir"
fetch() {
    if [ ! -d "$dir/$1" ]; then git clone -q --depth 1 --branch "$2" "$3" "$dir/$1"; fi
}
fetch kavita v0.9.2 https://github.com/Kareadita/Kavita
fetch blood v0.0.25 https://github.com/anomalyco/blood
echo "$dir"
