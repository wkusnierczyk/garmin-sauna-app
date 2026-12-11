#!/usr/bin/env python3
"""Check, or write, monkey.jungle's generated MIP palette mapping.

    python3 tools/mip-jungle.py            (make check-mip: exits 1 if the mapping is not current)
    python3 tools/mip-jungle.py --write    (make mip: rewrite the mapping)
    python3 tools/mip-jungle.py --palettes (make check-palettes: the colours; needs no device definitions)

A 64-colour MIP screen draws each channel in one of four levels and blends no alpha, so the app draws
there with its own palette, resources-mip/palette, which overrides resources/palette's (source/Palette.mc),
each a list of the same colours. Which products those are is in each one's device definition: pixelFormat ARGB2222 (or, with
no pixelFormat, 8 bits a pixel and no alpha blending). This writes one resourcePath line per such product in manifest.xml into
monkey.jungle, between the markers below, as the launcher icon mapping is written (and after it), so
the choice is made at build time and a product added to the manifest is caught here, not on the
watch. Every build's manifest lists the same products (make check-manifests), and each edition's jungle layers
over monkey.jungle, so the one mapping serves all three.

Needs nothing but Python 3 and the device definitions the SDK manager downloads (tools/ci-devices.py
finds them: macOS's, then Linux's, or CIQ_DEVICES).
"""
import importlib.util
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location('ci_devices', REPO / 'tools' / 'ci-devices.py')
ci = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ci)

BEGIN = '# BEGIN generated MIP palette mapping -- tools/mip-jungle.py'
END = '# END generated MIP palette mapping'
FOLDER = 'resources-mip'


def is_mip(definition):
    """Whether a device definition (its compiler.json) is a 64-colour screen: pixelFormat ARGB2222, or
    with none named, 8 bits a pixel and no alpha blending. Not every screen without alpha blending: the
    1-bit Instincts, the 4-bit Forerunners and a 16-bit LCD have none either, and the 64-colour palette
    is not theirs (a product of those would need its own resource path, for the solid box alone)."""
    if 'pixelFormat' in definition:
        return definition['pixelFormat'] == 'ARGB2222'
    return definition.get('bitsPerPixel') == 8 and definition.get('alphaBlendingSupport') is False


def mip_products(root, ids):
    """The products among ids whose definition is MIP, sorted; exits naming any undefined product."""
    missing = [p for p in ids if ci.definition(root, p) is None]
    if missing:
        sys.exit(f'the manifest names products with no device definition under\n  {root}\n  {", ".join(missing)}')
    return sorted(p for p in ids if is_mip(ci.definition(root, p)))


def block(products):
    """The mapping, markers included, as lines."""
    lines = [BEGIN,
             '# The products whose device definition draws in ARGB2222 (64 colours).',
             '# Regenerate with: make mip']
    lines += [f'{p}.resourcePath = $({p}.resourcePath);{FOLDER}' for p in products]
    return lines + [END]


def replaced(text, products):
    """text with its mapping replaced by the current one, or the mapping appended if it has none."""
    lines = text.splitlines()
    new = block(products)
    if BEGIN in lines:
        if END not in lines[lines.index(BEGIN):]:
            sys.exit(f'monkey.jungle has "{BEGIN}" and no "{END}" after it')
        b = lines.index(BEGIN)
        e = lines.index(END, b)
        lines[b:e + 1] = new
    else:
        lines += [''] + new
    return '\n'.join(lines) + '\n'


def palette_problems():
    """What is wrong with the two palettes: the app takes each colour by name and ends if one is
    missing, and a MIP colour must be one of the 64, or the screen picks another."""
    full = json.loads((REPO / 'resources/palette/palette.json').read_text())
    mip = json.loads((REPO / FOLDER / 'palette/palette.json').read_text())
    used = set(re.findall(r'named\("(\w+)"\)', (REPO / 'source/Palette.mc').read_text()))
    out = []
    for path, colours in (('resources/palette', full), (f'{FOLDER}/palette', mip)):
        if set(colours) != used:
            out.append(f'{path}: not the colours source/Palette.mc takes: {sorted(set(colours) ^ used)}')
        out += [f'{path}: {n} is {c!r}, not six hex digits' for n, c in colours.items()
                if not re.fullmatch('[0-9A-F]{6}', str(c))]
    out += [f'{FOLDER}/palette: {n} is {c}, which a 64-colour screen does not have' for n, c in mip.items()
            if not re.fullmatch('(00|55|AA|FF){3}', str(c))]
    return out


def main(argv):
    if '--palettes' in argv[1:]:
        problems = palette_problems()
        for p in problems:
            print(f'  FAIL  {p}')
        if not problems:
            print('  OK    both palettes have the colours the app takes, and the MIP one only colours of the 64')
        return 1 if problems else 0
    write = '--write' in argv[1:]
    jungle = REPO / 'monkey.jungle'
    text = jungle.read_text()
    want = replaced(text, mip_products(ci.devices_dir(), ci.products(REPO / 'manifest.xml')))
    if want == text:
        print('monkey.jungle: the MIP palette mapping is current.')
        return 0
    if write:
        jungle.write_text(want)
        print('monkey.jungle: the MIP palette mapping written.')
        return 0
    print('monkey.jungle: the MIP palette mapping is not current. Regenerate it with: make mip', file=sys.stderr)
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
