#!/usr/bin/env node
// Regenerate source/tests/Golden.mc from the watch simulator (make golden), or check it is current
// (make check-golden, --check).
//
// design/simulations/watch.html is the app's reference implementation, so the watch's tests compare
// against what its own functions compute, never against the watch's output (design/design.md §19).
// This takes the simulator's script from its constants down to its event log, runs it in Node with no
// browser, and gives it a scripted heart rate in place of its model of a body: one whole number a
// second, as the watch's sensor gives, and no noise. Two sessions are run, a program with one step
// skipped and a tracker session, and what the simulator shows, records and sums up is written as a
// Monkey C module.
import { readFileSync, writeFileSync } from 'node:fs';

const PAGE = 'design/simulations/watch.html';
const OUT = 'source/tests/Golden.mc';
const FROM = '// ---------- constants ----------', TO = '// ---------- event log ----------';
const BODY = 'function tickHR(h, s) {';

const html = readFileSync(PAGE, 'utf8');
const from = html.indexOf(FROM), to = html.indexOf(TO);
if (from < 0 || to < from) throw new Error(`${PAGE}: the script no longer runs from "${FROM}" to "${TO}"`);
let script = html.slice(from, to);
if (!script.includes(BODY)) throw new Error(`${PAGE}: no "${BODY}" to put the scripted heart rate in`);
script = script.replace(BODY, `${BODY}\n  hr = trace(++traceT); return;`);
// The drawing's pure functions the watch's tests hold it to, taken whole from the canvas drawing.
for (const name of ['timelineSpan']) {
  const at = html.indexOf(`\nfunction ${name}(`), end = html.indexOf('\n}\n', at);
  if (at < 0 || end < 0) throw new Error(`${PAGE}: no function ${name}`);
  script += html.slice(at, end + 3);
}

const element = () => ({ addEventListener() {}, classList: { add() {}, remove() {} }, style: {} });
const quiet = Object.create(Math);
quiet.random = () => 0.5;                       // three of them sum to 1.5: no noise
function simulator() {
  return new Function('document', 'window', 'localStorage', 'performance', 'log', 'renderLegend', 'Math', `
    let trace = () => 64, traceT = 0;
    ${script}
    return { S, cfg, HEAT_SIGN, genPrograms, timelineSpan, cutoffs, warnLevel, fmt, fmtShort, fmtMin, startSession, tickSession, advance, finishSession,
      scripted(f) { trace = f; traceT = 0; hrRaw = hrSmooth = hrShown = hrFast = f(0); hrZone = zoneOf(hrShown); },
      heart: () => ({ shown: hrShown, zone: hrZone }) };`)(
    { getElementById: element }, {}, { getItem: () => null, setItem() {} }, { now: () => 0 }, () => {}, () => {}, quiet);
}

// The heart rate between keyframes [second, bpm], in whole numbers as Monkey C's integers divide.
const between = keys => t => {
  let i = 0;
  while (i + 2 < keys.length && t >= keys[i + 1][0]) i++;
  const [t0, a] = keys[i], [t1, b] = keys[i + 1];
  return t >= t1 ? b : a + Math.trunc((b - a) * (t - t0) / (t1 - t0));
};
const EVERY = 60;

function run(sim, keys, skips, stop, program) {
  sim.scripted(between(keys));
  sim.startSession(program ? 'program' : 'tracker', program);
  const s = sim.S.session, shown = [], zone = [];
  let t = 0, ring = null;
  while (!s.complete && t < stop) {
    sim.tickSession(s, 1);
    t++;
    if (t === skips[0]) ring = s.zseg.map(g => [g.t, g.z]);
    if (skips.includes(t)) sim.advance(s, true);
    else if (program && s.stepT >= s.steps[s.idx].dur) sim.advance(s, false);
    if (t % EVERY === 0) { shown.push(sim.heart().shown); zone.push(sim.heart().zone); }
  }
  const complete = s.complete, hist = s.zhist.map(g => [g.t, g.z]);
  sim.finishSession();
  const m = sim.S.summary;
  return { complete, shown, zone, ring, hist, marks: m.marks, zoneT: m.zoneT,
    kinds: [m.heat, m.cold, m.rest], sums: [m.total, m.laps, m.rounds, m.avg, m.max, m.warnN, m.warnT] };
}

