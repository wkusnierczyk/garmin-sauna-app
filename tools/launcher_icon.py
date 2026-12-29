#!/usr/bin/env python3
"""Launcher icons and covers: the three waves of the Sauuna logo, drawn four ways (issue #37), twice
again for Sauna Demo (#53), and twice for Premium, with the family's gold star (#9).

The waves are the logo's (logo/sauuna-logo.svg in the private wkusnierczyk/sauuna): three steam
waves, each 24 short round-capped strokes tapering from thick at the foot to thin at the top,
normalised to 54 units wide in a 100-unit box centred on the origin (WAVES, the one copy of the
geometry). DRAWINGS puts them on a ground at the owner's picked scale (#37, 2026-12-23):

    icon          Lite's launcher icon: orange waves at 1.55, transparent
    premium       Premium's: the icon drawing with the gold star on its black disc, top right
    dev           the development build's (so Sauna Beta's too): black waves at 1.20 on an orange disc
    cover         Lite's store cover, and the beta's upload: orange waves at 1.30 on black
    premium-cover Premium's: the cover drawing with the star
    dev-cover     the development build's cover, never uploaded: black waves at 1.30 on orange
    demo          Sauna Demo's launcher icon: the dev drawing, as the playbook has a demo's inverted
    demo-cover    Sauna Demo's store cover, partly inverted (the picture on its main colour, its parts
                  inverted where they would vanish into it): the waves, of one colour, turn black, so
                  it is the dev-cover drawing

Premium's two are Lite's with the star on top, and nothing else (STAR): the playbook's Premium mark
(premium.md; reference/graphics.md, Each build's launcher icon and cover), as Matrix, Heartrate Time
and Rockits draw it. Its disc hides the top of the right wave, which is not moved clear of it.

Each is an SVG (svg()), drawn by rsvg-convert, as the owner's mock-up drew it in the browser.

The renderers of make icons: garmin-graphics-generator icons -R tools/launcher_icon.py calls render(size)
once per size the products' devices ask for, and writes resources-icon-<size>/;
-R tools/launcher_icon.py:render_premium writes premium/resources-icon-<size>/, which only premium.jungle
maps, -R tools/launcher_icon.py:render_dev dev/resources-icon-<size>/, which only dev.jungle maps, and
-R tools/launcher_icon.py:render_demo demo/resources-icon-<size>/, which only demo.jungle maps.
Run as a script, it renders one size to a file, prints a drawing's SVG, writes what that command does
not (the covers and the GitHub Pages site's icons), or checks everything it draws against the drawings
(what garmin-graphics-generator icons --check does not: it checks sizes and the mapping only):

    python3 tools/launcher_icon.py [premium|dev|demo] <size> <out.png>
    python3 tools/launcher_icon.py svg icon|premium|dev|cover|premium-cover|dev-cover|demo|demo-cover
    python3 tools/launcher_icon.py cover
    python3 tools/launcher_icon.py sign
    python3 tools/launcher_icon.py check

cover writes Lite's store cover (store/lite/graphics/SaunaCover.png), Premium's
(store/premium/graphics/SaunaPremiumCover.png), the development build's
(docs/images/SaunaDevCover.png), Sauna Demo's (store/demo/graphics/SaunaDemoCover.png), and the site's
icons, Lite's icon at 32 px with its transparency
and at 180 px on black (docs/images/icon-32.png and icon-180.png, which .gitattributes keeps out of
Git LFS: GitHub Pages serves an LFS file's pointer). make icons runs it after the launcher icons.
sign writes the watch app's heat icon (source/Icons.mc, HEAT_SIGN): the waves white on the heat-orange
disc, laid out as the dev drawing is, in whole hundredths of the disc's radius, every three strokes of a
wave merged into one (heat_sign()); make icons runs it too. check also holds that constant to WAVES,
and the watch simulator's copy of the waves (design/simulations/watch.html, LOGO_WAVES, which draws the
launcher icon in its activity list and derives the same sign from it) to WAVES.

Needs rsvg-convert (macOS: brew install librsvg; Linux: librsvg2-bin). Pillow too for the renderers,
cover and check: garmin-graphics-generator's environment has it (docs/graphics.md).
"""
import io
import json
import math
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
USAGE = "usage: python3 tools/launcher_icon.py [premium|dev|demo] <size> <out.png> | svg <drawing> | cover | sign | check"
NO_RSVG = "rsvg-convert not found: brew install librsvg (macOS) or apt install librsvg2-bin (Linux)"
# Two versions of librsvg antialias an edge a little differently, so a channel may differ by this
# much; a changed drawing differs by far more.
TOLERANCE = 12

