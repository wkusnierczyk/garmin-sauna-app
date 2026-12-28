# Graphics

## Launcher icons and covers

Every icon and cover is the three steam waves of the Sauuna logo: three tapering strokes, normalised to
54 units wide in a 100-unit box and centred. `tools/launcher_icon.py` holds their geometry, the one
copy (`WAVES`), and draws them four ways, and twice more for Sauna Demo, each as an SVG that `rsvg-convert` renders
(`python3 tools/launcher_icon.py svg <drawing>` prints one):

| Drawing | Waves | Ground | Used by |
|:--|:--|:--|:--|
| `icon` | heat orange `#FF8A3D`, at 1.55 | transparent | the launcher icon of Lite and Premium; the site's icons |
| `dev` | black, at 1.20 | an orange disc of radius 48 | the launcher icon of the development build, so of Sauna Beta, which is that build |
| `cover` | orange, at 1.30 | black | the store cover, `store/lite/graphics/SaunaCover.png`: Lite's, and the one Sauna Beta is uploaded with (the store adds its own beta mark) |
| `dev-cover` | black, at 1.30 | orange | the development build's cover, `docs/images/SaunaDevCover.png`: never uploaded, kept out of `store/` so that it is never taken for a listing's |
| `demo` | as `dev` | as `dev` | Sauna Demo's launcher icon, the inverse, as the playbook gives a demo |
| `demo-cover` | as `dev-cover` | as `dev-cover` | Sauna Demo's store cover, `store/demo/graphics/SaunaDemoCover.png`, partly inverted: the picture on its main colour, the waves, of one colour, black |

