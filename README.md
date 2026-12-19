# garmin-sauna-app

A Garmin Connect IQ app for sauna, cold plunge and contrast sessions, and a companion web app that
turns the recorded sessions into history, statistics, programs and insights.

**Status: design.** There is no app to install yet.

## What it will do

- **Two ways to run a session.** *Tracker* logs sauna, cold and rest phases as they happen. *Program*
  guides you through a planned sequence of steps, with a vibration at each change.
- **Readable in the sauna.** Large monospaced time and heart rate, the heart rate zone in colour and
  as a number, and an outer ring that records the zone over the step.
- **A heart rate warning** at a level you choose: the watch vibrates and the screen flashes.
- **On the wrist or off it.** Worn in the sauna, with a warning about the watch's rated temperature,
  or left outside with a chest strap.
- **A companion** for session history, a program library and builder, sharing, and AI insights. It is
  optional: the watch app works on its own.

It is a wellness and logging tool, not a medical device.

## Design

- [`design/design.md`](design/design.md): the design.
- [`design/considerations.md`](design/considerations.md): the first notes, kept as history.
- [`design/simulations/watch.html`](design/simulations/watch.html): the watch app, simulated. Start on
  the watch face, press START, and pick Sauna.
- [`design/simulations/companion.html`](design/simulations/companion.html): the companion web app,
  simulated, with example data. It adapts to phone, tablet and laptop widths.
- [`design/logo/`](design/logo/): the logo, the Sauuna wordmark, as SVG and PNG.

Each simulator is one HTML file with no build step: download it and open it in a browser.

## Licence

[MIT](LICENSE).