# The app's heat orange (resources/palette/palette.json's heat), and black.
ORANGE = "#FF8A3D"
BLACK = "#000000"

# Premium's mark, the family's gold star (playbook, reference/graphics.md, Each build's launcher icon
# and cover), as fractions of the edge: five points on a circle of radius 0.19, 0.04 from the top and
# the right edges, the inner corners at 0.45 of that radius, on a black disc 1.12 times the radius.
# The same on the icon and the cover; it may hide part of the waves, and is neither made smaller nor
# moved to spare them. The SVG's disc is a true circle, antialiased, so no rounding of its radius can
# leave a speck of what it hides.
GOLD = "#FFC42E"
STAR_RADIUS = 0.19
STAR_INSET = 0.04
STAR_INNER = 0.45
STAR_DISC = 1.12

# The logo's three waves: [x1, y1, x2, y2, stroke width] per stroke, in the 100-unit box
# (viewBox -50 -50 100 100), 54 units wide with the strokes' round caps, centred on the origin. The
# watch simulator holds a copy (LOGO_WAVES), which check compares.
WAVES = [
    # The left wave.
    (-19.34, 12.15, -17.66, 11.07, 5.18), (-17.66, 11.07, -16.1, 9.99, 5.04), (-16.1, 9.99, -14.79, 8.91, 4.9),
    (-14.79, 8.91, -13.82, 7.83, 4.76), (-13.82, 7.83, -13.26, 6.75, 4.62), (-13.26, 6.75, -13.16, 5.67, 4.48),
    (-13.16, 5.67, -13.53, 4.59, 4.34), (-13.53, 4.59, -14.33, 3.51, 4.2), (-14.33, 3.51, -15.5, 2.43, 4.06),
    (-15.5, 2.43, -16.97, 1.35, 3.92), (-16.97, 1.35, -18.61, 0.27, 3.78), (-18.61, 0.27, -20.31, -0.81, 3.64),
    (-20.31, -0.81, -21.93, -1.89, 3.5), (-21.93, -1.89, -23.36, -2.97, 3.36), (-23.36, -2.97, -24.49, -4.05, 3.22),
    (-24.49, -4.05, -25.23, -5.13, 3.08), (-25.23, -5.13, -25.53, -6.21, 2.94), (-25.53, -6.21, -25.36, -7.29, 2.8),
    (-25.36, -7.29, -24.74, -8.37, 2.66), (-24.74, -8.37, -23.72, -9.45, 2.52), (-23.72, -9.45, -22.37, -10.53, 2.37),
    (-22.37, -10.53, -20.78, -11.61, 2.23), (-20.78, -11.61, -19.09, -12.69, 2.09), (-19.09, -12.69, -17.42, -13.77, 1.95),
    # The middle wave.
    (-0.38, 12.15, 1.3, 11.07, 5.18), (1.3, 11.07, 2.86, 9.99, 5.04), (2.86, 9.99, 4.17, 8.91, 4.9),
    (4.17, 8.91, 5.14, 7.83, 4.76), (5.14, 7.83, 5.7, 6.75, 4.62), (5.7, 6.75, 5.8, 5.67, 4.48),
    (5.8, 5.67, 5.44, 4.59, 4.34), (5.44, 4.59, 4.63, 3.51, 4.2), (4.63, 3.51, 3.46, 2.43, 4.06),
    (3.46, 2.43, 1.99, 1.35, 3.92), (1.99, 1.35, 0.35, 0.27, 3.78), (0.35, 0.27, -1.35, -0.81, 3.64),
    (-1.35, -0.81, -2.97, -1.89, 3.5), (-2.97, -1.89, -4.4, -2.97, 3.36), (-4.4, -2.97, -5.53, -4.05, 3.22),
    (-5.53, -4.05, -6.27, -5.13, 3.08), (-6.27, -5.13, -6.57, -6.21, 2.94), (-6.57, -6.21, -6.4, -7.29, 2.8),
    (-6.4, -7.29, -5.78, -8.37, 2.66), (-5.78, -8.37, -4.76, -9.45, 2.52), (-4.76, -9.45, -3.4, -10.53, 2.37),
    (-3.4, -10.53, -1.82, -11.61, 2.23), (-1.82, -11.61, -0.13, -12.69, 2.09), (-0.13, -12.69, 1.54, -13.77, 1.95),
    # The right wave.
    (18.58, 12.15, 20.26, 11.07, 5.18), (20.26, 11.07, 21.82, 9.99, 5.04), (21.82, 9.99, 23.13, 8.91, 4.9),
    (23.13, 8.91, 24.1, 7.83, 4.76), (24.1, 7.83, 24.66, 6.75, 4.62), (24.66, 6.75, 24.76, 5.67, 4.48),
    (24.76, 5.67, 24.4, 4.59, 4.34), (24.4, 4.59, 23.6, 3.51, 4.2), (23.6, 3.51, 22.42, 2.43, 4.06),
    (22.42, 2.43, 20.95, 1.35, 3.92), (20.95, 1.35, 19.31, 0.27, 3.78), (19.31, 0.27, 17.61, -0.81, 3.64),
    (17.61, -0.81, 15.99, -1.89, 3.5), (15.99, -1.89, 14.56, -2.97, 3.36), (14.56, -2.97, 13.43, -4.05, 3.22),
    (13.43, -4.05, 12.69, -5.13, 3.08), (12.69, -5.13, 12.39, -6.21, 2.94), (12.39, -6.21, 12.56, -7.29, 2.8),
    (12.56, -7.29, 13.18, -8.37, 2.66), (13.18, -8.37, 14.2, -9.45, 2.52), (14.2, -9.45, 15.56, -10.53, 2.37),
    (15.56, -10.53, 17.14, -11.61, 2.23), (17.14, -11.61, 18.83, -12.69, 2.09), (18.83, -12.69, 20.5, -13.77, 1.95),]

