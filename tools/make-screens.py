#!/usr/bin/env python3
"""Capture every screen of the app, and lay them out on one sheet (make screens).

    tools/make-screens.py <product> <out.png> [--gallery] [--screen <out.webp>]

Builds capture.jungle's app, which poses the screens one after another, and runs it in the Connect
IQ simulator inside the family's tester image (the one CI pins), through garmin-graphics-generator's
shots command: no simulator on the desktop. Needs Docker, and garmin-graphics-generator and Pillow in
the Python that runs it. The poses are fixed, so two captures of one build show the same screens.

--gallery also writes, from the same capture, Lite's store gallery and the GitHub Pages site's
pictures (docs/graphics.md):

  store/lite/graphics/Sauna1.png .. 5.png   the GALLERY poses as watch renders, 200 px wide
  store/lite/graphics/SaunaCapture.png      the SCREEN pose's raw screen, nothing composited
  docs/images/Sauna1.webp .. 5.webp         the five for the site, as lossless WebP (*.png is in Git
  docs/images/Sauna1@2x.webp .. 5@2x.webp   LFS, and GitHub Pages serves its pointers), 200 and 400 px
                                            wide, transparent round the watch, for any page colour
  docs/images/SaunaCapture.webp             the raw screen, the same
  docs/images/preview.jpg                   the link preview, 1200 x 630: the PREVIEW poses

--screen writes the SCREEN pose's raw screen as a lossless WebP, for the site (the MIP watch's).
"""
import glob
import hashlib
import os
import re
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

IMAGE = ('ghcr.io/wkusnierczyk/connectiq-tester@sha256:'
         '43c0f915cf5dbb721c87dabf36bcb0109ce33d42414e05c9472b53bc0b14914e')
COLUMNS, GAP, GROUND = 5, 12, (32, 32, 32)
# Each pose is held for 4 s: a frame every 2 s misses none.
INTERVAL, SPARE = 2, 1.35

# The store gallery, in its order: Capture.mc's poses, as Poses.acts numbers them. A buyer sees the
# two modes, a program, a session under way, the pause menu and the summary.
GALLERY = (0, 2, 5, 10, 12)
# The screen the site shows large, and the link preview's three watches.
SCREEN = 5
PREVIEW = (2, 5, 12)
STORE = os.path.join(ROOT, 'store', 'lite', 'graphics')
SITE = os.path.join(ROOT, 'docs', 'images')
APP = 'Sauna'
# The family's sizes (playbook, reference/graphics.md, Store imagery): the gallery is 200 px wide;
# a link preview is 1200 x 630 (Open Graph's summary_large_image).
GALLERY_WIDTH = 200
# The site shows the gallery 200 CSS px wide, so it takes a second copy for screens of two device
# pixels to the CSS pixel and more.
SITE_SCALES = (1, 2)
PREVIEW_SIZE, PREVIEW_GROUND, PREVIEW_HEIGHT = (1200, 630), (24, 24, 24), 560


def webp(image, path):
    """A lossless WebP copy, for the site."""
    image.save(path, 'WEBP', lossless=True, quality=100, method=6)
    print(f'  wrote {os.path.relpath(path, ROOT)}')


def flat(image, ground):
    """An RGBA image on a solid ground, as RGB."""
    from PIL import Image
    out = Image.new('RGBA', image.size, ground + (255,))
    out.alpha_composite(image.convert('RGBA'))
    return out.convert('RGB')


def write_gallery(screens, watches):
    """Lite's store gallery, its raw capture, their copies for the site, and the link preview."""
    from PIL import Image
    os.makedirs(STORE, exist_ok=True)
    os.makedirs(SITE, exist_ok=True)
    for name in os.listdir(STORE):
        if re.fullmatch(APP + r'\d+\.png', name):
            os.remove(os.path.join(STORE, name))
    for index, pose in enumerate(GALLERY, start=1):
        watch = watches[pose]
        height = round(GALLERY_WIDTH * watch.height / watch.width)
        image = flat(watch.resize((GALLERY_WIDTH, height), Image.LANCZOS), (255, 255, 255))
        path = os.path.join(STORE, f'{APP}{index}.png')
        image.save(path, optimize=True)
        print(f'  wrote {os.path.relpath(path, ROOT)}: pose {pose}, {GALLERY_WIDTH} x {height}')
        for scale in SITE_SCALES:
            if GALLERY_WIDTH * scale > watch.width:
                raise SystemExit(f'the watch render is {watch.width} px wide, too narrow for {scale}x')
            size = (GALLERY_WIDTH * scale, round(GALLERY_WIDTH * scale * watch.height / watch.width))
            suffix = '' if scale == 1 else f'@{scale}x'
            webp(watch.resize(size, Image.LANCZOS), os.path.join(SITE, f'{APP}{index}{suffix}.webp'))
    path = os.path.join(STORE, f'{APP}Capture.png')
    screens[SCREEN].save(path, optimize=True)
    print(f'  wrote {os.path.relpath(path, ROOT)}: pose {SCREEN}')
    webp(screens[SCREEN], os.path.join(SITE, f'{APP}Capture.webp'))

    preview = Image.new('RGBA', PREVIEW_SIZE, PREVIEW_GROUND + (255,))
    shown = []
    for pose in PREVIEW:
        watch = watches[pose]
        shown.append(watch.resize((round(PREVIEW_HEIGHT * watch.width / watch.height), PREVIEW_HEIGHT), Image.LANCZOS))
    gap = (PREVIEW_SIZE[0] - sum(w.width for w in shown)) // (len(shown) + 1)
    x = gap
    for watch in shown:
        preview.alpha_composite(watch, (x, (PREVIEW_SIZE[1] - watch.height) // 2))
        x += watch.width + gap
    path = os.path.join(SITE, 'preview.jpg')
    preview.convert('RGB').save(path, 'JPEG', quality=88, optimize=True, progressive=True)
    print(f'  wrote {os.path.relpath(path, ROOT)}: poses {", ".join(map(str, PREVIEW))}')


def main(product, out, gallery=False, screen=None):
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
        # Each new screen in the order it was captured, which is the poses' order, and the watch
        # render taken with it, copied out of the temporary directory.
        frames, watches, seen = [], [], set()
        for path in sorted(glob.glob(f'{work}/screen-*.png'), key=lambda f: int(re.search(r'-(\d+)\.png', f)[1])):
            with Image.open(path) as image:
                image = image.convert('RGB')
            digest = hashlib.sha256(image.tobytes()).digest()
            if digest not in seen:
                seen.add(digest)
                frames.append(image)
                with Image.open(path.replace('/screen-', '/watch-')) as watch:
                    watches.append(watch.convert('RGBA'))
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
    if gallery:
        write_gallery(frames, watches)
    if screen:
        os.makedirs(os.path.dirname(screen) or '.', exist_ok=True)
        webp(frames[SCREEN], screen)
    return 0


if __name__ == '__main__':
    args = sys.argv[1:]
    gallery = '--gallery' in args
    args = [a for a in args if a != '--gallery']
    screen = None
    if '--screen' in args:
        at = args.index('--screen')
        screen = args[at + 1] if at + 1 < len(args) else None
        args = args[:at] + args[at + 2:]
        if not screen:
            args = []
    if len(args) != 2:
        sys.exit(__doc__.split('\n\n')[1].strip())
    sys.exit(main(*args, gallery=gallery, screen=screen))
