#!/usr/bin/env python3
"""Launcher icon: renders tools/launcher_icon.svg.

The renderer of make icons: garmin-graphics-generator icons -R tools/launcher_icon.py calls
render(size) once per size the products' devices ask for, and writes resources-icon-<size>/. Run as
a script, it renders one size to a file, or checks the committed icons against the drawing (what
garmin-graphics-generator icons --check does not: it checks sizes and the mapping only):

    python3 tools/launcher_icon.py <size> <out.png>
    python3 tools/launcher_icon.py check

Needs rsvg-convert (macOS: brew install librsvg; Linux: librsvg2-bin). Pillow too for render() and
check: garmin-graphics-generator's environment has it (docs/graphics.md).
"""
import io
import pathlib
import re
import shutil
import subprocess
import sys

SVG = pathlib.Path(__file__).with_name("launcher_icon.svg")
ROOT = SVG.parent.parent
USAGE = "usage: python3 tools/launcher_icon.py <size> <out.png> | check"
NO_RSVG = "rsvg-convert not found: brew install librsvg (macOS) or apt install librsvg2-bin (Linux)"
# Two versions of librsvg antialias an edge a little differently, so a channel may differ by this
# much; a changed drawing differs by far more.
TOLERANCE = 12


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


def check():
    """Every committed icon against the drawing; returns the exit status."""
    from PIL import Image, ImageChops
    bad = 0
    paths = sorted(ROOT.glob("resources-icon-*/launcher_icon.png")) + sorted(
        ROOT.glob("resources-icon-*/*/launcher_icon.png"))
    if not paths:
        print("  FAIL  no resources-icon-<size>/ holds a launcher_icon.png")
        return 1
    for path in paths + [ROOT / "resources" / "drawables" / "launcher_icon.png"]:
        with Image.open(path) as image:
            have = image.convert("RGBA")
        named = re.search(r"resources-icon-(\d+)", str(path))
        if named and have.size != (int(named[1]),) * 2:
            print(f"  FAIL  {path.relative_to(ROOT)} is {have.size}")
            bad += 1
            continue
        extrema = ImageChops.difference(have, render(have.size[0])).getextrema()
        off = max(high for _, high in extrema)
        if off > TOLERANCE:
            print(f"  FAIL  {path.relative_to(ROOT)} is not the drawing (a channel differs by {off}): make icons")
            bad += 1
    print("  OK    the icons are the drawing's" if not bad else f"{bad} icon(s) to regenerate: make icons")
    return 1 if bad else 0


def main(argv):
    if argv == ["check"]:
        return check()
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
