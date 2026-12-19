# Graphics

## Launcher icon

`tools/launcher_icon.svg` is the one drawing: the simulator's Sauna icon, three rising waves on a disc
in the app's heat orange. `make icons` renders it at every size the products ask for
([`garmin-graphics-generator`](https://github.com/wkusnierczyk/garmin-graphics-generator) 0.8.1 or
newer, and `rsvg-convert`), then the store cover and the site's icons (below), all through
`tools/launcher_icon.py`, in one Pillow. `make check-icons` compares every one of them with the drawing.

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

## Screens

`docs/images/screens-amoled.png` and `screens-mip.png` show every screen on the epix Pro (Gen 2) 47 mm and
on the fēnix 7X, drawn by the app itself from made-up sessions. `make screens` captures them in the
tester image, so it needs Docker and nothing opens on the desktop. No check can tell that they are out
of date: rerun it after any change to what a screen draws. It also writes the store gallery and the
site's pictures (below) from the same two captures.

![The screens on the fēnix 7X](images/screens-mip.png)

## The store's images

Lite's, in `store/lite/graphics/`, beside its texts, as the family keeps them. Premium has none yet.

| File | What | Made by |
|:--|:--|:--|
| `SaunaCover.png` | the store cover: the launcher icon's drawing at 500 x 500 on black, at most 300 KB | `make icons` (`tools/launcher_icon.py cover`), checked by `make check-icons` |
| `Sauna1.png` to `Sauna5.png` | the gallery: watch renders 200 px wide, on white, of the epix Pro (Gen 2) 47 mm | `make screens` (`tools/make-screens.py --gallery`) |
| `SaunaCapture.png` | the third picture's screen, 416 x 416, nothing composited | `make screens` |

The gallery shows what a buyer should see, in this order: the first screen, Tracker or Program; the
Classic Finnish program; a sauna step under way, with the heart rate, its zone and the ring; the pause
menu, Resume and End; and a session's summary. They are Lite's screens: the capture build leaves
out `(:premium)`, as Lite does. They are poses 0, 2, 5, 10 and 12 of `capture/Capture.mc`
(`GALLERY` in `tools/make-screens.py`), taken from the AMOLED capture alone, as the family's galleries
are. They are the app's own drawing, never an image model's.

| ![Tracker or Program](images/Sauna1.webp) | ![A program](images/Sauna2.webp) | ![A step under way](images/Sauna3.webp) |
|:-:|:-:|:-:|
| ![Paused](images/Sauna4.webp) | ![The summary](images/Sauna5.webp) | |

## The site

`docs/index.html` is the GitHub Pages landing page, served from `main`'s `docs/`. Pages serves a Git LFS
file's pointer, not the file, and `*.png` is in LFS here, so the page's pictures are WebP or JPEG copies,
or PNGs `.gitattributes` keeps out of LFS. All are in `docs/images/`:

| File | What | Made by |
|:--|:--|:--|
| `icon-32.png`, `icon-180.png` | the favicon and the Apple touch icon: the launcher icon's drawing, the 180 px one on black; out of LFS | `make icons`, checked by `make check-icons` |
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
