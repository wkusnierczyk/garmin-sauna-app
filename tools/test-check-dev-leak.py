#!/usr/bin/env python3
"""Test tools/check-dev-leak.py on made-up bundles (make test-dev-leak).

The store beta of the development build, Sauna Beta (#35), is told from a store bundle by the id in
the bundle's manifest, never by its file name, and an upload publishes to whichever app that id
names. So each case writes one made-up bundle, a 7-zip archive as monkeyc writes one, with a
manifest carrying an id and a .prg holding strings the way a .prg holds them, and runs the check on
it in a copy of what the check reads: the jungles, the manifests, dev/ and the names' resources.
A beta that passes must hold the development build's strings and its own name; everything else
named or carrying the wrong thing must fail, and a beta must fail without --beta-id.

Writing a 7-zip archive needs libarchive's tar: macOS's tar, or bsdtar on Linux
(libarchive-tools). Pure Python otherwise, no SDK.
"""
import contextlib
import glob
import importlib.util
import io
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHECK = os.path.join(ROOT, 'tools', 'check-dev-leak.py')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from manifest_id import application_id, normal  # noqa: E402

spec = importlib.util.spec_from_file_location('check_dev_leak', CHECK)
leak = importlib.util.module_from_spec(spec)
spec.loader.exec_module(leak)

FOUND = re.search(r'^(?:override\s+)?BETA_ID\s*:=\s*(\S+)\s*$', open(os.path.join(ROOT, 'Makefile'), encoding='utf-8').read(), re.M)
if not FOUND:
    sys.exit('test-check-dev-leak: no BETA_ID := ... in the Makefile')
BETA_ID = FOUND.group(1)


def manifest_id(path):
    return application_id(open(os.path.join(ROOT, path), encoding='utf-8').read())


LITE_ID, PREMIUM_ID = manifest_id('manifest.xml'), manifest_id('manifest-premium.xml')
DEMO_ID = manifest_id('manifest-demo.xml')

# The development build's strings, as the check reads them from the tree.
here = os.getcwd()
os.chdir(ROOT)
try:
    with contextlib.redirect_stdout(io.StringIO()):
        STRINGS = leak.markers()
finally:
    os.chdir(here)
DEV, BETA = leak.DEV_NAME, leak.BETA_NAME
if DEV not in STRINGS:
    sys.exit(f'test-check-dev-leak: the development build\'s name "{DEV}" is not among its strings')
BETA_STRINGS = sorted(set(STRINGS) - {DEV}) + [BETA]
# Strings every build holds, so that no .prg is empty.
COMMON = ['Sauna', 'heart rate']

tar = shutil.which('bsdtar') or shutil.which('tar')
version = subprocess.run([tar, '--version'], capture_output=True, text=True).stdout if tar else ''
if 'libarchive' not in version:
    sys.exit('test-check-dev-leak: needs libarchive\'s tar to write a 7-zip bundle (bsdtar on Linux, libarchive-tools)')

