# Settings

In Garmin Connect, under the app's settings, and on the watch: hold UP in any of the app's lists, before
a session. There, START steps to the next value. Each edition has its own: Lite, the free one, has four
settings and fixes the others at the values in the last column; Premium has them all.

| Setting | Values | At first | Lite |
|:--|:--|:--|:--|
| Watch | on the wrist; off the wrist, with a chest strap | on the wrist | a setting |
| Running screen | large, over three pages; packed, everything on one (below) | large | a setting |
| Heart rate zones | from Garmin Connect; from the max heart rate | from Garmin Connect | from Garmin Connect |
| Max heart rate | 120 to 220 bpm, or from Garmin Connect. Counts when the zones come from it | from Garmin Connect | from Garmin Connect |
| Warn at | off; zone 5; the max heart rate; a level of your own | zone 5 | a setting, without a level of your own |
| Your own warning level | 100 to 220 bpm. Counts when the warning is at it | 165 bpm | none |
| Zones in the summary | time in each zone; timeline; both | time in each zone | time in each zone |
| Your usual sauna | Finnish; Finnish, löyly; steam; infrared. Written into the activity in Tracker mode | Finnish | none: Lite records nothing |
| Its temperature | 30 to 120 °C. Written into the activity in Tracker mode, as stated | 85 °C | none: Lite records nothing |
| Record as | other; cardio. Cardio may count towards training load | other | none: Lite records nothing |
| Font | Sauuna; Barlow, narrower, so more fits on a line ([`docs/fonts.md`](fonts.md)). The app's own screens; the settings menus keep the watch's font | Sauuna | a setting |
| Programs | which of the ten built-in programs are listed, at most eight | the first five | the first five, the only ones Lite has |

The phone takes any number in a range. The watch steps by five through the usual part of it: 140 to
210 bpm for the max heart rate, 120 to 200 for the warning, 40 to 110 °C for the sauna.

Zones from the max heart rate start at 50, 60, 70, 80 and 90 % of it.

**Running screen** is how a session shows, for a fogged glass and eyes without glasses
(`design/design.md` §5.4). *Large* has few things on a page, each of them large: the timer and the heart
rate, one above the other at the same size, with the zone beside the heart rate; then the step, where in
the session it is and what comes next; then the session's totals. At the start and at every step or
phase change the step's page shows by itself for 6 seconds, framed in the step's colour, and the page
that was showing comes back; UP or DOWN take over. *Packed* is everything on one page, in smaller type,
with a banner at each step, and the totals on a second page. UP and DOWN step through the pages in
either, round and round. Changed during a session, from the phone, it starts again on the first page.

Before the first session with the watch on the wrist, the app says what temperature Garmin rates the
watch for ([`docs/devices.md`](devices.md)), in short. DOWN shows the details: what the manual says,
the damage heat can do, and the chest strap as the other way; BACK returns to the notice. START goes
on from either, and it is not said again.

## Lite

Lite's menu on the watch is Watch, Running screen, Warn at, Font and About, and its settings in
Garmin Connect are Watch, Running screen, Warn at and Font. It records no activity: a session's pause menu offers Resume and End, and End
shows the summary, on the watch only. Nothing of the session is kept once the summary is left
([`docs/privacy.md`](privacy.md)).

## Premium

Premium's menu on the watch has every setting above, then Programs, a list of the ten with a switch
each, and About. Its pause menu offers Resume, Save and Discard: a saved session is a Garmin activity,
and Discard asks first.

## Sauna Demo

Sauna Demo, an app of its own, has Premium's settings but two, on the watch and in Garmin Connect:
not Watch, since it reads no sensor and so no strap, nor Record as, since it records nothing. Its heart
rate is a made-up person's, whose maximum is 175 and whose heart responds strongly to heat, so that a
program reaches zones 4 and 5 and the warning goes off with the settings as they are at first. The
labels say so: Heart rate zones and Max heart rate read "The demo person's" where Premium reads "From
Garmin Connect", and the Tracker's ready screen "Demo HR ready". Its pause menu offers Resume and End,
as Lite's, and it never shows the rated-temperature notice. A session plays 20 times faster than real
time.