const sim = simulator();
// Premium's settings, for the warning at a level of the wearer's own in the tracker session.
Object.assign(sim.cfg, { edition: 'premium', maxHr: 175, warnAt: 'z5' });
const program = sim.genPrograms(20261210).find(p => p.steps.length >= 6);
const PROGRAM = { keys: [[0, 66], [420, 131], [700, 171], [760, 166], [900, 96], [1300, 70], [2100, 158], [2460, 172],
  [2640, 104], [3400, 71], [4300, 163], [4600, 92], [6000, 64]], skips: [800] };
const TRACKER = { keys: [[0, 72], [600, 149], [720, 156], [735, 120], [860, 84], [1500, 73], [2300, 152], [2410, 147],
  [2440, 110], [2700, 80]], skips: [700, 820, 1500, 2400], stop: 2700 };
const p = run(sim, PROGRAM.keys, PROGRAM.skips, 4 * 3600, program);
Object.assign(sim.cfg, { maxHr: 190, warnAt: 'custom', warnBpm: 150 });
const k = run(sim, TRACKER.keys, TRACKER.skips, TRACKER.stop, null);
if (!p.complete || !p.sums[5] || !k.sums[5]) throw new Error('the scripted sessions no longer cover a warning and the end of a program');

const MAXES = [], CUTOFFS = [];
for (let max = 120; max <= 220; max += 5) { sim.cfg.maxHr = max; MAXES.push(max); CUTOFFS.push(...sim.cutoffs()); }
const SECONDS = [0, 7, 59, 60, 90, 600, 754, 3599, 3600, 3661, 36000];
// Where the program screen's timeline is, read from drawProgDetail's own calls: timeline(p.steps, x, y, w, h)
// draws it, and timelineSpan(p.steps, x, w, i) places the triangle on it, so the two must agree.
const detail = (() => {
  const at = html.indexOf('\nfunction drawProgDetail('), end = html.indexOf('\n}\n', at);
  if (at < 0 || end < 0) throw new Error(`${PAGE}: no function drawProgDetail`);
  return html.slice(at, end);
})();
const NUM = '\\s*(-?\\d+(?:\\.\\d+)?)\\s*';
const drawn = detail.match(new RegExp(`\\btimeline\\(\\s*p\\.steps\\s*,${NUM},${NUM},${NUM},`));
const placed = detail.match(new RegExp(`\\btimelineSpan\\(\\s*p\\.steps\\s*,${NUM},${NUM},`));
if (!drawn) throw new Error(`${PAGE}: drawProgDetail no longer calls timeline(p.steps, x, y, w, h) with numbers`);
if (!placed) throw new Error(`${PAGE}: drawProgDetail no longer calls timelineSpan(p.steps, x, w, i) with numbers`);
const [PLAN_X, PLAN_Y, PLAN_W] = drawn.slice(1, 4).map(Number);
if (Number(placed[1]) !== PLAN_X || Number(placed[2]) !== PLAN_W) {
  throw new Error(`${PAGE}: drawProgDetail draws the timeline at x ${PLAN_X}, ${PLAN_W} wide, but places the triangle on one at x ${placed[1]}, ${placed[2]} wide`);
}
// Where each step's segment lies on that timeline: the golden program's, and a program with a step too short
// to show at its length, which is drawn at the least width.
const PLAN = [PLAN_X, PLAN_W];
const TINY = [['heat', 3600, 1], ['rest', 10, 1], ['cold', 60, 1]].map(([kind, dur, round]) => ({ kind, dur, round }));
const spans = steps => steps.flatMap((_, i) => { const g = sim.timelineSpan(steps, PLAN[0], PLAN[1], i); return [g.x, g.w].map(v => Math.round(v * 100)); });

