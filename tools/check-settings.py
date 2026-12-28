#!/usr/bin/env python3
"""Check the Running screen setting's declarations (make check-settings).

    python3 tools/check-settings.py

The watch cannot read a property's declared default, only its value now, so its tests cannot hold the
default to the design. This does, from the resources: the `layout` property is declared in Lite's
properties, which both editions read, at 0, the large layout (design/design.md §8); and both editions'
phone settings list it right after Watch, as the watch's menu does (source/SettingsMenu.mc), with 0 for
large and 1 for packed. Sauna Demo's, which has no Watch, lists it first. Pure Python, no SDK.
"""
import re
import sys

PROPERTIES = 'resources/properties/properties.xml'
SETTINGS = ['lite/resources-base/settings/settings.xml', 'premium/resources-base/settings/settings.xml',
            'demo/resources-base/settings/settings.xml']
# The settings before layout in each: Sauna Demo reads no strap, so it has no Watch (#53).
BEFORE = {'demo/resources-base/settings/settings.xml': []}
fail = []


def ok(cond, msg):
    print(f"  {'OK  ' if cond else 'FAIL'}  {msg}")
    if not cond:
        fail.append(msg)


def read(path):
    with open(path, encoding='utf-8') as f:
        return re.sub(r'<!--.*?-->', '', f.read(), flags=re.S)


declared = re.findall(r'<property\s+id="layout"\s+type="number">\s*(-?\d+)\s*</property>', read(PROPERTIES))
ok(declared == ['0'], f"{PROPERTIES} declares layout once, at 0, the large layout")
for path in SETTINGS:
    body = read(path)
    keys = re.findall(r'propertyKey="@Properties\.(\w+)"', body)
    before = BEFORE.get(path, ['wear'])
    ok(keys[:len(before) + 1] == before + ['layout'],
       f"{path} lists layout " + (f"right after {before[-1]}" if before else "first"))
    block = re.search(r'propertyKey="@Properties\.layout".*?</setting>', body, re.S)
    entries = re.findall(r'<listEntry value="(\d+)">@Strings\.(\w+)</listEntry>', block[0] if block else '')
    ok(entries == [('0', 'LayoutLarge'), ('1', 'LayoutPacked')], f"{path} offers 0 large and 1 packed")
print(f"\n{'ALL CONSISTENT' if not fail else f'{len(fail)} PROBLEM(S)'}\n")
sys.exit(1 if fail else 0)
