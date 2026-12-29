#!/usr/bin/env python3
"""Verify that nothing of the development build is in a store build.

The development build (dev.jungle) has a switch between Lite and Premium and the
instruments the store builds leave out (design/design.md §20.2). None of it may reach the
Lite, the Premium or Sauna Demo's binary (#53: a store app of its own, Premium's screens on
made-up data). Four checks:

  1. The jungles, which need no build: lite.jungle, premium.jungle and demo.jungle exclude the
     (:dev) annotation and name nothing under dev/; dev.jungle excludes (:store) and (:lite), and
     has dev/source on its sourcePath; monkey.jungle, which every build shares, names nothing
     under dev/. Every build excludes exactly its annotations (EXCLUSIONS): every one but the
     demo's (:demo), and the demo the real sensors' (:live) and (:nodemo); and only demo.jungle
     names demo/, so that the made-up person reaches no other build.

  2. The binaries: every store .prg given (or found: SaunaApp.prg,
     SaunaAppPremium.prg, SaunaDemo.prg, and the .prg inside each export/*.iq) is searched for the
     development build's strings. They are read from every file under dev/, so a string
     added there is looked for here: in each .mc file under dev/source but the tests, every
     string constant (the storage keys, the menu labels) and every other string of six
     characters or more (the labels and sublabels, the log lines), and in each .xml file
     under dev/, every string and property id. A .prg holds a string as 0x01, its length in
     two bytes, the text and a zero byte, or inside an array of literals without the 0x01 and
     with the zero byte counted, and those whole records are what is searched for, so that a two-letter storage key cannot match by chance, nor a label match inside a
     longer name.

     SaunaAppDev.prg, when it is there, is the control: it must hold every one of the
     strings, or this check could not have found them in a store build either. When a beta is
     given (and not --require), the beta is the control instead, and SaunaAppDev.prg, which may
     be older than the sources, is not read.

     A bundle whose manifest carries the store beta's id (--beta-id, the Makefile's BETA_ID)
     is the development build's store beta, Sauna Beta (make beta), and is a control too: it
     must hold every string, being the development build, but for its name, which is the
     beta's and not the development build's. The bundle, not its file name, says which it is.
     Every other bundle is a store bundle, searched as a store binary; so without --beta-id a
     beta fails, the safe way round.

  3. The builds' names (AppName), each pinned in NAMES: every build on the owner's watch says
     what it is (the playbook's reference/testing.md). So a store binary holds neither the
     development build's name nor the beta's, the development build not the beta's, and the
     beta its own and not the development build's.

  4. The bundles' names against their ids, since the name is what the owner picks the file
     to upload by, and an upload publishes at once: a name ending -beta.iq must carry the
     beta id (so without --beta-id it fails); SaunaApp-<version>.iq must carry
     manifest.xml's id, SaunaAppPremium-<version>.iq manifest-premium.xml's and
     SaunaDemo-<version>.iq manifest-demo.xml's, so Sauna Demo is told apart by its id; any
     other name, and any other id (the development build's tracked one among them), fails.
     make export cannot produce a mismatch; a copy, a rename or a stale file
     can. The ids are read by tools/manifest_id.py and compared as the bundle writes them.

With --require, a missing Lite, Premium, Sauna Demo or development .prg fails the check (make
check-store, which builds the four first). Without it, what is there is checked and what
is missing is named (make check, which needs no SDK).

Pure Python, no SDK.
"""
import glob
import re
import os
import shutil
import struct
import subprocess
import sys
import tempfile

from manifest_id import application_id, normal

STORE = {'lite.jungle': 'SaunaApp.prg', 'premium.jungle': 'SaunaAppPremium.prg', 'demo.jungle': 'SaunaDemo.prg'}
DEV_PRG = 'SaunaAppDev.prg'
# A string that is not a named constant is looked for from this length on: shorter ones
# (" @", "cur") are fragments a store build may well hold for reasons of its own.
MIN_LENGTH = 6
# The fewest strings the sources must yield, or the parsing is taken to be broken. Raise it as
# the development build grows.
MIN_MARKERS = 10

# Each build's name, from the resource that holds it. The store beta's is in no file here:
# tools/export-beta.sh writes it into a copy of the tree, in the development build's place.
NAMES = {'resources/strings/strings.xml': 'Sauna',
         'premium/resources-base/strings/strings.xml': 'Sauna Premium',
         'dev/resources-base/strings/strings.xml': 'Sauna Dev',
         'demo/resources-base/strings/strings.xml': 'Sauna Demo'}
DEV_NAME = NAMES['dev/resources-base/strings/strings.xml']
BETA_NAME = 'Sauna Beta'