# The drawings: the ground (a square filling the box, a disc of radius 48, or none), the waves'
# colour, their scale about the centre, and whether the star is on top.
DRAWINGS = {
    "icon": {"ink": ORANGE, "scale": 1.55},
    "dev": {"disc": ORANGE, "ink": BLACK, "scale": 1.20},
    "cover": {"ground": BLACK, "ink": ORANGE, "scale": 1.30},
    "dev-cover": {"ground": ORANGE, "ink": BLACK, "scale": 1.30},
}
# Sauna Demo's are the development build's (playbook, reference/graphics.md, Each build's launcher
# icon and cover), kept as drawings of their own so that either can change alone.
DRAWINGS["demo"] = dict(DRAWINGS["dev"])
DRAWINGS["demo-cover"] = dict(DRAWINGS["dev-cover"])
# Premium's are Lite's and the star, so that the two editions cannot drift apart.
DRAWINGS["premium"] = {**DRAWINGS["icon"], "star": True}
DRAWINGS["premium-cover"] = {**DRAWINGS["cover"], "star": True}
DISC_RADIUS = 48

# The store covers: 500 x 500 is the size the store's dashboard asks for, and it takes at most 300 KB
# (playbook, reference/graphics.md, Store imagery). Lite's is the public one, and Sauna Beta uploads
# it too (Garmin adds its own beta mark); Premium's is Lite's with the star. The development build's
# is never uploaded, so it is kept with the site's images rather than under store/.
COVERS = {
    "cover": ROOT / "store" / "lite" / "graphics" / "SaunaCover.png",
    "premium-cover": ROOT / "store" / "premium" / "graphics" / "SaunaPremiumCover.png",
    "dev-cover": ROOT / "docs" / "images" / "SaunaDevCover.png",
    "demo-cover": ROOT / "store" / "demo" / "graphics" / "SaunaDemoCover.png",
}
COVER_SIZE = 500
COVER_LIMIT = 300 * 1000
# What shows behind the public icon where it is transparent, on the 180 px site icon.
GROUND = (0, 0, 0)
# The site's icons, by size: the favicon keeps its transparency, the Apple touch icon is on GROUND,
# as iOS would put it on black anyway.
SITE_ICONS = {
    32: ROOT / "docs" / "images" / "icon-32.png",
    180: ROOT / "docs" / "images" / "icon-180.png",
}
# Premium's launcher icons and the development build's. No fallback of their own: every product
# their manifests list is mapped in premium.jungle and dev.jungle, and garmin-graphics-generator icons
# --check reports one that is not.
PREMIUM_ICONS = ROOT / "premium"
DEV_ICONS = ROOT / "dev"
# Sauna Demo's, likewise mapped in demo.jungle.
DEMO_ICONS = ROOT / "demo"
SIMULATOR = ROOT / "design" / "simulations" / "watch.html"
# The watch app's heat icon: its sign is the waves as the dev drawing lays them out on its disc, in whole
# hundredths of the disc's radius, with every MERGE strokes of a wave drawn as one. Three keeps the
# shape within about half a pixel of the curve at the largest icon (radius 32 at 454 px) in 24 draw calls, which
# every frame pays for each icon shown. The simulator's HEAT_SIGN derives the same from LOGO_WAVES.
ICONS = ROOT / "source" / "Icons.mc"
MERGE = 3
SIGN = re.compile(r"    const HEAT_SIGN = \[.*?\] as Array<Number>;\n", re.S)


