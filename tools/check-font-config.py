#!/usr/bin/env python3
"""Check that the bitmap fonts agree with their configuration, the manifest and docs/fonts.md.

    python3 tools/check-font-config.py              (make check-fonts)
    python3 tools/check-font-config.py --write      (make fonts: record the hashes, copy the table)

The sources of truth are resources/fonts/resolutions.json (the reference resolution and the
targets), resources/fonts/fonts.xml (each font's size at the reference, in its .fnt filename) and
resources/fonts/charsets.json (each font's glyphs). garmin-font-scaler derives the rest. This script
derives what that must be and checks it, never the reverse. It also holds:

  - every character of the strings and the built-in programs to the label fonts' glyphs: a glyph a
    font lacks draws nothing, and nothing else says so;
  - the number fonts to one advance, so that digits never shift (design/design.md §5.7);
  - every glyph to its cell: ttf2bmp spills ink left of a glyph's origin into the gap before it;
  - the typefaces and every bitmap to the SHA-256 hashes make fonts records in fonts.sha256;
  - every product in manifest.xml to a family with fonts, where the SDK's device definitions are
    present: a product without one compiles with the reference's bitmaps, and nothing else says so.

Adapted from the watch faces'. Pure Python, no SDK, no font tools.
"""
import glob
import hashlib
import json
import os
import re
import struct
import sys
import zlib

LABEL, NUMBER = 'BarlowSemiCondensed-SemiBold', 'Inconsolata-Bold'
LICENCES = {LABEL: 'OFL-BarlowSemiCondensed.txt', NUMBER: 'OFL-Inconsolata.txt'}
CIQ_SHAPES = {'round', 'semiround', 'rectangle', 'semioctagon'}
DEVICE_DIRS = ['~/Library/Application Support/Garmin/ConnectIQ/Devices', '~/.Garmin/ConnectIQ/Devices']
HASHES = 'fonts.sha256'
PAGE = 'docs/fonts.md'
START, END = '<!-- fonts.md: start -->', '<!-- fonts.md: end -->'
FONT_RE = re.compile(r'<font\s+id="(\w+)"\s+filename="([^"]+)-(\d+)\.fnt"')
WRITE = '--write' in sys.argv[1:]

fail = []


def ok(cond, msg):
    print(f"  {'OK  ' if cond else 'FAIL'}  {msg}")
    if not cond:
        fail.append(msg)