# Strings of the development build that a store build may hold too, each with its reason.
ALLOWED = {}
# Entries of ALLOWED that hold only while a string resource outside dev/ has exactly that text.
ALLOWED_WHILE_RESOURCE = set()

fail = []


def check(ok, message):
    print(('  OK    ' if ok else '  FAIL  ') + message)
    if not ok:
        fail.append(message)


def setting(text, key):
    """The right-hand sides of every assignment to `key` in a jungle, comments dropped."""
    lines = [line.split('#', 1)[0] for line in text.splitlines()]
    return [line.split('=', 1)[1].strip() for line in lines if re.match(r'\s*' + re.escape(key) + r'\s*=', line)]


# What each build leaves out, exactly: an exclusion lost or swapped compiles the wrong edition, or the
# replay's made-up heart rate, and everything still builds. The development build has what Premium
# has, (:premium) declarations included, and leaves out what only the store builds have.
EXCLUSIONS = {'lite.jungle': {'premium', 'dev', 'demo'}, 'premium.jungle': {'lite', 'dev', 'demo'},
              'dev.jungle': {'lite', 'store', 'demo'}, 'replay.jungle': {'live'},
              'capture.jungle': {'premium', 'dev', 'demo'}, 'capture-premium.jungle': {'lite', 'dev', 'demo'},
              'monkey.jungle': set(),
              'demo.jungle': {'lite', 'dev', 'live', 'nodemo'}}
# The folders of the builds that are never released, which no store build may name.
PRIVATE = ('dev', 'replay', 'capture')


def check_exclusions():
    for name, want in EXCLUSIONS.items():
        got = {a for v in setting(open(name).read(), 'base.excludeAnnotations') for a in v.split(';')}
        got -= {'$(base.excludeAnnotations)', ''}
        check(got == want, f'{name} must exclude exactly {sorted(want)}' + ('' if got == want else f', not {sorted(got)}'))
    for name in ('monkey.jungle', *STORE):
        values = [p for line in open(name).read().splitlines() if re.match(r'\s*\w+\.(source|resource)Path\s*=', line)
                  for p in line.split('#', 1)[0].split('=', 1)[1].split(';')]
        named = sorted({p.strip().split('/')[0] for p in values} & set(PRIVATE))
        check(not named, f'{name} must name nothing under {", ".join(PRIVATE)}' + (f': {named}' if named else ''))
    # The made-up person is Sauna Demo's alone.
    for name in sorted(set(EXCLUSIONS) - {'demo.jungle'}):
        code = '\n'.join(line.split('#', 1)[0] for line in open(name).read().splitlines())
        check('demo/' not in code, f'{name} must name nothing under demo/, which is Sauna Demo\'s')


def check_jungles():
    print('The jungles:')
    check_exclusions()
    for name in STORE:
        text = open(name).read()
        code = '\n'.join(line.split('#', 1)[0] for line in text.splitlines())
        excluded = ';'.join(setting(text, 'base.excludeAnnotations')).split(';')
        check('dev' in excluded, f'{name} must exclude the dev annotation')
        check('store' not in excluded, f'{name} must not exclude the store annotation')
        check('dev/' not in code and 'dev.jungle' not in code, f'{name} must name nothing under dev/')
    shared = '\n'.join(line.split('#', 1)[0] for line in open('monkey.jungle').read().splitlines())
    check('dev/' not in shared, 'monkey.jungle must name nothing under dev/')
    dev = open('dev.jungle').read()
    excluded = ';'.join(setting(dev, 'base.excludeAnnotations')).split(';')
    check('store' in excluded, 'dev.jungle must exclude the store annotation')
    check('dev' not in excluded, 'dev.jungle must not exclude the dev annotation')
    check(any('dev/source' in value.split(';') for value in setting(dev, 'base.sourcePath')),
          'dev.jungle must have dev/source on its sourcePath')


def check_names():
    print('The names:')
    for path, want in NAMES.items():
        text = re.sub(r'<!--.*?-->', '', open(path, encoding='utf-8').read(), flags=re.S)
        got = re.findall(r'<string\s+id="AppName"\s*>([^<]*)</string>', text)
        check(got == [want], f'{path} must name its build "{want}"' + ('' if got == [want] else f', not {got}'))


