# Development

macOS and Linux. The Connect IQ SDK comes from Garmin's SDK manager; the `Makefile` reads the one
selected there, or takes `SDK_BIN=/path/to/sdk/bin`. Clone with [Git LFS](https://git-lfs.com)
installed: the images and the typefaces are LFS objects.

```sh
make help                        # every target and variable
make build                       # SaunaAppDev.prg, the development build, for the epix Pro (Gen 2) 47 mm
make build EDITION=lite DEVICE=fenix7x
make run                         # build and load into the simulator
make run REPLAY=1                # the same, with a recorded session played ten times as fast
make test                        # the unit tests, in the simulator
make sideload                    # build for the watch connected by USB and copy it over
make export EDITION=lite         # the store bundle, export/SaunaApp-<version>.iq
make export DEMO=1               # Sauna Demo's store bundle, export/SaunaDemo-<version>.iq
make sideload DEMO=1             # Sauna Demo on the watch, SaunaDemo.prg beside the others
make beta                        # the development build's store beta, export/SaunaBeta-<X.Y.Z.N>-beta.iq
make programs                    # the watch's programs, from programs/*.json
make golden                      # the tests' expected values, from the watch simulator's page
make logo                        # the logo's bitmaps, from design/logo/ (Pillow, rsvg-convert)
make screens                     # every screen, the store gallery and hero, the site's pictures (Docker, uv)
make pictures                    # the site's fogged screen and WebP copies of Premium's pictures (uv)
make page                        # the site's copy of the watch simulator, after a change to it
make check                       # the consistency checks, no SDK needed
make check-store                 # nothing of the development build is in a store build
```

Every build is signed. `DEV_KEY` defaults to `../garmin-keys/developer_key`, beside the checkout; the
SDK's documentation says how to make one. The key never enters the repository.

`make check` needs no SDK, but Python 3, Perl and libarchive's `tar`: macOS's own, or `bsdtar` on
Linux (`libarchive-tools`), since the made-up bundles of `make test-dev-leak` are 7-zip archives.
`make sideload` needs Perl too, which puts a time limit on every call to the watch.

## Four builds

One source tree builds four apps, each with its own manifest, application id and name, so all
four can sit on one watch.

| | Development | Lite | Premium | Sauna Demo |
|:--|:--|:--|:--|:--|
| Make | `EDITION=dev`, the default | `EDITION=lite` | `EDITION=premium` | `DEMO=1` |
| Jungles | `monkey.jungle;dev.jungle` | `monkey.jungle;lite.jungle` | `monkey.jungle;premium.jungle` | `monkey.jungle;demo.jungle` |
| Manifest | `manifest-dev.xml` | `manifest.xml` | `manifest-premium.xml` | `manifest-demo.xml` |
| Adds | `premium/`, `dev/` | `lite/` | `premium/` | `premium/` but its recording, `demo/` |
| Reads the sensors | yes | yes | yes | no: a made-up person |
| Records an activity | with its switch on Premium | no | yes | no |
| In the store | as its beta, *Sauna Beta*, alone | yes | yes | yes, free |

Lite has four settings, Watch, Running screen, Warn at and Font, and the first five programs, and records nothing: a session
ends on its summary. Premium has every setting and all ten programs, and records the session as a
Garmin activity ([`design/design.md`](../design/design.md) §20.2). The development build has
everything Premium has, and a switch between the two: *Dev: edition* in its settings menu on the
watch, before a session (the property `devPremium`, `source/Edition.mc`). It starts as Lite. It is
the one to sideload.

What only Premium has is kept out of Lite's build, so that Lite can be frozen:

- whole files under `premium/`: `premium/source/` (the recording, the programs' menu, their tests),
  and `premium/resources-base/` (Premium's strings, properties, phone settings, FIT field names, and
  the five programs Lite does not have);
- in a shared file, a pair of declarations marked `(:lite)` and `(:premium)`, of the function that
  differs. `lite.jungle` excludes `(:premium)`, `premium.jungle` `(:lite)`, and the development build
  excludes `(:lite)` and `(:store)`, so it has Premium's, which act as Lite's when its switch is on
  Lite. Premium's own `Edition.isPremium` is marked `(:premium :store)`, so that the development build
  leaves it out for its own;
- Lite's phone settings in `lite/resources-base/`, on no other build's path: Warn at has a value more
  in Premium's.

**Sauna Demo** (`make build DEMO=1`, design §20.2) is Premium's screens, settings and ten programs on
made-up data, a free app of its own. `DEMO=1` is taken from the command line only, as `EDITION`, and
takes no `EDITION` beside it; it works for `build`, `run`, `sideload`, `test` and `export`.

- It reads no sensor. `demo.jungle` leaves out `(:live)`, `source/Inputs.mc`, as the replay does, and
  `(:nodemo)`, the watch's `Sensors` class among them; `demo/source/` has the made-up person in their
  place, the watch simulator's model (`Body`: the heart warms in the heat, less in an infrared or steam
  room, rises sharply in the cold and settles in the rest, sampled with the simulator's noise), whose
  zones are those of a maximum of 175. So its manifest asks for no permission at all.
- It plays 20 times as fast (`Inputs.pace`, the simulator's `DEMO_SPEED`): every real second counts
  for 20 of the session's, so the steps and the warning come 20 times as often, while what stays up
  for a while (the next step's banner, and the step page when it shows itself) keeps to real time, as
  in the simulator. During a session the one timer runs once for each of its seconds, every 50 ms
  (`Ticker.every`; `Ticker.due` counts each real millisecond as 20 of the session's),
  so each second is drawn, and the warning's vibration is asked for after every second, so that one
  that comes and goes within a real second is still felt.
- It records nothing and shows no rated-temperature notice: `Edition.records()` and `Edition.worn()`
  are Premium's in `source/Edition.mc` and the demo's own in `demo/source/`. Its `App.recorder` is
  `Recorder`, and `ActivityRecorder` is `(:nodemo)`.
- Its menu on the watch, and its phone settings (`demo/resources-base/settings/`), are Premium's less
  Watch and Record as; `make check-manifests` holds the phone's to Premium's.

Every other jungle excludes `(:demo)`, and only `demo.jungle` names `demo/` (`make check-dev-leak`), so
nothing of the made-up person reaches another build. The tests in `demo/source/tests/` run in
`make test DEMO=1` alone. `make check-manifests` holds the manifests to their pinned
ids and to each other, and `make check-lite` proves that Lite's release build does not depend on any
Premium-only file.

## How the app is put together

| File | What it does |
|:--|:--|
| `source/App.mc` | the app: its timer, the sensors, and the buttons handed to the flow |
| `source/Splash.mc` | the logo when the app starts, before the flow's first screen: its buttons, and a timer of its own, a one-shot of 3 s, stopped when the logo hides |
| `source/Flow.mc` | which screen is shown, and what each button does there |
| `source/utils/Session.mc` | a session as it runs: steps or phases, laps, time per kind and zone, the warning |
| `source/utils/HeartRate.mc` | the heart rate between the sensor and the screen |
| `source/Screens.mc`, `Canvas.mc`, `Icons.mc`, `Palette.mc` | the drawing |
| `source/Settings.mc`, `SettingsMenu.mc`, `About.mc` | the settings as the app reads them, their menu on the watch, the About page |
| `premium/source/ProgramsMenu.mc` | Premium's menu of the programs listed |
| `premium/source/ActivityRecorder.mc` | Premium's Garmin activity: its laps and the app's own FIT fields |
| `source/Recorder.mc`, `Signals.mc`, `Sensors.mc` | what the app does to the outside world, and hears from it; `Recorder` records nothing, as Lite does |
| `source/Edition.mc` | which edition the build behaves as |

A session moves on one second at a time (`Session.tick`), from a clock that counts real seconds however
late the timer comes (`Ticker`). Nothing in `Session`, `HeartRate` or `Flow` touches the watch, so the
tests run whole sessions at once.

## Testing against the simulator

`design/simulations/watch.html` is the reference. `make golden` runs the page's own script in Node
with a scripted heart rate, and writes what it shows and sums up into `source/tests/Golden.mc`; the
tests run the same sessions through the app and compare. A change of behaviour goes into the page
first. Never put the app's own output into `Golden.mc`.

`make screens` poses every screen (`capture/`) and captures it on one AMOLED and one MIP watch, in a
container, and writes Lite's store gallery and hero and the site's pictures from the captures
([`graphics.md`](graphics.md)). Rerun it when a screen changes.

## The development build's instruments

- **Measurements:** hold UP during a session. The heart rate raw and smoothed, the temperature inside
  the watch, how much it moves, the time to draw a screen (last and longest), the battery and the memory.
- **A log:** the same every ten seconds, as comma-separated lines under a header, and every button, tap
  and swipe as it arrives. `make sideload` creates
  the file the watch needs for it, `GARMIN/Apps/LOGS/SaunaAppDev.TXT`; copy it off the watch after a
  session.
- **A replay:** the simulator has no heart rate or temperature of its own, so `make run REPLAY=1` plays a
  recorded session in the sensors' place (`replay/`), ten times as fast, from its start when the session starts.
  `tools/make-replay.py` writes the recording. The replay is never sideloaded.

None of this is in a store build: `make check-store` builds all four and searches the store ones, Sauna
Demo's among them, for it.

## The store beta

*Sauna Beta* is the development build installed from the store, not sideloaded: one install with the
*Dev: edition* switch, so it covers both editions. It shows what a sideload cannot: whether Garmin
Connect shows the app's own fields (each lap's phase and stated temperature, the summary's sums), and
whether a session saved when the app is closed reaches Connect (#8). It is an app of its own, with its
own application id, so it sits on a watch beside the sideloaded *Sauna Dev* and the store's editions,
with settings of its own.

A bundle uploaded under an app's id publishes to that app at once, so the beta's id, `BETA_ID`, is in
the `Makefile` alone, never in a manifest. `make beta` (`tools/export-beta.sh`) copies what git would
commit, puts `BETA_ID` into the copy's `manifest-dev.xml` and "Sauna Beta" into its name
(`dev/resources-base/strings/strings.xml`), and checks that those are the only two lines changed. It
exports there as `make export` does, reads the id back out of the bundle, and runs
`tools/check-dev-leak.py --beta-id` on it: every string of the development build, the name "Sauna
Beta" and not "Sauna Dev", and the file name against the id. Only then is it
`export/SaunaBeta-<X.Y.Z.N>-beta.iq`, named by the version to type at its upload (below). Uncommitted changes go into it with a warning, and its About page
shows the commit, with `-dirty`. It needs the developer key, so CI never makes it.

The guards: `make export` and `make check-manifests` (so CI) refuse a manifest that carries
`BETA_ID`, and `check-dev-leak.py` tells a beta from a store bundle by the id inside it, never by its
file name. Without `--beta-id` every bundle counts as a store bundle, so a beta fails, the safe way round.

Uploading it, the owner's steps:

1. `make beta` on the commit to try.
2. The first time, in the developer dashboard: create the beta app by uploading
   `export/SaunaBeta-<X.Y.Z.N>-beta.iq`, marked as a beta, with Lite's cover,
   `store/lite/graphics/SaunaCover.png` (the store adds its beta mark; the development build's own
   cover is never uploaded, [`graphics.md`](graphics.md)). Put "Do Not Approve" in its
   title or description: betas have been approved and published by mistake. Later uploads go to the
   same beta app.
3. Type the version as the bundle's name says, `X.Y.Z.N-beta`: `manifest-dev.xml`'s version, then the
   count of its uploads (#39). The store reads no version from the bundle and refuses only one it has
   already seen, so each upload needs a new string. `make beta` works it out from
   `store/beta/uploads.txt` (`tools/beta_version.py`), counting from 1, a bare `X.Y.Z-beta` (the first
   upload, `0.1.0-beta`) as 0, and prints it: after `0.1.0-beta`, `0.1.0.1-beta` and `0.1.0.2-beta`,
   `0.1.0.3-beta` next. The manifest's version is not raised for it, and the public editions' versions
   are their own, since the beta is a separate app.
4. Add the upload to `store/beta/uploads.txt`, the typed version and the commit `make beta` printed,
   and land it through a PR into the current `dev-<version>` (`main` is protected), so that the next
   one counts on. Run `make beta` only on a tree that has the latest log: one without it works out a
   version already used, which the store refuses. Left uncommitted, the line also marks every later
   beta `-dirty` on its About page.
5. A beta is not reviewed: do not wait for an approval. Once the store has scanned it, install it from
   the store's website, signed in as the developer: the beta's page, Download, Confirm Device, Allow
   (not from the phone app).

If the beta ever shows up in the public store, it has gone public by mistake: delete it. Delete it in
any case once both editions have listings of their own, and file an issue to remove `make beta` and
its guards, or to keep them for a later beta under a new id.

## The recording

Premium's alone: Lite records nothing, and its manifest does not ask for the `Fit` and
`FitContributor` permissions. A session is a Garmin activity with a lap for every step or phase. The fields Garmin has no place for
are the app's own (`premium/source/ActivityRecorder.mc` writes them, `premium/resources-base/fit/fit.xml` names those that
Garmin Connect shows):

| Message | Field | Holds |
|:--|:--|:--|
| every second | `kind` | 0 heat, 1 cold, 2 rest |
| | `zone` | the displayed zone, 0 below zone 1, -1 without a signal |
| | `watch_temperature` | °C inside the watch: neither the skin's nor the air's |
| lap | `phase`, `step` | the step's label, and its place in the program, 0 in Tracker mode |
| | `ambient`, `ambient_source` | °C of the room or the water, and `stated` or `none` |
| | `room` | what the program says of the step, or the wearer's usual sauna |
| | `wear` | `wrist` or `strap`, as set |
| session | `program` | the program's id, or `tracker` |
| | `rounds`, `heat`, `cold`, `rest` | rounds (heat laps in Tracker mode), and minutes of each kind |
| | `warnings`, `warning_time` | how often the heart rate warning came on, and for how many seconds |

`python3 tools/read-fit.py <activity.fit>` prints what a file holds, from the simulator or a watch.
A field's id is never reused or renumbered.

## Settings

Every setting is in Garmin Connect and on the watch (hold UP before a session; `source/SettingsMenu.mc`),
in the same order. Lite's are in `lite/resources-base/settings/settings.xml`, with their defaults in
`resources/properties/properties.xml`; Premium's in `premium/resources-base/settings/settings.xml` and
`premium/resources-base/properties/properties.xml`. Add a setting to the phone's screen and the
watch's menu in the same change, with its default and its range in `source/Settings.mc`.
[`docs/settings.md`](settings.md) describes them.

## Programs

`programs/*.json` are the built-in programs, in the program model's schema (`design/design.md` §9.1).
`make programs` holds them to the validator's rules (§11) and writes the compact form the watch loads:
Lite's five in `resources/programs`, the others in `premium/resources-base/programs`, and all ten into
the watch simulator's `BUILTINS` block, so that it lists what each edition lists. When it rewrites
`design/simulations/watch.html`, republish the simulator published for the owner (the link in
`design/design.md`'s header) from the new file, as every change to the page needs.
A program that the validator blocks or warns about fails the build. **The validator's limits are
placeholders, not safe limits.**

## Layout

| Path | What it is |
|:--|:--|
| `design/` | the design, the earlier notes, and the two simulators |
| `source/` | the watch app; the rules that draw nothing in `source/utils/`, the tests in `source/tests/` |
| `premium/`, `dev/` | what only those builds have |
| `demo/` | Sauna Demo's: its made-up person and faster clock, its strings, phone settings and launcher icons |
| `programs/` | the built-in programs |
| `capture/` | the builds `make screens` photographs: Lite's (`capture.jungle`) and Premium's (`capture-premium.jungle`) |
| `replay/` | the recorded session `REPLAY=1` plays |
| `resources/`, `resources-round-*/` | strings, settings, colours, and the fonts for each screen |
| `resources-mip/` | the colours of the 64-colour screens |
| `resources-rated-*/` | the rated temperature of the watches not rated to 45 °C |
| `resources-icon-*/` | the launcher icon at each size a device asks for (generated) |
| `premium/resources-icon-*/` | Premium's launcher icon, Lite's with the gold star, at the same sizes (generated) |
| `dev/resources-icon-*/` | the development build's launcher icon, the inverse, at the same sizes (generated) |
| `store/<edition>/` | the store listing's texts, and in `graphics/` its images |
| `docs/` | these pages, and the GitHub Pages site, `index.html`, with its images and fonts |
| `tools/` | the checks and generators `make` runs |

## The product page

`docs/index.html`, the GitHub Pages site, is the family's product page (the playbook's
`templates/product-page/`), filled once with its `fill.py` and edited as itself since: the owner's
picks are in #73. Its hero and its *Try it* section run the watch simulator itself, so that they
draw and behave as the app's design does:

- `tools/page-watch.py` (`make page`) writes `docs/js/sauna-watch.js` from
  `design/simulations/watch.html`: the simulator's script whole, as a factory that takes its
  `document`, `window`, `localStorage`, clock and frame scheduler from the page, with its bench's
  markup and its stylesheet, scoped under `.sim`. Its few changes to the text are checked
  substitutions, which fail when the simulator no longer fits them: Barlow's numbers in
  Inconsolata, and the free edition called Sauna Lite. `make check-page`, part of `make check`,
  fails when the copy is not the simulator's; `make test-page-watch` tests that check.
- The hero runs a hidden copy on a clock of its own, which only the template's motion controller
  advances (pause, watch pace, reduced motion): the Classic Finnish program on the large running
  screen, 20 times faster than real time, or in real time at the watch's pace. The page copies the
  simulator's screen onto its canvas.
- *Try it* runs a second copy, shown, on the page's clock, whose frames stop while it is off
  screen. Its keys work only while focus is inside it, and those held are let go when focus leaves it.

After a change to the simulator, run `make page` and commit the copy with it. The page's pictures are
`make screens`' and `make pictures`' (`docs/graphics.md`, *The site*), its fonts are in `docs/fonts/`
(`docs/fonts.md`), and `docs/_config.yml` keeps Jekyll to the page alone. `make check-published`, part
of `make check`, fails when Pages would publish a Git LFS pointer, or when the page refers to a file it
would not publish. The page opens dark and has
a light theme, which a visitor's choice keeps in their browser's storage.

## CI

`.github/workflows/build.yml` runs on every push to `main` and `dev-*` and on every pull request: the checks
that need no SDK, the page's pictures among them, all four builds for one product per screen size with the store bundles, Sauna Demo's
too, and each build's unit tests on an AMOLED and a MIP watch. The last two run in the family's private tester image, so the
repository needs read access on that package.

## Releases

1. Lite is always released, Premium once `store/premium/` exists, and Sauna Demo once `store/demo/` does. Each released edition has its store text, `store/<edition>/description.txt`, and one with a new version its
   `whats-new-<version>.txt`; `CHANGELOG.md` has a section `## X.Y.Z -- YYYY-MM-DD`. `make check-release
   VERSION=X.Y.Z` says what is missing.
2. A `v*` tag on `main` runs `.github/workflows/release.yml`, which exports each edition's bundle into a
   draft release, signed with the key in the environment `release`: the secret `DEVELOPER_KEY`, base64 of
   the DER file. The environment admits only `v*` tags. To replace the key:
   `base64 < ../garmin-keys/developer_key | gh secret set DEVELOPER_KEY --env release`.
3. The owner uploads the draft's bundles, and publishes the draft once both listings are public. An upload
   to a public listing publishes at once; a new app's waits for Garmin's approval. The
   store reads no version from a bundle: type Lite's and Premium's exactly as their manifests have
   them, `X.Y.Z`, and Sauna Demo's as `X.Y.Z-demo` (`0.1.0-demo` first), so that it is never taken
   for an edition's (playbook, `reference/store.md`). Sauna Demo's first upload creates its listing,
   with its cover, `store/demo/graphics/SaunaDemoCover.png`.
