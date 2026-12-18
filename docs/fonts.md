# Fonts

Two typefaces, both under the SIL Open Font License, taken from Google Fonts at the commit the
`Makefile` pins (`make font-sources`), with their licences beside them in `resources/fonts`.

| Typeface | Draws | Why |
|:--|:--|:--|
| [Barlow Semi Condensed](https://github.com/jpt/barlow) SemiBold | labels | the simulator's label typeface; narrow, so a label fits beside its value |
| [Inconsolata](https://github.com/googlefonts/Inconsolata) Bold | the timers, the heart rate and the totals | monospaced, so digits never shift as they tick. Every glyph is half an em wide, as the simulator's Ubuntu Mono is, so the simulator's layout holds |

The simulator's Ubuntu Mono is a stand-in (`design/design.md` §5.7): its licence is not the OFL.

## Sizes

Each font's size is a share of the screen's width. `resources/fonts/fonts.xml` states it in pixels
at the reference resolution, 416 x 416, the epix Pro (Gen 2) 47 mm's, and `garmin-font-scaler`
derives every other.

<!-- fonts.md: start -->

|    Element    |             Font             | round<br/>416x416 | round<br/>240x240 | round<br/>260x260 | round<br/>280x280 | round<br/>360x360 | round<br/>390x390 | round<br/>454x454 | round<br/>466x466 |
| :------------ | :--------------------------- | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: |
| Label small   | BarlowSemiCondensed semibold |                21 |                12 |                13 |                14 |                18 |                20 |                23 |                24 |
| Label medium  | BarlowSemiCondensed semibold |                26 |                15 |                16 |                18 |                22 |                24 |                28 |                29 |
| Label large   | BarlowSemiCondensed semibold |                33 |                19 |                21 |                22 |                29 |                31 |                36 |                37 |
| Number small  | Inconsolata bold             |                28 |                16 |                18 |                19 |                24 |                26 |                31 |                31 |
| Number medium | Inconsolata bold             |                53 |                31 |                33 |                36 |                46 |                50 |                58 |                59 |
| Number long   | Inconsolata bold             |                86 |                50 |                54 |                58 |                74 |                81 |                94 |                96 |
| Number large  | Inconsolata bold             |               114 |                66 |                71 |                77 |                99 |               107 |               124 |               128 |

<!-- fonts.md: end -->

## Changing them

`make fonts` regenerates the bitmaps after a change to `fonts.xml` (a size), `charsets.json` (the
glyphs) or `resolutions.json` (the screens). It needs
[`ttf2bmp`](https://github.com/wkusnierczyk/ttf2bmp) and
[`garmin-font-scaler`](https://github.com/wkusnierczyk/garmin-font-scaler), 0.3.0 or newer of each.
The table above and `fonts.md` are generated; never edit them by hand.

A bitmap font holds exactly the characters `charsets.json` lists, and a missing one draws nothing.
`make check-fonts` holds every string and every built-in program to the label fonts' glyphs, and
the bitmaps to their configuration. It runs on a bare clone, with no SDK.
