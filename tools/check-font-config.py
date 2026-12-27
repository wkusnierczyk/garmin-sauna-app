#!/usr/bin/env python3
"""Check that the bitmap fonts agree with their configuration, the manifest and docs/fonts.md.

    python3 tools/check-font-config.py              (make check-fonts)
    python3 tools/check-font-config.py --write      (make fonts: record the hashes, copy the table)

The sources of truth are resources/fonts/resolutions.json (the reference resolution and the
targets), resources/fonts/fonts.xml (each font's size at the reference, in its .fnt filename) and
resources/fonts/charsets.json (each font's glyphs). garmin-font-scaler derives the rest. This script
derives what that must be and checks it, never the reverse. It also holds:

  - the two sets, Narrow and Sauuna (design/design.md §5.7): each Sauuna font's glyphs are its Narrow
    twin's less those Sauuna lacks, and every font's glyphs are in its typeface;
  - every character of the strings and the built-in programs to every label font's glyphs, in both
    sets: a glyph a font lacks draws nothing, and nothing else says so. About's credit draws in
    Narrow's LabelSmall whichever set is chosen, so it is held to that font alone;
  - the number fonts' digits to one advance, so that digits never shift (§5.7);
  - a Reserved Font Name out of every bitmap's file name, .fnt and PNG chunks, and of fonts.xml's
    filenames: a bitmap is a modified version, which may not carry it (OFL condition 3), so Sauuna's
    are named Loyly, and the Makefile's name for them is held to this script's;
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

# Each bitmap face, by the name the bitmaps carry, and the typeface it is made from. Sauuna reserves
# its name, so its bitmaps carry another (make fonts gives the tools the TTF under it).
TYPEFACES = {'BarlowSemiCondensed-SemiBold': 'BarlowSemiCondensed-SemiBold', 'Inconsolata-Bold': 'Inconsolata-Bold',
             'Loyly-Regular': 'Sauuna-Regular'}
LICENCES = {'BarlowSemiCondensed-SemiBold': 'OFL-BarlowSemiCondensed.txt', 'Inconsolata-Bold': 'OFL-Inconsolata.txt',
            'Sauuna-Regular': 'OFL-Sauuna.txt'}
# The two sets: Narrow's font ids, and Sauuna's, which are Narrow's with a prefix.
SAUUNA = 'Sauuna'
NARROW_LABELS, NUMBERS = ['LabelSmall', 'LabelMedium', 'LabelLarge'], ['NumberSmall', 'NumberMedium', 'NumberLong', 'NumberLarge']
FACES = {'narrow': {**{i: 'BarlowSemiCondensed-SemiBold' for i in NARROW_LABELS}, **{i: 'Inconsolata-Bold' for i in NUMBERS}},
         'sauuna': {SAUUNA + i: 'Loyly-Regular' for i in NARROW_LABELS + NUMBERS}}
# The glyphs Narrow's fonts have and Sauuna 0.1.0 does not; and the credit's font, with its own glyphs.
SAUUNA_LACKS = set('@©åøéłś')
CREDIT, CREDIT_STRING, CREDIT_ONLY = 'LabelSmall', 'AboutFonts', set('łś')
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


def cmap(path):
    """The characters a TrueType font maps, from its cmap's format 4 or 12 subtable."""
    data = open(path, 'rb').read()
    if data[:4] not in (b'\x00\x01\x00\x00', b'true'):
        sys.exit(f"{path}: not a TrueType font. A Git LFS pointer? Run: git lfs install && git lfs pull")
    tables = {data[12 + 16 * i:16 + 16 * i]: struct.unpack('>I', data[20 + 16 * i:24 + 16 * i])[0]
              for i in range(struct.unpack('>H', data[4:6])[0])}
    at = tables[b'cmap']
    out = set()
    for k in range(struct.unpack('>H', data[at + 2:at + 4])[0]):
        platform, encoding, off = struct.unpack('>HHI', data[at + 4 + 8 * k:at + 12 + 8 * k])
        if (platform, encoding) not in ((3, 1), (3, 10), (0, 3), (0, 4)):
            continue
        t = at + off
        fmt = struct.unpack('>H', data[t:t + 2])[0]
        if fmt == 4:
            n = struct.unpack('>H', data[t + 6:t + 8])[0] // 2
            ends = struct.unpack(f'>{n}H', data[t + 14:t + 14 + 2 * n])
            starts = struct.unpack(f'>{n}H', data[t + 16 + 2 * n:t + 16 + 4 * n])
            deltas = struct.unpack(f'>{n}h', data[t + 16 + 4 * n:t + 16 + 6 * n])
            ro = t + 16 + 6 * n
            offsets = struct.unpack(f'>{n}H', data[ro:ro + 2 * n])
            for i in range(n):
                for c in range(starts[i], ends[i] + 1):
                    if c == 0xFFFF:
                        continue
                    if offsets[i] == 0:
                        g = (c + deltas[i]) & 0xFFFF
                    else:
                        a = ro + 2 * i + offsets[i] + 2 * (c - starts[i])
                        g = struct.unpack('>H', data[a:a + 2])[0]
                        g = (g + deltas[i]) & 0xFFFF if g else 0
                    if g:
                        out.add(chr(c))
        elif fmt == 12:
            for g in range(struct.unpack('>I', data[t + 12:t + 16])[0]):
                first, last, glyph = struct.unpack('>III', data[t + 16 + 12 * g:t + 28 + 12 * g])
                out |= {chr(c) for c in range(first, last + 1) if glyph + c - first}
    return out


