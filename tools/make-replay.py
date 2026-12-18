#!/usr/bin/env python3
"""Write the replay's recording, replay/resources/recording.json (make replay).

A made-up session in the sensors' place (replay/Inputs.mc): two rounds of sauna, plunge and rest, as
keyframes joined by lines and roughened a little, always the same. In the second sauna the heart rate
goes past zone 5's floor, and in the plunges a strap's signal is lost. The watch's temperature climbs in
the heat and falls in the cold, as the owner's forum sources say (design/design.md §18); no real one
has been measured yet. Pure Python, no SDK.
"""
import json
import os
import random

PACE, EVERY = 10, 10
# second, heart rate (0: no signal), the watch's °C, motion in milli-g
KEYS = [(0, 68, 31, 25), (60, 72, 31, 25), (780, 138, 43, 12), (790, 0, 42, 90), (870, 0, 27, 120),
        (880, 104, 27, 60), (1500, 74, 31, 10), (2220, 176, 45, 12), (2230, 0, 44, 90), (2310, 0, 27, 120),
        (2320, 112, 27, 60), (3000, 72, 31, 10)]
OUT = 'replay/resources/recording.json'

noise = random.Random(19)
rows = []
for (t0, *a), (t1, *b) in zip(KEYS, KEYS[1:]):
    for t in range(t0, t1, EVERY):
        hr, temp, motion = (x + (y - x) * (t - t0) / (t1 - t0) for x, y in zip(a, b))
        lost = a[0] == 0 or b[0] == 0
        rows.append([t, 0 if lost else round(hr + noise.uniform(-2, 2)), round(temp * 10), round(motion)])
os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, 'w', encoding='utf-8') as f:
    f.write(f'{{"pace": {PACE}, "rows": [\n' + ',\n'.join(json.dumps(r) for r in rows) + '\n]}\n')
with open('replay/resources/recording.xml', 'w', encoding='utf-8') as f:
    f.write('<resources>\n    <!-- The replay\'s recording, written by tools/make-replay.py (make replay). -->\n'
            '    <jsonData id="Recording" filename="recording.json"/>\n</resources>\n')
print(f'  wrote {OUT}: {rows[-1][0] // 60} min, {len(rows)} rows, {PACE} times as fast')
