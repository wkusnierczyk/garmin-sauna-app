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
// The drawing's functions the watch's tests hold it to, taken whole from the canvas drawing: the
// timeline's, and the large running screen's (its section whole, and what it draws with). They draw on a
// canvas that records what is drawn, with text as wide as half its size a character: the large layout's
// block is placed from the widths it measures, whatever they are. rrect is recorded in its place.
const LARGE_FROM = '// ---------- large layout ----------', LARGE_TO = '\nfunction drawTotals(';
const largeAt = html.indexOf(LARGE_FROM), largeEnd = html.indexOf(LARGE_TO, largeAt);
if (largeAt < 0 || largeEnd < 0) throw new Error(`${PAGE}: no "${LARGE_FROM}" section before drawTotals`);
script += html.slice(largeAt, largeEnd);
for (const name of ['timelineSpan', 'setFont', 'txt', 'num', 'fit', 'fitSize', 'hrText', 'zoneRing', 'drawTotals', 'drawRun']) {
  const at = html.indexOf(`\nfunction ${name}(`), end = html.indexOf('\n}\n', at);
  if (at < 0 || end < 0) throw new Error(`${PAGE}: no function ${name}`);
  script += html.slice(at, end + 3);
}
script += '\nfunction rrect(x, y, w, h, r) { ctx.drawn.push({ op: \'rrect\', x, y, w, h, r }); }\n';

// A canvas that writes down the texts and shapes drawn on it.
function recorder() {
  let font = '10px sans-serif';
  const size = () => Number(/(\d+(?:\.\d+)?)px/.exec(font)[1]);
  const none = () => {};
  return {
    drawn: [], textAlign: 'start', textBaseline: '', fillStyle: '', strokeStyle: '', lineWidth: 1, lineCap: '', letterSpacing: '0px',
    get font() { return font; }, set font(f) { font = f; },
    // A text given a width of its own in widths is that wide, whatever its size: how a cut's limit is found.
    widths: {},
    measureText(s) { return { width: s in this.widths ? this.widths[s] : s.length * size() / 2 }; },
    fillText(s, x, y) { this.drawn.push({ op: 'text', s, x, y, size: size(), align: this.textAlign }); },
    fillRect(x, y, w, h) { this.drawn.push({ op: 'rect', x, y, w, h }); },
    arc(x, y, r) { this.drawn.push({ op: 'arc', x, y, r }); },
    stroke() { this.drawn.push({ op: 'stroke', width: this.lineWidth }); },
    beginPath: none, moveTo: none, lineTo: none, arcTo: none, closePath: none, fill: none,
    save: none, restore: none, translate: none, scale: none, bezierCurveTo: none,
  };
}

const element = () => ({ addEventListener() {}, classList: { add() {}, remove() {} }, style: {} });
const quiet = Object.create(Math);
quiet.random = () => 0.5;                       // three of them sum to 1.5: no noise
// The simulator's clock, which the paging script moves on.
const clock = { t: 0, now() { return this.t; } };
function simulator() {
  return new Function('document', 'window', 'localStorage', 'performance', 'log', 'renderLegend', 'Math', 'ctx', `
    let trace = () => 64, traceT = 0;
    ${script}
    return { S, cfg, HEAT_SIGN, AUTO_PAGE_MS, genPrograms, timelineSpan, cutoffs, warnLevel, fmt, fmtShort, fmtMin, startSession, tickSession, advance,
      finishSession, press, drawRun, drawLargeNow, drawLargeStep, curStep,
      scripted(f) { trace = f; traceT = 0; hrRaw = hrSmooth = hrShown = hrFast = f(0); hrZone = zoneOf(hrShown); },
      rate(shown, zone) { hrShown = shown; hrZone = zone; },
      heart: () => ({ shown: hrShown, zone: hrZone }) };`)(
    { getElementById: element }, {}, { getItem: () => null, setItem() {} }, clock, () => {}, () => {}, quiet, canvas);
}
const canvas = recorder();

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