def png_texts(path):
    """Every chunk of a PNG but its pixels and its header, as text, the compressed ones inflated."""
    data = open(path, 'rb').read()
    pos, out = 8, []
    while pos < len(data):
        n, kind = struct.unpack('>I4s', data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b'zTXt':
            key, _, rest = body.partition(b'\0')
            body = key + b' ' + zlib.decompress(rest[1:])
        elif kind == b'iTXt':
            key, _, rest = body.partition(b'\0')
            if rest[:1] == b'\1':
                head, text = rest[2:].split(b'\0', 2)[:2], rest[2:].split(b'\0', 2)[2]
                body = key + b' ' + b' '.join(head) + b' ' + zlib.decompress(text)
        if kind not in (b'IDAT', b'IHDR'):
            out.append(kind.decode('latin-1') + ' ' + body.decode('latin-1'))
        pos += 12 + n
    return out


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
want = {i: f for faces in FACES.values() for i, f in faces.items()}
ok({i: f for i, (f, _) in fonts.items()} == want,
   "fonts.xml has the two sets, Narrow's fonts and Sauuna's, each in its face" +
   ''.join(f'\n          {i}: {fonts.get(i, (None,))[0]}, not {want.get(i)}' for i in sorted(set(fonts) | set(want))
           if fonts.get(i, (None,))[0] != want.get(i)))
for face, licence in LICENCES.items():
    ok(os.path.exists(f'resources/fonts/{face}.ttf') and os.path.exists(f'resources/fonts/{licence}'),
       f"{face}.ttf and its licence are in resources/fonts")
ok(all(fonts[SAUUNA + i][1] == fonts[i][1] for i in NARROW_LABELS + NUMBERS if i in fonts and SAUUNA + i in fonts),
   "each Sauuna font has its Narrow twin's size (design/design.md §5.7)")
ok(all(set(charsets[SAUUNA + i]) == set(charsets[i]) - SAUUNA_LACKS for i in NARROW_LABELS + NUMBERS
       if i in charsets and SAUUNA + i in charsets),
   "each Sauuna font's glyphs are its Narrow twin's less those Sauuna lacks, " + ' '.join(sorted(SAUUNA_LACKS)))
ok(all(set(charsets[i]) - CREDIT_ONLY == set(charsets['LabelMedium']) for i in NARROW_LABELS if i in charsets)
   and CREDIT_ONLY <= set(charsets.get(CREDIT, '')),
   f"Narrow's label fonts have one set of glyphs, and {CREDIT}, About's credit, has {' '.join(sorted(CREDIT_ONLY))} too")
mapped = {}
for i, (face, _) in fonts.items():
    ttf = f'resources/fonts/{TYPEFACES.get(face, face)}.ttf'
    if os.path.exists(ttf):
        mapped.setdefault(ttf, cmap(ttf))
        lacking = set(charsets.get(i, '')) - mapped[ttf] - {' '}
        ok(not lacking, f"{i}'s glyphs are all in {ttf[len('resources/fonts/'):]}" + (f": not {sorted(lacking)}" if lacking else ''))
makefile = read('Makefile')
ok(re.search(r'^SAUUNA_BITMAPS := (\S+)$', makefile, re.M) is not None
   and re.search(r'^SAUUNA_BITMAPS := (\S+)$', makefile, re.M)[1] + '-Regular' == 'Loyly-Regular',
   "the Makefile names Sauuna's bitmaps as this script does, Loyly")

print("\nTEXT")
labels = [i for i in NARROW_LABELS + [SAUUNA + j for j in NARROW_LABELS] if i in charsets]
have = set.intersection(*(set(charsets[i]) for i in labels))
used, credit = set(), set()
for path in glob.glob('resources/strings/*.xml') + glob.glob('*/resources-base/strings/*.xml'):
    body = re.sub(r'<!--.*?-->', '', read(path), flags=re.S)
    for key, s in re.findall(r'<string\s+id="([^"]*)"\s*>([^<]*)</string>', body):
        chars = set(re.sub(r'\$\d\$', '', s).replace('\\n', '').replace('&amp;', '&'))
        if key == CREDIT_STRING:
            credit |= chars
        else:
            used |= chars
for path in glob.glob('programs/*.json'):
    program = json.loads(read(path))
    used |= set(program['name']) | {c for s in program['steps'] for c in s['label']}
used |= set('0123456789°C ·′:')
ok(used <= have, "every label font, in both sets, has every character of the strings and the programs"
   + ('' if used <= have else f": missing {sorted(used - have)}"))
ok(credit != set() and credit <= set(charsets.get(CREDIT, '')),
   f"{CREDIT}, Narrow's, has every character of {CREDIT_STRING}, About's credit"
   + ('' if credit <= set(charsets.get(CREDIT, '')) else f": missing {sorted(credit - set(charsets.get(CREDIT, '')))}"))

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
        if i.replace(SAUUNA, '') in NUMBERS and len({chars[c][4] for c in '0123456789' if c in chars}) != 1:
            wrong.append(f'{i} has digits of more than one advance')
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

print("\nRESERVED FONT NAMES")
reserved = {licence: re.findall(r'reserved font names? "([^"]+)"', read(f'resources/fonts/{licence}'), re.I)
            for licence in LICENCES.values() if os.path.exists(f'resources/fonts/{licence}')}
names = sorted({n for ns in reserved.values() for n in ns})
ok('Sauuna' in names, "OFL-Sauuna.txt reserves the name Sauuna, the name the bitmaps must not carry")
carriers = []
for path in sorted({p for p in hashed if p.endswith(('.fnt', '.png'))}):
    texts = [os.path.basename(path)] + (png_texts(path) if path.endswith('.png') else [read(path)])
    carriers += [f'{path} ({n})' for n in names if any(n.lower() in t.lower() for t in texts)]
for path in ['resources/fonts/fonts.xml'] + sorted(f'{d}/fonts.xml' for d in dirs):
    if os.path.exists(path):
        carriers += [f'{path} ({n})' for f in re.findall(r'filename="([^"]+)"', read(path)) for n in names if n.lower() in f.lower()]
ok(not carriers, f"no bitmap, nor fonts.xml's filenames, carries a reserved name ({', '.join(names)})"
   + ''.join(f'\n          {c}' for c in carriers))

print("\nHASHES")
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