def number(value):
    """A coordinate as the SVG writes it: no trailing zeros."""
    return f"{value:g}"


def star():
    """Premium's star and the disc behind it, as SVG elements in the 100-unit box: ten corners from
    the top one clockwise, outer and inner by turns, in the top right corner."""
    r = 100 * STAR_RADIUS
    cx, cy = 50 - 100 * STAR_INSET - r, -50 + 100 * STAR_INSET + r
    points = []
    for k in range(10):
        reach, angle = (r if k % 2 == 0 else r * STAR_INNER), -math.pi / 2 + k * math.pi / 5
        points.append(f"{cx + reach * math.cos(angle):.3f},{cy + reach * math.sin(angle):.3f}")
    return [f'<circle cx="{number(cx)}" cy="{number(cy)}" r="{number(round(r * STAR_DISC, 3))}" fill="{BLACK}"/>',
            f'<polygon points="{" ".join(points)}" fill="{GOLD}"/>']


def svg(name):
    """A drawing as an SVG document."""
    drawing = DRAWINGS[name]
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="-50 -50 100 100">']
    if "ground" in drawing:
        parts.append(f'<rect x="-50" y="-50" width="100" height="100" fill="{drawing["ground"]}"/>')
    if "disc" in drawing:
        parts.append(f'<circle r="{DISC_RADIUS}" fill="{drawing["disc"]}"/>')
    parts.append(f'<g transform="scale({number(drawing["scale"])})" fill="none" '
                 f'stroke="{drawing["ink"]}" stroke-linecap="round">')
    for x1, y1, x2, y2, width in WAVES:
        parts.append(f'<line x1="{number(x1)}" y1="{number(y1)}" x2="{number(x2)}" y2="{number(y2)}" '
                     f'stroke-width="{number(width)}"/>')
    parts.append("</g>")
    if drawing.get("star"):
        parts += star()
    parts.append("</svg>")
    return "\n".join(parts) + "\n"


def rasterise(size, name):
    """A drawing at size x size by rsvg-convert, as PNG bytes."""
    if shutil.which("rsvg-convert") is None:
        raise RuntimeError(NO_RSVG)
    result = subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size)],
                            input=svg(name).encode(), capture_output=True)
    if result.returncode:
        raise RuntimeError("rsvg-convert failed: " + result.stderr.decode(errors="replace").strip())
    return result.stdout


