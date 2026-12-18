#!/usr/bin/env python3
"""Capture every screen of the app, and lay them out on one sheet (make screens).

    tools/make-screens.py <product> <out.png>

Builds capture.jungle's app, which poses the screens one after another, and runs it in the Connect
IQ simulator inside the family's tester image (the one CI pins), through garmin-graphics-generator's
shots command: no simulator on the desktop. Needs Docker, and garmin-graphics-generator and Pillow in
the Python that runs it. The poses are fixed, so two captures of one build show the same screens.
"""
import glob
import hashlib
import os
import re
import sys
import tempfile

IMAGE = ('ghcr.io/wkusnierczyk/connectiq-tester@sha256:'
         '43c0f915cf5dbb721c87dabf36bcb0109ce33d42414e05c9472b53bc0b14914e')
COLUMNS, GAP, GROUND = 5, 12, (32, 32, 32)
# Each pose is held for 4 s: a frame every 2 s misses none.
INTERVAL, SPARE = 2, 1.35


def main(product, out):
    from PIL import Image, ImageDraw
    from garmin_graphics_generator.cli import main as generator

    source = open('capture/Capture.mc', encoding='utf-8').read()
    poses = int(re.search(r'const COUNT = (\d+);', source).group(1))
    with tempfile.TemporaryDirectory() as work:
        sys.argv = ['garmin-graphics-generator', 'shots', '-d', product, '-o', work,
                    '-n', str(int(poses * 4 / INTERVAL * SPARE)), '-i', str(INTERVAL), '--settle', '1',
                    '--jungle', 'monkey.jungle;capture.jungle', '--image', IMAGE, '--platform', 'linux/amd64',
                    '--timezone', 'UTC', '-q']
        status = generator()
        if status:
            return status
        frames, seen = [], set()
        for path in sorted(glob.glob(f'{work}/screen-*.png'), key=lambda f: int(re.search(r'-(\d+)\.png', f)[1])):
            with Image.open(path) as image:
                image = image.convert('RGB')
            digest = hashlib.sha256(image.tobytes()).digest()
            if digest not in seen:
                seen.add(digest)
                frames.append(image)
    if len(frames) != poses:
        print(f'{len(frames)} different screens captured, not the {poses} posed', file=sys.stderr)
        return 1
    side = frames[0].width
    mask = Image.new('L', (side * 4, side * 4))
    ImageDraw.Draw(mask).ellipse((0, 0, side * 4 - 1, side * 4 - 1), fill=255)
    mask = mask.resize((side, side))
    rows = -(-poses // COLUMNS)
    sheet = Image.new('RGB', (COLUMNS * (side + GAP) + GAP, rows * (side + GAP) + GAP), GROUND)
    for i, frame in enumerate(frames):
        sheet.paste(frame, (GAP + i % COLUMNS * (side + GAP), GAP + i // COLUMNS * (side + GAP)), mask)
    os.makedirs(os.path.dirname(out) or '.', exist_ok=True)
    sheet.save(out, optimize=True)
    print(f'  wrote {out}: {poses} screens of {side} x {side}')
    return 0


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__.split('\n\n')[1].strip())
    sys.exit(main(*sys.argv[1:]))
