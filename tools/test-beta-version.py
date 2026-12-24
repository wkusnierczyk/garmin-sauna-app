#!/usr/bin/env python3
"""Test tools/beta_version.py (make test-beta-version, #39): the next typed version of the store
beta from a made-up log, and the log's own lines, which must fail when they could give a wrong one.

Pure Python, no SDK.
"""
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from beta_version import next_typed  # noqa: E402

# (what, the version, the log's lines, the next typed version, or None when it must fail)
CASES = [
    ('an empty log', '0.1.0', [], '0.1.0.1-beta'),
    ('only comments and blank lines', '0.1.0', ['# a comment', '', '   '], '0.1.0.1-beta'),
    ('a bare X.Y.Z-beta counts as 0', '0.1.0', ['0.1.0-beta  79c1dfe'], '0.1.0.1-beta'),
    ('the count goes on', '0.1.0', ['0.1.0-beta  79c1dfe', '0.1.0.1-beta  41c1864'], '0.1.0.2-beta'),
    ('the highest, whatever the order', '0.1.0', ['0.1.0.3-beta a', '0.1.0.1-beta b'], '0.1.0.4-beta'),
    ('a two-digit count', '0.1.0', ['0.1.0.9-beta a', '0.1.0.10-beta b'], '0.1.0.11-beta'),
    ('another version does not count', '0.1.1', ['0.1.0-beta a', '0.1.0.1-beta b'], '0.1.1.1-beta'),
    ('a version that only starts the same does not count', '0.1.1', ['0.1.10.4-beta a'], '0.1.1.1-beta'),
    ('a trailing comment', '0.1.0', ['0.1.0.1-beta  41c1864  # the new cover'], '0.1.0.2-beta'),
    ('the commit is optional', '0.1.0', ['0.1.0.1-beta'], '0.1.0.2-beta'),
    ('a line that is not a beta version', '0.1.0', ['0.1.0  79c1dfe'], None),
    ('a demo\'s version', '0.1.0', ['0.1.0-demo  79c1dfe'], None),
    ('a count of 0 written out', '0.1.0', ['0.1.0.0-beta  79c1dfe'], None),
    ('a version logged twice', '0.1.0', ['0.1.0.1-beta a', '0.1.0.1-beta b'], None),
    ('a version that is not X.Y.Z', '0.1', [], None),
]


def run():
    failed = 0
    for what, version, lines, expected in CASES:
        try:
            got = next_typed(version, lines)
        except ValueError as e:
            got = None
            reason = str(e)
        ok = got == expected
        failed += not ok
        shown = got if got else f'fails ({reason})'
        print(f'  {"OK  " if ok else "FAIL"} {what}: {shown}')
    # The tracked log as make beta reads it: it must parse, and give a version.
    log = os.path.join(ROOT, 'store', 'beta', 'uploads.txt')
    result = subprocess.run([sys.executable, os.path.join(ROOT, 'tools', 'beta_version.py'), '0.1.0', log],
                            capture_output=True, text=True)
    ok = result.returncode == 0 and result.stdout.strip().endswith('-beta')
    failed += not ok
    print(f'  {"OK  " if ok else "FAIL"} the tracked log: {result.stdout.strip() or result.stderr.strip()}')
    # A log an editor saved with a byte-order mark reads as without one.
    with tempfile.TemporaryDirectory() as work:
        bom = os.path.join(work, 'uploads.txt')
        with open(bom, 'w', encoding='utf-8-sig') as f:
            f.write('0.1.0-beta  79c1dfe\n')
        result = subprocess.run([sys.executable, os.path.join(ROOT, 'tools', 'beta_version.py'), '0.1.0', bom],
                                capture_output=True, text=True)
    ok = result.stdout.strip() == '0.1.0.1-beta'
    failed += not ok
    print(f'  {"OK  " if ok else "FAIL"} a log with a byte-order mark: {result.stdout.strip() or result.stderr.strip()}')
    total = len(CASES) + 2
    print(f'{total - failed} of {total} passed.' if failed else f'All {total} passed.')
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(run())
