using Toybox.Math;
using Toybox.Test;

import Toybox.Lang;


// The rules against design/simulations/watch.html's own output (Golden, made by make golden).
(:test)
module GoldenTest {

    // The scripted heart rate at second t, between keyframes of second and bpm, as
    // tools/make-golden.mjs gives it to the simulator.
    function scripted(keys as Array<Number>, t as Number) as Number {
        var i = 0;
        while (i + 4 < keys.size() && t >= keys[i + 2]) {
            i += 2;
        }
        var t0 = keys[i], a = keys[i + 1], t1 = keys[i + 2], b = keys[i + 3];
        return t >= t1 ? b : a + (b - a) * (t - t0) / (t1 - t0);
    }

    function same(want as Array<Number>, got as Array<Number>, what as String) as Void {
        Test.assertEqualMessage(want.toString(), got.toString(), what);
    }

    function flat(history as History) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < history.size(); i++) {
            out.add(history.starts[i]);
            out.add(history.zones[i]);
        }
        return out;
    }

    function goldenProgram() as Program {
        return made(Golden.PROGRAM_STEPS);
    }

    // A program of steps given as kind, seconds and round in turn.
    function made(rows as Array<Number>) as Program {
        var steps = [] as Array<Step>;
        for (var i = 0; i < rows.size(); i += 3) {
            steps.add(new Step(rows[i], rows[i + 1], rows[i + 2], "", "", null));
        }
        return new Program("golden", 1, "Golden", steps);
    }

    // Runs a session by the script; returns what the simulator's SHOWN, ZONE and RING hold.
    function run(session as Session, heart as HeartRate, keys as Array<Number>, skips as Array<Number>,
            stop as Number, warnAt as Number?) as Array<Array<Number>> {
        var shown = [] as Array<Number>, zone = [] as Array<Number>, ring = [] as Array<Number>;
        heart.sample(scripted(keys, 0));
        for (var t = 1; t <= stop && !session.complete; t++) {
            heart.sample(scripted(keys, t));
            session.tick(heart, warnAt);
            if (t == skips[0]) {
                ring = flat(session.ring);
            }
            if (skips.indexOf(t) >= 0) {
                session.advance();
            }
            if (t % Golden.EVERY == 0) {
                shown.add(heart.shown);
                zone.add(heart.zone);
            }
        }
        session.finish();
        return [shown, zone, ring] as Array<Array<Number>>;
    }

    // The sums but the laps (SUMS[1]), which Lite does not count.
    function sums(s as Session) as Array<Number> {
        return [s.total, s.rounds, s.heartMean(), s.heartMost, s.warnings, s.warningTime] as Array<Number>;
    }

    function wanted(sums as Array<Number>) as Array<Number> {
        return [sums[0]].addAll(sums.slice(2, null)) as Array<Number>;
    }

    // Premium's: the session's timeline, the laps' ends and their number. Lite keeps none of them.
    (:lite)
    function timeline(session as Session, history as Array<Number>, marks as Array<Number>, sums as Array<Number>) as Void {
    }

    (:premium)
    function timeline(session as Session, history as Array<Number>, marks as Array<Number>, sums as Array<Number>) as Void {
        same(history, flat(session.timeline), "the timeline");
        same(marks, session.marks, "the laps' ends");
        Test.assertEqualMessage(session.marks.size(), sums[1], "the laps");
    }

    (:test)
    function aProgramRunsAsInTheSimulator(logger as Test.Logger) as Boolean {
        var zones = Zones.fromMax(175);
        var session = new Session(goldenProgram());
        var out = run(session, new HeartRate(zones), Golden.PROGRAM_KEYS, Golden.PROGRAM_SKIPS, 14400,
            Zones.warning(Zones.WARN_ZONE_5, zones, 0));
        same(Golden.PROGRAM_SHOWN, out[0], "the displayed heart rate");
        same(Golden.PROGRAM_ZONE, out[1], "the displayed zone");
        same(Golden.PROGRAM_RING, out[2], "the ring");
        timeline(session, Golden.PROGRAM_HISTORY, Golden.PROGRAM_MARKS, Golden.PROGRAM_SUMS);
        same(Golden.PROGRAM_ZONE_TIMES, session.zoneTimes, "the time per zone");
        same(Golden.PROGRAM_KIND_TIMES, session.kindTimes, "the time per kind");
        same(wanted(Golden.PROGRAM_SUMS), sums(session), "the sums");
        return true;
    }

    (:test)
    function aTrackerSessionRunsAsInTheSimulator(logger as Test.Logger) as Boolean {
        var session = new Session(null);
        var out = run(session, new HeartRate(Zones.fromMax(190)), Golden.TRACKER_KEYS, Golden.TRACKER_SKIPS,
            Golden.TRACKER_STOP, 150);
        same(Golden.TRACKER_SHOWN, out[0], "the displayed heart rate");
        same(Golden.TRACKER_ZONE, out[1], "the displayed zone");
        same(Golden.TRACKER_RING, out[2], "the ring");
        timeline(session, Golden.TRACKER_HISTORY, Golden.TRACKER_MARKS, Golden.TRACKER_SUMS);
        same(Golden.TRACKER_ZONE_TIMES, session.zoneTimes, "the time per zone");
        same(Golden.TRACKER_KIND_TIMES, session.kindTimes, "the time per kind");
        same(wanted(Golden.TRACKER_SUMS), sums(session), "the sums");
        return true;
    }

    (:test)
    function theCutoffsAreTheSimulators(logger as Test.Logger) as Boolean {
        for (var i = 0; i < Golden.MAXES.size(); i++) {
            var want = (Golden.CUTOFFS.slice(5 * i, 5 * i + 5) as Array<Number>).add(Golden.MAXES[i]);
            same(want, Zones.fromMax(Golden.MAXES[i]), "the cutoffs at " + Golden.MAXES[i]);
        }
        return true;
    }

    (:test)
    function timesReadAsInTheSimulator(logger as Test.Logger) as Boolean {
        for (var i = 0; i < Golden.SECONDS.size(); i++) {
            Test.assertEqual(Golden.CLOCKS[i], Clock.full(Golden.SECONDS[i]));
            Test.assertEqual(Golden.BRIEFS[i], Clock.brief(Golden.SECONDS[i]));
        }
        return true;
    }

    // Each step's segment on the program screen's timeline, where the triangle points at its centre,
    // as the simulator's timelineSpan puts it, to a hundredth of a unit.
    function spans(p as Program) as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < p.steps.size(); i++) {
            var seg = Screens.span(p, Screens.PLAN_X, Screens.PLAN_W, i);
            out.add(Math.round(seg[0] * 100).toNumber());
            out.add(Math.round(seg[1] * 100).toNumber());
        }
        return out;
    }

    (:test)
    function theTimelinesSegmentsAreTheSimulators(logger as Test.Logger) as Boolean {
        Test.assertMessage(Screens.PLAN_X.toFloat() == Golden.PLAN_X.toFloat(), "the timeline's left edge");
        Test.assertMessage(Screens.PLAN_Y.toFloat() == Golden.PLAN_Y.toFloat(), "the timeline's top");
        Test.assertMessage(Screens.PLAN_W.toFloat() == Golden.PLAN_W.toFloat(), "the timeline's width");
        same(Golden.PLAN_SPANS, spans(goldenProgram()), "the golden program's segments");
        same(Golden.TINY_SPANS, spans(made(Golden.TINY_STEPS)), "a step too short for its length");
        return true;
    }

    // The large layout's first page: the block's right edge and the zone's pill, for the simulator's cases
    // of timers and heart rates of each width, with a signal and without, to a hundredth of a unit.
    (:test)
    function theLargeBlockStandsWhereTheSimulatorPutsIt(logger as Test.Logger) as Boolean {
        Test.assertEqualMessage(Screens.LARGE_TIMER_Y, Golden.LARGE_TIMER_Y, "the timer's line");
        Test.assertEqualMessage(Screens.LARGE_RATE_Y, Golden.LARGE_RATE_Y, "the heart rate's line");
        Test.assertEqualMessage(Screens.LARGE_QUIET_Y, Golden.LARGE_QUIET_Y, "no signal's line");
        same(Golden.LARGE_PILL, [Screens.LARGE_PILL_Y, Screens.LARGE_PILL_W, Screens.LARGE_PILL_H, Screens.LARGE_PILL_R] as Array<Number>,
            "the pill's top, width, height and corner");
        var cases = Golden.LARGE_BLOCKS;
        for (var i = 0; i < cases.size(); i += 5) {
            var signal = cases[i + 2] == 1, at = Screens.block(cases[i] / 100.0, cases[i + 1] / 100.0, signal);
            Test.assertEqualMessage(Math.round(at[0] * 100).toNumber(), cases[i + 3], "the block's right edge, case " + i / 5);
            if (signal) {
                Test.assertEqualMessage(Math.round(at[1] * 100).toNumber(), cases[i + 4], "the pill's left edge, case " + i / 5);
            }
        }
        return true;
    }

    // The large layout's pages through a tracker session, by the simulator's script: the step page shows
    // itself at the start and at every phase change, for its time, paused or not, and UP or DOWN take over.
    (:test)
    function theLargePagesTurnAsInTheSimulator(logger as Test.Logger) as Boolean {
        Test.assertEqual(Flow.AUTO_PAGE, Golden.AUTO_PAGE);
        var flow = FlowTest.made(new Recorder(), new Signals());
        flow.settings.layout = Settings.LARGE;
        flow.press(Flow.START, 0);
        flow.press(Flow.START, 0);
        var rows = Golden.PAGING;
        for (var i = 0; i < rows.size(); i += 4) {
            var t = rows[i], button = rows[i + 1];
            if (button >= 0) {
                flow.press(button, t);
            }
            var what = "at " + t + " ms";
            if (rows[i + 2] < 0) {
                Test.assertEqualMessage(flow.screen, Flow.PAUSED, what + ", paused");
                continue;
            }
            Test.assertEqualMessage(flow.screen, Flow.RUNNING, what);
            Test.assertEqualMessage(flow.showing(t), rows[i + 2], "the page " + what);
            Test.assertEqualMessage(flow.shownByItself(t), rows[i + 3] == 1, "by itself or not " + what);
        }
        return true;
    }

    // A font of the Barlow set, as its resource: what Golden names the simulator's sizes by.
    function font(id as Number) as ResourceId {
        return Canvas.ids(Settings.BARLOW)[id];
    }

    function sameFonts(want as Array<ResourceId>, ids as Array<Number>, what as String) as Void {
        Test.assertEqualMessage(ids.size(), want.size(), what);
        for (var i = 0; i < ids.size(); i++) {
            Test.assertMessage(font(ids[i]) == want[i], what + ", " + i);
        }
    }

    // The large layout's other drawing, as the simulator's drawLargeNow and drawLargeStep draw it: the
    // phase label, the badges, the step page's lines and frame, and each text's two cuts, the widest the
    // larger may be and the fonts the simulator's sizes are.
    (:test)
    function theLargePagesAreDrawnAsInTheSimulator(logger as Test.Logger) as Boolean {
        Test.assertEqualMessage(Screens.LARGE_PHASE_Y, Golden.LARGE_PHASE_Y, "the phase label's line");
        Test.assertMessage(font(Screens.LARGE_PHASE_FONT) == Golden.LARGE_PHASE_FONT, "the phase label's font");
        same(Golden.LARGE_NOW_BADGE, Screens.LARGE_NOW_BADGE, "page 1's badge");
        same(Golden.LARGE_STEP_LINES, Screens.LARGE_STEP_LINES, "the step page's lines");
        same(Golden.LARGE_FRAME, Screens.LARGE_FRAME, "the step page's frame");
        same(Golden.LARGE_STEP_BADGE, Screens.LARGE_STEP_BADGE, "the step page's badge");
        Test.assertMessage(font(Screens.LARGE_STEP_TIMER_FONT) == Golden.LARGE_STEP_TIMER_FONT, "the step page's timer");
        var mosts = [[Screens.LARGE_TIMER_MOST, Golden.LARGE_TIMER_MOST], [Screens.LARGE_NAME_MOST, Golden.LARGE_NAME_MOST],
            [Screens.LARGE_LINE_MOST, Golden.LARGE_LINE_MOST]] as Array<[Number, Number]>;
        for (var i = 0; i < mosts.size(); i++) {
            Test.assertEqualMessage(mosts[i][0], mosts[i][1], "the widest in the larger cut, " + i);
            Test.assert(Screens.larger(mosts[i][1].toFloat(), mosts[i][0]));
            Test.assert(!Screens.larger(mosts[i][1] + 0.5, mosts[i][0]));
        }
        sameFonts(Golden.LARGE_TIMER_FONTS, Screens.LARGE_TIMER_FONTS, "the timer's cuts");
        sameFonts(Golden.LARGE_NAME_FONTS, Screens.LARGE_NAME_FONTS, "the name's cuts");
        sameFonts(Golden.LARGE_LINE_FONTS, Screens.LARGE_LINE_FONTS, "the lines' cuts");
        return true;
    }

    (:test)
    function theHeatIconIsTheSimulators(logger as Test.Logger) as Boolean {
        same(Golden.HEAT_SIGN, Icons.HEAT_SIGN, "the heat icon's sign");
        return true;
    }

}
