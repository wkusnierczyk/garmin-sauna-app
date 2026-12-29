#!/usr/bin/env python3
"""Test tools/check-manifests.py against made-up trees (make test-manifests).

Each case copies the manifests and the jungles into a temporary directory, changes one thing, and
runs the check there: the tree as it is must pass, and each change must fail. The changes are the
ones the check exists for, among them the one it once missed: the capture build's manifest asking
for the recording's permissions, which its comparison with Lite's drops (PR #25's review). The
check runs as make runs it, with the Makefile's BETA_ID as --beta-id, and a manifest carrying the
store beta's id, however it is spelt, or a new manifest carrying it, must fail it (#35). So must
Sauna Demo's (#53) asking for any permission, carrying a store edition's id, or a phone setting that
is not Premium's less Watch and Record as. Premium's capture build's manifest (#9) is held to
Premium's: it must keep the recording's permissions and its own id.

Pure Python, no SDK.
"""
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHECK = os.path.join(ROOT, 'tools', 'check-manifests.py')
RECORDING = '            <iq:uses-permission id="Fit"/>\n            <iq:uses-permission id="FitContributor"/>\n'
SENSOR = '            <iq:uses-permission id="Sensor"/>\n'
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from manifest_id import replace_id  # noqa: E402

# The phone settings the check holds Sauna Demo's to.
SETTINGS = {'premium': 'premium/resources-base/settings/settings.xml', 'demo': 'demo/resources-base/settings/settings.xml'}


def copy_tree(tree):
    for f in glob.glob(os.path.join(ROOT, 'manifest*.xml')) + glob.glob(os.path.join(ROOT, '*.jungle')):
        shutil.copy(f, tree)
    for path in SETTINGS.values():
        os.makedirs(os.path.join(tree, os.path.dirname(path)), exist_ok=True)
        shutil.copy(os.path.join(ROOT, path), os.path.join(tree, path))


# The store beta's id, read from the Makefile, as make check-manifests passes it.
FOUND = re.search(r'^(?:override\s+)?BETA_ID\s*:=\s*(\S+)\s*$', open(os.path.join(ROOT, 'Makefile'), encoding='utf-8').read(), re.M)
if not FOUND:
    sys.exit('test-check-manifests: no BETA_ID := ... in the Makefile')
BETA_ID = FOUND.group(1)


def gains_recording(text):
    return text.replace(SENSOR, RECORDING + SENSOR, 1)


def loses_recording(text):
    return text.replace(RECORDING, '', 1)


def gains_product(text):
    return text.replace('<iq:products>\n', '<iq:products>\n            <iq:product id="venu3"/>\n', 1)


def asks_for_sensor(text):
    return text.replace('<iq:permissions/>', '<iq:permissions>\n' + SENSOR + '        </iq:permissions>', 1)


def lite_id(text):
    return replace_id(text, 'd3db555c-6af8-465c-ba53-743b6abcb315')


def gains_watch(text):
    return text.replace('    <setting propertyKey="@Properties.zoneSource"', '''    <setting propertyKey="@Properties.wear" title="@Strings.SettingWear">
        <settingConfig type="list">
            <listEntry value="0">@Strings.WearWrist</listEntry>
            <listEntry value="1">@Strings.WearStrap</listEntry>
        </settingConfig>
    </setting>
    <setting propertyKey="@Properties.zoneSource"''', 1)


def loses_font(text):
    return re.sub(r'    <setting propertyKey="@Properties.font".*?</setting>\n', '', text, count=1, flags=re.S)


def beta_id(text):
    return replace_id(text, BETA_ID)


def beta_id_spelt_otherwise(text):
    """The beta id as a bundle writes it, upper case for good measure: still the beta's."""
    return replace_id(text, BETA_ID.replace('-', '').upper())


# (what is changed, in which file, how, whether the check must pass). A file that is not in the
# tree is made from manifest-dev.xml. A change that carries the beta id must fail for that reason
# too, not only for the pinned id it replaces.
CASES = [
    ('nothing', None, None, True),
    ("the development build's manifest carries the store beta's id", 'manifest-dev.xml', beta_id, False),
    ("Lite's manifest carries the store beta's id", 'manifest.xml', beta_id, False),
    ("Premium's carries it, spelt as a bundle spells it", 'manifest-premium.xml', beta_id_spelt_otherwise, False),
    ("a new manifest carries the store beta's id", 'manifest-beta.xml', beta_id, False),
    ('the capture manifest asks for Fit and FitContributor', 'manifest-capture.xml', gains_recording, False),
    ("Lite's manifest asks for Fit and FitContributor", 'manifest.xml', gains_recording, False),
    ("Premium's manifest does not ask for them", 'manifest-premium.xml', loses_recording, False),
    ("the development build's does not ask for them", 'manifest-dev.xml', loses_recording, False),
    ('the capture manifest gains a product', 'manifest-capture.xml', gains_product, False),
    ("Premium's capture manifest does not ask for the recording's", 'manifest-capture-premium.xml', loses_recording, False),
    ("Premium's capture manifest gains a product", 'manifest-capture-premium.xml', gains_product, False),
    ("Premium's capture manifest carries Lite's capture id", 'manifest-capture-premium.xml',
     lambda text: replace_id(text, '00000000-0000-4000-8000-000000000001'), False),
    ("Premium's manifest gains a product", 'manifest-premium.xml', gains_product, False),
    ("Sauna Demo's manifest asks for Sensor", 'manifest-demo.xml', asks_for_sensor, False),
    ("Sauna Demo's manifest carries Lite's id", 'manifest-demo.xml', lite_id, False),
    ("Sauna Demo's manifest gains a product", 'manifest-demo.xml', gains_product, False),
    ("Sauna Demo's phone settings gain Watch", SETTINGS['demo'], gains_watch, False),
    ("Sauna Demo's phone settings lose Font", SETTINGS['demo'], loses_font, False),
]

failed = 0
BETA_FAILURE = "FAIL  {path} must not carry the store beta's id"
for what, path, change, passes in CASES:
    with tempfile.TemporaryDirectory() as tree:
        copy_tree(tree)
        if change:
            target = os.path.join(tree, path)
            source = target if os.path.exists(target) else os.path.join(tree, 'manifest-dev.xml')
            before = open(source, encoding='utf-8').read()
            after = change(before)
            if after == before:
                sys.exit(f'test-check-manifests: the change "{what}" changed nothing in {path}')
            open(target, 'w', encoding='utf-8').write(after)
        run = subprocess.run([sys.executable, CHECK, '--beta-id', BETA_ID], cwd=tree, capture_output=True, text=True)
        good = (run.returncode == 0) == passes
        if change in (beta_id, beta_id_spelt_otherwise):
            good = good and BETA_FAILURE.format(path=path) in run.stdout
        failed += not good
        print(f"  {'OK  ' if good else 'FAIL'}  {what}: the check {'passes' if run.returncode == 0 else 'fails'}")
        if not good:
            print(run.stdout)

# And the beta id itself must be one.
with tempfile.TemporaryDirectory() as tree:
    copy_tree(tree)
    run = subprocess.run([sys.executable, CHECK, '--beta-id', 'not-a-uuid'], cwd=tree, capture_output=True, text=True)
    good = run.returncode != 0
    failed += not good
    print(f"  {'OK  ' if good else 'FAIL'}  a beta id that is not a UUID: the check {'passes' if run.returncode == 0 else 'fails'}")

print(f"\n{'ALL AS EXPECTED' if not failed else f'{failed} PROBLEM(S)'}\n")
sys.exit(1 if failed else 0)
