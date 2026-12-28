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

    (:test)
    function theHeatIconIsTheSimulators(logger as Test.Logger) as Boolean {
        same(Golden.HEAT_SIGN, Icons.HEAT_SIGN, "the heat icon's sign");
        return true;
    }

}
