# Changelog

A `v*` tag is a code release of the repository. Each edition's version is its own manifest's, and
every release carries both editions' bundles, so an edition that did not change keeps its version. A
version reaches its wearers when its bundle is uploaded to the Connect IQ store. Release headings
read `## X.Y.Z -- YYYY-MM-DD`, which the release tooling parses.

## 0.1.0 -- 2026-12-29

- The project: Lite, Premium, Sauna Demo and a development build from one source tree, for 51
  products, round five-button watches of 240 px and up on Connect IQ 5 or newer, AMOLED and MIP
  ([the list](https://github.com/wkusnierczyk/garmin-sauna-app/blob/main/docs/devices.md)).
- Sauna Demo, a free app of its own: Sauna Premium's screens, settings and all ten programs on a
  made-up person (the watch simulator's model of a heart warming in the heat, rising sharply in the
  cold and settling in the rest), 20 times faster than real time, so a program passes in a few
  minutes. It reads no sensors, asks for no permissions and records nothing: pause offers Resume and
  End, there is no rated-temperature notice, and its settings leave out Watch and Record as. Its
  launcher icon is the inverse, as the development build's, and its cover black waves on orange.
- Two editions: Sauna, free, with the settings Watch, Running screen, Warn at and Font and the first
  five programs, which records nothing and ends a session on its summary; and Sauna Premium, with
  every setting and all ten programs, which records the session as a Garmin activity.
- Two ways to run a session: Tracker, which times sauna, cold and rest phases as BACK marks them, and
  Program, which follows a plan step by step.
- Ten built-in programs, five of them in Lite.
- A program's screen before it starts: its timeline, with a red triangle at the step in the first row,
  and its steps three at a time, large, scrolling until the last step is the first row.
- The heart rate, smoothed, with its zone in colour and as a number, and a ring that shows the zone
  over the step.
- A heart rate warning: the watch vibrates and the screen flashes.
- A summary at the end: times, heart rate, and the time in each zone.
- In Premium, the session is recorded as a Garmin activity, with a lap for every step or phase, and
  with the zone, the watch's temperature, the stated temperature and the time in heat, cold and rest.
- Settings in Garmin Connect and on the watch, and an About page.
- A large running screen, the default, for a fogged glass and eyes without glasses: the timer and
  the heart rate one above the other at the same size, the step on a page of its own that shows by
  itself for 6 s at every step, and the session's totals. The Running screen setting, in both
  editions, keeps the packed screen instead, everything on one page.
- A Font setting, in both editions: the app's screens in Sauuna, a typeface made for reading a watch
  through fog, by default, or in Barlow (Barlow Semi Condensed and Inconsolata). About and the store
  descriptions credit Sauuna beside the other two.
- The Sauuna logo when the app starts: alone, on black, its wordmark centred and the steam above it, for
  3 s, then the mode list. START goes past it at once and BACK leaves the app. On a 64-colour MIP
  screen it is drawn in the app's MIP colours.
- Before the first session on the wrist, the temperature Garmin rates the watch for.
- The launcher icon and the store cover: the three steam waves of the Sauuna logo, in the heat
  orange, on no ground for the icon and on black for the cover; Sauna Premium's have the family's gold
  star. The development build's launcher icon, and so Sauna Beta's, is the inverse: black waves on an
  orange disc. Sauna Beta's store cover is the public one, and the app's own heat icon (the heat
  notice, the lists, the session banner) is the same waves, white on its disc.
- The product page, on the family's template: the Sauuna logo as its title, a watch in the hero
  playing a session as the app draws it, a watch to try with its five buttons, both run by the watch
  simulator itself, and a light theme beside the dark one.
