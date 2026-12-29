#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = ["pillow==11.3.0", "numpy==2.3.2"]
# ///
"""The product page's pictures that make screens does not write, from pictures already in the tree.

  uv run tools/page-pictures.py           write them (make pictures)
  uv run tools/page-pictures.py --check   fail if a written one is not what it would write (make check-pictures)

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
the same capture gives the same picture. The check decodes each file and compares its pixels with a
fresh drawing: exactly for the lossless copies, within a mean of two levels for the fog and the heroes,
whose WebP is lossy. Pillow and numpy are pinned here, as they decide the pixels; uv runs it with them.
"""
import argparse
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


def pictures():
    """Each picture: its path, the image, and its WebP quality (None: lossless)."""
    with Image.open(CAPTURE) as capture:
        yield FOG, fogged(capture), 82
    for n in PREMIUM:
        yield IMAGES / f"SaunaPremium{n}.webp", store_png("premium", f"SaunaPremium{n}"), None
    for edition, name in HEROES.items():
        yield IMAGES / f"{name}.webp", store_png(edition, name), 85


def main():
    ap = argparse.ArgumentParser(description="The product page's pictures that make screens does not write.")
    ap.add_argument("--check", action="store_true", help="compare, do not write")
    check = ap.parse_args().check
    failed = 0
    for path, image, quality in pictures():
        rel, lossless = path.relative_to(ROOT), quality is None
        if not check:
            if lossless:
                image.save(path, "WEBP", lossless=True, quality=100, method=6)
            else:
                image.save(path, "WEBP", quality=quality, method=6)
            print(f"  wrote {rel}")
            continue
        if not path.exists():
            print(f"  missing {rel}")
            failed += 1
            continue
        with Image.open(path) as have:
            a = np.asarray(have.convert("RGB"), float)
        b = np.asarray(image, float)
        diff = np.abs(a - b).mean() if a.shape == b.shape else float("inf")
        ok = diff == 0 if lossless else diff <= 2.0
        failed += not ok
        print(f"  {'OK  ' if ok else 'FAIL'} {rel}: mean difference {diff:.3f}")
    if failed:
        sys.exit("page-pictures: run make pictures, and commit what it writes")


if __name__ == "__main__":
    main()
