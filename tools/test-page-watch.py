#!/usr/bin/env python3
"""Test tools/page-watch.py (make test-page-watch, #73): its check must pass on the simulator's own
copy and fail on every way the two can part, and the generator must refuse a simulator it no longer
fits rather than write a copy that differs from it unseen.

Pure Python, no SDK.
"""
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.join(ROOT, 'tools', 'page-watch.py')
SIM = os.path.join(ROOT, 'design', 'simulations', 'watch.html')


def tool(*args):
    return subprocess.run([sys.executable, TOOL, *args], capture_output=True, text=True)


def edited(work, name, old, new):
    """A copy of the simulator with one change."""
    with open(SIM, encoding='utf-8') as f:
        text = f.read()
    if old not in text:
        raise SystemExit(f'test-page-watch: the simulator has no {old!r} to change')
    path = os.path.join(work, name)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text.replace(old, new, 1))
    return path


def run():
    failed = 0

    def report(what, ok, result):
        nonlocal failed
        failed += not ok
        said = (result.stdout + result.stderr).strip().splitlines()
        print(f'  {"OK  " if ok else "FAIL"} {what}: {said[-1] if said else ""}')

    with tempfile.TemporaryDirectory() as work:
        out = os.path.join(work, 'sauna-watch.js')
        report('the tracked copy is the simulator\'s', tool('--check').returncode == 0, tool('--check'))
        r = tool('--out', out)
        report('it writes a copy', r.returncode == 0 and os.path.exists(out), r)
        r = tool('--check', '--out', out)
        report('the copy it wrote passes', r.returncode == 0, r)
        # The simulator changes, the copy does not: the check fails.
        sim = edited(work, 'changed.html', 'const AUTO_PAGE_MS = 6000;', 'const AUTO_PAGE_MS = 5000;')
        r = tool('--check', '--source', sim, '--out', out)
        report('a changed simulator fails the check', r.returncode != 0, r)
        # The copy changes, the simulator does not: the check fails.
        hand = os.path.join(work, 'hand.js')
        shutil.copy(out, hand)
        with open(hand, 'a', encoding='utf-8') as f:
            f.write('// edited by hand\n')
        r = tool('--check', '--out', hand)
        report('an edited copy fails the check', r.returncode != 0, r)
        r = tool('--check', '--out', os.path.join(work, 'missing.js'))
        report('a missing copy fails the check', r.returncode != 0, r)
        # A substitution that no longer matches stops the generator, and it writes nothing.
        sim = edited(work, 'label.html', '<label for="ed-lite">Lite, free</label>', '<label for="ed-lite">Free</label>')
        gone = os.path.join(work, 'none.js')
        r = tool('--source', sim, '--out', gone)
        report('a substitution that no longer matches stops it', r.returncode != 0 and not os.path.exists(gone), r)
    print('test-page-watch: ' + ('all passed' if not failed else f'{failed} failed'))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(run())