const numbers = values => {
  const lines = [];
  for (let i = 0; i < values.length; i += 20) lines.push(`        ${values.slice(i, i + 20).join(', ')}`);
  return `[\n${lines.join(',\n')}\n    ] as Array<Number>`;
};
const strings = values => `[${values.map(v => JSON.stringify(v)).join(', ')}] as Array<String>`;
const constant = (name, value) => `    const ${name} = ${value};\n`;
const session = (name, script, out) => [
  constant(`${name}_KEYS`, numbers(script.keys.flat())), constant(`${name}_SKIPS`, numbers(script.skips)),
  constant(`${name}_SHOWN`, numbers(out.shown)), constant(`${name}_ZONE`, numbers(out.zone)),
  constant(`${name}_RING`, numbers(out.ring.flat())), constant(`${name}_HISTORY`, numbers(out.hist.flat())),
  constant(`${name}_MARKS`, numbers(out.marks)), constant(`${name}_ZONE_TIMES`, numbers(out.zoneT)),
  constant(`${name}_KIND_TIMES`, numbers(out.kinds)), constant(`${name}_SUMS`, numbers(out.sums)),
].join('');
const KINDS = ['heat', 'cold', 'rest'];
const text = `import Toybox.Lang;


// GENERATED by tools/make-golden.mjs (make golden) from ${PAGE}, the app's
// reference implementation. Never copy the watch's own output in here.
//
// KEYS are the scripted heart rate's keyframes, second and bpm in turn; SKIPS the seconds BACK is
// pressed at. SHOWN and ZONE are the displayed heart rate and zone every ${EVERY} s. RING is the zone ring
// at the first press, and HISTORY the whole session's: second and zone in turn. SUMS are the total,
// laps, rounds, average and maximum heart rate, warnings and their seconds.
(:test)
module Golden {

${constant('EVERY', EVERY)}
    // The program: its steps' kind (${KINDS.map((n, i) => `${i} ${n}`).join(', ')}), seconds and round in turn. Maximum heart rate 175, the
    // warning at zone 5's floor.
${constant('PROGRAM_STEPS', numbers(program.steps.flatMap(s => [KINDS.indexOf(s.kind), s.dur, s.round])))}${session('PROGRAM', PROGRAM, p)}
    // The tracker session, stopped at ${TRACKER.stop} s. Maximum heart rate 190, the warning at 150 bpm.
${constant('TRACKER_STOP', TRACKER.stop)}${session('TRACKER', TRACKER, k)}
    // The five zones' cutoffs at each maximum heart rate.
${constant('MAXES', numbers(MAXES))}${constant('CUTOFFS', numbers(CUTOFFS))}
    // Seconds, as the timers show them and as the step lists do.
${constant('SECONDS', numbers(SECONDS))}${constant('CLOCKS', strings(SECONDS.map(sim.fmt)))}${constant('BRIEFS', strings(SECONDS.map(sim.fmtShort)))}
    // The program screen's timeline: its left edge, its top and its width, in units (drawProgDetail).
${constant('PLAN_X', PLAN_X)}${constant('PLAN_Y', PLAN_Y)}${constant('PLAN_W', PLAN_W)}
    // Each step's left edge and width on it in turn, in hundredths of a unit, for the golden program and for
    // TINY's steps (kind, seconds and round in turn).
${constant('PLAN_SPANS', numbers(spans(program.steps)))}${constant('TINY_STEPS', numbers(TINY.flatMap(s => [KINDS.indexOf(s.kind), s.dur, s.round])))}${constant('TINY_SPANS', numbers(spans(TINY)))}
    // The heat icon's sign: x0, y0, x1, y1 and width per stroke, in hundredths of the disc's radius.
${constant('HEAT_SIGN', numbers(sim.HEAT_SIGN))}}
`;

if (process.argv.includes('--check')) {
  let have = '';
  try { have = readFileSync(OUT, 'utf8'); } catch { /* missing: out of date */ }
  if (have !== text) { console.error(`  FAIL  ${OUT} is not what ${PAGE} computes: run make golden`); process.exit(1); }
  console.log(`  OK    ${OUT} is what ${PAGE} computes`);
} else {
  writeFileSync(OUT, text);
  console.log(`  wrote ${OUT}`);
}
