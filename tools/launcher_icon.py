#!/usr/bin/env python3
"""Launcher icon: renders tools/launcher_icon.svg, and from it the store cover and the site's icons.

The renderer of make icons: garmin-graphics-generator icons -R tools/launcher_icon.py calls
render(size) once per size the products' devices ask for, and writes resources-icon-<size>/. Run as
a script, it renders one size to a file, writes what that command does not (Lite's store cover and
the GitHub Pages site's icons), or checks everything it draws against the drawing (what
garmin-graphics-generator icons --check does not: it checks sizes and the mapping only):

    python3 tools/launcher_icon.py <size> <out.png>
    python3 tools/launcher_icon.py cover
    python3 tools/launcher_icon.py check

cover writes the store cover, the drawing at 500 x 500 on black (store/lite/graphics/SaunaCover.png),
and the site's icons, the drawing at 32 px with its transparency and at 180 px on black
(docs/images/icon-32.png and icon-180.png, which .gitattributes keeps out of Git LFS: GitHub Pages
serves an LFS file's pointer). make icons runs it after the launcher icons.

Needs rsvg-convert (macOS: brew install librsvg; Linux: librsvg2-bin). Pillow too for render(), cover
and check: garmin-graphics-generator's environment has it (docs/graphics.md).
"""
import io
import pathlib
import re
import shutil
import subprocess
import sys

SVG = pathlib.Path(__file__).with_name("launcher_icon.svg")
ROOT = SVG.parent.parent
USAGE = "usage: python3 tools/launcher_icon.py <size> <out.png> | cover | check"
NO_RSVG = "rsvg-convert not found: brew install librsvg (macOS) or apt install librsvg2-bin (Linux)"
# Two versions of librsvg antialias an edge a little differently, so a channel may differ by this
# much; a changed drawing differs by far more.
TOLERANCE = 12
# What shows behind the drawing where it is transparent, on the cover and the 180 px icon.
GROUND = (0, 0, 0)
# The store cover: 500 x 500 is the size the store's dashboard asks for, and it takes at most 300 KB
# (playbook, reference/graphics.md, Store imagery). Lite's alone: Premium's is not decided.
COVER = ROOT / "store" / "lite" / "graphics" / "SaunaCover.png"
COVER_SIZE = 500
COVER_LIMIT = 300 * 1000
# The site's icons, by size: the favicon keeps its transparency, the Apple touch icon is on GROUND,
# as iOS would put it on black anyway.
SITE_ICONS = {
    32: ROOT / "docs" / "images" / "icon-32.png",
    180: ROOT / "docs" / "images" / "icon-180.png",
}


def rasterise(size):
    """The SVG drawn at size x size by rsvg-convert, as PNG bytes."""
    if shutil.which("rsvg-convert") is None:
        raise RuntimeError(NO_RSVG)
    result = subprocess.run(
        ["rsvg-convert", "-w", str(size), "-h", str(size), str(SVG)], capture_output=True)
    if result.returncode:
        raise RuntimeError("rsvg-convert failed: " + result.stderr.decode(errors="replace").strip())
    return result.stdout


def render(size):
    """The icon at size x size, as an RGBA Pillow image: the renderer garmin-graphics-generator calls."""
    from PIL import Image
    with Image.open(io.BytesIO(rasterise(size))) as image:
        return image.convert("RGBA")


def on_ground(size):
    """The icon at size x size on GROUND, as an RGB image."""
    from PIL import Image
    image = Image.new("RGBA", (size, size), GROUND + (255,))
    image.alpha_composite(render(size))
    return image.convert("RGB")


def cover():
    """Lite's store cover."""
    return on_ground(COVER_SIZE)


def site_icon(size):
    """One of the site's icons."""
    return render(size) if size < 180 else on_ground(size)


def write_cover():
    COVER.parent.mkdir(parents=True, exist_ok=True)
    cover().save(COVER, optimize=True)
    print(f"  {COVER_SIZE}x{COVER_SIZE}  {COVER.relative_to(ROOT)}  ({COVER.stat().st_size} bytes, Lite's store cover)")
    for size, path in SITE_ICONS.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        site_icon(size).save(path, optimize=True)
        print(f"  {size}x{size}  {path.relative_to(ROOT)}  (the site's icon)")


def differs(path, drawn):
    """By how much the image at path differs from the image drawn in its most different channel,
    alpha included (both as RGBA, so a cover made transparent is caught): decoded pixels, not file
    bytes."""
    from PIL import Image, ImageChops
    drawn = drawn.convert("RGBA")
    with Image.open(path) as image:
        have = image.convert("RGBA")
    if have.size != drawn.size:
        return 255
    return max(high for _, high in ImageChops.difference(have, drawn).getextrema())


def check():
    """Every committed icon, the store cover and the site's icons against the drawing; returns the
    exit status."""
    from PIL import Image
    bad = 0

    def fail(message):
        nonlocal bad
        print(f"  FAIL  {message}")
        bad += 1

    paths = sorted(ROOT.glob("resources-icon-*/launcher_icon.png")) + sorted(
        ROOT.glob("resources-icon-*/*/launcher_icon.png"))
    if not paths:
        print("  FAIL  no resources-icon-<size>/ holds a launcher_icon.png")
        return 1
    for path in paths + [ROOT / "resources" / "drawables" / "launcher_icon.png"]:
        with Image.open(path) as image:
            size = image.size
        named = re.search(r"resources-icon-(\d+)", str(path))
        if named and size != (int(named[1]),) * 2:
            fail(f"{path.relative_to(ROOT)} is {size}")
            continue
        off = differs(path, render(size[0]))
        if off > TOLERANCE:
            fail(f"{path.relative_to(ROOT)} is not the drawing (a channel differs by {off}): make icons")
    print("  OK    the icons are the drawing's" if not bad else f"  {bad} icon(s) to regenerate: make icons")

    before = bad
    name = COVER.relative_to(ROOT)
    if not COVER.exists():
        fail(f"{name} is missing: make icons")
    else:
        with Image.open(COVER) as image:
            size = image.size
        weight = COVER.stat().st_size
        if size != (COVER_SIZE, COVER_SIZE):
            fail(f"{name} is {size[0]}x{size[1]}, not {COVER_SIZE}x{COVER_SIZE}: make icons")
        elif weight > COVER_LIMIT:
            fail(f"{name} is {weight} bytes, more than the store's {COVER_LIMIT // 1000} KB")
        else:
            off = differs(COVER, cover())
            if off > TOLERANCE:
                fail(f"{name} is not the drawing (a channel differs by {off}): make icons")
        if bad == before:
            print(f"  OK    {name} is the drawing at {COVER_SIZE}x{COVER_SIZE}, {weight} bytes")

    before = bad
    for size, path in SITE_ICONS.items():
        name = path.relative_to(ROOT)
        if not path.exists():
            fail(f"{name} is missing: make icons")
            continue
        off = differs(path, site_icon(size))
        if off > TOLERANCE:
            fail(f"{name} is not the drawing at {size}x{size} (a channel differs by {off}): make icons")
    if bad == before:
        print("  OK    the site's icons are the drawing's")
    return 1 if bad else 0


def main(argv):
    if argv == ["check"]:
        return check()
    if argv == ["cover"]:
        write_cover()
        return 0
    if len(argv) == 2 and argv[0].isdigit():
        pathlib.Path(argv[1]).write_bytes(rasterise(int(argv[0])))
        return 0
    print(USAGE, file=sys.stderr)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except RuntimeError as error:
        sys.exit(str(error))
