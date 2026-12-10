# Devices

Round wrist watches with five buttons, a screen of at least 240 px, and Connect IQ 5 or newer:
51 products, 35 AMOLED and 16 MIP.

| Screen | Display | Products | Watches |
|:--|:--|--:|:--|
| 240 x 240 | MIP | 2 | fēnix 7S; fēnix 7S Pro |
| 260 x 260 | MIP | 7 | Forerunner 255 Music; Forerunner 955 / Solar; fēnix 7 / quatix 7; fēnix 7 Pro; fēnix 7 Pro - Solar Edition (no Wi-Fi); fēnix 8 Solar 47mm; fēnix 9 Pro Solar 47mm |
| 280 x 280 | MIP | 7 | Enduro 3; Enduro 4; fēnix 7X / tactix 7 / quatix 7X Solar / Enduro 2; fēnix 7X Pro; fēnix 7X Pro - Solar Edition (no Wi-Fi); fēnix 8 Solar 51mm / tactix 8 Solar 51mm; fēnix 9 Pro Solar 51mm |
| 360 x 360 | AMOLED | 1 | Forerunner 265s |
| 390 x 390 | AMOLED | 12 | Descent G2; Descent Mk3 43mm / Mk3i 43mm; Forerunner 165; Forerunner 165 Music; Forerunner 170; Forerunner 170 Music; Forerunner 570 42mm; Forerunner 70; Instinct 3 AMOLED 45mm; MARQ (Gen 2) Athlete / Adventurer / Captain / Golfer / Carbon Edition / Commander - Carbon Edition; MARQ (Gen 2) Aviator; epix Pro (Gen 2) 42mm |
| 416 x 416 | AMOLED | 9 | D2 Mach 1; Forerunner 265; Instinct 3 AMOLED 50mm; epix (Gen 2) / quatix 7 Sapphire; epix Pro (Gen 2) 47mm / quatix 7 Pro; fēnix 8 43mm; fēnix 9 43mm; fēnix 9 Pro 43mm; fēnix E |
| 454 x 454 | AMOLED | 12 | D2 Mach 2; D2 Mach 2 Pro; Descent Mk3i 51mm; Forerunner 570 47mm; Forerunner 965; Forerunner 970; MARQ (Gen 3) Athlete / Adventurer / Aviator / Commander / Golfer / Diver; epix Pro (Gen 2) 51mm / D2 Mach 1 Pro / tactix 7 – AMOLED Edition; fēnix 8 47mm / 51mm / tactix 8 47mm / 51mm / quatix 8 47mm / 51mm; fēnix 8 Pro 47mm / 51mm / MicroLED / quatix 8 Pro 47mm / 51mm; fēnix 9 47mm / 51mm; fēnix 9 Pro 47mm |
| 466 x 466 | AMOLED | 1 | fēnix 9 Pro 51mm |

Both kinds of display are first-class: the owner wears one of each, an epix Pro (Gen 2) 47 mm
(AMOLED) and a fēnix 7X Solar (MIP).

## Why these

- **Five buttons.** The app is worked with wet hands in the heat, where a touchscreen is unreliable,
  and its flow is written for START, BACK, UP and DOWN (`design/design.md` §5.2). The watches with two
  or three buttons (Venu, vívoactive, Approach, D2 Air) would need a flow of their own.
- **Round.** The outer ring is the step's progress; a rectangular screen has no place for it.
- **AMOLED and 64-colour MIP.** Everything drawn is a solid colour, with no gradient and no
  transparency, so 64 colours are enough, from a palette of their own (`resources-mip`). Screens with
  two or 16 colours cannot tell the six zones apart.
- **At least 240 px.** On a 218 px screen (Forerunner 255S) the small labels would be 11 px high.
- **Connect IQ 5 or newer**, the manifests' `minApiLevel`.

Left out though they fit: the Forerunner 255 without music, which allows half the instructions per
call and two thirds of the memory of every other product here, until the app has been measured
against that; and the Instinct Crossover, whose physical hands cover the screen.

## Changing the list

Edit `manifest.xml`, copy the change to `manifest-premium.xml` and `manifest-dev.xml`
(`make check-manifests`), download the new products' definitions in the SDK manager, and run
`make icons`, `make mip` and `make check-fonts`.