// The large layout's first page (drawLargeNow): where the block of the timer and the heart rate stands, and
// the zone's pill in it, for timers and heart rates of each width, with and without a signal. Each case is
// the mode, the step's kind, the seconds into it and its planned seconds, the heart rate and its zone, and
// where the watch is.
const BLOCK_CASES = [
  ['tracker', 'heat', 75, 0, 72, 0, 'wrist'], ['tracker', 'heat', 754, 0, 135, 3, 'wrist'],
  ['program', 'heat', 120, 720, 188, 5, 'wrist'], ['program', 'rest', 30, 600, 99, 1, 'wrist'],
  ['tracker', 'heat', 3661, 0, 142, 4, 'wrist'], ['tracker', 'cold', 300, 0, 0, 0, 'strap'],
  ['program', 'cold', 10, 90, 0, 0, 'strap'],
];
const blocks = [];
let large = null;
for (const [mode, kind, stepT, dur, shown, zone, wear] of BLOCK_CASES) {
  sim.cfg.wear = wear;
  const s = { mode, kind, stepT, warn: false, idx: 0, lap: 1, steps: mode === 'program' ? [{ kind, label: 'Step', detail: '', dur, round: 1 }] : null };
  sim.rate(shown, zone);
  canvas.drawn = [];
  sim.drawLargeNow(s, sim.curStep(s));
  const texts = canvas.drawn.filter(d => d.op === 'text' && d.align === 'right'), pills = canvas.drawn.filter(d => d.op === 'rrect');
  const [timer, rate, quiet] = texts, signal = rate.s !== '--';
  if (timer.s !== sim.fmt(mode === 'program' ? dur - stepT : stepT)) throw new Error(`${PAGE}: drawLargeNow's first right-aligned text is not the timer`);
  if (timer.x !== rate.x) throw new Error(`${PAGE}: drawLargeNow no longer aligns the timer and the heart rate on one right edge`);
  if (pills.length !== (signal ? 1 : 0) || (!signal && !quiet)) throw new Error(`${PAGE}: drawLargeNow draws a pill only with a signal, and "no signal" without`);
  const wide = d => d.s.length * d.size / 2;
  const hundredths = v => Math.round(v * 100);
  blocks.push([hundredths(wide(timer)), hundredths(wide(rate)), signal ? 1 : 0, hundredths(timer.x), signal ? hundredths(pills[0].x) : -1]);
  if (signal) large = { timer: timer.y, rate: rate.y, pill: [pills[0].y, pills[0].w, pills[0].h, pills[0].r] };
  else large.quiet = quiet.y;
}
sim.cfg.wear = 'wrist';

// The large layout's pages through a tracker session: the step page shows itself at the start and at every
// phase change, for AUTO_PAGE_MS, also while paused, and UP or DOWN take over. Each row is the time in ms, the
// button pressed then (Flow's numbers: 0 START, 1 BACK, 2 UP, 3 DOWN; -1 none), and the page then and
// whether it shows by itself, or -1 and -1 while paused. The session starts at 0.
const BUTTONS = ['START', 'BACK', 'UP', 'DOWN'];
const PAGING_SCRIPT = [[0, -1], [6000, -1], [6001, -1], [7000, 3], [8000, 1], [9000, 3], [10000, 3], [11000, 1],
  [14000, 1], [20000, -1], [20001, -1], [21000, 2], [22000, 2], [23000, 2], [24000, 1], [24500, 3], [26000, 1],
  [27000, 0], [34000, 1], [35000, 1], [36000, 0], [37000, 1], [41000, -1], [41001, -1]];
sim.cfg.layout = 'large';
clock.t = 0;
sim.startSession('tracker', null);
const paging = [];
for (const [t, button] of PAGING_SCRIPT) {
  clock.t = t;
  // The live simulator draws every frame, and its drawing is what ends the step page's time: before a press
  // as after it.
  if (button >= 0) {
    if (sim.S.screen === 'run') { canvas.drawn = []; sim.drawRun(t); }
    sim.press(BUTTONS[button]);
  }
  if (sim.S.screen === 'run') { canvas.drawn = []; sim.drawRun(t); }
  paging.push(t, button, ...(sim.S.screen === 'run' ? [sim.S.page, sim.S.autoPage ? 1 : 0] : [-1, -1]));
}
if (!paging.some((v, i) => i % 4 === 2 && v === 2)) throw new Error('the paging script no longer reaches the totals page');