# (what, the bundle's file name, the id in its manifest, the strings in its .prg, --beta-id given,
# whether the check must pass, and optionally the strings of a local SaunaAppDev.prg)
CASES = [
    ('the beta, under the beta id as monkeyc writes it', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID),
     BETA_STRINGS, True, True),
    ('the beta, without --beta-id', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID), BETA_STRINGS, False, False),
    ('the beta still named "Sauna Dev"', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID), STRINGS, True, False),
    ('the beta named "Sauna Beta" but holding "Sauna Dev" too', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID),
     BETA_STRINGS + [DEV], True, False),
    ('the beta named neither "Sauna Beta" nor "Sauna Dev"', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID),
     [s for s in BETA_STRINGS if s != BETA], True, False),
    ('the beta short of a string of the development build', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID),
     [s for s in BETA_STRINGS if s != BETA_STRINGS[0]], True, False),
    ('the beta copied to Lite\'s upload name', 'SaunaApp-0.1.0.iq', normal(BETA_ID), BETA_STRINGS, True, False),
    ('Lite\'s bundle copied to the beta\'s upload name', 'SaunaBeta-0.1.0-beta.iq', normal(LITE_ID), [], True, False),
    ('Lite\'s bundle', 'SaunaApp-0.1.0.iq', normal(LITE_ID), [], True, True),
    ('Premium\'s bundle', 'SaunaAppPremium-0.1.0.iq', normal(PREMIUM_ID), [], True, True),
    ('Lite\'s bundle holding the beta\'s name', 'SaunaApp-0.1.0.iq', normal(LITE_ID), [BETA], True, False),
    ('Premium\'s bundle holding a string of the development build', 'SaunaAppPremium-0.1.0.iq',
     normal(PREMIUM_ID), [STRINGS[0]], True, False),
    # Sauna Demo (#53), a store app of its own, told apart by its id.
    ('Sauna Demo\'s bundle', 'SaunaDemo-0.1.0.iq', normal(DEMO_ID), [], True, True),
    ('Sauna Demo\'s bundle copied to Premium\'s upload name', 'SaunaAppPremium-0.1.0.iq', normal(DEMO_ID), [], True, False),
    ('Lite\'s bundle copied to Sauna Demo\'s upload name', 'SaunaDemo-0.1.0.iq', normal(LITE_ID), [], True, False),
    ('Sauna Demo\'s bundle copied to the beta\'s upload name', 'SaunaBeta-0.1.0-beta.iq', normal(DEMO_ID), [], True, False),
    ('Sauna Demo\'s bundle holding a string of the development build', 'SaunaDemo-0.1.0.iq', normal(DEMO_ID),
     [STRINGS[0]], True, False),
    # With a local SaunaAppDev.prg older than the sources (short of a string): a beta is its own
    # control, so the stale build does not fail it; with no beta, the stale control still fails.
    ('the beta, beside a stale development build', 'SaunaBeta-0.1.0-beta.iq', normal(BETA_ID),
     BETA_STRINGS, True, True, STRINGS[1:]),
    ('Lite\'s bundle, beside a stale development build', 'SaunaApp-0.1.0.iq', normal(LITE_ID), [], True, False,
     STRINGS[1:]),
]


def copy_tree(tree):
    """What the check reads, and nothing it would find as a build: no .prg, no export/."""
    for f in glob.glob(os.path.join(ROOT, '*.jungle')) + glob.glob(os.path.join(ROOT, 'manifest*.xml')):
        shutil.copy(f, tree)
    shutil.copytree(os.path.join(ROOT, 'dev'), os.path.join(tree, 'dev'),
                    ignore=shutil.ignore_patterns('resources-stamp'))
    for path in leak.NAMES:
        os.makedirs(os.path.join(tree, os.path.dirname(path)), exist_ok=True)
        shutil.copy(os.path.join(ROOT, path), os.path.join(tree, path))


def prg(strings):
    """A .prg's bytes holding `strings`, as the check searches them."""
    return b'\xd0\x00\xd0\x0d' + b''.join(leak.records(s)[0] + b'\x00' * 3 for s in COMMON + strings)


def bundle(path, app_id, strings):
    """A 7-zip bundle at `path`: a manifest with `app_id`, and a .prg holding `strings`."""
    with tempfile.TemporaryDirectory() as stage:
        with open(os.path.join(stage, 'manifest.xml'), 'w', encoding='utf-8') as handle:
            handle.write('<?xml version="1.0"?>\n<iq:manifest xmlns:iq="http://www.garmin.com/xml/connectiq" version="3">'
                         f'<iq:application entry="App" id="{app_id}" type="watch-app" version="0.1.0"/></iq:manifest>\n')
        os.makedirs(os.path.join(stage, 'epix2pro47mm'))
        with open(os.path.join(stage, 'epix2pro47mm', 'App.prg'), 'wb') as handle:
            handle.write(prg(strings))
        subprocess.run([tar, '--format', '7zip', '-cf', path, '-C', stage, 'manifest.xml', 'epix2pro47mm'], check=True)


failed = 0
for what, name, app_id, strings, given, passes, *stale in CASES:
    with tempfile.TemporaryDirectory() as tree:
        copy_tree(tree)
        if stale:
            with open(os.path.join(tree, leak.DEV_PRG), 'wb') as handle:
                handle.write(prg(stale[0]))
        os.makedirs(os.path.join(tree, 'export'))
        path = os.path.join('export', name)
        bundle(os.path.join(tree, path), app_id, strings)
        arguments = [sys.executable, CHECK] + (['--beta-id', BETA_ID] if given else []) + [path]
        run = subprocess.run(arguments, cwd=tree, capture_output=True, text=True)
        good = (run.returncode == 0) == passes
        failed += not good
        print(f"  {'OK  ' if good else 'FAIL'}  {what}: the check {'passes' if run.returncode == 0 else 'fails'}")
        if not good:
            print(run.stdout)

print(f"\n{'ALL AS EXPECTED' if not failed else f'{failed} PROBLEM(S)'}\n")
sys.exit(1 if failed else 0)