def draw(size, name):
    """A drawing at size x size, as an RGBA Pillow image."""
    from PIL import Image
    with Image.open(io.BytesIO(rasterise(size, name))) as image:
        return image.convert("RGBA")


def render(size):
    """Lite's launcher icon at size x size: the renderer garmin-graphics-generator calls."""
    return draw(size, "icon")


def render_premium(size):
    """Premium's launcher icon at size x size: the renderer garmin-graphics-generator calls for
    premium/resources-icon-<size>/."""
    return draw(size, "premium")


def render_dev(size):
    """The development build's launcher icon at size x size: the renderer
    garmin-graphics-generator calls for dev/resources-icon-<size>/."""
    return draw(size, "dev")


def render_demo(size):
    """Sauna Demo's launcher icon at size x size: the renderer garmin-graphics-generator calls for
    demo/resources-icon-<size>/."""
    return draw(size, "demo")


def cover(name):
    """A store cover, opaque."""
    return draw(COVER_SIZE, name).convert("RGB")


def site_icon(size):
    """One of the site's icons: Lite's icon, the larger on GROUND."""
    from PIL import Image
    icon = render(size)
    if size < 180:
        return icon
    image = Image.new("RGBA", (size, size), GROUND + (255,))
    image.alpha_composite(icon)
    return image.convert("RGB")


def write_covers():
    for name, path in COVERS.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        cover(name).save(path, optimize=True)
        print(f"  {COVER_SIZE}x{COVER_SIZE}  {path.relative_to(ROOT)}  ({path.stat().st_size} bytes, {name})")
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


def heat_sign():
    """The heat icon's sign: [x1, y1, x2, y2, width] per merged stroke, flat, in whole hundredths of
    the disc's radius, rounded half up as the simulator's Math.round does."""
    unit = DRAWINGS["dev"]["scale"] * 100 / DISC_RADIUS
    sign = []
    for i in range(0, len(WAVES), MERGE):
        group = WAVES[i:i + MERGE]
        # Added left to right, as the simulator's reduce does: sum() compensates its rounding (Python
        # 3.12 on), and a mean width of 4.2 gives 10.5 hundredths, which the two would round apart.
        width = 0
        for stroke in group:
            width += stroke[4]
        width /= len(group)
        for value in (group[0][0], group[0][1], group[-1][2], group[-1][3], width):
            sign.append(math.floor(value * unit + 0.5))
    return sign


def sign_constant():
    """HEAT_SIGN as source/Icons.mc declares it, four strokes a line."""
    sign, step = heat_sign(), 4 * 5
    rows = [", ".join(str(v) for v in sign[i:i + step]) for i in range(0, len(sign), step)]
    return "    const HEAT_SIGN = [\n" + ",\n".join("        " + row for row in rows) + "\n    ] as Array<Number>;\n"


def write_sign():
    text = ICONS.read_text(encoding="utf-8")
    if not SIGN.search(text):
        raise RuntimeError(f"{ICONS.relative_to(ROOT)} has no HEAT_SIGN to write")
    ICONS.write_text(SIGN.sub(lambda _: sign_constant(), text, count=1), encoding="utf-8")
    print(f"  {ICONS.relative_to(ROOT)}  HEAT_SIGN, {len(heat_sign()) // 5} strokes")


def simulator_waves():
    """The watch simulator's copy of the waves, or None if it has none."""
    found = re.search(r"const LOGO_WAVES = (\[.*?\]);", SIMULATOR.read_text(encoding="utf-8"), re.S)
    return json.loads(found[1]) if found else None