// The large layout's step page (drawLargeStep): where each line, the frame and the warning's badge stand, from
// a tracker session's step with the warning on, the page showing by itself.
const stepPage = (s, st, auto) => {
  sim.S.autoPage = auto ? { back: 0, t: 0 } : null;
  canvas.drawn = [];
  sim.drawLargeStep(s, st, 0);
  sim.S.autoPage = null;
  return canvas.drawn;
};
const tracker = { mode: 'tracker', kind: 'heat', stepT: 75, total: 3700, warn: true, idx: 0, lap: 3, steps: null };
const drawnStep = stepPage(tracker, sim.curStep(tracker), true);
const stepTexts = drawnStep.filter(d => d.op === 'text'), frames = drawnStep.filter(d => d.op === 'arc');
const strokes = drawnStep.filter(d => d.op === 'stroke'), badges = drawnStep.filter(d => d.op === 'rrect');
if (stepTexts.length !== 6 || frames.length !== 1 || strokes.length !== 1 || badges.length !== 1) {
  throw new Error(`${PAGE}: drawLargeStep no longer draws the badge's text and five lines, one frame and one badge`);
}
const plain = stepPage({ ...tracker, warn: false }, sim.curStep(tracker), false);
if (plain.some(d => d.op === 'arc' || d.op === 'rrect')) throw new Error(`${PAGE}: drawLargeStep draws its frame or badge unasked`);
const [badgeText, ...lines] = stepTexts, badge = badges[0];
const LARGE_STEP = { lines: lines.map(d => d.y), frame: [frames[0].r, strokes[0].width],
  badge: [badge.x, badge.y, badge.w, badge.h, badge.r, badgeText.y] };
// And page 1's phase label and badge (drawLargeNow).
const nowPage = warn => {
  const s = { mode: 'tracker', kind: 'heat', stepT: 75, warn, idx: 0, lap: 1, steps: null };
  sim.rate(120, 2);
  canvas.drawn = [];
  sim.drawLargeNow(s, sim.curStep(s));
  return canvas.drawn;
};
const phaseLabel = nowPage(false).find(d => d.op === 'text' && d.s === 'SAUNA');
const warned = nowPage(true), nowBadge = warned.find(d => d.op === 'rrect' && d.w !== 66), nowBadgeText = warned.find(d => d.s === 'HIGH HEART RATE');
if (!phaseLabel || !nowBadge || !nowBadgeText) throw new Error(`${PAGE}: drawLargeNow no longer draws the phase label, or the badge in its place`);
const LARGE_NOW = { phase: phaseLabel.y, badge: [nowBadge.x, nowBadge.y, nowBadge.w, nowBadge.h, nowBadge.r, nowBadgeText.y] };