def markers():
    found = set()
    sources = [p for p in sorted(glob.glob('dev/source/**/*.mc', recursive=True)) if '/tests/' not in p]
    for path in sources:
        code = '\n'.join(re.sub(r'//.*', '', line) for line in open(path).read().splitlines())
        found.update(re.findall(r'^\s*const\s+\w+\s*=\s*"([^"\\]+)"\s*;', code, re.M))
        found.update(s for s in re.findall(r'"([^"\\]*)"', code) if len(s) >= MIN_LENGTH)
    # Not the build stamp, which make writes into dev/resources-stamp before a development
    # build: its version and commit are every edition's, on their About pages.
    resources = sorted(p for p in glob.glob('dev/**/*.xml', recursive=True)
                       if not p.startswith('dev/resources-stamp/'))
    for path in resources:
        text = re.sub(r'<!--.*?-->', '', open(path).read(), flags=re.S)
        found.update(re.findall(r'<string\s+id="[^"]*"\s*>([^<]+)</string>', text))
        found.update(re.findall(r'<property\s+id="([^"]+)"', text))
    check(len(resources) >= 2, 'dev/ must hold the development build\'s resources')
    return sorted(found - set(ALLOWED))


def records(text):
    """The ways a .prg holds a string: in the string table, and inside an array of literals, where
    the length counts the zero byte (read from SDK 9.3.0's output)."""
    data = text.encode('utf-8')
    return (b'\x01' + struct.pack('>H', len(data)) + data + b'\x00',
            struct.pack('>H', len(data) + 1) + data + b'\x00')


def present(binary, strings):
    return [s for s in strings if any(r in binary for r in records(s))]


# The store bundles' names, as make export writes them, and the manifest whose id each must carry.
STORE_BUNDLES = {'SaunaApp': 'manifest.xml', 'SaunaAppPremium': 'manifest-premium.xml', 'SaunaDemo': 'manifest-demo.xml'}
STORE_NAME_RE = re.compile(r'^(' + '|'.join(STORE_BUNDLES) + r')-\d+\.\d+\.\d+\.iq$')


def store_ids():
    """{app: its tracked manifest's id} for the store editions."""
    out = {}
    for app, manifest in STORE_BUNDLES.items():
        with open(manifest, encoding='utf-8') as handle:
            out[app] = application_id(handle.read())
    return out


def name_problem(path, bundle_id, ids, beta_id):
    """Why the bundle `path`, whose manifest carries `bundle_id`, is misnamed, or None.

    `ids` is store_ids(); `beta_id` the beta's id, or None when it was not given."""
    name = os.path.basename(path)
    if not bundle_id:
        return f'{path} must carry an application id'
    if name.endswith('-beta.iq'):
        if not beta_id:
            return f'{path} is named as a beta, and no --beta-id was given to check it against'
        if normal(bundle_id) != normal(beta_id):
            return f'{path} is named as a beta but carries id {bundle_id}, not the beta\'s {beta_id}'
        return None
    store = STORE_NAME_RE.match(name)
    if not store:
        return (f'{path} must be named as make export names a bundle: '
                + ', '.join(f'{app}-<version>.iq' for app in STORE_BUNDLES) + ' or <app>-<version>-beta.iq')
    app = store.group(1)
    if normal(bundle_id) != normal(ids.get(app)):
        return f'{path} is named as {app} but carries id {bundle_id}, not {STORE_BUNDLES[app]}\'s {ids.get(app)}'
    return None


def bundle_binaries(path):
    """(application id, [(label, bytes) for each .prg]) of the bundle `path`, or None when
    the bundle cannot be read.

    An .iq is a 7-zip archive, not a zip (#12: Python's zipfile refuses it), and Python
    has no reader for one. libarchive's tar does: macOS's tar is it, and on Linux it is
    bsdtar (apt-get install libarchive-tools), where GNU tar cannot."""
    tar = shutil.which('bsdtar') or shutil.which('tar')
    if not tar:
        return None
    with tempfile.TemporaryDirectory() as directory:
        done = subprocess.run([tar, '-xf', path, '-C', directory], capture_output=True, check=False)
        if done.returncode != 0:
            return None
        manifest = os.path.join(directory, 'manifest.xml')
        if not os.path.isfile(manifest):
            return None
        with open(manifest, encoding='utf-8') as handle:
            found = application_id(handle.read())
        out = []
        for folder, _, names in sorted(os.walk(directory)):
            for name in sorted(names):
                if name.endswith('.prg'):
                    member = os.path.relpath(os.path.join(folder, name), directory)
                    with open(os.path.join(folder, name), 'rb') as handle:
                        out.append((f'{path}:{member}', handle.read()))
        return found, out


