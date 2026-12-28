#!/usr/bin/env python3
"""The logo the app shows when it starts (design/design.md §5.1, #46): a bitmap per screen size.

The source is design/logo/sauuna-logo-on-dark.svg, the Sauuna logo for dark grounds (the owner's, all
rights reserved: neither the repository's MIT licence nor the fonts' OFL). rsvg-convert draws its whole
viewBox at 0.62 of each screen's width, on black, for every target resolution of
resources/fonts/resolutions.json, into resources-round-<W>x<H>/drawables/, the folders the compiler
picks by the product's device family, as it picks the fonts:

    logo.png        a full-colour screen's: the SVG's own colours
    logo-mip.png    a 64-colour MIP screen's: the ink and the steam in the MIP palette's text and heat
                    (resources-mip/palette, as the rest of the app draws there), each channel then
                    put to the nearest of the screen's four levels, so the compiler has nothing to
                    dither

The splash centres the wordmark, not the whole logo (the steam above it): write also puts the middle of
the simulator's LOGO_TEXT, the wordmark's ink in the viewBox, into source/Splash.mc as TEXT_MIDDLE, below
the logo's top in widths of the logo, and check holds it there.

Which of the two a size gets is its products' kind of screen, read from the device definitions
(tools/mip-jungle.py's is_mip): every product of one family is the one kind, or this refuses to write.
Its drawables.xml names the file, so a check without the definitions still knows which drawing to
hold it to.

    python3 tools/logo.py write     (make logo: the bitmaps, their drawables.xml and TEXT_MIDDLE; needs the definitions)
    python3 tools/logo.py check     (make check-logo: the committed bitmaps against the SVG)
    python3 tools/logo.py kinds     (make check-mip: each size's kind against its products'; Python alone)

check redraws every bitmap and compares decoded pixels, not file bytes: every pixel opaque, as drawn on
black (a transparent one, whatever its colour, would draw the ground or nothing); within TOLERANCE a channel for
a full-colour one (two librsvg versions antialias an edge a little differently), and for a MIP one each
channel one of the four levels and no further from the drawing than half a step and TOLERANCE. It also
holds each drawables.xml to what write puts there, every target to a folder and no folder to a size that
is not a target, the watch simulator's copy of the logo (design/simulations/watch.html, LOGO) to the
SVG, and, where the device definitions are present, the kinds.

Needs rsvg-convert (macOS: brew install librsvg; Linux: librsvg2-bin) and Pillow for write and check:
GRAPHICS_PYTHON, as for the launcher icons (docs/graphics.md).
"""
import importlib.util
import io
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "design" / "logo" / "sauuna-logo-on-dark.svg"
RESOLUTIONS = ROOT / "resources" / "fonts" / "resolutions.json"
MIP_PALETTE = ROOT / "resources-mip" / "palette" / "palette.json"
SIMULATOR = ROOT / "design" / "simulations" / "watch.html"
SPLASH = ROOT / "source" / "Splash.mc"
MIDDLE = re.compile(r"static const TEXT_MIDDLE = ([0-9.]+);")
USAGE = "usage: python3 tools/logo.py write | check | kinds"
NO_RSVG = "rsvg-convert not found: brew install librsvg (macOS) or apt install librsvg2-bin (Linux)"

# The logo's width, as a fraction of the screen's (design.md §5.1; the simulator's drawSplash).
WIDTH = 0.62
# The SVG's two colours, which a MIP screen's drawing replaces with the palette's text and heat.
INK, HEAT = "#efe9e2", "#f2803f"
GROUND = "#000000"
FILES = {False: "logo.png", True: "logo-mip.png"}
LEVELS = (0x00, 0x55, 0xAA, 0xFF)
# A channel's leeway between librsvg versions, as for the launcher icons (tools/launcher_icon.py).
TOLERANCE = 12


def _tool(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), ROOT / "tools" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def svg():
    return SOURCE.read_text(encoding="utf-8")


def view_box(text):
    """The SVG's viewBox as (x, y, width, height)."""
    found = re.search(r'viewBox="([^"]+)"', text)
    if not found:
        raise RuntimeError(f"{SOURCE.relative_to(ROOT)} has no viewBox")
    return tuple(float(v) for v in found[1].split())