Premium's icon and cover are Lite's with the family's gold star (decided, #37); until Premium's imagery is drawn (#9), they are Lite's.

| `cover` | `dev-cover` | `demo-cover` |
|:-:|:-:|:-:|
| ![The store cover](../store/lite/graphics/SaunaCover.png) | ![The development build's cover](images/SaunaDevCover.png) | ![Sauna Demo's cover](../store/demo/graphics/SaunaDemoCover.png) |

`make icons` renders the public icon at every size the products ask for into `resources-icon-<size>/`,
mapped in `monkey.jungle`, and the development build's into `dev/resources-icon-<size>/`, mapped in
`dev.jungle` after `monkey.jungle`'s entries, so that its icon wins in that build and no store build
reads it, and Sauna Demo's into `demo/resources-icon-<size>/`, mapped in `demo.jungle` the same way
([`garmin-graphics-generator`](https://github.com/wkusnierczyk/garmin-graphics-generator) 0.8.1
or newer, `-R tools/launcher_icon.py`, `-R tools/launcher_icon.py:render_dev` and `:render_demo`). Then
it draws the three covers and the site's icons (below), all in one Pillow. `make check-icons` checks the
three mappings and
compares every icon, cover and site icon with its drawing, and the watch simulator's copy of the waves
(`LOGO_WAVES` in `design/simulations/watch.html`, which draws the public icon in its activity list) with
`WAVES`.

One public icon serves every device. The system's activity list shows each built-in activity as a
coloured glyph on no ground, on the older interface (fēnix 7, epix Pro, as on the owner's epix) and on
the newer one (fēnix 8, Forerunner 965) alike. It shows an app's launcher icon as the bitmap is, so
orange waves on no ground sit among them. Every device in the manifests belongs to those families. The
simulator's list draws the other activities the same way.

The app's own heat icon, on the heat notice, in the lists of programs and phases and on the session
banner, is the same waves laid out as the `dev` drawing, but white on the heat-orange disc, so that it
stays one of the set with cold and rest. The watch draws it as 24 straight strokes, each three of a
wave's 24 merged into one at their mean width (within about half a pixel of the curve at the largest icon, in about
as many draw calls as the old sign), in whole hundredths of the disc's radius and never thinner than
1 px. `make icons` writes that constant (`HEAT_SIGN` in `source/Icons.mc`, `tools/launcher_icon.py
sign`) and `make check-icons` holds it to `WAVES`; the simulator derives the same strokes from
`LOGO_WAVES`, and `make golden` pins them for the watch's tests.

Each supported product is mapped to the icon its device asks for:

| Product             |    Icon |
| :------------------ | ------: |
| d2mach2             | 65 x 65 |
| d2mach2pro          | 65 x 65 |
| fenix847mm          | 65 x 65 |
| fenix8pro47mm       | 65 x 65 |
| fenix947mm          | 65 x 65 |
| fenix9pro47mm       | 65 x 65 |
| fenix9pro51mm       | 65 x 65 |
| fr57047mm           | 65 x 65 |
| fr965               | 65 x 65 |
| fr970               | 65 x 65 |
| marq3               | 65 x 65 |
| d2mach1             | 60 x 60 |
| descentg2           | 60 x 60 |
| descentmk343mm      | 60 x 60 |
| descentmk351mm      | 60 x 60 |
| epix2               | 60 x 60 |
| epix2pro42mm        | 60 x 60 |
| epix2pro47mm        | 60 x 60 |
| epix2pro51mm        | 60 x 60 |
| fenix843mm          | 60 x 60 |
| fenix943mm          | 60 x 60 |
| fenix9pro43mm       | 60 x 60 |
| fenixe              | 60 x 60 |
| fr265               | 60 x 60 |
| fr265s              | 60 x 60 |
| instinct3amoled45mm | 60 x 60 |
| instinct3amoled50mm | 60 x 60 |
| marq2               | 60 x 60 |
| marq2aviator        | 60 x 60 |
| fr165               | 54 x 54 |
| fr165m              | 54 x 54 |
| fr170               | 54 x 54 |
| fr170m              | 54 x 54 |
| fr57042mm           | 54 x 54 |
| fr70                | 54 x 54 |
| enduro3             | 40 x 40 |
| enduro4             | 40 x 40 |
| fenix7              | 40 x 40 |
| fenix7pro           | 40 x 40 |
| fenix7pronowifi     | 40 x 40 |
| fenix7s             | 40 x 40 |
| fenix7spro          | 40 x 40 |
| fenix7x             | 40 x 40 |
| fenix7xpro          | 40 x 40 |
| fenix7xpronowifi    | 40 x 40 |
| fenix8solar47mm     | 40 x 40 |
| fenix8solar51mm     | 40 x 40 |
| fenix9prosolar47mm  | 40 x 40 |
| fenix9prosolar51mm  | 40 x 40 |
| fr255m              | 40 x 40 |
| fr955               | 40 x 40 |

## The logo when the app starts

The app opens on the Sauuna logo for dark grounds, alone, on black, for 3 s, then shows the mode list.
The wordmark is centred on the screen and the steam sits above it, since the steam weighs little and the
whole logo centred would sit low (`design/design.md` §5.1; `source/Splash.mc`). Its source is
`design/logo/sauuna-logo-on-dark.svg`, the wordmark stroked in `#efe9e2` and the steam filled in
`#f2803f`, copied from the typeface project (wkusnierczyk/sauuna, `logo/`). `make logo`
(`tools/logo.py`) draws the SVG's whole viewBox at 0.62 of each target screen's width
(`resources/fonts/resolutions.json`), on black, into `resources-round-<W>x<H>/drawables/`, which the
compiler picks by the product's device family, as it picks the fonts:

| Screen | Bitmap | Drawn |
|:--|:--|:--|
| 240 x 240 | `logo-mip.png`, 149 x 70 | for a 64-colour MIP screen |
| 260 x 260 | `logo-mip.png`, 161 x 75 | for a 64-colour MIP screen |
| 280 x 280 | `logo-mip.png`, 174 x 81 | for a 64-colour MIP screen |
| 360 x 360 | `logo.png`, 223 x 104 | in the SVG's colours |
| 390 x 390 | `logo.png`, 242 x 113 | in the SVG's colours |
| 416 x 416 | `logo.png`, 258 x 121 | in the SVG's colours |
| 454 x 454 | `logo.png`, 281 x 131 | in the SVG's colours |
| 466 x 466 | `logo.png`, 289 x 135 | in the SVG's colours |

A MIP screen's logo is drawn as the rest of the app is drawn there: the ink in the MIP palette's text
and the steam in its heat (`resources-mip/palette`, white and `#FF5500`), then each channel put to the
nearest of the screen's four levels, so that the compiler has nothing left to dither. Which drawing a
size gets is its products' kind of screen, from the device definitions; every product of a family is
one kind, or `make logo` refuses to write. The file's name says which it is, so that a check without the
definitions knows what to hold it to. The bitmaps are compressed (`compress="true"`, lossless), which
takes about 26 KB off the epix Pro (Gen 2) 47 mm's build, and the app loads one only while the logo
shows.

`make check-logo` (Pillow and `rsvg-convert`, in `GRAPHICS_PYTHON`, as for the icons; CI runs it)
redraws every bitmap and compares pixels, holds each `drawables.xml` to what `make logo` writes, every
target to its folder, and the watch simulator's copy of the logo (`LOGO` in
`design/simulations/watch.html`) to the SVG. `make logo` also writes, and `make check-logo` holds, the
watch's `TEXT_MIDDLE` (`source/Splash.mc`): the middle of the simulator's `LOGO_TEXT`, the wordmark's ink
in the viewBox, below the logo's top in widths of the logo, which the watch puts on the screen's centre,
to the nearest pixel. Where the device definitions are present it also holds
each size to its products' kind of screen, as `make check-mip` does in CI.

**The logo is not under the repository's licence.** Copyright 2026 Wacław Kuśnierczyk, all rights
reserved: `design/logo/` and the bitmaps drawn from it are under neither the MIT licence nor the fonts'
SIL Open Font License. Each `drawables.xml` beside a bitmap says so too.

`make screens` does not capture it: the capture build poses the app's screens, and the logo is not one.

## Screens

`docs/images/screens-amoled.png` and `screens-mip.png` show every screen on the epix Pro (Gen 2) 47 mm and
on the fēnix 7X, drawn by the app itself from made-up sessions. `make screens` captures them in the
tester image, so it needs Docker and nothing opens on the desktop. No check can tell that they are out
of date: rerun it after any change to what a screen draws. It also writes the store gallery, the hero
and the site's pictures (below) from the same two captures.

![The screens on the fēnix 7X](images/screens-mip.png)

## The store's images

Lite's, in `store/lite/graphics/`, beside its texts, as the family keeps them. Premium has none yet.

| File | What | Made by |
|:--|:--|:--|
| `SaunaCover.png` | the store cover, the `cover` drawing (above) at 500 x 500, at most 300 KB; Sauna Beta is uploaded with it too | `make icons` (`tools/launcher_icon.py cover`), checked by `make check-icons` |
| `Sauna1.png` to `Sauna5.png` | the gallery: watch renders 200 px wide, on white, of the epix Pro (Gen 2) 47 mm | `make screens` (`tools/make-screens.py --gallery`) |
| `SaunaCapture.png` | the third picture's screen, 416 x 416, nothing composited | `make screens` |
| `SaunaHero.png` | the hero, 1440 x 720, the one size the store takes: the gallery's five screens on five epix Pro (Gen 2) 47 mm watches, on white | `make screens`, through `ghg` (below) |
| `SaunaHero-small.png` | the same, 900 x 450: the README's banner, not uploaded | `make screens`, through `ghg` |

The gallery shows what a buyer should see, in this order: the first screen, Tracker or Program; the
Classic Finnish program; a sauna step under way, on the large running screen, with the heart rate, its
zone and the ring; the pause menu, Resume and End; and a session's summary. They are Lite's screens: the capture build leaves
out `(:premium)`, as Lite does. They are poses 0, 2, 5, 10 and 12 of `capture/Capture.mc`
(`EDITIONS` in `tools/make-screens.py`), taken from the AMOLED capture alone, as the family's galleries
are. They are the app's own drawing, never an image model's.

| ![Tracker or Program](images/Sauna1.webp) | ![A program](images/Sauna2.webp) | ![A step under way](images/Sauna3.webp) |
|:-:|:-:|:-:|
| ![Paused](images/Sauna4.webp) | ![The summary](images/Sauna5.webp) | |

### The hero

![The hero](../store/lite/graphics/SaunaHero.png)

The family's hero generator, `ghg`
([`garmin-hero-generator`](https://github.com/wkusnierczyk/garmin-hero-generator)), makes it. The watches
are a picture with blank screens, drawn once by an image model; `ghg` fills each with one of the app's
raw screens, by perspective warp. The layout is `5a-white`, five watches in a shallow arc, and the
screens are the gallery's in its order from left to right, so the step under way is in the centre, the
nearest. It carries no name and no icon: the cover has the logo. Each of the two sizes is `ghg`'s own
output, not a resized copy.

`tools/make-screens.py` pins `ghg` 0.2.1, and the Pillow and numpy it runs on, since another version of
any of them can change the picture; so the same screens give the same file, byte for byte. It runs
through [uv](https://docs.astral.sh/uv/)'s `uvx`, which downloads it on the first run, and a Python of
3.12 or newer if the machine has none: only uv has to be installed. `make check-ghg` checks that it runs,
as `make screens` does before it captures anything. After a change of a pin or of the layout, look at the
hero before committing it.

## The site

`docs/index.html` is the GitHub Pages landing page, served from `main`'s `docs/`. Pages serves a Git LFS
file's pointer, not the file, and `*.png` is in LFS here, so the page's pictures are WebP or JPEG copies,
or PNGs `.gitattributes` keeps out of LFS. All are in `docs/images/`:

| File | What | Made by |
|:--|:--|:--|
| `icon-32.png`, `icon-180.png` | the favicon and the Apple touch icon: the public launcher icon's drawing, the 180 px one on black; out of LFS | `make icons`, checked by `make check-icons` |
| `SaunaDevCover.png` | not on the site: the development build's cover, the `dev-cover` drawing at 500 x 500 (above), in LFS | `make icons`, checked by `make check-icons` |
| `Sauna1.webp` to `Sauna5.webp`, `Sauna1@2x.webp` to `Sauna5@2x.webp` | the gallery's watch renders, 200 and 400 px wide (the page's `srcset`, for screens of two pixels to the CSS pixel and more), lossless, transparent round the watch so that they sit on the page's light or dark ground | `make screens` |
| `SaunaCapture.webp` | a lossless copy of the gallery's raw screen | `make screens` |
| `SaunaCaptureMip.webp` | the same screen on the fēnix 7X | `make screens` (`--screen`) |
| `preview.jpg` | the link preview, 1200 x 630: the second, third and fifth gallery pictures, larger | `make screens` |

The site's pictures are written by the same run as the store's, from the same captures, but nothing
checks that the two still agree: a WebP or JPEG edited or left behind passes every check. Rerun
`make screens` and commit both together whenever a screen changes.

The typefaces are in `docs/fonts/` ([`fonts.md`](fonts.md), *The site's web fonts*). Their licences,
`docs/fonts/OFL-BarlowSemiCondensed.txt` and `OFL-Inconsolata.txt`, are copies of the ones in
`resources/fonts/`, which `make font-sources` downloads from Google Fonts at the commit the `Makefile`
pins, each held to its SHA-256.

The page has no store link yet: a marked placeholder, which the release PR replaces with the listing's.