def check():
    """Every committed launcher icon of every build, the covers and the site's icons against the
    drawings, and the simulator's waves against WAVES; returns the exit status."""
    from PIL import Image
    bad = 0

    def fail(message):
        nonlocal bad
        print(f"  FAIL  {message}")
        bad += 1

    def icons(root, renderer, extra, what):
        nonlocal bad
        before = bad
        paths = sorted(root.glob("resources-icon-*/drawables/launcher_icon.png"))
        if not paths:
            fail(f"no {root.relative_to(ROOT) if root != ROOT else '.'}/resources-icon-<size>/ holds a launcher_icon.png")
            return
        for path in paths + extra:
            with Image.open(path) as image:
                size = image.size
            named = re.search(r"resources-icon-(\d+)", str(path))
            if named and size != (int(named[1]),) * 2:
                fail(f"{path.relative_to(ROOT)} is {size}")
                continue
            off = differs(path, renderer(size[0]))
            if off > TOLERANCE:
                fail(f"{path.relative_to(ROOT)} is not the drawing (a channel differs by {off}): make icons")
        if bad == before:
            print(f"  OK    {what} are the drawing's")

    icons(ROOT, render, [ROOT / "resources" / "drawables" / "launcher_icon.png"], "Lite's launcher icons")
    icons(PREMIUM_ICONS, render_premium, [], "Premium's launcher icons")
    icons(DEV_ICONS, render_dev, [], "the development build's launcher icons")
    icons(DEMO_ICONS, render_demo, [], "Sauna Demo's launcher icons")

    for name, path in COVERS.items():
        before = bad
        rel = path.relative_to(ROOT)
        if not path.exists():
            fail(f"{rel} is missing: make icons")
            continue
        with Image.open(path) as image:
            size = image.size
        weight = path.stat().st_size
        if size != (COVER_SIZE, COVER_SIZE):
            fail(f"{rel} is {size[0]}x{size[1]}, not {COVER_SIZE}x{COVER_SIZE}: make icons")
        elif weight > COVER_LIMIT:
            fail(f"{rel} is {weight} bytes, more than the store's {COVER_LIMIT // 1000} KB")
        else:
            off = differs(path, cover(name))
            if off > TOLERANCE:
                fail(f"{rel} is not the drawing (a channel differs by {off}): make icons")
        if bad == before:
            print(f"  OK    {rel} is the drawing at {COVER_SIZE}x{COVER_SIZE}, {weight} bytes")

    before = bad
    for size, path in SITE_ICONS.items():
        rel = path.relative_to(ROOT)
        if not path.exists():
            fail(f"{rel} is missing: make icons")
            continue
        off = differs(path, site_icon(size))
        if off > TOLERANCE:
            fail(f"{rel} is not the drawing at {size}x{size} (a channel differs by {off}): make icons")
    if bad == before:
        print("  OK    the site's icons are the drawing's")

    copy = simulator_waves()
    rel = SIMULATOR.relative_to(ROOT)
    if copy is None:
        fail(f"{rel} has no LOGO_WAVES")
    elif [list(segment) for segment in WAVES] != copy:
        fail(f"{rel}'s LOGO_WAVES are not tools/launcher_icon.py's WAVES")
    else:
        print(f"  OK    {rel}'s LOGO_WAVES are the waves")

    rel = ICONS.relative_to(ROOT)
    found = SIGN.search(ICONS.read_text(encoding="utf-8"))
    if found is None:
        fail(f"{rel} has no HEAT_SIGN")
    elif found[0] != sign_constant():
        fail(f"{rel}'s HEAT_SIGN is not the waves' sign: make icons")
    else:
        print(f"  OK    {rel}'s HEAT_SIGN is the waves' sign")
    return 1 if bad else 0


def main(argv):
    if argv == ["check"]:
        return check()
    if argv == ["cover"]:
        write_covers()
        return 0
    if argv == ["sign"]:
        write_sign()
        return 0
    if len(argv) == 2 and argv[0] == "svg" and argv[1] in DRAWINGS:
        sys.stdout.write(svg(argv[1]))
        return 0
    name = "icon"
    if argv[:1] in (["premium"], ["dev"], ["demo"]):
        name, argv = argv[0], argv[1:]
    if len(argv) == 2 and argv[0].isdigit() and int(argv[0]) > 0:
        pathlib.Path(argv[1]).write_bytes(rasterise(int(argv[0]), name))
        return 0
    print(USAGE, file=sys.stderr)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except RuntimeError as error:
        sys.exit(str(error))