def targets():
    """The target resolutions, as (width, height, folder), the folder named by the device family."""
    out = []
    for target in json.loads(RESOLUTIONS.read_text())["targets"]:
        w, h = target["resolution"]
        out.append((w, h, ROOT / f"resources-{target['shape']}-{w}x{h}"))
    return out


def size(screen_width):
    """The bitmap's size on a screen this wide: the viewBox at WIDTH of it, whole pixels."""
    _, _, bw, bh = view_box(svg())
    width = int(screen_width * WIDTH + 0.5)
    return width, int(width * bh / bw + 0.5)


def mip_colours():
    palette = json.loads(MIP_PALETTE.read_text())
    return "#" + palette["text"], "#" + palette["heat"]


def drawing(mip):
    """The SVG to draw: its own, or with the MIP palette's colours."""
    text = svg()
    for colour in (INK, HEAT):
        if text.count(f'"{colour}"') != 1:
            raise RuntimeError(f"{SOURCE.relative_to(ROOT)} does not use {colour} exactly once: "
                               "tools/logo.py's INK and HEAT are not its colours")
    if mip:
        ink, heat = mip_colours()
        text = text.replace(f'"{INK}"', f'"{ink}"').replace(f'"{HEAT}"', f'"{heat}"')
    return text


def draw(screen_width, mip):
    """The logo for a screen this wide, as an RGB image on black, before any MIP levels."""
    from PIL import Image
    if shutil.which("rsvg-convert") is None:
        raise RuntimeError(NO_RSVG)
    width, height = size(screen_width)
    result = subprocess.run(["rsvg-convert", "-w", str(width), "-h", str(height), "-b", GROUND],
                            input=drawing(mip).encode(), capture_output=True)
    if result.returncode:
        raise RuntimeError("rsvg-convert failed: " + result.stderr.decode(errors="replace").strip())
    with Image.open(io.BytesIO(result.stdout)) as image:
        return image.convert("RGB")


def level(value):
    """A channel at the nearest of a 64-colour screen's four levels."""
    return min(LEVELS, key=lambda l: abs(l - value))


def bitmap(screen_width, mip):
    """The bitmap as committed: the drawing, put to the MIP levels on a MIP screen."""
    image = draw(screen_width, mip)
    return image.point(level) if mip else image


def drawables(width, height, mip):
    """The size's drawables.xml."""
    _, _, bw, bh = view_box(svg())
    kind = ("in the 64-colour MIP palette's text and heat (resources-mip/palette), each channel at the\n"
            "         nearest of the screen's four levels, so nothing is left to dither"
            if mip else "in its own colours, ink #efe9e2 and steam #f2803f")
    return f"""<resources>

    <!-- The Sauuna logo for dark grounds, shown alone when the app starts (design/design.md §5.1):
         design/logo/sauuna-logo-on-dark.svg at {WIDTH} of this screen's width, {width} x {height}, on black,
         {kind}.

         Copyright 2026 Wacław Kuśnierczyk. All rights reserved: the logo is under neither the
         repository's MIT licence nor the fonts' SIL Open Font License (docs/graphics.md).

         Written by make logo (tools/logo.py); make check-logo holds it to the SVG. -->
    <bitmap id="Logo" filename="{FILES[mip]}" dithering="none" compress="true" />

</resources>
"""


def committed_kind(folder):
    """True for a MIP bitmap, False for a full-colour one, None if the folder has neither or both."""
    found = [mip for mip, name in FILES.items() if (folder / "drawables" / name).exists()]
    return found[0] if len(found) == 1 else None


def family_kinds():
    """{folder: True if the family's products are MIP, False if none is, None if mixed}, for the
    families the manifest's products are of; needs the device definitions."""
    ci, mipj = _tool("ci-devices"), _tool("mip-jungle")
    root = ci.devices_dir()
    kinds = {}
    for product in ci.products(ROOT / "manifest.xml"):
        definition = ci.definition(root, product)
        if definition is None:
            raise RuntimeError(f"no device definition for {product} under {root}")
        folder = ROOT / f"resources-{definition['deviceFamily']}"
        mip = mipj.is_mip(definition)
        kinds[folder] = mip if kinds.get(folder, mip) == mip else None
    return kinds


