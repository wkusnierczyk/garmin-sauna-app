# Fonts

Two sets of fonts, by the Font setting ([`settings.md`](settings.md)), in both editions: **Sauuna**,
the default, and **Barlow**. They draw the app's own screens; the settings menus are the watch's and
keep its font. Only the chosen set is loaded. Every typeface is under the SIL Open Font License, its
licence beside it in `resources/fonts`.

| Set | Typeface | Draws | Why |
|:--|:--|:--|:--|
| Sauuna | [Sauuna](https://github.com/wkusnierczyk/sauuna) 0.1.0 Regular | labels and numbers | made for reading a watch through fog: a tall x-height, open counters, strokes of one width. Its figures are tabular, so digits never shift as they tick |
| Barlow | [Barlow Semi Condensed](https://github.com/jpt/barlow) SemiBold | labels | narrow, so a label fits beside its value |
| Barlow | [Inconsolata](https://github.com/googlefonts/Inconsolata) Bold | the timers, the heart rate and the totals | monospaced, so digits never shift as they tick. Every glyph is half an em wide, as the simulator's Ubuntu Mono is, so the simulator's layout holds |

The simulator draws Sauuna from its WOFF2, and stands in for the Barlow set with Barlow Semi Condensed and
Ubuntu Mono, whose licence is not the OFL (`design/design.md` §5.7).

`make font-sources` downloads them again: Barlow Semi Condensed and Inconsolata from Google Fonts at
the commit the `Makefile` pins (`GOOGLE_FONTS_COMMIT`), each file held to its SHA-256; Sauuna from its
release on GitHub, `Sauuna-0.1.0.zip`, held to its SHA-256 (`SAUUNA_VERSION`, `SAUUNA_SHA256`).

**Sauuna's bitmaps keep its name.** The bitmaps are converted from Sauuna 0.1.0, a modified version
under its OFL, and keep the reserved name Sauuna by permission of its copyright holder, the app's
owner (2026-12-27, #33).

**Sauuna has 89 characters**: `A` to `Z`, `a` to `z`, `Ä Ö Ü ä ö ü`, the figures and 20 marks. Each
Sauuna font has its Barlow twin's glyphs less those it lacks (`@ © å é ø`), and every string and
built-in program keeps to the glyphs of both sets. About's credit names Sauuna's author, whose `ł` and
`ś` Sauuna 0.1.0 does not have, so it draws in Barlow's small label font whichever set is chosen; that
font alone has them.

## Sizes

Each font's size is a share of the screen's width. `resources/fonts/fonts.xml` states it in pixels
at the reference resolution, 416 x 416, the epix Pro (Gen 2) 47 mm's, and `garmin-font-scaler`
derives every other. Sauuna's fonts have their Barlow twins' sizes, as the simulator draws them: its
capitals stand as tall as Barlow's (0.7 em), and its figures, 13 % wider than Inconsolata's, still fit
every layout (the ticking timer and the heart rate are measured, not fixed), checked by their ink on the
round screen at 416 and 280 px.

The large running screen (`design/design.md` §5.4.1) has five fonts of its own in each set, at the
reference resolution: the phase label over the timer (32), the step's name (52), the step page's lines
(35) and its timer (30), and the timer and the heart rate (106). They are near the simulator's sizes, not
at them: `garmin-font-scaler` names a bitmap by its typeface and size alone, so in Sauuna's set, where
labels and numbers share a typeface, a label and a number must not come to one size on any screen, and
`make check-fonts` holds both sets to it (`resources/fonts/fonts.xml` says which sizes would meet). The
step page's lines shrink to the medium label font before they are cut short.

<!-- fonts.md: start -->

|       Element        |             Font             | round<br/>416x416 | round<br/>240x240 | round<br/>260x260 | round<br/>280x280 | round<br/>360x360 | round<br/>390x390 | round<br/>454x454 | round<br/>466x466 |
| :------------------- | :--------------------------- | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: | ----------------: |
| Label small          | BarlowSemiCondensed semibold |                21 |                12 |                13 |                14 |                18 |                20 |                23 |                24 |
| Label medium         | BarlowSemiCondensed semibold |                26 |                15 |                16 |                18 |                22 |                24 |                28 |                29 |
| Label large          | BarlowSemiCondensed semibold |                33 |                19 |                21 |                22 |                29 |                31 |                36 |                37 |
| Number small         | Inconsolata bold             |                28 |                16 |                18 |                19 |                24 |                26 |                31 |                31 |
| Number medium        | Inconsolata bold             |                53 |                31 |                33 |                36 |                46 |                50 |                58 |                59 |
| Number long          | Inconsolata bold             |                86 |                50 |                54 |                58 |                74 |                81 |                94 |                96 |
| Number large         | Inconsolata bold             |               114 |                66 |                71 |                77 |                99 |               107 |               124 |               128 |
| Label phase          | BarlowSemiCondensed semibold |                32 |                18 |                20 |                22 |                28 |                30 |                35 |                36 |
| Label line           | BarlowSemiCondensed semibold |                35 |                20 |                22 |                24 |                30 |                33 |                38 |                39 |
| Label step           | BarlowSemiCondensed semibold |                52 |                30 |                32 |                35 |                45 |                49 |                57 |                58 |
| Number line          | Inconsolata bold             |                30 |                17 |                19 |                20 |                26 |                28 |                33 |                34 |
| Number huge          | Inconsolata bold             |               106 |                61 |                66 |                71 |                92 |                99 |               116 |               119 |
| Sauuna label small   | Sauuna regular               |                21 |                12 |                13 |                14 |                18 |                20 |                23 |                24 |
| Sauuna label medium  | Sauuna regular               |                26 |                15 |                16 |                18 |                22 |                24 |                28 |                29 |
| Sauuna label large   | Sauuna regular               |                33 |                19 |                21 |                22 |                29 |                31 |                36 |                37 |
| Sauuna number small  | Sauuna regular               |                28 |                16 |                18 |                19 |                24 |                26 |                31 |                31 |
| Sauuna number medium | Sauuna regular               |                53 |                31 |                33 |                36 |                46 |                50 |                58 |                59 |
| Sauuna number long   | Sauuna regular               |                86 |                50 |                54 |                58 |                74 |                81 |                94 |                96 |
| Sauuna number large  | Sauuna regular               |               114 |                66 |                71 |                77 |                99 |               107 |               124 |               128 |
| Sauuna label phase   | Sauuna regular               |                32 |                18 |                20 |                22 |                28 |                30 |                35 |                36 |
| Sauuna label line    | Sauuna regular               |                35 |                20 |                22 |                24 |                30 |                33 |                38 |                39 |
| Sauuna label step    | Sauuna regular               |                52 |                30 |                32 |                35 |                45 |                49 |                57 |                58 |
| Sauuna number line   | Sauuna regular               |                30 |                17 |                19 |                20 |                26 |                28 |                33 |                34 |
| Sauuna number huge   | Sauuna regular               |               106 |                61 |                66 |                71 |                92 |                99 |               116 |               119 |

<!-- fonts.md: end -->

## Changing them

`make fonts` regenerates the bitmaps after a change to `fonts.xml` (a size), `charsets.json` (the
glyphs) or `resolutions.json` (the screens). It needs
[`ttf2bmp`](https://github.com/wkusnierczyk/ttf2bmp) and
[`garmin-font-scaler`](https://github.com/wkusnierczyk/garmin-font-scaler), 0.3.0 or newer of each.
The table above and `fonts.md` are generated; never edit them by hand.

A bitmap font holds exactly the characters `charsets.json` lists, and a missing one draws nothing.
`make check-fonts` holds every string and every built-in program to every label font's glyphs, in
both sets, and the bitmaps to their configuration and their typeface: every glyph of Inconsolata's
fonts to one width, and the figures of Sauuna's number fonts to one. It holds every typeface and
licence in `resources/fonts` to the SHA-256 the `Makefile` pins it to. It runs on a bare clone, with
no SDK.

## The site's web fonts

The GitHub Pages page (`docs/index.html`) credits all three typefaces, and draws its headings in Barlow Semi Condensed SemiBold and
the watch's button names in Inconsolata Bold, from `docs/fonts/`, with their licences beside them; nothing is
fetched from a third party. Each WOFF2 is the TTF in `resources/fonts` compressed whole, neither subset
nor given metadata, with fontTools 4.55.0 and Brotli 1.1.0:

```sh
uvx --from fonttools==4.55.0 --with brotli==1.1.0 fonttools ttLib.woff2 compress \
  -o docs/fonts/<name>.woff2 resources/fonts/<name>.ttf
```

Checked on 2026-12-18: every glyph's outline and advance, the glyph order and the character map are
the TTF's. Neither licence declares a Reserved Font Name, so a subset would be allowed too; the whole
fonts are about 40 KB each.
