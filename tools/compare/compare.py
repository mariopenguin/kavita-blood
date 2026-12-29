#!/usr/bin/env python3
"""Sends the same requests to the original Kavita and to this server, and diffs the answers.

Usage: compare.py SCENARIO.json REFERENCE_URL BLOOD_URL

A scenario is a list of steps:
  {"name", "method", "path", "body"?, "headers"?, "save"?: {"var": "json.path"}, "ignore"?: ["json.path"]}
A saved path may end in "~regex": the first group is saved, percent-decoded. The token of a link
is masked.
"{var}" in a path, body or header is replaced by that server's own saved value, so tokens and ids
never cross between servers. Values that differ on every run are masked by shape, not dropped: a
missing token still shows up as a difference.
"""
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

HEADERS = ("content-type", "x-frame-options", "content-security-policy", "location")
SHAPES = [
    ("<time>", re.compile(r"^(?!0001-01-01)\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?(Z|[+-]\d\d:\d\d)?$")),
    ("<jwt>", re.compile(r"^eyJ[\w-]+\.[\w-]+\.[\w-]+$")),
]
SECRET_KEYS = {"refreshToken", "apiKey", "key", "traceId"}
# The API key at the end of a feed address, so that the rest of the address is still compared.
FEED_KEY = re.compile(r"(/(?:api/opds|Kobo)/)[A-Za-z0-9]{8,32}$")


def mask(value, key=None):
    if isinstance(value, dict):
        return {k: mask(v, k) for k, v in value.items()}
    if isinstance(value, list):
        return [mask(v, key) for v in value]
    if isinstance(value, str):
        if key in SECRET_KEYS and value:
            return f"<{key}>"
        value = re.sub(r"(?<=[?&]token=)[^&]+", "<token>", value)
        for name, shape in SHAPES:
            if shape.match(value):
                return name
        return FEED_KEY.sub(r"\1<key>", value)
    return value


def lookup(value, path):
    for part in path.split("."):
        value = value[int(part)] if isinstance(value, list) else value[part]
    return value


def drop(value, path):
    head, _, rest = path.partition(".")
    if isinstance(value, list):
        targets = value if head == "*" else [value[int(head)]]
        for item in targets:
            drop(item, rest)
    elif isinstance(value, dict) and head in value:
        if rest:
            drop(value[head], rest)
        else:
            value[head] = "<ignored>"


def fill(template, saved):
    if isinstance(template, dict):
        return {k: fill(v, saved) for k, v in template.items()}
    if isinstance(template, list):
        return [fill(v, saved) for v in template]
    if isinstance(template, str):
        return re.sub(r"\{(\w+)\}", lambda m: str(saved.get(m[1], m[0])), template)
    return template


def call(base, step, saved):
    headers = fill(step.get("headers", {}), saved)
    data = None
    if "body" in step:
        body = fill(step["body"], saved)
        data = (body if isinstance(body, str) else json.dumps(body)).encode()
        headers.setdefault("Content-Type", "application/json")
    request = urllib.request.Request(base + fill(step["path"], saved), data, headers, method=step.get("method", "GET"))
    try:
        response = urllib.request.urlopen(request, timeout=20)
    except urllib.error.HTTPError as error:
        response = error
    raw = response.read()
    try:
        body = json.loads(raw)
    except ValueError:
        body = raw.decode("utf-8", "replace")
    for name, path in step.get("save", {}).items():
        path, _, pattern = path.partition("~")
        found = lookup(body, path)
        saved[name] = urllib.parse.unquote(re.search(pattern, found)[1]) if pattern else found
    body = mask(body)
    for path in step.get("ignore", []):
        drop(body, path)
    return {"status": response.status, "headers": {h: response.headers.get(h) for h in HEADERS}, "body": body}


def differences(want, got, path=""):
    if type(want) is not type(got):
        yield path, want, got
    elif isinstance(want, dict):
        for key in list(want) + [k for k in got if k not in want]:
            if key not in want or key not in got:
                yield f"{path}.{key}", want.get(key, "<absent>"), got.get(key, "<absent>")
            else:
                yield from differences(want[key], got[key], f"{path}.{key}")
    elif isinstance(want, list):
        if len(want) != len(got):
            yield f"{path}.length", len(want), len(got)
        for i, (a, b) in enumerate(zip(want, got)):
            yield from differences(a, b, f"{path}.{i}")
    elif want != got:
        yield path, want, got


def main():
    scenario, *urls = sys.argv[1:]
    with open(scenario, encoding="utf-8") as file:
        steps = json.load(file)
    saved = [{}, {}]
    failed = 0
    for step in steps:
        try:
            want, got = (call(url.rstrip("/"), step, store) for url, store in zip(urls, saved))
            found = list(differences(want, got))
        except (OSError, KeyError, IndexError, TypeError, ValueError) as error:
            found = [("request", "an answer", repr(error))]
        print(f"{'FAIL' if found else 'ok  '} {step['name']}")
        for path, a, b in found[:20]:
            print(f"       {path}: Kavita {json.dumps(a)[:200]} | Blood {json.dumps(b)[:200]}")
        failed += bool(found)
    print(f"{len(steps) - failed}/{len(steps)} equal")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