def text_middle():
    """The watch's TEXT_MIDDLE: the middle of the simulator's LOGO_TEXT (the wordmark's ink, top and
    bottom in the viewBox), below the viewBox's top, in viewBox widths, as source/Splash.mc writes it."""
    found = re.search(r"const LOGO_TEXT = \[([-0-9.]+), ([-0-9.]+)\];", SIMULATOR.read_text(encoding="utf-8"))
    if not found:
        raise RuntimeError(f"{SIMULATOR.relative_to(ROOT)} has no LOGO_TEXT this tool can read")
    _, by, bw, _ = view_box(svg())
    return f"{((float(found[1]) + float(found[2])) / 2 - by) / bw:.5f}"


def write_middle():
    text = SPLASH.read_text(encoding="utf-8")
    if not MIDDLE.search(text):
        raise RuntimeError(f"{SPLASH.relative_to(ROOT)} has no TEXT_MIDDLE to write")
    SPLASH.write_text(MIDDLE.sub(f"static const TEXT_MIDDLE = {text_middle()};", text, count=1), encoding="utf-8")
    print(f"  {SPLASH.relative_to(ROOT)}  TEXT_MIDDLE = {text_middle()}")


def middle_problems():
    """source/Splash.mc's TEXT_MIDDLE against the simulator's LOGO_TEXT."""
    rel = SPLASH.relative_to(ROOT)
    found = MIDDLE.search(SPLASH.read_text(encoding="utf-8"))
    if not found:
        return [f"{rel} has no TEXT_MIDDLE"]
    if found[1] != text_middle():
        return [f"{rel}'s TEXT_MIDDLE is {found[1]}, and the simulator's LOGO_TEXT makes it {text_middle()}: make logo"]
    return []


def write():
    kinds = family_kinds()
    mixed = [f.name for f, k in kinds.items() if k is None]
    if mixed:
        raise RuntimeError("a family with MIP and full-colour products alike, which one bitmap cannot "
                           f"serve: {', '.join(sorted(mixed))}")
    for width, height, folder in targets():
        if folder not in kinds:
            raise RuntimeError(f"{folder.name}: a target of resolutions.json no product is of")
        mip = kinds[folder]
        out = folder / "drawables"
        out.mkdir(parents=True, exist_ok=True)
        for name in FILES.values():
            (out / name).unlink(missing_ok=True)
        image = bitmap(width, mip)
        image.save(out / FILES[mip], optimize=True)
        (out / "drawables.xml").write_text(drawables(*image.size, mip), encoding="utf-8")
        print(f"  {image.size[0]}x{image.size[1]}  {(out / FILES[mip]).relative_to(ROOT)}")
    write_middle()


def kind_problems(kinds):
    """What is wrong with each size's kind, against the products' (family_kinds())."""
    out = []
    for folder, want in sorted(kinds.items()):
        have = committed_kind(folder)
        if want is None:
            out.append(f"{folder.name}: MIP and full-colour products alike, which one bitmap cannot serve")
        elif have is None:
            out.append(f"{folder.name}/drawables has no logo, or both: make logo")
        elif have != want:
            out.append(f"{folder.name}/drawables has {FILES[have]}, and its products want {FILES[want]}: make logo")
    return out


def simulator_problems():
    """The watch simulator's copy of the logo against the SVG."""
    rel = SIMULATOR.relative_to(ROOT)
    found = re.search(r"const LOGO = \{ box: \[([^\]]*)\], width: ([\d.]+), ink: '([^']*)', heat: '([^']*)',"
                      r"\s*word: '([^']*)',\s*steam: '([^']*)'", SIMULATOR.read_text(encoding="utf-8"))
    if not found:
        return [f"{rel} has no LOGO this check can read"]
    text = svg()
    paths = re.findall(r'<path d="([^"]*)"', text)
    width = re.search(r'stroke-width="([^"]*)"', text)
    if (tuple(float(v) for v in found[1].split(",")) != view_box(text) or len(paths) != 2
            or width is None or float(found[2]) != float(width[1])
            or (found[3], found[4]) != (INK, HEAT) or [found[5], found[6]] != paths):
        return [f"{rel}'s LOGO is not {SOURCE.relative_to(ROOT)}: its box, stroke width, colours or paths differ"]
    return []


