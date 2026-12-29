#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow==11.3.0", "numpy==2.3.2"]
# ///
"""The product page's pictures that make screens does not write, from pictures already in the tree.

  uv run tools/page-pictures.py           write them (make pictures)
  uv run tools/page-pictures.py --check   fail if a written one is not what it would write (make check-pictures)
  uv run tools/page-pictures.py --test    fail if the check would pass a source changed by one level, or in a small spot

  docs/images/SaunaCaptureFog.webp        the app's capture (docs/images/SaunaCapture.webp, make screens)
                                          seen through a steamed-up watch glass, 832 px, for The app
  docs/images/SaunaPremium<n>.webp        Premium's store gallery pictures 1, 4 and 5
                                          (store/premium/graphics/, in Git LFS, which Pages serves as
                                          pointers), as lossless WebP, for On the wrist
  docs/images/SaunaHero-small.webp        each edition's smaller store hero (store/<edition>/graphics/
  docs/images/SaunaPremiumHero-small.webp <app>Hero-small.png, make screens), 900 x 450, as WebP at
                                          quality 85, for the edition cards: rerun this after make screens

The fog is drawn over the screen, which is otherwise the capture unchanged: an uneven haze, denser
towards the rim and the bottom, that softens and lightens it, and fine condensation. It is seeded, so
the same capture gives the same picture. The check encodes each picture again, in memory, and compares
what the two files decode to: exactly for the lossless copies; for the fog and the heroes, whose WebP is
lossy, by the mean difference in each square of 16 px, of which the worst may be half a level, room for
another platform's encoder. Measured: the pinned Pillow's encoder gives the same pixels, a difference of
0, on macOS's arm64 and x86_64; a source one level lighter or darker gives 2.9 levels or more, and a spot of 8 px
changed by 8 levels 2.0 or more. Pillow and numpy are pinned here, as they decide the pixels; uv runs it
with them.
"""
import argparse
import io
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "docs" / "images"
CAPTURE = IMAGES / "SaunaCapture.webp"
FOG = IMAGES / "SaunaCaptureFog.webp"
PREMIUM = [1, 4, 5]
HEROES = {"lite": "SaunaHero-small", "premium": "SaunaPremiumHero-small"}
SIZE = 832           # twice the capture: sharp on a screen of two pixels to the CSS pixel
SEED = 45
GLASS = np.array([214, 220, 226])
SQUARE, TOLERANCE = 16, 0.5         # the check's: px, and levels of 255


def fogged(capture):
    rng = np.random.default_rng(SEED)
    src = capture.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)

    def noise(cells):
        n = Image.fromarray((rng.random((cells, cells)) * 255).astype("uint8")).resize((SIZE, SIZE), Image.BICUBIC)
        return np.asarray(n, float) / 255

    y, x = np.mgrid[0:SIZE, 0:SIZE] / (SIZE - 1) * 2 - 1
    r = np.hypot(x, y)
    # Denser towards the rim and the bottom, in uneven patches, and fine condensation.
    d = 0.50 + 0.55 * (noise(4) - 0.5) + 0.30 * (noise(9) - 0.5) + 0.22 * np.clip(r - 0.45, 0, 1) + 0.10 * y
    d += 0.10 * (noise(260) - 0.5)
    d = np.clip(d, 0.12, 0.95)[..., None]
    sharp = np.asarray(src, float)
    soft = np.asarray(src.filter(ImageFilter.GaussianBlur(7)), float)
    halo = np.asarray(src.filter(ImageFilter.GaussianBlur(26)), float)
    out = sharp * (1 - d) + soft * d
    out = out * (1 - 0.22 * d) + halo * 0.55 * d          # the light scattered in the fog
    out = out * (1 - 0.30 * d) + GLASS * 0.30 * d         # the glass's own grey
    return Image.fromarray(np.clip(out, 0, 255).astype("uint8"))


def store_png(edition, name):
    src = ROOT / "store" / edition / "graphics" / f"{name}.png"
    try:
        image = Image.open(src)
    except Exception:
        raise SystemExit(f"page-pictures: {src.relative_to(ROOT)} is not a picture: fetch it from Git LFS (git lfs pull)")
    with image:
        return image.convert("RGB")


