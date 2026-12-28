#!/usr/bin/env python3
"""Compares what two databases hold about people, row by row and column by column.

Usage: rows.py ORIGINAL.db OURS.db [--skip TABLE]...

Compared: AspNetUsers and every table with a UserId or AppUserId column. Row ids are left out, and
dates and secrets are reduced to their shape, so a wrong format or length still shows. Everything
else, JSON text included, must be the same byte for byte. Both files are read through copies.
"""
import collections
import os
import re
import shutil
import sqlite3
import sys
import tempfile

SHAPES = [
    ("guid", re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")),
    ("date", re.compile(r"^(?!0001-01-01)\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(\.\d{0,6}[1-9])?$")),
]
# Column name to the form its secret must have.
SECRETS = {
    "PasswordHash": r"[A-Za-z0-9+/]{82}==",
    "SecurityStamp": r"[A-Z2-7]{32}",
    "Key": r"[A-Za-z0-9]+",
    "Value": r".+",
}


def shape(column, value):
    if not isinstance(value, str):
        return value
    if column in SECRETS:
        return f"<secret of {len(value)}>" if re.fullmatch(SECRETS[column], value) else value
    for name, pattern in SHAPES:
        if pattern.match(value):
            return f"<{name}>"
    return value


def read(path, folder):
    os.mkdir(folder)
    for suffix in ("", "-wal", "-shm"):
        if os.path.exists(path + suffix):
            shutil.copy(path + suffix, os.path.join(folder, "copy.db" + suffix))
    if not os.path.exists(os.path.join(folder, "copy.db")):
        sys.exit(f"no database at {path}")
    database = sqlite3.connect(os.path.join(folder, "copy.db"))
    tables = {}
    for (table,) in database.execute("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name"):
        columns = [row[1] for row in database.execute(f'PRAGMA table_info("{table}")')]
        if table != "AspNetUsers" and not {"UserId", "AppUserId"} & set(columns):
            continue
        rows = database.execute(f'SELECT * FROM "{table}" ORDER BY rowid')
        tables[table] = [{c: shape(c, v) for c, v in zip(columns, row) if c != "Id"} for row in rows]
    database.close()
    return tables


def main():
    arguments = sys.argv[1:]
    skipped = []
    while "--skip" in arguments:
        at = arguments.index("--skip")
        skipped.append(arguments[at + 1])
        del arguments[at:at + 2]
    with tempfile.TemporaryDirectory() as folder:
        want = read(arguments[0], os.path.join(folder, "want"))
        got = read(arguments[1], os.path.join(folder, "got"))
    failed = 0
    compared = collections.Counter()
    for table in sorted(set(want) | set(got)):
        if table in skipped:
            continue
        a, b = want.get(table, []), got.get(table, [])
        if len(a) != len(b):
            print(f"FAIL {table}: {len(a)} rows in Kavita, {len(b)} here")
            failed += 1
        for number, (x, y) in enumerate(zip(a, b)):
            compared[table] += 1
            for column in x:
                if x[column] != y.get(column) or type(x[column]) is not type(y.get(column)):
                    print(f"FAIL {table}[{number}].{column}: Kavita {x[column]!r} | here {y.get(column)!r}")
                    failed += 1
    for table, rows in compared.items():
        print(f"     {table}: {rows} rows compared")
    print("equal" if not failed and compared else f"{failed} differences")
    return 0 if not failed and compared else 1


if __name__ == "__main__":
    sys.exit(main())