def store_binaries(arguments, beta_id):
    """(store, betas): (label, bytes) for each store binary to search, and for each .prg of
    a bundle under the beta id, which must hold every string instead."""
    out, betas = [], []
    ids = store_ids()
    paths = arguments or [p for p in STORE.values() if glob.glob(p)] + sorted(glob.glob('export/*.iq'))
    for path in paths:
        if path.endswith('.iq'):
            read = bundle_binaries(path)
            inside = read[1] if read else None
            check(bool(inside), f'{path} must be readable and hold its .prg files (an .iq is a 7-zip '
                  'archive: this needs libarchive\'s tar, which is macOS\'s tar, and bsdtar on Linux)')
            if read:
                problem = name_problem(path, read[0], ids, beta_id)
                check(not problem, problem or f'{path} is named for the app whose id it carries, {read[0]}')
            if read and beta_id and normal(read[0]) == normal(beta_id):
                print(f'  --    {path} is under the beta id {beta_id}: the development build\'s store beta')
                betas += inside or []
            else:
                out += inside or []
        else:
            out.append((path, open(path, 'rb').read()))
    return out, betas


def check_allowed():
    print('The allowances:')
    texts = set()
    paths = sorted(set(glob.glob('resources*/**/*.xml', recursive=True) + glob.glob('lite/**/*.xml', recursive=True)
                       + glob.glob('premium/**/*.xml', recursive=True) + glob.glob('demo/**/*.xml', recursive=True)))
    for path in paths:
        text = re.sub(r'<!--.*?-->', '', open(path, encoding='utf-8').read(), flags=re.S)
        texts.update(re.findall(r'<string\s+id="[^"]*"\s*>([^<]+)</string>', text))
    for entry in sorted(ALLOWED_WHILE_RESOURCE):
        held = entry in texts
        check(held, f'ALLOWED entry {entry!r} must be the text of a string resource outside dev/'
              + ('' if held else ': ALLOWED entry stale'))


def check_binaries(arguments, require, beta_id):
    strings = markers()
    print(f'The binaries, for {len(strings)} strings of the development build:')
    check(len(strings) >= MIN_MARKERS, f'the sources must yield the development build\'s strings (storage keys, menu labels; '
          f'{MIN_MARKERS} at least)')

    binaries, betas = store_binaries(arguments, beta_id)
    if betas and not require:
        # A beta given is its own control, built from these sources; a local development build
        # may be older than they are.
        print(f'  --    the beta is the control: {DEV_PRG} is not read.')
    elif glob.glob(DEV_PRG):
        binary = open(DEV_PRG, 'rb').read()
        held = present(binary, strings)
        missing = sorted(set(strings) - set(held))
        check(not missing, f'{DEV_PRG}, the control, must hold every one of them'
              + (f' (not found: {", ".join(missing)})' if missing else ''))
        check(not present(binary, [BETA_NAME]), f'{DEV_PRG} must not be named "{BETA_NAME}", the store beta\'s name')
    else:
        check(not require, f'{DEV_PRG} must be there as the control (make build EDITION=dev)')

    # The beta is the development build under another name: every string but that name.
    wanted = sorted(set(strings) - {DEV_NAME})
    for label, binary in betas:
        missing = sorted(set(wanted) - set(present(binary, wanted)))
        check(not missing, f'{label}, the store beta of the development build, must hold every one of them but its name'
              + (f' (not found: {", ".join(missing)})' if missing else ''))
        check(bool(present(binary, [BETA_NAME])) and not present(binary, [DEV_NAME]),
              f'{label} must be named "{BETA_NAME}", not "{DEV_NAME}"')
    if not arguments:
        for name, prg in STORE.items():
            if not glob.glob(prg):
                check(not require, f'{prg} must be there to be checked (make build EDITION={name.split(".")[0]})')
    for label, binary in binaries:
        held = present(binary, strings + [BETA_NAME])
        check(not held, f'{label} must hold none of them, nor the beta\'s name' + (f' (found: {", ".join(held)})' if held else ''))
    if not binaries and not betas:
        print('  --    no store binary here: only the jungles were checked.')


def main():
    arguments, require, beta_id = [], False, None
    rest = sys.argv[1:]
    while rest:
        argument = rest.pop(0)
        if argument == '--require':
            require = True
        elif argument == '--beta-id' and rest:
            beta_id = rest.pop(0)
        elif argument.startswith('--beta-id='):
            beta_id = argument.split('=', 1)[1]
        elif argument.startswith('--'):
            print(f'usage: {sys.argv[0]} [--require] [--beta-id UUID] [store .prg or .iq ...]')
            return 2
        else:
            arguments.append(argument)
    check_jungles()
    check_names()
    check_allowed()
    check_binaries(arguments, require, beta_id)
    if fail:
        print(f'\n{len(fail)} check(s) failed: something of the development build is, or could be, in a store build,'
              ' or a beta bundle is stale or wrong (rebuild it with make beta, or delete it).')
        return 1
    print('\nNothing of the development build is in a store build.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