def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def sha(path):
    with open(path, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def png_alpha(path):
    """Rows of alpha values from an 8-bit RGBA PNG, the format ttf2bmp writes."""
    data = open(path, 'rb').read()
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        sys.exit(f"{path}: not a PNG. A Git LFS pointer? Run: git lfs install && git lfs pull")
    pos, idat, width = 8, b'', 0
    while pos < len(data):
        n, kind = struct.unpack('>I4s', data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b'IHDR':
            width, _, depth, colour = struct.unpack('>IIBB', body[:10])
            if (depth, colour) != (8, 6):
                sys.exit(f"{path}: not 8-bit RGBA")
        elif kind == b'IDAT':
            idat += body
        pos += 12 + n
    raw, stride, rows, prev, at = zlib.decompress(idat), width * 4, [], bytearray(width * 4), 0
    while at < len(raw):
        kind, line = raw[at], bytearray(raw[at + 1:at + 1 + stride])
        at += 1 + stride
        for x in range(stride):
            a = line[x - 4] if x >= 4 else 0
            b, c = prev[x], (prev[x - 4] if x >= 4 else 0)
            if kind == 1:
                p = a
            elif kind == 2:
                p = b
            elif kind == 3:
                p = (a + b) // 2
            elif kind == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                p = a if pa <= pb and pa <= pc else b if pb <= pc else c
            else:
                p = 0
            line[x] = (line[x] + p) & 255
        rows.append([line[x] for x in range(3, stride, 4)])
        prev = line
    return rows


CHAR_RE = re.compile(r'^char id=(\d+)\s+x=(\d+)\s+y=(\d+)\s+width=(\d+)\s+height=(\d+).*?xadvance=(-?\d+)', re.M)


def glyphs(path):
    return {chr(int(m[0])): tuple(map(int, m[1:])) for m in CHAR_RE.findall(read(path))}


def spills(path, chars, gap=3):
    """The glyphs with ink in the gap columns after their cell (the watch draws the next column too)."""
    alpha = png_alpha(path[:-4] + '.png')
    width = len(alpha[0])
    return [c for c, (x, y, w, h, _) in chars.items()
            if any(x + w + d < width and alpha[y + r][x + w + d] for d in range(gap) for r in range(h))]


print("\nCONFIGURATION")
res = json.loads(read('resources/fonts/resolutions.json'))
ref = res['reference']
rw = ref['resolution'][0]
targets = [(t['resolution'][0], t['resolution'][1], t['shape']) for t in res['targets']]
fonts = {i: (f, int(s)) for i, f, s in FONT_RE.findall(read('resources/fonts/fonts.xml'))}
charsets = {c['fontId']: c['fontCharset'] for c in json.loads(read('resources/fonts/charsets.json'))}
ok((rw, ref['resolution'][1], ref['shape']) in targets, f"the reference, {rw}x{rw}, is one of the targets")
ok(all(s in CIQ_SHAPES for _, _, s in targets), "every shape is spelt as Connect IQ spells it")
ok(set(fonts) == set(charsets) and fonts != {}, "charsets.json has an entry for every font in fonts.xml, and no other")
ok(all(f in LICENCES for f, _ in fonts.values()), f"every font is {LABEL} or {NUMBER}")
for face, licence in LICENCES.items():
    ok(os.path.exists(f'resources/fonts/{face}.ttf') and os.path.exists(f'resources/fonts/{licence}'),
       f"{face}.ttf and its licence are in resources/fonts")

print("\nTEXT")
labels = {i for i, (f, _) in fonts.items() if f == LABEL}
have = set.intersection(*(set(charsets[i]) for i in labels))
used = set()
for path in glob.glob('resources/strings/*.xml') + glob.glob('*/resources-base/strings/*.xml'):
    body = re.sub(r'<!--.*?-->', '', read(path), flags=re.S)
    for s in re.findall(r'<string\s+id="[^"]*"\s*>([^<]*)</string>', body):
        used |= set(re.sub(r'\$\d\$', '', s).replace('\\n', '').replace('&amp;', '&'))
for path in glob.glob('programs/*.json'):
    program = json.loads(read(path))
    used |= set(program['name']) | {c for s in program['steps'] for c in s['label']}
used |= set('0123456789°C ·′:')
ok(used <= have, "the label fonts have every character of the strings and the programs"
   + ('' if used <= have else f": missing {sorted(used - have)}"))

print("\nBITMAPS")
dirs = {f'resources-{s}-{w}x{h}/fonts': (w, h) for w, h, s in targets}
found = {d + '/fonts' for d in glob.glob('resources-round-*') + glob.glob('resources-rectangle-*')}
ok(found == set(dirs), "the resources-<family> directories are exactly the targets"
   + ('' if found == set(dirs) else f": {sorted(found ^ set(dirs))}"))
hashed = [f'resources/fonts/{f}' for f in sorted(os.listdir('resources/fonts')) if f.endswith(('.ttf', '.txt'))]
for d, (w, h) in [('resources/fonts', (rw, rw))] + sorted(dirs.items()):
    wrong = []
    if not os.path.exists(f'{d}/fonts.xml'):
        ok(False, f"{d}/fonts.xml is missing: run make fonts")
        continue
    here = {i: (f, int(s)) for i, f, s in FONT_RE.findall(read(f'{d}/fonts.xml'))}
    files = set()
    for i, (face, size) in fonts.items():
        want = int(size * min(w, h) / rw + 0.5)
        if here.get(i, (None, 0))[0] != face or abs(here[i][1] - want) > 1:
            wrong.append(f'{i} is {here.get(i)}, not {face} at {want}')
            continue
        path = f'{d}/{face}-{here[i][1]}.fnt'
        files |= {path, path[:-4] + '.png'}
        if not os.path.exists(path):
            wrong.append(f'{path} is missing')
            continue
        chars = glyphs(path)
        if set(chars) != set(charsets[i]):
            wrong.append(f'{i} has other glyphs than charsets.json: {sorted(set(chars) ^ set(charsets[i]))}')
        if face == NUMBER and len({c[4] for c in chars.values()}) != 1:
            wrong.append(f'{i} has more than one advance')
        if spills(path, chars):
            wrong.append(f'{i} spills ink after {spills(path, chars)}')
    on_disk = {f'{d}/{f}' for f in os.listdir(d) if f.endswith(('.fnt', '.png'))}
    if on_disk - files:
        wrong.append(f'bitmaps no font names: {sorted(on_disk - files)}')
    hashed += sorted(files & on_disk)
    ok(not wrong, f"{d} holds the {len(fonts)} fonts at their sizes" + ''.join(f'\n          {x}' for x in wrong))

reference = f"resources-{ref['shape']}-{rw}x{rw}/fonts"
ok(all(sha(f'resources/fonts/{f}-{s}.{x}') == sha(f'{reference}/{f}-{s}.{x}')
       for f, s in fonts.values() for x in ('fnt', 'png')
       if os.path.exists(f'resources/fonts/{f}-{s}.{x}') and os.path.exists(f'{reference}/{f}-{s}.{x}')),
   f"resources/fonts has {reference}'s own bitmaps")

lines = ''.join(f'{sha(p)}  {p}\n' for p in hashed)
if WRITE:
    open(HASHES, 'w', encoding='utf-8').write(lines)
ok(os.path.exists(HASHES) and read(HASHES) == lines, f"{HASHES} records every typeface, licence and bitmap: make fonts")

print("\nDOCUMENTATION")
table = read('fonts.md').split('# Font sizes by resolution')[0].split('\n', 1)[1].strip()
page = read(PAGE)
if START in page and END in page:
    head, rest = page.split(START, 1)
    tail = rest.split(END, 1)[1]
    new = f'{head}{START}\n\n{table}\n\n{END}{tail}'
    if WRITE and new != page:
        open(PAGE, 'w', encoding='utf-8').write(new)
        page = new
    ok(page == new, f"{PAGE} has fonts.md's size table")
else:
    ok(False, f"{PAGE} has the markers {START} and {END}")

root = next((os.path.expanduser(d) for d in DEVICE_DIRS if os.path.isdir(os.path.expanduser(d))), None)
if root is None:
    print("  --    no device definitions here: the products' families are not checked")
else:
    families = {d.split('/')[0][len('resources-'):] for d in dirs}
    missing = []
    for product in re.findall(r'<iq:product id="([^"]+)"', read('manifest.xml')):
        path = f'{root}/{product}/compiler.json'
        family = json.loads(read(path))['deviceFamily'] if os.path.exists(path) else 'no definition'
        if family not in families:
            missing.append(f'{product} ({family})')
    ok(not missing, "every product in manifest.xml belongs to a family with fonts"
       + ('' if not missing else f": {', '.join(missing)}"))

print(f"\n{'ALL CONSISTENT' if not fail else f'{len(fail)} PROBLEM(S)'}\n")
sys.exit(1 if fail else 0)