def check():
    from PIL import Image, ImageChops
    bad = []
    wanted = set()
    for width, height, folder in targets():
        wanted.add(folder)
        rel = (folder / "drawables").relative_to(ROOT)
        mip = committed_kind(folder)
        if mip is None:
            bad.append(f"{rel} has no logo, or both: make logo")
            continue
        path = folder / "drawables" / FILES[mip]
        with Image.open(path) as image:
            alpha = image.convert("RGBA").getchannel("A").getextrema()
            have = image.convert("RGB")
        if alpha != (255, 255):
            # The logo is drawn on opaque black: a transparent pixel would let the ground through,
            # and one fully transparent draws nothing, whatever its colour.
            bad.append(f"{rel}/{FILES[mip]} is not opaque (its alpha runs {alpha[0]} to {alpha[1]}): make logo")
            continue
        if have.size != size(width):
            bad.append(f"{rel}/{FILES[mip]} is {have.size[0]}x{have.size[1]}, not {WIDTH} of {width} px: make logo")
            continue
        xml = (folder / "drawables" / "drawables.xml")
        if not xml.exists() or xml.read_text(encoding="utf-8") != drawables(*have.size, mip):
            bad.append(f"{rel}/drawables.xml is not what make logo writes")
        drawn = draw(width, mip)
        if mip:
            off_level = any(v not in LEVELS for channel in have.split() for v in set(channel.getdata()))
            if off_level:
                bad.append(f"{rel}/{FILES[mip]} has a channel off the four levels of a MIP screen: make logo")
            limit = (LEVELS[1] + 1) // 2 + TOLERANCE
        else:
            limit = TOLERANCE
        off = max(high for _, high in ImageChops.difference(have, drawn).getextrema())
        if off > limit:
            bad.append(f"{rel}/{FILES[mip]} is not the SVG's drawing (a channel differs by {off}): make logo")
        else:
            print(f"  OK    {rel}/{FILES[mip]}, {have.size[0]} x {have.size[1]}, is the SVG's")
    for folder in sorted(ROOT.glob("resources-*/drawables")):
        if folder.parent not in wanted and any((folder / name).exists() for name in FILES.values()):
            bad.append(f"{folder.relative_to(ROOT)} has a logo, and its size is no target of resolutions.json")
    problems = simulator_problems()
    bad += problems
    if not problems:
        print(f"  OK    {SIMULATOR.relative_to(ROOT)}'s LOGO is the SVG's")
    problems = middle_problems()
    bad += problems
    if not problems:
        print(f"  OK    {SPLASH.relative_to(ROOT)}'s TEXT_MIDDLE centres the simulator's LOGO_TEXT")
    if definitions_present():
        problems = kind_problems(family_kinds())
        bad += problems
        if not problems:
            print("  OK    each size's logo is for its products' kind of screen")
    else:
        print("  SKIP  the kinds of screen: no device definitions (make check-mip checks them in CI)")
    for message in bad:
        print(f"  FAIL  {message}")
    return 1 if bad else 0


def definitions_present():
    named = os.environ.get("CIQ_DEVICES")
    dirs = [named] if named else [os.path.expanduser(d) for d in _tool("ci-devices").DEVICE_DIRS]
    return any(os.path.isdir(d) for d in dirs)


def kinds():
    problems = kind_problems(family_kinds())
    for message in problems:
        print(f"  FAIL  {message}")
    if not problems:
        print("  OK    each size's logo is for its products' kind of screen")
    return 1 if problems else 0


def main(argv):
    if argv == ["write"]:
        write()
        return 0
    if argv == ["check"]:
        return check()
    if argv == ["kinds"]:
        return kinds()
    print(USAGE, file=sys.stderr)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except RuntimeError as error:
        sys.exit(str(error))
