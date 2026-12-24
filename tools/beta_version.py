#!/usr/bin/env python3
"""The store beta's next typed version (make beta, #39).

Usage: tools/beta_version.py <X.Y.Z> [<log>]

Prints the version to type at the next upload of the beta built at X.Y.Z, the development manifest's
version: X.Y.Z.N-beta, where N is one more than the highest of X.Y.Z's uploads in the log
(store/beta/uploads.txt), a bare X.Y.Z-beta counting as 0, and 1 when there are none. The store takes
any string and refuses only one it has already seen (playbook, reference/store.md), so the count, not
the store, keeps the strings apart, and the manifest's version stays readable in each.

A line of the log is the typed version, then the commit; # starts a comment. A line that is not a
beta version, or a version logged twice, fails: the log is what the next string is worked out from.
"""
import re
import sys

LOG = 'store/beta/uploads.txt'
TYPED = re.compile(r'(\d+\.\d+\.\d+)(?:\.([1-9]\d*))?-beta')


def uploads(lines):
    """The (version, count) of each upload in the log's lines, or ValueError for a bad line."""
    seen, out = set(), []
    for number, line in enumerate(lines, 1):
        fields = line.split('#', 1)[0].split()
        if not fields:
            continue
        match = TYPED.fullmatch(fields[0])
        if not match:
            raise ValueError(f'line {number}: {fields[0]!r} is not X.Y.Z-beta or X.Y.Z.N-beta')
        if fields[0] in seen:
            raise ValueError(f'line {number}: {fields[0]} is logged twice')
        seen.add(fields[0])
        out.append((match.group(1), int(match.group(2) or 0)))
    return out


def next_typed(version, lines):
    """The version to type at the next upload of `version`."""
    if not re.fullmatch(r'\d+\.\d+\.\d+', version):
        raise ValueError(f'{version!r} is not a MAJOR.MINOR.PATCH version')
    counts = [n for v, n in uploads(lines) if v == version]
    return f'{version}.{max(counts) + 1 if counts else 1}-beta'


def main(argv):
    if len(argv) not in (2, 3):
        sys.exit(f'usage: {argv[0]} <X.Y.Z> [<log>]')
    log = argv[2] if len(argv) == 3 else LOG
    if not re.fullmatch(r'\d+\.\d+\.\d+', argv[1]):
        sys.exit(f'{argv[0]}: {argv[1]!r} is not a MAJOR.MINOR.PATCH version')
    try:
        # utf-8-sig: an editor's byte-order mark is not part of the first line.
        with open(log, encoding='utf-8-sig') as f:
            print(next_typed(argv[1], f.read().splitlines()))
    except (OSError, ValueError) as e:
        sys.exit(f'{log}: {e}')


if __name__ == '__main__':
    main(sys.argv)