def pictures(change=lambda source: source):
    """Each picture: its path, the image, and its WebP quality (None: lossless). change: a source, changed (--test)."""
    with Image.open(CAPTURE) as capture:
        yield FOG, fogged(change(capture.convert("RGB"))), 82
    for n in PREMIUM:
        yield IMAGES / f"SaunaPremium{n}.webp", change(store_png("premium", f"SaunaPremium{n}")), None
    for edition, name in HEROES.items():
        yield IMAGES / f"{name}.webp", change(store_png(edition, name)), 85


def encoded(image, quality):
    out = io.BytesIO()
    if quality is None:
        image.save(out, "WEBP", lossless=True, quality=100, method=6)
    else:
        image.save(out, "WEBP", quality=quality, method=6)
    return out.getvalue()


def pixels(data):
    with Image.open(io.BytesIO(data)) as image:
        return np.asarray(image.convert("RGB"), float)


def difference(have, want):
    """The largest mean difference in a square of SQUARE px, in levels."""
    if have.shape != want.shape:
        return float("inf")
    d = np.abs(have - want).mean(axis=2)
    d = np.pad(d, [(0, -n % SQUARE) for n in d.shape], mode="edge")
    return d.reshape(d.shape[0] // SQUARE, SQUARE, -1, SQUARE).mean(axis=(1, 3)).max()


def same(have, want, quality):
    return np.array_equal(have, want) if quality is None else difference(have, want) <= TOLERANCE


def shifted(levels):
    return lambda source: Image.fromarray(np.clip(np.asarray(source, int) + levels, 0, 255).astype("uint8"))


def spotted(fx, fy, px=8, levels=8):
    """A square of px changed by levels, away from the nearer end of the range, at a share of the width and height."""
    def change(source):
        a = np.asarray(source, int).copy()
        x, y = int(a.shape[1] * fx), int(a.shape[0] * fy)
        spot = a[y:y + px, x:x + px]
        spot += np.where(spot < 128, levels, -levels)
        return Image.fromarray(a.astype("uint8"))
    return change


def test():
    """The check must pass the pictures as they are, and fail each when its source changes."""
    cases = [("unchanged", lambda source: source, True)]
    cases += [(f"one level {'lighter' if v > 0 else 'darker'}", shifted(v), False) for v in (1, -1)]
    cases += [(f"a spot of 8 px by 8 levels at {x:.0%}, {y:.0%}", spotted(x, y), False)
              for x, y in ((0.5, 0.5), (0.5, 0.8))]
    failed = 0
    for what, change, passes in cases:
        for path, image, quality in pictures(change):
            have, want = pixels(path.read_bytes()), pixels(encoded(image, quality))
            ok = same(have, want, quality) == passes
            failed += not ok
            print(f"  {'OK  ' if ok else 'FAIL'} {path.name}, its source {what}: {difference(have, want):.3f}")
    if failed:
        sys.exit(f"page-pictures: {failed} wrong")


def main():
    ap = argparse.ArgumentParser(description="The product page's pictures that make screens does not write.")
    ap.add_argument("--check", action="store_true", help="compare, do not write")
    ap.add_argument("--test", action="store_true", help="test the check on changed sources")
    args = ap.parse_args()
    if args.test:
        return test()
    check = args.check
    failed = 0
    for path, image, quality in pictures():
        rel, data = path.relative_to(ROOT), encoded(image, quality)
        if not check:
            path.write_bytes(data)
            print(f"  wrote {rel}")
            continue
        if not path.exists():
            print(f"  missing {rel}")
            failed += 1
            continue
        have, want = pixels(path.read_bytes()), pixels(data)
        ok = same(have, want, quality)
        failed += not ok
        print(f"  {'OK  ' if ok else 'FAIL'} {rel}: difference {difference(have, want):.3f}, "
              f"allowed {0 if quality is None else TOLERANCE}")
    if failed:
        sys.exit("page-pictures: run make pictures, and commit what it writes")


if __name__ == "__main__":
    main()
