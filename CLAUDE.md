# garmin-sauna-app

What is specific to this repository. The family's rules are in `~/dev/garmin/CLAUDE.md` (on the owner's machine), and how
Garmin projects are built, tested, tracked and released is the playbook
(`wkusnierczyk/garmin-playbook`). Read both; follow the playbook unless `design/design.md` §20 says
why not.

## What this is

A Connect IQ **device app** (`watchApp`) for sauna, cold plunge and contrast sessions, plus a companion
web app and backend. Not a watch face: no always-on mode, it records an activity, and it uses
communications, Bluetooth and a background service, which the faces do not. The playbook's
face-specific parts (always-on, burn-in, the face gallery) do not apply as written: `design.md` §20.6.

Status: the watch app is being built, towards Lite 0.1.0 (`design.md` milestones M0 and M1). No
companion code yet.

## Where things are

| Path | Holds |
|:--|:--|
| `design/design.md` | the design, **authoritative**; when it is silent, match the simulators |
| `design/considerations.md` | the first notes, kept as history |
| `design/simulations/watch.html`, `companion.html` | the simulators, one HTML file each, opened straight in a browser |
| `source/`, `resources*/`, `premium/`, `dev/` | the watch app: `docs/development.md` says what each holds |
| `docs/` | devices, settings, fonts, graphics, development, and the privacy statement |
| `store/<edition>/` | the store texts, plain text: every sentence a promise the code keeps |
| `companion/` | not there yet: the web app, the backend and its deployment, `design.md` §20.1 |

## Rules for this repository

- **Design first.** A behaviour change goes into the simulator and `design.md` before Monkey C. The
  watch is tested against the simulator's output (golden values, `design.md` §19), so the two must
  not drift.
- **The simulators exist twice**: in `design/simulations/` and as artifacts published for the owner
  (links in `design.md`'s header). Change both in one step: republish the same artifact, so its link
  stays, and commit the file. The repository copy carries a small page header the artifact host
  otherwise supplies; keep it.
- **New mocks** follow the playbook's `reference/mocks.md` (layout, every combination drawn
  statically). The two simulators predate it.
- **Sizes as fractions of the screen**, never pixels. The watch simulator draws at 454 px: convert as
  px ÷ 454.
- **Health data, wellness only.** Alerts say what was measured, never what to do medically; no
  diagnoses or treatment claims in the app, the insights, program descriptions or the store texts.
  Privacy wording promises no more than the code does (`design.md` §17).
- **Validator limits are placeholders** (`design.md` §11). Do not present them as safe limits.
- **The owner's watches**: epix Pro (Gen 2) 47 mm (AMOLED, 416 px, to be the default `DEVICE`) and fēnix
  7X Solar (MIP, 280 px). Both kinds of display matter from the start (`design.md` §5.9).
- **Keep `README.md` in step** with any change to what the project is or how to open, build or run it.
- **Design document headings** stay valid anchors: no em or en dashes, slashes or colons; separate
  with a period or a hyphen. Keep the two trailing spaces on the metadata lines.

## Git and PRs

- `main` is protected: every change goes through a PR, which the owner merges.
- The playbook's PR steps apply (`reference/tracking.md`, *Opening and landing a PR*): title prefix,
  labels, `Closes #N`; Copilot's review of every push (step 8); then the reviews Claude runs unasked
  (step 9): Codex first, locally (`~/dev/garmin/playbook/tools/codex-review.sh`, `codex exec`
  read-only; not the `@codex review` connector), then the independent review.
- `Co-Authored-By:` trailers stay. **No Claude session links** in commits, PR bodies or comments:
  the repository is public.
