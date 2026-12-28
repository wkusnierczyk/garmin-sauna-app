# garmin-sauna-app

![SOURCE](.github/badges/source.svg)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Garmin build](https://img.shields.io/github/actions/workflow/status/wkusnierczyk/garmin-sauna-app/build.yml?branch=main&label=Garmin%20build&logo=github)](https://github.com/wkusnierczyk/garmin-sauna-app/actions/workflows/build.yml)<br/>
![DEMO](.github/badges/demo.svg)
[![Connect IQ Demo](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fapps.garmin.com%2Fapi%2FappsLibraryExternalServices%2Fapi%2Fasw%2Fapps%2F4470f0ab-9ab1-4d97-b2ce-70fb0e655f50&search=%22latestExternalVersion%22%3A%22v%3F%28%5B0-9.%5D%2B%29&replace=v%241&label=Connect%20IQ%20Demo&logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAxNiAxNiI%2BPHBhdGggZD0iTTggMS41IDE1IDE0LjVIMXoiIGZpbGw9IiNjMGMwYzAiIHN0cm9rZT0iI2MwYzBjMCIgc3Ryb2tlLXdpZHRoPSIxIiBzdHJva2UtbGluZWpvaW49InJvdW5kIi8%2BPC9zdmc%2B&color=007CC3)](https://apps.garmin.com/apps/4470f0ab-9ab1-4d97-b2ce-70fb0e655f50)
[![Demo downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapps.garmin.com%2Fapi%2FappsLibraryExternalServices%2Fapi%2Fasw%2Fapps%2F4470f0ab-9ab1-4d97-b2ce-70fb0e655f50&query=%24.downloadCount&label=Demo%20downloads&suffix=%2B&logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAxNiAxNiI%2BPHBhdGggZD0iTTggMS41IDE1IDE0LjVIMXoiIGZpbGw9IiNjMGMwYzAiIHN0cm9rZT0iI2MwYzBjMCIgc3Ryb2tlLXdpZHRoPSIxIiBzdHJva2UtbGluZWpvaW49InJvdW5kIi8%2BPC9zdmc%2B&color=007CC3)](https://apps.garmin.com/apps/4470f0ab-9ab1-4d97-b2ce-70fb0e655f50)

A Garmin Connect IQ app for sauna, cold plunge and contrast sessions, and a companion web app that
turns the recorded sessions into history, statistics, programs and insights.

![Sauna on five epix Pro watches: Tracker or Program, a program, a step under way, paused, and the summary](store/lite/graphics/SaunaHero-small.png)

**Status: the watch app is being built.** *Sauna Demo* is in the Connect IQ store
([its listing](https://apps.garmin.com/apps/4470f0ab-9ab1-4d97-b2ce-70fb0e655f50)); *Sauna* and
*Sauna Premium* are not listed yet, and there is no companion.

![The watch app's screens on an epix Pro](docs/images/screens-amoled.png)

The store's gallery, drawn by the app itself ([`docs/graphics.md`](docs/graphics.md)):

| ![Tracker or Program](store/lite/graphics/Sauna1.png) | ![A program](store/lite/graphics/Sauna2.png) | ![A step under way](store/lite/graphics/Sauna3.png) |
|:-:|:-:|:-:|
| ![Paused](store/lite/graphics/Sauna4.png) | ![The summary](store/lite/graphics/Sauna5.png) | |

The app's page, [`docs/index.html`](docs/index.html), will be served at
<https://wkusnierczyk.github.io/garmin-sauna-app/> once it is on `main` and GitHub Pages is enabled.

## What it will do

- **Two ways to run a session.** *Tracker* times sauna, cold and rest phases as they happen. *Program*
  guides you through a planned sequence of steps, with a vibration at each change.
- **Readable in the sauna.** The time and the heart rate, large, one above the other, in
  [Sauuna](https://github.com/wkusnierczyk/sauuna), a typeface made for reading a watch through fog (or
  Barlow, narrower, by the Font setting), the heart rate zone in colour and as a number, and an outer
  ring that shows the zone over the step. At every step its own page shows by itself, large; or, by the
  Running screen setting, everything on one page.
- **A heart rate warning** at a level you choose: the watch vibrates and the screen flashes.
- **Two editions.** *Sauna* is free: four settings, five programs, and nothing recorded, the session
  ending on its summary. *Sauna Premium* opens every setting and all ten programs, and records the
  session as a Garmin activity, with a lap for every phase and the time in heat, cold and rest.
- **A demo to try at home.**
  [*Sauna Demo*](https://apps.garmin.com/apps/4470f0ab-9ab1-4d97-b2ce-70fb0e655f50), a free app of
  its own, shows Sauna Premium's screens, settings and ten programs on a made-up person, 20 times
  faster than real time, so a program passes in a few minutes. It reads no sensors, asks for no permissions and records nothing.
- **On the wrist or off it.** Worn in the sauna, with a warning about the watch's rated temperature,
  or left outside with a chest strap.
- **A companion** for session history, a program library and builder, sharing, and AI insights. It is
  optional: the watch app works on its own.

It is a wellness tool, and in Sauna Premium a logging one too, not a medical device.

## Design

- [`design/design.md`](design/design.md): the design.
- [`design/considerations.md`](design/considerations.md): the first notes, kept as history.
- [`design/simulations/watch.html`](design/simulations/watch.html): the watch app, simulated. Start on
  the watch face, press START, and pick Sauna.
- [`design/simulations/companion.html`](design/simulations/companion.html): the companion web app,
  simulated, with example data. It adapts to phone, tablet and laptop widths.
- [`design/logo/`](design/logo/): the logo, the Sauuna wordmark, as SVG and PNG, and as SVG for dark
  grounds, which the app shows when it starts.

Each simulator is one HTML file with no build step: download it and open it in a browser.

## Building the watch app

```sh
make build                       # the development build, for the epix Pro (Gen 2) 47 mm
make sideload DEMO=1             # Sauna Demo, on the watch connected by USB
make help                        # everything else
```

It needs the Connect IQ SDK, a developer key and Git LFS: [`docs/development.md`](docs/development.md).
The watches it runs on are in [`docs/devices.md`](docs/devices.md), its settings in
[`docs/settings.md`](docs/settings.md), the typefaces in
[`docs/fonts.md`](docs/fonts.md), and the icon, the store's images and the page's in
[`docs/graphics.md`](docs/graphics.md).

## Privacy

The app sends nothing anywhere. Sauna records nothing; in Sauna Premium, a session you save is a
Garmin activity on your watch; Sauna Demo reads nothing and records nothing:
[`docs/privacy.md`](docs/privacy.md).

## Licence

[MIT](LICENSE). The typefaces are under the SIL Open Font License, whose texts are beside
them in `resources/fonts`. The Sauuna logo, in `design/logo/`, drawn from there into the app's
`resources-round-*/drawables/`, and copied as paths into `design/simulations/watch.html` (`LOGO`), is the
owner's, all rights reserved: under neither licence (`LICENSE`, `design/logo/README.md`).
