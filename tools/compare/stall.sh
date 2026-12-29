#!/bin/sh
# Measures how long /api/health takes while sign-ins are waiting, on a server with an empty
# config folder. Each worst time has to be 50 ms at most.
# Usage: tools/compare/stall.sh [PORT] [BINARY] (default: port 5012, this tree built now)
set -eu
cd "$(dirname "$0")/../.."
PATH="$HOME/.blood/bin:$PATH"
port=${1:-5012}
binary=${2:-}
if [ -z "$binary" ]; then
    mkdir -p .reference
    binary=.reference/kavita-stall
    # Two builds at once can run the machine out of memory.
    flock "$(git rev-parse --git-common-dir)/step.lock" blood build kavita.main -o "$binary"
fi
binary=$(realpath "$binary")
work=$(mktemp -d)
server=
stop() {
    if [ -n "$server" ]; then kill "$server" 2>/dev/null || true; fi
    rm -rf "$work"
}
trap stop EXIT
mkdir "$work/config"
printf '{"Port":%s,"IpAddresses":"127.0.0.1","BaseUrl":"/","Cache":75}\n' "$port" > "$work/config/appsettings.json"
if curl -fs -m 5 -o /dev/null "http://127.0.0.1:$port/api/health"; then
    echo "something already answers on port $port" >&2
    exit 1
fi
KAVITA_CONFIG="$work/config" "$binary" 2> "$work/log" &
server=$!
for _ in $(seq 100); do
    if curl -fs -m 5 -o /dev/null "http://127.0.0.1:$port/api/health"; then break; fi
    sleep 0.1
done
timeout 120 python3 -I - "$port" <<'PY'
import collections, json, socket, sys, threading, time

PORT = int(sys.argv[1])
LIMIT_MS = 50


def connect():
    return socket.create_connection(("127.0.0.1", PORT), timeout=60)


def request(method, path, body=b"", close=True):
    head = f"{method} {path} HTTP/1.1\r\nHost: localhost\r\nContent-Length: {len(body)}\r\n"
    if body:
        head += "Content-Type: application/json\r\n"
    if close:
        head += "Connection: close\r\n"
    return head.encode() + b"\r\n" + body


def status(stream):
    """The status of the next reply on a connection, whose body is read past."""
    line = stream.readline()
    if not line:
        return "none"
    length = 0
    while (header := stream.readline()) not in (b"\r\n", b""):
        name, _, value = header.partition(b":")
        if name.lower() == b"content-length":
            length = int(value)
    stream.read(length)
    return line.split()[1].decode()


def answer(raw):
    with connect() as sock:
        sock.sendall(raw)
        return status(sock.makefile("rb"))


ACCOUNT = json.dumps({"username": "Root", "password": "Passw0rd!"}).encode()
SIGN_IN = request("POST", "/api/account/login", ACCOUNT)


def health_while(busy, at_least):
    """Asks for health again and again, while `busy` says so and for `at_least` seconds."""
    times, started = [], time.monotonic()
    while busy() or time.monotonic() - started < at_least:
        before = time.monotonic()
        assert answer(request("GET", "/api/health")) == "200"
        times.append((time.monotonic() - before) * 1000)
        time.sleep(0.005)
    return times


def report(name, times, replies):
    counts = " ".join(f"{n}x{s}" for s, n in sorted(collections.Counter(replies).items()))
    worst = max(times)
    print(f"{name:32} worst {worst:8.1f} ms  median {sorted(times)[len(times) // 2]:6.1f} ms  "
          f"({len(times)} samples){'  sign-ins: ' + counts if counts else ''}", flush=True)
    return worst <= LIMIT_MS


def reading(socks, per_sock):
    """Reads the replies on a thread of its own, so that the sampling is not held up."""
    replies = []

    def read():
        for sock in socks:
            stream = sock.makefile("rb")
            for _ in range(per_sock):
                replies.append(status(stream))
            sock.close()

    thread = threading.Thread(target=read, daemon=True)
    thread.start()
    return thread, replies


def settle():
    """Waits until nothing of the last measurement is left: sign-ins are quick again."""
    quick = 0
    while quick < 3:
        time.sleep(0.5)
        before = time.monotonic()
        quick = quick + 1 if answer(SIGN_IN) == "200" and time.monotonic() - before < 0.5 else 0


def at_once():
    socks = [connect() for _ in range(50)]
    for sock in socks:
        sock.sendall(SIGN_IN)
    thread, replies = reading(socks, 1)
    times = health_while(thread.is_alive, 1)
    return report("50 sign-ins at once", times, replies) and replies == ["200"] * 50


def hung_up():
    socks = [connect() for _ in range(40)]
    for sock in socks:
        sock.sendall(SIGN_IN)
    for sock in socks:
        sock.close()
    return report("40 clients that hung up", health_while(lambda: False, 4), [])


def pipelined():
    sock = connect()
    sock.sendall(request("POST", "/api/account/login", ACCOUNT, close=False) * 60)
    thread, replies = reading([sock], 60)
    times = health_while(thread.is_alive, 1)
    return report("60 pipelined sign-ins", times, replies) and replies == ["200"] * 60


assert answer(request("POST", "/api/account/register", ACCOUNT)) == "200"
report("idle", health_while(lambda: False, 1), [])
ok = True
for measure in (at_once, hung_up, pipelined):
    settle()
    ok = measure() and ok
sys.exit(0 if ok else 1)
PY
