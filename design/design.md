# Sauna App. Design

Status: Draft  
Version: 0.4  
Date: 2026-12-28  
Owner: Wacek  
Repository: https://github.com/wkusnierczyk/garmin-sauna-app  
Process: the Garmin playbook (wkusnierczyk/garmin-playbook), as adapted in [§20](#20-repository-build-and-release)  
Watch simulator: [simulations/watch.html](simulations/watch.html), also published for the owner at https://claude.ai/artifact/Qb7C17vU1umjzQ9bRGrT41  
Companion simulator: [simulations/companion.html](simulations/companion.html), also published for the owner at https://claude.ai/artifact/SpRYheRUkiU91DbDsfbcgy

The product's name is "Sauna" for Lite, the free edition, and "Sauna Premium" for the paid one (owner, 2026-12-18, wkusnierczyk/garmin-sauna-app#10). The README and the product page call the free edition "Sauna Lite", and say that the store lists it as "Sauna" (owner, 2026-12-29). See [Risks and open questions](#21-risks-and-open-questions).

Version 0.2 brings the design in line with the playbook, which grew out of the watch faces after 0.1 was written: on-watch settings (§8), storage limits measured on a watch (§12.4), devices and display types (§5.9), fonts (§5.7), testing against the simulator (§19), the privacy statement for the store (§17.5), and a new §20 on the repository, build and release, which renumbers the former §20 to §22 as §21 to §23. It also adds BLE beacons in sauna rooms as a later boundary source (§5.6).

Version 0.3 adds the two editions, as the owner decided them on 2026-12-18 (§20.2, §21): Lite, free, fixes most settings and records no activity; Premium opens the settings and records the session as a Garmin activity (§5.1, §5.5, §8, §13.1).

Version 0.4 makes a large running screen the default, for a fogged glass and eyes without glasses, with the former screen kept as the packed layout (§5.4, the `layout` setting in §8).

## Contents

1. [Overview](#1-overview)
2. [Goals and non-goals](#2-goals-and-non-goals)
3. [System components](#3-system-components)
4. [Deployment modes](#4-deployment-modes)
5. [Watch app](#5-watch-app)
6. [Heart rate pipeline](#6-heart-rate-pipeline)
7. [Warnings and alerts](#7-warnings-and-alerts)
8. [Connect IQ settings](#8-connect-iq-settings)
9. [Program model](#9-program-model)
10. [Program sources and ownership](#10-program-sources-and-ownership)
11. [Program validation](#11-program-validation)
12. [Watch and backend sync](#12-watch-and-backend-sync)
13. [Session data](#13-session-data)
14. [Companion web app](#14-companion-web-app)
15. [AI insights and suggestions](#15-ai-insights-and-suggestions)
16. [Backend and deployment](#16-backend-and-deployment)
17. [Privacy and data protection](#17-privacy-and-data-protection)
18. [Device temperature limits](#18-device-temperature-limits)
19. [Testing and validation](#19-testing-and-validation)
20. [Repository, build and release](#20-repository-build-and-release)
21. [Risks and open questions](#21-risks-and-open-questions)
22. [Milestones](#22-milestones)
23. [References](#23-references)

## 1. Overview

A Garmin Connect IQ app for sauna, cold plunge and contrast sessions, plus a companion that turns the recorded sessions into history, statistics, insights and programs.

The watch app works on its own. It tracks sessions as they happen (Tracker mode) or guides the user through a planned sequence of steps (Program mode). It shows time and heart rate in a form readable through a fogged screen without glasses, warns when heart rate crosses a user-chosen level, and, in Premium, records the session as a Garmin activity (§20.2).

The companion adds what a watch cannot do well: browsing history, detailed charts, building and sharing programs, and AI-generated insights and program suggestions.

The watch behaviour in this document was developed in the watch simulator, and the companion layout in the companion simulator. Both are single HTML files in `design/simulations/`; open them in a browser, no build step. **This document is authoritative.** When it is silent, match the simulators.

## 2. Goals and non-goals

### 2.1 Goals

- A watch app that is useful with no phone app, no account and no backend.
- Glanceable in the sauna: large monospaced time, large heart rate, colour-coded zones, vibration for anything important.
- Two ways to run a session: Tracker (log phases as they happen) and Program (follow a plan).
- A program library with four sources: built-in, community, user-made and AI-suggested, all in one model.
- A companion that lets the user choose which deployment they want: everything on their own devices, or an account-based web app with sync, sharing and AI.
- Self-hosting first. The backend runs on the owner's workstation in Kubernetes before any cloud hosting.

### 2.2 Non-goals for v1

- Medical claims of any kind. The app is a wellness and logging tool (§17.4).
- The native phone app. It follows the web app (§22).
- BLE beacons in sauna rooms. They need a venue to pilot with (§5.6, §22).
- The community service. Sharing starts with share codes (§10.4).
- Automatic phase detection on the watch. It is designed for (§5.6) but ships after manual phases.
- Garmin Health API or Activity API integration. It needs approval from Garmin's developer program (§13.4).

## 3. System components

```
                         ┌────────────────────────────────────────────────┐
                         │  Backend (Kubernetes, owner's workstation)     │
 ┌──────────────┐  HTTPS │  ┌─────────┐  ┌──────────┐  ┌──────────────┐  │
 │  Watch app   │◄──────►│  │   API   │──│ Postgres │  │  AI worker   │──┼──► AI provider API
 │ (Connect IQ) │ via GCM│  └────┬────┘  └──────────┘  └──────────────┘  │
 └──────┬───────┘  proxy │       │                                        │
        │ settings       │  ┌────┴────────┐                               │
 ┌──────┴───────┐        │  │  Web app    │◄──── browser (phone, tablet,  │
 │ Garmin       │        │  │  (static)   │       laptop)                 │
 │ Connect app  │        │  └─────────────┘                               │
 └──────────────┘        └────────────────────────────────────────────────┘

 Later: native phone app (Personal mode, talks to the watch directly)
        community service (shared program catalogue)
```

| Component | Role | Needs the backend |
|---|---|---|
| Watch app | Runs sessions, records activities, holds up to 8 programs, queues uploads | No |
| Connect IQ settings | Simple per-user settings, edited in the Garmin Connect phone app (§8) | No |
| Web app | History, charts, program library and builder, insights, settings | Yes |
| Backend API | Accounts, watch pairing, session ingest, program sync, validation | Yes |
| AI worker | Insights and suggested programs, off the request path | Yes |
| Native phone app (later) | Personal mode: history and programs on the phone, no account | No |
| Community service (later) | Shared catalogue of programs | Yes |

"GCM proxy" means Garmin Connect Mobile: a watch app's `Communications.makeWebRequest` goes through the paired phone, so the backend must be reachable from the phone's network (§16.3).

## 4. Deployment modes

The user decides how much infrastructure they want. Both modes share one data model (§9) and one program file format, so a user can move between them.

| | Watch only | Personal (later) | Connected |
|---|---|---|---|
| What runs | Watch app | Watch app + native phone app | Watch app + web app + backend |
| Account | None | None | Yes |
| Programs on the watch | Built-in set, chosen in Connect IQ settings | Any, pushed from the phone | Any, synced from the backend |
| History | Garmin Connect only | On the phone | In the web app |
| AI insights | No | No, unless the user brings an API key (open question) | Yes |
| Sharing | No | Share codes (file or QR) | Share codes, later community |
| Who maintains a service | Nobody | Nobody | Owner of the backend |

Order of delivery: Watch only (M1), Connected (M2 to M4), Personal (M5).

## 5. Watch app

### 5.1 Screens and flow

```
Watch face ─START─► Activity list ─START on Sauna─► Logo, 3 s (START skips it; BACK leaves)
                                                     │
                                                 Mode list
                                                     │
                     ┌───────────────────────────────┴──────────────┐
                     ▼                                              ▼
              Tracker ready                                   Program list
                     │ START                                        │ START
                     │                                       Program detail
                     │                                              │ START
                     └──────────────────► Running ◄─────────────────┘
                                          │  START
                                          ▼
                       Paused: Resume, Save, Discard (Premium)
                               Resume, End (Lite)
                                          │ Save or End       │ Discard
                                          ▼                   ▼
                                       Summary        Confirm ─► Watch face
                                          │ START or BACK
                                          ▼
                                     Watch face
```

**The logo when the app starts** (owner, 2026-12-28, #46): the Sauuna logo for dark grounds alone, about 0.62 of the screen wide, its wordmark centred on the screen and the steam above it (the steam weighs little; centring the whole logo makes it sit low), for 3 s, then the mode list. START goes past it at once; BACK leaves the app, by the button or a swipe, as on the mode list. The logo is the owner's (wkusnierczyk/sauuna, `logo/`, all rights reserved), not under the fonts' licence.

Before the first session with the watch on the wrist, START shows what the watch is rated for (§18) instead of starting; START again begins.

**The program screen** (Program detail; owner, 2026-12-27, #44) shows the program's name, its rounds and length, its timeline, and its steps three at a time, large: each step's name, its detail where there is room (a detail too long keeps its first part whole, "85°C" of "85°C · Finnish", before it is cut short), and its length. The name says the step's kind, so the rows carry no coloured dot and no round number. A red triangle under the timeline points at the centre of the segment of the step in the first row (the owner's pick over a bar). The subtitle is large enough to read, the timeline sits close above the rows, and the rows are spaced tightly. UP and DOWN scroll a step at a time, down until the last step is the first row, just under the timeline. No heart rate on this screen. The timeline gives every step at least 2 units, which a program of many very short steps would push past the timeline's right end: none of the built-in programs comes close (the shortest segment is 3 units), and programs of the user's own come later (§12.2).

When a program's last step ends, the pause menu opens as "Complete" with Save and Discard only, or End only in Lite.

**The session's end, per edition.** Premium records the session (§13.1): Save keeps it as a Garmin activity and shows the summary, and Discard asks first, then drops it. Lite records nothing: its pause menu offers Resume and End, End shows the summary, and once the summary is left nothing of the session is kept, on the watch or anywhere else. There is no Discard in Lite, since there is nothing to discard. If the app is closed during a session, Premium saves the session so far (§5.5); Lite just ends it.

### 5.2 Buttons

START and BACK act only when their key is down or has just been let go. The system sends the same events for a tap and a swipe, and a wet screen taps and swipes by itself in a sauna, which must never mark a lap or end a pause. UP and DOWN take swipes too, except in the pause menu and the question before discarding. A long press of UP becomes `onMenu` without also scrolling.

| Screen | START | BACK | UP | DOWN |
|---|---|---|---|---|
| Lists | Select | Back | Previous (hold: settings) | Next |
| Program detail | Begin | Programs | Scroll steps | Scroll steps |
| Running | Pause | Lap: next phase (Tracker), skip step (Program) | Previous page | Next page |
| Paused | Select | Resume (not after Complete) | Previous | Next |
| Summary | Done | Done | | |

Lists, and the running screen's pages, wrap around at both ends.

### 5.3 Modes

- **Tracker.** Phases cycle Sauna, Cold, Rest. BACK marks a phase change and records a lap. There is no planned length. A phase left in its first second leaves no lap, so a second press skips one.
- **Program.** Steps advance automatically at their planned length, with a vibration and the next step shown: its page in the large layout, a banner in the packed one (§5.4). BACK skips to the next step early. Plan adaptation (stretching or shortening a step from heart rate) is designed later.

### 5.4 Running screen

In the sauna the watch glass fogs, people do not wear glasses, and text the size of a label cannot be read. So the running screen has two layouts, chosen with the `layout` setting (§8):

- **Large**, the default: few things on a page, each of them large, over three pages.
- **Packed**: everything on one page, plus the session totals, for those who see the small text well or want it all at a glance.

UP and DOWN step through the pages in either layout, and the page dots on the left show where you are. Sizes below are shares of the screen's height.

#### 5.4.1 Large layout

1. **Timer and heart rate**, one above the other at the same size, about 0.26 each, because the heart rate matters as much as the time. Above them the phase label in the phase colour (the large label, about 0.08), replaced by the warning pill while a warning is on (§7.1); to the left of the heart rate's digits, the zone as a pill in the zone's colour, its label in black ("Z3"), and no heart (owner, 2026-12-28, #47). Below zone 1 the pill reads "Z0" in light text on the ring's dark grey for that zone (§6.2); with no signal there is no pill, the digits read "--" and "no signal" stands under them, aligned with them. The digits are in the zone's text colour, white below zone 1. The timer and the heart rate line (the pill and the digits) are right-aligned on one edge and centred together as a block: the wider of the two is centred, the other aligned to its right edge (the owner's pick over a fixed box, a centred group, and the line right-aligned to a centred timer). So the block re-centres when the timer gains or loses a figure, the heart rate gains or loses a digit, or the signal drops or returns; between those, nothing moves.
2. **The step**: the phase label in the phase colour (about 0.125; a name too long for it, such as "COLD SHOWER", drops to the lines' size, about 0.084, and is cut short only if it still does not fit); the step detail (Program) or lap number (Tracker); the round, "Round 2 of 3" (Program), or the session total (Tracker); and the next step. These lines are about 0.084 and drop to the medium label, about 0.062, before they are cut short. The timer sits small at the bottom (about 0.072). While a warning is on, its badge sits above the step (§7.1), so the automatic page never hides it.
3. **Session totals**, as in the packed layout.

**The step page shows itself.** At the start of a session and at every step or phase change the watch vibrates and page 2 shows for 6 s, framed by a thin ring in the step colour, just inside the zone ring so that it crosses none of the page's lines, then the page that was showing comes back. It takes the place of the banner, which says the same in smaller type. A press of UP or DOWN during those seconds takes over: the page stays where the press puts it. The 6 s are counted in real time, also while paused. Nobody has to press a button with wet fingers to learn what comes next.

#### 5.4.2 Packed layout

From the top: phase label in the phase colour (heat orange, cold blue, rest grey), step detail or lap number, the large timer, round and step counter (Program) or session total (Tracker), the heart rate block, and the next step. The second page is the session totals. A step change shows a banner naming the next step.

#### 5.4.3 Both layouts

- **Timer:** remaining time in Program, elapsed phase time in Tracker. Its figures are of one width, so digits never shift as they tick (the large layout's block re-centres only when a line's width changes, §5.4.1).
- **Ring:** the outer ring is the step's progress, coloured by heart rate zone over time (§6.4). In Program one turn is the planned step. In Tracker one turn is a reference length (heat 15 min, cold 3 min, rest 15 min) until the phase runs over, then the ring rescales to the elapsed time.
- **Heart rate block (packed):** heart icon, value and zone badge ("Z4"), all in the zone colour. The block is a fixed-width box, sized for three digits and the badge, centred once. Content is right-aligned in it, so only the heart icon moves when the value gains a digit. The badge slot is reserved below zone 1 (the large layout shows Z0 there instead, §5.4.1).
- **Not recording** (Premium): where the watch refuses to start the recording, "NOT RECORDING" replaces the step detail line; in the large layout it shows on the step page there, and on page 1 in the phase label's place, where a heart rate warning's badge takes precedence. Lite starts no recording, so it never shows it.
- **Session totals page:** total time, heat, cold, rest and max heart rate. No zone strip here, because it collides with the ring.
- **Warnings** (§7.1) flash the whole screen on every page; where the badge sits depends on the layout and page.

### 5.5 Summary

One header line, "Saved: <program name>" in Premium and "Ended: <program name>" in Lite, under a green tick, then five rows: time, rounds (or heat laps in Tracker; replaced by warning count and time when a warning fired), heat time, cold time, average and max heart rate. Labels get whatever width the value leaves, so they never overlap. Below the rows, the zone strip, spanning the same margins as the rows. A session the watch fails to save says "Not saved" instead, and START tries again (Premium; Lite saves nothing, so it cannot fail).

Zone strip options (a Premium setting, §8; Lite always shows the time per zone):

| Option | Shows |
|---|---|
| Time per zone (default) | Time in each zone, sorted by zone, like a histogram laid end to end |
| Timeline | Zones in time order, start to end, with a notch at each phase change |
| Both | Timeline above time per zone |

The timeline keeps every zone change for the session. Cap it, or merge segments shorter than a few seconds, so a long session cannot grow it without limit.

### 5.6 Wear profiles and phase boundaries

| | Watch on wrist | Watch off wrist with chest strap |
|---|---|---|
| Heart rate | Wrist optical or strap | Strap only, drops out under water |
| Phase boundaries | Manual now; automatic later from the temperature slope and motion | Manual; later prompts from the strap's heart rate pattern |
| Ambient temperature | Crude estimate from the internal sensor, or stated | Stated, or an external sensor |
| Warning | Device temperature warning (§18) | None needed |

Wrist detection uses the accelerometer: a watch on a bench has a fixed gravity vector and almost no variance; on a wrist there is constant micro-motion. Re-evaluate continuously, because users take the watch off mid-session. Record the detection mode per segment in the FIT file. A lap says what held at its end, so a setting changed during one counts for the whole of it.

While the strap is under water in the cold phase, the watch shows "--" and "no signal", and the ring segment is drawn in the no-signal grey.

**Later: BLE beacons in the rooms.** Once the app works and can be demonstrated, the owner plans to offer a sauna centre a pilot with a BLE beacon in each room. The watch scans for them (`BluetoothLowEnergy` scanning, API 3.1 and later), and the strongest beacon above a signal threshold names the room. That gives three things the sensors cannot: the phase boundary in both wear profiles, the room's kind (Finnish, steam, plunge, rest area), and its temperature as the venue states it (`stated`, §13.3). Questions for the pilot:

- **Heat rating.** Check each beacon's rated operating range against sauna air (70 to 100 °C). A beacon outside the door frame, or low by the floor, may stay within it; inside the room it needs a rating for that heat.
- **Signal.** Wood, steam, water and bodies attenuate 2.4 GHz. Calibrate the threshold per room, and require the room to win for a few seconds before switching, as the zone hysteresis does (§6.1).
- **Battery** of the watch while scanning for a whole session. Measure it (§19).
- **Payload.** A beacon carries an id only; the venue's rooms and temperatures come from the backend (§12) or a venue file in Connect IQ settings.
- **Location data.** A room id says where the user was and when. Decide what is recorded (the room's kind and temperature only, or the venue too) and what is uploaded, and say so in the privacy statement (§17.5).

### 5.7 Fonts

Ticking numbers (clock, timers, heart rate, totals) use figures of one width, so digits never shift as they tick. Both faces ship with the app as custom bitmap fonts, with sizes per display resolution.

**Two sets, by the Font setting** (owner, 2026-12-27, #33; §8), in both editions:

- **Sauuna**, the default: [Sauuna](https://github.com/wkusnierczyk/sauuna) 0.1.0, made for reading a watch through fog, draws labels and numbers alike. One style, Regular; tabular figures.
- **Barlow**: Barlow Semi Condensed SemiBold for labels and Inconsolata Bold for numbers, the faces before Sauuna. Narrower and heavier, so more fits on a line.

The setting changes the app's own screens: the mode and program lists, the program, the notice, the running screens, pause, the summary and About. The watch face, the activity list and the settings menus (`Menu2`) are the watch's and keep its font. Only the chosen set is loaded. About's credit draws in Barlow's small label face whichever is set, because Sauuna 0.1.0 has no `ł` or `ś` for its author's name.

The fonts follow the playbook's pipeline (`reference/fonts.md`): a typeface from `google/fonts` at a pinned commit (Sauuna: its GitHub release, pinned by version and the zip's SHA-256), its licence committed beside the `.ttf`, bitmaps by `ttf2bmp` and `garmin-font-scaler` with the default `DEVICE` (the epix Pro, Gen 2, 47 mm) as the reference resolution, and `make check-fonts`. Fits are checked by ink, not by the glyph box.

- **Licence.** Only typefaces under the OFL or similar. The simulator draws Sauuna from its WOFF2, embedded, and stands in for Barlow with Barlow Semi Condensed (OFL) and Ubuntu Mono (Ubuntu Font Licence), whose glyphs are as wide as Inconsolata's (`docs/fonts.md`). A Reserved Font Name means renaming the bitmaps, which are a converted, so modified, version (OFL FAQ 1.21, 5.3). Sauuna's bitmaps keep the name Sauuna: Sauuna's copyright holder, the app's owner, allows it for this app (owner, 2026-12-27, #33), and `docs/fonts.md` says so beside them.
- **Credit.** An OFL font is credited last in the store description, and on the About page: all three typefaces, whichever is set.
- **Glyphs.** Every glyph the app draws must be in both sets' charsets: the degree sign, `ö` of löyly and the `·` separator are easy to forget. Sauuna 0.1.0 has 89 characters (`A`–`Z`, `a`–`z`, `Ä Ö Ü ä ö ü`, the figures and 20 marks): no `ß`, `&`, `@` or other accents, so the app's strings keep to them.
- **Sizes.** The large running screen (§5.4.1) needs larger cuts of the fonts, in both sets: digits at about 0.255 of the screen height (a timer of an hour or more in the long timer's cut, about 0.21), labels at about 0.084 and 0.125, and the small timer at about 0.072. They are fixed cuts, as bitmap fonts must be: a text that does not fit drops to the next smaller cut, never to a size in between, in the simulator as on the watch. The phase label on page 1 is the large label, so that no cut a pixel from another is loaded.

### 5.8 Built-in programs on the watch

The watch app bundles the built-in program library (§10.1). In Watch-only mode the Premium user picks which built-ins appear on the watch in Connect IQ settings, up to eight of the ten; Lite lists the first five, fixed, and carries no others. In Connected mode the backend's selection replaces this (§12.3).

### 5.9 Devices and display types

The device list follows from a display-type policy decided for this app by investigation, not carried over from the faces (`reference/devices.md`). Where this design stands:

- **Solid colours only.** Zone colours, the phase colours and the warning flash are flat fills, with no gradients and no alpha, so nothing rules out 8-bit MIP. 1-bit screens cannot show six zone colours; the one 4-bit (16-colour) product is unchecked and left out until looked at. The owner wears an AMOLED watch (epix Pro, Gen 2, 47 mm, 416 px) and a MIP one (fēnix 7X Solar, 280 px), so both kinds matter from the start.
- **8-bit MIP snaps colours** to 64 (ARGB2222). Check the six zone colours and the phase colours stay distinct there; if not, a MIP palette resource selected at build time, as Ferrata Time does.
- **Sizes and positions are fractions of the screen**, never pixels, in this document, in mocks and in code. The watch simulator draws at 454 px; convert its numbers as px ÷ 454.
- **App type.** This is a device app (`watchApp`) that records an activity, not a watch face. Survey the device definitions for `watchApp` and for `ActivityRecording` and `BluetoothLowEnergy` support, and the per-device `watchdogCount` and memory: the Forerunner 255 and 255S (not their Music versions) allow 120,000 instructions a call against 240,000, and 512 KB of app memory against 768 KB.
- **A store export needs every manifest product's definition downloaded.** Download a definition when its product is added to the manifest.
- **Selling** is only offered on products at API level 3.4 and later, if an edition is paid (§20.2).

## 6. Heart rate pipeline

### 6.1 Stages

```
sensor (1 Hz) ──► raw ──► smoothed (τ = 6 s) ──► displayed integer ──► displayed zone
                    └───► fast estimate (τ = 2 s) ──► warning (§7)
```

| Stage | Rule | Why |
|---|---|---|
| Smoothing | Exponential, τ = 6 s | Rises and falls gradually instead of jittering |
| Displayed integer | Changes only when the smoothed value is 0.8 bpm away from it | Stops toggling between neighbouring values |
| Displayed zone | Drops a zone only 2 bpm below that zone's lower cutoff | Stops the ring striping and alerts repeating at a boundary |
| Fast estimate | Exponential, τ = 2 s | The warning should not wait for the display smoothing |

The 6 s smoothing delays the cold-shock spike by a few seconds. That is acceptable for display only.

### 6.2 Zones

Zone cutoffs come from the user's own Garmin zones via `UserProfile.getHeartRateZones()`, so any changes made in Garmin Connect apply. Without them, use Garmin's default: percentages of max heart rate.

| Zone | Range (% of max HR) | Colour |
|---|---|---|
| Below 1 | under 50 | white text, dark grey ring |
| 1 | 50 to 60 | grey |
| 2 | 60 to 70 | blue |
| 3 | 70 to 80 | green |
| 4 | 80 to 90 | orange |
| 5 | 90 to 100 | red |

These are exercise zones. In the sauna, heart rate rises from heat load, not effort, so a zone does not mean the same strain as on a run. A sauna-specific override of the cutoffs is a later setting (§8).

### 6.3 Colour is not the only channel

Green, orange and red are the hardest colours to tell apart with red-green colour blindness. The zone number is always shown in the badge, and warnings also vibrate.

### 6.4 Zone ring

Each stretch of the ring takes the colour of the displayed zone at that time. A new segment starts whenever the displayed zone changes; the hysteresis in §6.1 keeps the number of segments small. A white tick marks the current position.

## 7. Warnings and alerts

### 7.1 Heart rate warning

| Setting | Threshold |
|---|---|
| Off | None |
| Zone 5 floor (default) | Lower cutoff of zone 5 |
| Max HR | Max heart rate (the zone 5 ceiling) |
| Custom (Premium) | A bpm value the user enters |

- **On** when the fast estimate reaches the threshold. **Off** when it falls 2 bpm below.
- While on: vibration every 2.5 s, the screen flashes red at 2 Hz (under the 3 flashes per second photosensitivity limit), and a "HIGH HEART RATE" badge shows: in the packed layout in place of the step detail line, in the large layout in place of the phase label on page 1 and above the step on page 2 (§5.4). On the session totals page the flash and the vibration carry it.
- The summary shows how many times the warning fired and for how long, and Premium records it in the activity.

### 7.2 Other alerts

Designed, not yet simulated: phase too long (Tracker), strap signal lost, device temperature near its rated limit (§18).

### 7.3 Wording

Alerts state what was measured. They do not tell the user what to do medically. "HIGH HEART RATE" is acceptable; "Leave the sauna now, you are in danger" is not (§17.4).

## 8. Connect IQ settings

Edited in the Garmin Connect phone app, defined in `settings.xml` and `properties.xml`, read at start and in `onSettingsChanged()`. These settings work in every deployment mode.

Lite fixes most of them and Premium opens them (owner, 2026-12-18, §20.2). Lite keeps what decides whether the readings are right and whether the watch is safe, and the two display settings, Running screen (§5.4) and Font (§5.7); every other setting has its default in Lite, fixed, and is in neither Lite's phone settings nor its menu on the watch.

| Key | Values | Default | Lite | Premium |
|---|---|---|---|---|
| wear | wrist, strap | wrist | setting | setting |
| layout | large, packed (the running screen, §5.4) | large | setting | setting |
| zoneSource | watch zones, custom | watch zones | fixed: watch zones | setting |
| maxHr | number (custom zones only) | from user profile | fixed: from user profile | setting |
| warnAt | off, z5, max, custom | z5 | setting: off, z5, max | setting |
| warnBpm | number | 165 | none: no custom level | setting |
| zoneStrip | perZone, timeline, both | perZone | fixed: perZone | setting |
| defaultSaunaType | finnish, finnishLoyly, steam, infrared | finnish | none: nothing is recorded | setting |
| defaultSaunaTemp | number, °C | 85 | none: nothing is recorded | setting |
| recordAs | generic, cardio | generic | none: nothing is recorded | setting |
| font | sauuna, barlow | sauuna | setting | setting |
| builtins | one toggle per built-in program (Watch-only mode) | first 5 on | fixed: the first 5, and only they are in Lite | setting, up to 8 of the 10 |
| pairingCode | read-only text, shown when pairing (Connected mode) | | | |

Programs are not edited here. A program is a list of structured steps, and the settings UI is not built for editing lists of objects.

**Every setting is also changeable on the watch** (the playbook's rule, never optional): a sideloaded app gets no phone settings at all. Holding UP in the app's lists (`onMenu`, §5.2) opens a `Menu2` with one item per setting of the edition, the current value as its sub-label, and select stepping to the next value. Lite's menu is Watch, Running screen, Warn at, Font and About; Premium's has every setting above, then Programs and About. The menu's value lists sit next to each other in the code and follow `settings.xml`'s order. A new setting extends the menu in the same change. Number settings (`maxHr`, `warnBpm`, `defaultSaunaTemp`) step through a list of values on the watch; `builtins` is a submenu with one toggle per program; `pairingCode` is shown, not edited.

- **Read with care.** Every property has a default and is read through `PropertyUtils`. `Properties.getValue` on an undeclared key raises an exception a `catch` handles, but with no property table at all (no `properties.xml`, or one declaring nothing) it ends the app with an error no `catch` stops. The table's `settingsSchema` marker keeps it from ever being empty.
- **A property set on the watch is saved at `onStop()`**, not at `setValue()`. If a background service (§12.4) must see a setting changed on the watch while the app runs, mirror it into `Application.Storage` at once.
- `onSettingsChanged()` re-runs everything derived from settings: zone cutoffs, the warning level, the zone strip, and the running screen's layout. A change of layout during a session starts again on page 1, since the layouts' pages differ, and ends an automatic step page and the packed layout's banner.
- **A program no longer listed is closed.** When a change takes a program off the list (Premium's Programs, from the phone or the watch, or the development build's edition switch) while it is open, its detail, or the rated-temperature notice before it starts (§18), goes back to the program list, at its top: START never begins a program the list does not show. A program still listed stays open, and the list's selection stays on it.
- **A value Lite does not offer is its default.** The development build switches between the editions on one set of properties, so its Lite can find a `warnAt` of custom: it reads it as zone 5, as it would any value out of range.

`recordAs`: depending on the sport type, Garmin may count an HR-heavy sauna session toward training load. Generic is the default; cardio is an explicit opt-in. Verify how Connect IQ sessions affect training load.

## 9. Program model

### 9.1 Schema

```json
{
  "id": "p_8f2c1a",
  "schema": 1,
  "rev": 4,
  "name": "Heat ladder",
  "origin": "mine",
  "copiedFrom": { "id": "b_heat_ladder", "rev": 2, "origin": "builtin" },
  "author": null,
  "createdAt": "2026-10-10T17:20:00Z",
  "updatedAt": "2026-10-12T08:02:11Z",
  "steps": [
    { "kind": "heat", "label": "Sauna", "dur": 480, "round": 1,
      "sauna": { "type": "finnishLoyly", "tempC": 86 } },
    { "kind": "cold", "label": "Plunge", "dur": 120, "round": 1,
      "water": { "type": "plunge", "tempC": 6 } },
    { "kind": "rest", "label": "Rest", "dur": 600, "round": 1 }
  ],
  "tags": ["contrast", "evening"]
}
```

- `kind` is one of `heat`, `cold`, `rest`. Only `kind` and `dur` drive the watch; the rest is display and validation.
- `dur` is in seconds. `round` groups steps for display and summaries.
- `origin` is one of `builtin`, `community`, `mine`, `suggested`.
- `rev` increases on every saved change. Sync compares ids and revisions (§12).
- `copiedFrom` links a copy to the program it came from, with that program's revision at copy time, so the app can say "the original has changed".

### 9.2 Watch form

The watch receives a compact form: id, rev, name, and steps as `[kind, dur, round, label, detail, tempC]`, where detail is a short display string such as "86°C · löyly" and tempC the stated temperature of the room or the water, null for rest, which the FIT record needs as a number (§13.1). A program is well under 1 KB.

## 10. Program sources and ownership

| | Built-in | Community | Mine | Suggested |
|---|---|---|---|---|
| Comes from | Shipped with the app | Shared by other users | Built by the user, from scratch or from another program | Generated from history, profile and current guidance |
| Editing | Edit makes a linked copy | Edit makes a linked copy | In place | Accept first, then it is the user's |
| Updates from origin | With app updates | When the author revises it | No | No |
| Can go on the watch | Yes | Yes | Yes | Only after acceptance |

### 10.1 Built-in

A curated set of about ten programs covering classic Finnish rounds, quick contrast, a gentle first-timer session, a heat ladder, infrared and steam. Read-only. They ship with the watch app and the web app, versioned with releases.

### 10.2 Mine

- **New** starts from an empty program or a template.
- **Edit** changes the program in place and increases `rev`.
- **Clone** makes a new program with a new id and `copiedFrom` set.
- **Edit on a built-in or community program** creates a linked copy in Mine and opens it. Editing the original in place would force the next update to either overwrite the user's changes or stop updating that program.
- When the original of a copy gets a newer revision, the program shows "Original updated" with the option to view the differences. Nothing changes automatically.

### 10.3 Suggested

Generated by the AI worker (§15). A suggestion is a draft: it can be viewed, accepted or dismissed, but not put on the watch. Accepting it moves it to Mine with `origin: mine` and keeps a note of where it came from. A program should not reach the watch without a person having looked at it.

### 10.4 Community

**Phase 1, share codes.** Any program can be exported as a share link, a file or a QR code containing the program JSON. Importing one creates a program in Mine with the original author recorded. No catalogue, moderation or accounts for strangers are needed.

**Phase 2, community service.** A shared catalogue with browsing, search, ratings and reporting. Its programs appear under Community and follow the same model. It needs moderation, a reporting path and terms for shared content.

### 10.5 On the watch

- The user ticks which programs go on the watch, up to **8**. Storage is not the limit; the limit is how many programs can be scrolled through comfortably on a round screen with buttons.
- The user orders them; the watch list follows that order.
- Suggested programs cannot be ticked until accepted. A program that fails validation (§11) cannot be ticked.

## 11. Program validation

Every program from every source passes the same validator before it can be saved to the watch selection. Rules have two levels: **block** (cannot go on the watch) and **warn** (allowed, with a visible note).

The numbers below are **placeholders** for review. They are not medical advice, and they need checking against the literature and, ideally, a clinician before release.

| Rule | Warn | Block |
|---|---|---|
| Heat step length | over 20 min | under 1 min or over 30 min |
| Sauna temperature | over 100 °C | over 110 °C |
| Cold step length | over 5 min | over 10 min |
| Cold water temperature | under 4 °C | under 0 °C |
| Rounds | more than 6 | more than 10 |
| Total session | over 2 h | over 3 h |
| Order | heat directly after heat with no rest or cold between | |
| Empty | | no heat step, or no steps at all |

The validator runs in the web app as the user edits, and again on the backend before sync. The watch trusts what it receives.

## 12. Watch and backend sync

### 12.1 Pairing

1. In Connected mode the watch calls `POST /api/watch/pair/start` and shows a 6-character code (also visible in Connect IQ settings).
2. The user enters the code in the web app under Settings, Watch.
3. The backend binds the watch to the account and returns a device token on the watch's next poll. The watch stores it in `Application.Storage`.

`Communications.makeOAuthRequest` is an alternative; the code flow is simpler and needs no browser on the watch side.

### 12.2 Endpoints

| Method and path | Purpose |
|---|---|
| `POST /api/watch/pair/start` | Get a pairing code |
| `GET /api/watch/pair/status` | Poll for the device token |
| `GET /api/watch/programs/manifest` | Ordered list of `{id, rev}` selected for the watch |
| `GET /api/watch/programs/{id}` | Compact program (§9.2) |
| `POST /api/watch/sessions` | Upload a session summary and trace (§13.2) |
| `GET /api/watch/settings` | Optional server-side settings, if any move off Connect IQ settings |

### 12.3 Program sync

On app start and after saving a session, the watch fetches the manifest, downloads programs whose id is new or whose revision changed, deletes programs no longer listed, and stores the order. If the backend is unreachable, the watch keeps what it has.

### 12.4 Upload queue

`makeWebRequest` only works while the phone is connected, and after a sauna the phone is often in a locker. The watch stores each finished session in `Application.Storage` and retries on later starts and connections, and from a background service on a temporal event while the app is closed. Each session carries a client-generated UUID, and the backend treats uploads as idempotent, so a retry after a lost response cannot create a duplicate. Cap the queue (for example 20 sessions) and drop the oldest trace first, keeping the summary.

`Application.Storage` has limits that bite well before the documented 32 KB a value (measured on an epix Pro, Gen 2, for Heartrate Time; `reference/storage.md`):

- **Keep every stored value to a few hundred bytes.** A 5,000-byte value ended the app with an Out Of Memory error that no `catch` stops, with about 26 KB free; 372 bytes was fine. So a session is stored as several keys: the summary in one, the laps in one or more, and the trace (§13.2) in pages of at most about 370 bytes. An hour's trace, packed to three bytes a point, is about three pages.
- **Check free memory before every write** (`System.getSystemStats().freeMemory`) and skip below a margin (Heartrate Time uses 8 KB). A skipped page is written at the next chance.
- **Each call costs about 14 ms to read and 18 ms to write**, whatever its size: budget reads and writes by count. Write pages as the session runs, not all at the end, so saving is quick and a crash loses little.
- **A value read back is a copy.** The unit tests' fake store copies too, or a test passes that the watch fails.
- The background service can read and write storage but cannot write properties.

### 12.5 Transport

The backend must be served over HTTPS with a publicly trusted certificate, reachable from the phone's network. Requests through the phone proxy have practical size limits; keep uploads to a few kilobytes and verify the limits for target devices in M0.

## 13. Session data

### 13.1 On the watch (FIT)

**Lite records nothing** (owner, 2026-12-18): no activity, no FIT file and no developer fields, and its manifest does not ask for the `Fit` and `FitContributor` permissions. A Lite session lives only while the app shows it, and ends on the summary (§5.1). What follows is Premium's.

`ActivityRecording.createSession`, a lap at every phase boundary, and FIT developer fields for: phase kind, plan step, ambient temperature and its source, device temperature, detection mode per segment, displayed zone. `docs/development.md` lists them as built. Until phases are detected (§5.6), the detection mode is the wear profile the user set.

### 13.2 Upload

| Part | Content | Size |
|---|---|---|
| Summary | UUID, start time, mode, program id and rev, totals per kind, rounds, avg and max HR, warning count and time, time per zone, wear profile | about 0.5 KB |
| Laps | per lap: kind, duration, avg and max HR, ambient value and source | about 40 bytes each |
| Trace | every 10 s: HR, displayed zone, phase index | an hour is 360 points, about 1 KB packed, stored in pages (§12.4) |

### 13.3 Ambient values

Every ambient value carries its source: `stated` (user or saved sauna), `estimated` (internal sensor), or `sensor` (external). Summaries and the AI weight values by source. The user can correct values after the session in the web app; anything derived from them is recomputed.

### 13.4 Full-resolution data, later

Garmin's Activity API can deliver the recorded FIT file, including developer fields, to the backend. It needs approval from Garmin's developer program. When available, it replaces the 10 s trace for detailed charts.

## 14. Companion web app

### 14.1 Views

| View | Content |
|---|---|
| Overview | This week (sessions, heat and cold time), last session with its chart, what is on the watch, latest insight, pending suggestions |
| Sessions | List with date, program, length, max HR and zone strip. Detail: HR chart with phase bands, zone cutoff lines and the warning threshold; per-lap table; ambient values with their source; correction of ambient values |
| Programs | Library filtered by source (All, On watch, Built-in, Mine, Community, Suggested); watch selection with checkboxes, the 8-program limit and ordering; program detail with timeline, steps and validation |
| Builder | Name, steps grouped by round, add, duplicate round, reorder, remove; live validation; Save increases `rev` |
| Insights | AI insights with evidence level and citations; generate a suggested program |
| Settings | Deployment mode, watch pairing, heart rate zones, warning level, saved saunas, data and privacy (AI consent, export, delete) |

### 14.2 Layout

One adaptive layout, not separate mobile and desktop sites.

| Width | Navigation | Lists with detail |
|---|---|---|
| Phone, under 720 px | Bottom tab bar | One pane; detail opens as its own view with a back button |
| Tablet, 720 to 1100 px | Top tab bar | Two panes side by side where space allows |
| Laptop, over 1100 px | Left sidebar | Two panes; the builder gets the wider pane |

### 14.3 Visual language

The web app shares the watch's vocabulary: the same zone colours, heat orange and cold blue, monospaced numbers, and the zone strip. A session on the web reads like a larger version of what the watch showed.

**The logo** is the Sauuna wordmark, the default logo of the app's typeface project (wkusnierczyk/sauuna, `logo/`), copied into `design/logo/` as SVG and PNG. It is used by the companion web app, the store listing and, cut down to fit, the launcher icon. Colour variants are made in the typeface project as they are needed and copied here.

## 15. AI insights and suggestions

### 15.1 Pipeline

1. A job runs after each uploaded session, and on request.
2. The worker builds a compact context: profile (age band, max HR, resting HR if known), aggregates over recent weeks, the last few sessions as summaries, and the user's stated goals.
3. Retrieval selects passages from a curated literature corpus (§15.2).
4. The model returns structured JSON: insights (text, evidence level, citation ids) and, when asked, a suggested program in the §9 schema.
5. Suggested programs go through the validator (§11). Failing suggestions are discarded or regenerated, never shown.
6. Results are stored and shown in the web app.

The API key lives only on the backend. Per-user rate limits and a monthly cost cap apply.

### 15.2 Evidence corpus

A curated, versioned set of sources with citations. The evidence base for sauna and cold exposure is thin compared with exercise: much of it is observational cohort data (notably the Finnish KIHD cohort), plus small intervention trials. Each insight states its evidence level (observational, small trial, review), and the wording stays hedged.

### 15.3 Data minimisation

The model receives summaries and aggregates, not raw traces, and no names or identifiers. AI processing needs the user's explicit consent (§17.2), and it can be switched off.

## 16. Backend and deployment

### 16.1 Components

| Component | Notes |
|---|---|
| API service | Accounts, pairing, ingest, programs, validation, sync |
| Web app | Static build served by the same ingress |
| Postgres | Users, devices, sessions, laps, traces, programs, insights |
| AI worker | Queue consumer for insight and suggestion jobs |
| Backups | Nightly database dump to a second disk or off-site storage |

Stack (language and framework) is open.

### 16.2 Hosting on the workstation

- A local Kubernetes distribution (for example k3s) on the owner's workstation.
- Manifests or a Helm chart kept in the repository, so the same deployment can move to a cloud cluster later.
- Secrets (database password, AI key, session signing key) as Kubernetes secrets, never in the repository.

### 16.3 Reaching the workstation from phones

The watch talks to the backend through the user's phone, from whatever network the phone is on, so the backend needs a public HTTPS address. Options: a tunnel service that terminates TLS (for example Cloudflare Tunnel), or a public DNS name with a Let's Encrypt certificate and a port forward. A tunnel avoids opening ports at home.

When the workstation is off, the watch keeps its programs and queues uploads (§12.4), so downtime delays sync but loses nothing.

### 16.4 Moving to the cloud

The same manifests deploy to a managed cluster. The triggers for moving are other users depending on the service, or the community service going live.

## 17. Privacy and data protection

### 17.1 Category of data

Heart rate and session data are health data. Under the GDPR (Article 9) and the Swiss revised Federal Act on Data Protection, health data is a special or sensitive category, with stricter rules on consent and processing.

### 17.2 Rules

- Explicit consent at sign-up for storing session data, and separate consent for AI processing.
- Export of all data (JSON, plus FIT where available) and full account deletion from Settings.
- The AI provider is a processor; check its data processing terms and retention before enabling AI for anyone other than the owner.
- No analytics or third-party trackers in the web app.

### 17.3 Personal mode

Personal mode keeps all data on the user's devices. That is the privacy-maximal option and a reason to build it (§4).

### 17.4 Wellness, not medical

No diagnoses, no treatment claims, no instructions framed as medical advice, in alerts, insights, program descriptions or the store listing. Get a wording review before release. This is general guidance, not legal advice.

### 17.5 The privacy statement and the store listing

- **A data statement opens the store description**: what the watch app records, where it goes in each deployment mode (§4), how long it is kept, how to erase it or stop it, why each permission the store lists is asked for (sensors for heart rate, temperature and motion, the user profile for heart rate zones and max heart rate, activity recording, communications, Bluetooth, background), and "not a medical device". Then the features. Each edition's listing names its own permissions: Lite asks for no recording permission (§13.1).
- **Every sentence is a promise the code keeps, as worded, and no stronger.** "Sessions are queued on the watch until the phone is in reach" only if they are; "uploaded within minutes" only if the background service runs that often.
- **The full statement is `docs/privacy.md`**, linked from the listing's privacy-policy field as its copy on `main`, never a release branch's.
- **Store texts are plain text**, at `store/<edition>/description.txt` and `whats-new-<version>.txt`. The store refuses some symbols as emoji (the heart `♥` was refused): write them without such symbols.

## 18. Device temperature limits

Garmin owner's manuals list an operating range under Specifications. Read for every watch the app supports (2026-12-10, `docs/devices.md`), the upper limit is **45 °C** for the fēnix 7, 8, E and 9, the epix, the Enduro, the D2, the MARQ and the Descent Mk3, both of the owner's watches included; 50 °C for the Forerunner 265; and 60 °C for the other Forerunners, the Instinct 3 AMOLED and the Descent G2. Sauna air is typically 70 to 100 °C. Many users, the owner included, wear their watches in saunas without problems: skin cools the case and exposure is short. The likely damage is cumulative (seals and adhesive), not sudden.

- The app supports wearing the watch in the sauna, with an explicit, referenced, device-specific warning on first use of the on-wrist profile, and the same statement in the store listing.
- The warning is a screen of its own, shown when a session is about to start on the wrist and START has never been pressed on it. It is short and large (owner, 2026-12-19: the full text in small type was hard to read): `Watch rated to 45°C` (the watch, not the app, is rated), one line (a sauna is hotter, and heat can harm the watch), and DOWN for more. DOWN shows the details on a second screen: what the manual says and where, the damage heat can do, and the strap as the other way. Both use the large and medium labels only, never the small. START wears it anyway on either screen; BACK goes back from the notice, and from the details to the notice.
- `tools/rated-temperatures.json` has each product's rated maximum and the manual it comes from; the build gives each product its own figure, and the lowest to one without.
- A live guard reads `Sensor.Info.temperature` and alerts as it approaches the rated maximum. Not built: at 45 °C, close to the skin's own temperature, it would alert within minutes on most wrists, so what it should do is open (§21).

The internal sensor is a poor thermometer for the sauna air (it reads a blend of skin and air, with errors amplified about five times when inverted) but a good boundary detector: its slope jumps on entering or leaving. Details in the earlier design notes.

## 19. Testing and validation

- **Unit tests** for the heart rate pipeline (smoothing, step threshold, hysteresis), zone computation, warning on and off, the validator rules, program revision and copy logic, sync manifest diffing, storage paging, and the settings menu's stepping and value lists. The arithmetic lives in pure modules under `source/utils/`, with tests beside it from the first commit, under strict typing.
- **Golden values from the watch simulator.** The watch is tested against the simulator's own output, never its own: a `make golden` target runs `design/simulations/watch.html` headless with a probe inside the page's script, feeds it fixed inputs (a seed, a scripted heart rate trace, button presses), and writes a `(:test)` Monkey C module of constants: displayed values, zones, ring segments, warning on and off times, summary totals. Climber Time's `tools/make-golden.py` is the example. Pin more than positions: sizes and colours too.
- **A replay input seam.** Testing needs repeatable sauna sessions: scripted heart rate, temperature and motion traces. The simulator's own sources cannot script temperature and motion for a session; whether a played-back FIT file feeds heart rate to an app is not verified. A replay build (`make run REPLAY=1`) feeds a scripted `[t, hr, temp, motion]` recording through the app's own input in place of the sensors, as Ferrata Time does for GPS. The golden values have scripted heart rates of their own, kept in `tools/make-golden.mjs`.
- **One device in the simulator:** the default `DEVICE`, the epix Pro (Gen 2) 47 mm. Other products are built, locally and in CI; CI runs the tests on that device and on the fēnix 7X, the MIP watch the owner wears.
- **Hardware probes (M0)**, with the development build (§20.2): `makeWebRequest` size limits, behaviour without a phone, internal temperature in a real sauna, strap dropout under water, wrist detection signal, what an AMOLED watch shows when its screen times out mid-session, and battery over a session.
- **Measured and published:** time per update, memory at the worst moment, and battery over a session, on the owner's watches, in `docs/performance.md`.
- **Sync tests:** retries with lost responses must not duplicate sessions; manifest changes must add, update, remove and reorder correctly.
- **Web app:** layout at 375, 768 and 1280 px; keyboard navigation; both colour themes.

## 20. Repository, build and release

The watch app is built, tested and released the way the owner's watch faces are, by the Garmin playbook (wkusnierczyk/garmin-playbook). The playbook is written for faces; this section says what carries over and what does not. Where the two disagree on the watch app, the playbook wins unless this section says why not.

### 20.1 Layout

The watch app's part is in place as below; the companion's is a proposal.

| Path | Holds |
|---|---|
| repository root | the Connect IQ project: `manifest*.xml`, `monkey.jungle` and the edition jungles, `source/`, `resources/`, `Makefile`, `tools/`, as the playbook's copy kit lays them out, so its tooling and CI copy with few changes; Git LFS for `.ttf` and `.png` from the first commit |
| `design/` | this document, the earlier notes, `simulations/` |
| `docs/` | `privacy.md`, `performance.md`, the devices and development pages, and the GitHub Pages landing page |
| `store/<edition>/` | the store texts (§17.5) |
| `companion/web/`, `companion/api/`, `companion/deploy/` | the web app, the backend, and the Kubernetes manifests (§16), with their own build and CI jobs |
| `CHANGELOG.md` | headings as `## X.Y.Z -- YYYY-MM-DD`, which the release tooling parses |

### 20.2 Editions and builds

The playbook lays out Lite and Premium from the first commit, even with Premium empty, because a retrofit costs far more. What each edition has was decided by the owner on 2026-12-18 (§21; wkusnierczyk/garmin-sauna-app#10, #24):

| | Lite, "Sauna", free | Premium, "Sauna Premium", USD 2.99 |
|---|---|---|
| Tracker and Program, the running screen, the totals page, pause, the summary, a lost signal, About | yes | yes |
| The rated-temperature notice (§18), the heart rate warning (§7.1) | yes | yes |
| Built-in programs | the first five, fixed | all ten; which are listed, up to eight |
| Recorded as a Garmin activity (§13.1) | no: the session ends on the summary, on the watch only | yes |
| Settings (§8) | Watch; Running screen; Warn at, without a level of your own; Font | all of them |
| Planned | the temperature guard (§18) | the temperature guard; the companion and sync, insights, sharing programs |

The price is the store listing's, not the app's. Selling needs the owner's Garmin merchant account, which is active.

Lite is to be frozen once released, taking defect fixes only, so nothing of Premium's is in its build: Premium's code is in `premium/source/` or in declarations marked `(:premium)`, which Lite's jungle excludes, and Premium's strings, properties, settings, FIT field names and the five programs Lite does not list are in `premium/resources-base/`. `make check-lite` proves that Lite's release build is the same without them. Whatever Premium adds later goes the same way.

- `monkey.jungle` shared, `lite.jungle` and `premium.jungle`, two manifests with distinct ids, from the first commit.
- **A development build** (`make build EDITION=dev`, the default of a bare `make build`) with a Lite/Premium switch (*Dev: edition* in its settings menu on the watch, before a session) and the instruments the store builds leave out: sensor logs (internal temperature, accelerometer variance for wrist detection, heart rate raw and smoothed), a measurements page, and the replay seam (§19). It is sideloaded, and a check proves none of it reaches a store bundle. M0's probes run on it.
- A slip never builds Premium: the default is the development build, then Lite.

**Sauna Demo** (owner, 2026-12-28, #53), a third app, free and public in 0.1.0, as Ferrata Demo is to Ferrata: it shows what Sauna Premium shows, on made-up data, so a reader of the listing can see it at home.

- **What it is:** Premium's screens, settings and all ten programs, under its own id, name ("Sauna Demo"), manifest (`manifest-demo.xml`) and jungle (`demo.jungle`, appending a `demo` exclusion as the playbook's *Two apps from one source* says).
- **Made-up data:** it reads no sensors. The heart rate is a model, the simulator's (a person warming in the heat, a cold shock, settling in the rest), with the strong response, so that a program reaches zones 4 and 5 and the warning goes off with the default settings; its manifest asks for no permission at all. Its labels say so: the zones are "the demo person's", not Garmin Connect's, and the Tracker is ready with "Demo HR".
- **Faster than real time:** a session plays 20 times faster, so a 77-minute program passes in about 4 minutes; the step page shows itself and the warning goes off as they would in a session.
- **Records nothing:** pause offers Resume and End, as Lite's; no activity, no Fit permissions. No notice of what the watch is rated for, since it is not worn in a sauna, and no Watch setting, since it reads no strap. Its settings menu is Premium's less Record as and Watch.
- **In the store:** its version typed `X.Y.Z-demo`, its own README badge, the inverted launcher icon and a partly inverted cover (playbook `reference/store.md`, `reference/graphics.md`); the store text says it reads no sensors and records nothing.

### 20.3 Build and CI

- `make build`, `sim`, `run`, `test`, `sideload`, `export`, `check-*`, and `make help` from `##` comments, copied from the playbook's sources and adapted (`copy-kit.md`).
- Strict typing (`project.typecheck = 3`) and an explicit `base.sourcePath` from the first line.
- `build.yml`: one product built per device family, the unit tests of all three builds run in the tester image, pinned by digest, on the epix Pro and the fēnix 7X; `release.yml` with the developer key in a `release` environment that admits only `v*` tags.
- The companion's jobs are separate and run only when `companion/` changes.

### 20.4 Release

Each release goes through a `dev-<version>` branch, ends at a draft GitHub release with a signed bundle per edition, and is uploaded to the store by the owner (`release.md`). The What's New text is written before the upload form is opened. The GitHub Pages landing page comes at the first release at the latest, with no Git LFS files on it.

### 20.5 Tracking

Issues and PRs follow the playbook's tracking (`reference/tracking.md`): the title prefixes, the `category:`, `urgency:`, `importance:`, `edition:` and `progress:` labels, milestones per edition release plus a backlog per edition, and a project board with `Pending`, `Parked`, `Progressing` and `Done`. Work on the companion takes the same labels; like other shared work, it carries both `edition:lite` and `edition:premium`. It was set up on 2026-12-10.

### 20.6 What does not carry over from the faces

- **Always-on and burn-in.** A device app has no always-on mode of its own. What an AMOLED watch shows when its screen times out mid-session, and whether the app should keep it on, is an M0 probe.
- **The face's launcher icon and gallery** become the app's launcher icon and screenshots of its screens; the tools are the same.
- **Activity recording, communications, Bluetooth and a background service** are new to the family. Their permissions appear in the store listing and need a line each in the privacy statement (§17.5).

## 21. Risks and open questions

| Item | Status | Notes |
|---|---|---|
| Product name | Decided (owner, 2026-12-18) | "Sauna" for Lite and "Sauna Premium" for Premium, as the faces name their editions (#10). "Nordic" was ruled out: it clashes with Nordic Semiconductor in the Garmin ecosystem (the EmberDip rename). |
| Validator limits | Open | Placeholder numbers in §11 need review. |
| makeWebRequest limits | M0 | Payload size and behaviour through the phone proxy on target devices. |
| Health metrics in Connect IQ | M0 | Which `SensorHistory` and profile values exist on target devices. |
| Training load side effects | M1 | Effect of the recorded sport type on Garmin's training load. |
| Workstation availability | Accepted | Downtime delays sync only (§16.3). |
| Garmin Activity or Health API | Later | Needs approval; full FIT data depends on it. |
| AI cost and provider terms | M3 | Per-user caps; processor terms before opening AI to others. |
| Community moderation | Later | Needed before the community service, not for share codes. |
| Personal mode AI | Open | Whether a user may bring their own API key in the native app. |
| Backend stack | Open | Language, framework and auth library. |
| Editions | Decided (owner, 2026-12-18) | Lite, free, fixes most settings and records no activity; Premium, "Sauna Premium" at USD 2.99, opens the settings and records the session (§8, §13.1, §20.2). |
| Display-type policy | Proposed | AMOLED and 64-colour MIP, round, five buttons, 240 px and up (`docs/devices.md`); the owner confirms by looking at one watch of each kind. |
| Screen timeout on AMOLED | M0 | What the watch shows when the screen times out mid-session, and whether the app keeps it on (§20.6). |
| Typefaces | Decided (owner, 2026-12-27, #33) | Sauuna by default; Barlow, Barlow Semi Condensed for labels and Inconsolata for numbers, by the Font setting; all OFL (§5.7, `docs/fonts.md`). |
| Repository layout | Settled for the watch app | §20.1. The companion's part is still a proposal. |
| Live temperature guard | Open | With a rated maximum of 45 °C the internal sensor passes it early in any sauna. It comes (owner, 2026-12-29); what it does, alert once or only show, is open (§18). |
| Beacons | Later | Heat rating, signal through wood and steam, the watch's battery while scanning, a venue to pilot with (§5.6). |

## 22. Milestones

| Milestone | Scope | Done when |
|---|---|---|
| M0. Probes | Repository layout, editions and the development build (§20); hardware and transport probes (§19) | The layout and the editions settled, the development build sideloaded, limits and sensor behaviour recorded for target devices |
| M1. Watch v1 | Tracker and Program modes, built-in programs, HR pipeline, zones, warning, summary, Connect IQ settings and the on-watch menu, FIT fields, CI, golden tests, the privacy statement | Usable on the owner's watches in a real sauna, Watch-only mode, and released to the store |
| M2. Backend and web app | Accounts, pairing, upload queue and ingest, sessions views, program library, builder, validator, sync | A program built on the web runs on the watch, and the session appears on the web |
| M3. AI | Insights and suggested programs, evidence corpus, consent | Suggestions pass validation and cite sources |
| M4. Sharing | Share codes; later the community service | A program moves between two accounts via a share code |
| M5. Native app | Personal mode via the Connect IQ Mobile SDK | Watch and phone work with no backend |
| M6. Beacon pilot | BLE beacons in one sauna centre's rooms (§5.6) | Phases and room temperatures come from the beacons in a real session |

## 23. References

- [EmberDip (formerly Nordic) showcase thread, Garmin forums](https://forums.garmin.com/developer/connect-iq/f/showcase/445304/app-nordic-free-sauna-cold-plunge-contrast-session-timer)
- [Garmin owner's manual Specifications page, 60 °C example](https://www8.garmin.com/manuals/webhelp/GUID-5D183A14-BB43-4A9B-B441-5F824214CE40/EN-GB/GUID-0ED1C47A-727F-4481-9911-BAF1FBC40166.html)
- [Garmin forum. 735XT in sauna (50 °C rating)](https://forums.garmin.com/sports-fitness/sports-fitness/f/forerunner-735xt/123512/735xt-in-sauna-good-or-bad-idea)
- [Garmin forum. Fenix 6 in sauna (48 °C internal reading at 85 °C)](https://forums.garmin.com/outdoor-recreation/outdoor-recreation/f/fenix-6-series/239785/fenix6-sauna-spa-wellness)
- Earlier design notes: [considerations.md](considerations.md) (temperature model, boundary detection, EmberDip comparison)
- The Garmin playbook, wkusnierczyk/garmin-playbook: `copy-kit.md`, `new-face.md`, `release.md`, and in `reference/`: `devices.md`, `fonts.md`, `settings.md`, `storage.md`, `store.md`, `testing.md`, `tracking.md`