// Each text the large layout draws in one of two cuts: the widest it may be in the larger, found from the
// simulator's own choice, and the two cuts' sizes. The timer on page 1, the step's name and a line on page 2.
const CUT_TEXTS = [
  ['timer', '12:34', 168, w => { canvas.widths = { '12:34': w }; return nowTimer(); }],
  ['name', 'SAUNA', 118, w => { canvas.widths = { SAUNA: w }; return stepPage(tracker, { ...sim.curStep(tracker), label: 'Sauna' }, false); }],
  ['line', 'Lap 3', 186, w => { canvas.widths = { 'Lap 3': w }; return stepPage(tracker, sim.curStep(tracker), false); }],
];
function nowTimer() {
  const s = { mode: 'tracker', kind: 'heat', stepT: 754, warn: false, idx: 0, lap: 1, steps: null };
  canvas.drawn = [];
  sim.drawLargeNow(s, sim.curStep(s));
  return canvas.drawn;
}
const cuts = {};
for (const [what, text, y, draw] of CUT_TEXTS) {
  const size = w => draw(w).find(d => d.op === 'text' && d.y === y).size;
  const big = size(0), small = size(10000);
  if (big === small) throw new Error(`${PAGE}: the large layout's ${what} no longer drops to a smaller cut`);
  let lo = 0, hi = 10000;
  while (hi - lo > 0.25) { const mid = (lo + hi) / 2; if (size(mid) === big) lo = mid; else hi = mid; }
  const most = Math.round(lo);
  if (size(most) !== big || size(most + 0.5) !== small) throw new Error(`${PAGE}: the ${what}'s larger cut takes no whole width at most`);
  cuts[what] = { most, big, small };
}
canvas.widths = {};
// The cuts are the watch's (design/design.md §5.7): each size the simulator draws them in, at 454 px, is a
// font of the watch's, as resources/fonts/fonts.xml sizes it at 416 px. A size that is no font's fails here.
const watchFonts = Object.fromEntries([...readFileSync('resources/fonts/fonts.xml', 'utf8')
  .matchAll(/<font id="(\w+)" filename="[^"]+-(\d+)\.fnt"/g)].map(m => [m[1], Number(m[2])]));
const FONT_OF = { timer: ['NumberHuge', 'NumberLong'], name: ['LabelStep', 'LabelLine'], line: ['LabelLine', 'LabelMedium'] };
const sized = (px, id) => {
  if (Math.round(px * 416 / 454) !== watchFonts[id]) {
    throw new Error(`${PAGE}: the large layout draws at ${px} px, ${Math.round(px * 416 / 454)} at 416, where the watch's ${id} is ${watchFonts[id]}`);
  }
  return id;
};
for (const [what, [big, small]] of Object.entries(FONT_OF)) { sized(cuts[what].big, big); sized(cuts[what].small, small); }
sized(phaseLabel.size, 'LabelLarge');
sized(lines[4].size, 'NumberLine');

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
${constant('HEAT_SIGN', numbers(sim.HEAT_SIGN))}
    // The large layout's first page (drawLargeNow), in units: the timer's and the heart rate's line, the zone's
    // pill (its top, width, height and corner), and "no signal". BLOCKS are its cases, each the timer's width and
    // the heart rate's, 1 for a signal, then the block's right edge and the pill's left, -1 for none, all in
    // hundredths of a unit.
${constant('LARGE_TIMER_Y', large.timer)}${constant('LARGE_RATE_Y', large.rate)}${constant('LARGE_PILL', numbers(large.pill))}${constant('LARGE_QUIET_Y', large.quiet)}${constant('LARGE_BLOCKS', numbers(blocks.flat()))}
    // How long the step page shows by itself, in ms, and the pages of a tracker session in the large layout:
    // each row the time in ms, the button pressed (0 START, 1 BACK, 2 UP, 3 DOWN; -1 none), the page and 1
    // when it shows by itself, or -1 and -1 while paused.
${constant('AUTO_PAGE', sim.AUTO_PAGE_MS)}${constant('PAGING', numbers(paging))}
    // Page 1's phase label, and the warning's badge in its place: left, top, width, height, corner and its text's
    // line. The step page (drawLargeStep): its name's, three lines' and timer's lines, its frame's radius and pen,
    // and its badge, as page 1's.
${constant('LARGE_PHASE_Y', LARGE_NOW.phase)}${constant('LARGE_NOW_BADGE', numbers(LARGE_NOW.badge))}${constant('LARGE_STEP_LINES', numbers(LARGE_STEP.lines))}${constant('LARGE_FRAME', numbers(LARGE_STEP.frame))}${constant('LARGE_STEP_BADGE', numbers(LARGE_STEP.badge))}
    // The texts drawn in one of two cuts, the larger while they are at most so wide, in units, then the
    // smaller: the timer on page 1, the step's name, and the step page's lines; and the watch's fonts for
    // the two, as the simulator's sizes are theirs (make golden fails a size that is no font's).
${constant('LARGE_TIMER_MOST', cuts.timer.most)}${constant('LARGE_NAME_MOST', cuts.name.most)}${constant('LARGE_LINE_MOST', cuts.line.most)}${constant('LARGE_TIMER_FONTS', `[Rez.Fonts.${FONT_OF.timer[0]}, Rez.Fonts.${FONT_OF.timer[1]}] as Array<ResourceId>`)}${constant('LARGE_NAME_FONTS', `[Rez.Fonts.${FONT_OF.name[0]}, Rez.Fonts.${FONT_OF.name[1]}] as Array<ResourceId>`)}${constant('LARGE_LINE_FONTS', `[Rez.Fonts.${FONT_OF.line[0]}, Rez.Fonts.${FONT_OF.line[1]}] as Array<ResourceId>`)}${constant('LARGE_PHASE_FONT', 'Rez.Fonts.LabelLarge')}${constant('LARGE_STEP_TIMER_FONT', 'Rez.Fonts.NumberLine')}}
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
