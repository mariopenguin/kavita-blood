#!/bin/sh
# Starts the original Kavita v0.9.2 with an empty data folder, to compare answers against.
# Usage: tools/reference/start.sh [PORT] (default 5001). Prints its process id once it answers.
set -eu
VERSION=v0.9.2
SHA256=34a6274cdd38b618bfd0c2581c00bdde8bfb938b15b86bbb3b4df6df59f22432
port=${1:-5001}
root=$(cd "$(dirname "$0")/../.." && pwd)/.reference
app="$root/$VERSION/Kavita"

if [ ! -x "$app/Kavita" ]; then
    mkdir -p "$root/$VERSION"
    curl -fsSL "https://github.com/Kareadita/Kavita/releases/download/$VERSION/kavita-linux-x64.tar.gz" -o "$root/kavita.tar.gz"
    echo "$SHA256  $root/kavita.tar.gz" | sha256sum -c - >&2
    tar -xzf "$root/kavita.tar.gz" -C "$root/$VERSION"
    rm "$root/kavita.tar.gz"
    chmod +x "$app/Kavita"
fi

if curl -fs -o /dev/null "http://127.0.0.1:$port/api/health"; then
    echo "something already answers on port $port" >&2
    exit 1
fi

# The first start runs years of migrations, so its result is kept and copied from then on.
launch() {
    cd "$app"
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 nohup ./Kavita > "$root/kavita.log" 2>&1 &
    pid=$!
    for _ in $(seq 240); do
        if curl -fs -o /dev/null "http://127.0.0.1:$port/api/health"; then return 0; fi
        sleep 0.25
    done
    echo "Kavita did not start; see $root/kavita.log" >&2
    kill "$pid"
    exit 1
}

fresh="$root/$VERSION/fresh-config"
rm -rf "$app/config"
if [ ! -d "$fresh" ]; then
    mkdir "$app/config"
    printf '{"TokenKey":"super secret unguessable key that is longer because we require it","Port":%s,"IpAddresses":"127.0.0.1","BaseUrl":"/","Cache":75}\n' "$port" > "$app/config/appsettings.json"
    launch
    kill "$pid"
    wait "$pid" || true
    mv "$app/config" "$fresh"
fi
cp -r "$fresh" "$app/config"
sed -i "s/\"Port\": *[0-9]*/\"Port\": $port/" "$app/config/appsettings.json"
launch
echo "$pid"
