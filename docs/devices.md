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

## What each watch is rated for

The highest operating temperature Garmin states in each watch's owner's manual, under Specifications
(read on 2026-12-10). Sauna air is typically 70 to 100 °C, so the app says this before the watch is first
worn in one (`design/design.md` §18). The Forerunner 265's manuals disagree, 50 °C in English and 60 °C in
the Asia-Pacific edition: the lower is used. The MARQ (Gen 2) Carbon editions are rated to 60 °C, but share
their product id with editions rated to 45 °C.

<!-- rated: start -->

| Rated to | Products | Manual |
|--:|:--|:--|
| 45 °C | `marq2aviator` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-1E5740B3-60A1-4890-B39A-7587060D785A/EN-US/) |
| 45 °C | `enduro4` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-25EFCCBC-D0EB-4E1B-AE9F-B4B900891C20/EN-US/) |
| 45 °C | `marq2` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-69467D38-DE67-4A49-A78A-F7C809EFF8B5/EN-US/) |
| 45 °C | `fenix943mm`, `fenix947mm`, `fenix9pro43mm`, `fenix9pro47mm`, `fenix9pro51mm`, `fenix9prosolar47mm`, `fenix9prosolar51mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-708A8F4D-9A78-49CF-9528-DE109BBCC472/EN-US/) |
| 45 °C | `enduro3` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-7AD1A592-9044-4D84-9688-7B5209F85BFF/EN-US/) |
| 45 °C | `d2mach1` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-85E8D94D-E009-4EDD-A980-C9EE59C1F323/EN-US/) |
| 45 °C | `descentmk343mm`, `descentmk351mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-9183E86B-2399-4CFC-AB50-EAFC6D6ED326/EN-US/) |
| 45 °C | `marq3` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-9B3E3E08-8A56-47B7-90E3-D5ECC3EE1390/EN-US/) |
| 45 °C | `fenixe` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-A315BE5B-E191-4238-9712-D9C368997ADB/EN-US/) |
| 45 °C | `fenix7`, `fenix7pro`, `fenix7pronowifi`, `fenix7s`, `fenix7spro`, `fenix7x`, `fenix7xpro`, `fenix7xpronowifi` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-C001C335-A8EC-4A41-AB0E-BAC434259F92/EN-US/) |
| 45 °C | `epix2`, `epix2pro42mm`, `epix2pro47mm`, `epix2pro51mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-E5C62F3F-DCE3-4197-8CA5-E419B2A55D12/EN-US/) |
| 45 °C | `d2mach2`, `d2mach2pro` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-EA112C95-8563-4EED-AADF-2AADFBB95646/EN-US/) |
| 45 °C | `fenix843mm`, `fenix847mm`, `fenix8pro47mm`, `fenix8solar47mm`, `fenix8solar51mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-EECCAC99-90D6-4AB1-9A3A-EC433D3365E2/EN-US/) |
| 50 °C | `fr265`, `fr265s` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-F41EAFB3-6CC9-42DE-9C6C-9E358DBB0671/EN-US/) |
| 60 °C | `fr965` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-0221611A-992D-495E-8DED-1DD448F7A066/EN-US/) |
| 60 °C | `fr970` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-025D75CF-3445-49E1-8D81-1AA74AB4E00F/EN-US/) |
| 60 °C | `fr57042mm`, `fr57047mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-25E3235D-44D2-4384-A591-DD1D71BEBCB1/EN-US/) |
| 60 °C | `instinct3amoled45mm`, `instinct3amoled50mm` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-2DA54DF8-8084-40ED-954F-EDA09C13B47F/EN-US/) |
| 60 °C | `fr170`, `fr170m` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-4A2FC8FE-7025-4AEC-946E-097B31131B45/EN-US/) |
| 60 °C | `fr165`, `fr165m` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-607F08F6-33FC-40BF-9727-84E54043D82D/EN-US/) |
| 60 °C | `fr255m` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-676967A0-1B23-4384-9BC9-76F3D643F1C8/EN-US/) |
| 60 °C | `fr955` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-9D99A9D4-467A-4F1A-A0EA-023184FEA3DD/EN-US/) |
| 60 °C | `fr70` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-E3AB50C9-691D-4482-8387-7EEB3961CA87/EN-US/) |
| 60 °C | `descentg2` | [manual](https://www8.garmin.com/manuals/webhelp/GUID-EA4C028F-6CC0-4957-9BB2-20B2E5DAE9CD/EN-US/) |

<!-- rated: end -->

## Changing the list

Edit `manifest.xml`, copy the change to `manifest-premium.xml`, `manifest-dev.xml`,
`manifest-capture.xml` and `manifest-capture-premium.xml` (`make check-manifests`; Premium's, the
development build's and Premium's capture build's alone ask for `Fit` and `FitContributor`),
download the new products' definitions in the SDK manager, and run `make icons`, `make mip` and
`make check-fonts`. Look up its rated temperature in its manual, add it to
`tools/rated-temperatures.json`, and run `make rated`.
