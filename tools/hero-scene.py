#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow==13.0.0"]
# ///
"""Set ghg's watches on the photo of a sauna: the last step of a store hero (make screens).

  uv run tools/hero-scene.py <blank-white.png> <blank-black.png> <hero-black.png> <out.png>
  uv run tools/hero-scene.py --check    fail unless it can run: its Pillow, and the photo

The first two are the layout with blank, black screens, on white and on black. Where a watch covers the
ground the two are the same, and elsewhere they differ by what shows through, a shadow's part included.
The third is the hero itself, on black, with the app's screens: the result is that, plus the photo where
the ground shows through. The matte comes from the blank pair and not from the hero's own, because the
screens' places in the two grounds' pictures differ by a fraction of a pixel, which their text would show.

Pillow is pinned here, as it decides the pixels; uv runs it with that version.
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageEnhance, ImageFilter

# The site's photo (docs/graphics.md), and how it is shown: where the part shown begins, as a share of the
# photo's height; the blur at 1440 px wide; the brightness; how much the corners darken.
SCENE = Path(__file__).resolve().parent.parent / 'docs' / 'images' / 'sauna.webp'
TOP, BLUR, LIGHT, CORNERS = 0.2, 3.5, 0.95, 0.23
# How far down the watches are moved from ghg's place, as a share of the height: the steam and the lamp
# show above them (the owner, 2026-12-29).
DROP = 0.065
# A difference of the blank pair below this is the two pictures' own shading of a watch, not see-through.
SOLID = 18


def scene(size):
    """The photo's widest part of the hero's shape, from TOP down as far as it goes, blurred and darkened."""
    width, height = size
    with Image.open(SCENE) as photo:
        photo = photo.convert('RGB')
    wide = min(photo.width, photo.height * width // height)
    high = min(photo.height, round(wide * height / width))
    left, top = (photo.width - wide) // 2, min(round(photo.height * TOP), photo.height - high)
    ground = photo.crop((left, top, left + wide, top + high)).resize(size, Image.LANCZOS)
    ground = ground.filter(ImageFilter.GaussianBlur(BLUR * width / 1440))
    ground = ImageEnhance.Brightness(ground).enhance(LIGHT)
    corners = Image.radial_gradient('L').resize(size, Image.BICUBIC)
    corners = corners.point([round(255 * (1 - CORNERS * max(0, v / 255 - 0.25) / 0.75)) for v in range(256)])
    return ImageChops.multiply(ground, Image.merge('RGB', [corners] * 3))


def lowered(path, ground):
    """A picture of ghg's, moved down by DROP on its ground."""
    with Image.open(path) as image:
        moved = Image.new('RGB', image.size, ground)
        moved.paste(image.convert('RGB'), (0, round(image.height * DROP)))
    return moved


def main(blank_white, blank_black, hero_black, out):
    white, black, hero = lowered(blank_white, 'white'), lowered(blank_black, 'black'), lowered(hero_black, 'black')
    if not white.size == black.size == hero.size:
        raise SystemExit(f'{out}: the pictures are {white.size}, {black.size} and {hero.size}, not of one size')
    through = ImageChops.subtract(white, black).convert('L').point([v if v >= SOLID else 0 for v in range(256)])
    through = Image.merge('RGB', [through] * 3)
    ImageChops.add(hero, ImageChops.multiply(scene(hero.size), through)).save(out, optimize=True)


if __name__ == '__main__':
    if sys.argv[1:] == ['--check']:
        scene((144, 72))
        raise SystemExit(0)
    if len(sys.argv) != 5:
        raise SystemExit(__doc__)
    main(*sys.argv[1:])
