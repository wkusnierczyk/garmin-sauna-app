using Toybox.Test;

import Toybox.Lang;


// What the simulator does not cover: a lost signal, what it feeds in no other way, and the edges.
(:test)
module SessionTest {

    function twoSteps() as Program {
        return new Program("two", 1, "Two", [
            new Step(Kinds.HEAT, 3, 1, "Sauna", "", 85),
            new Step(Kinds.COLD, 2, 1, "Plunge", "", 8)
        ] as Array<Step>);
    }

    (:test)
    function aShortGapKeepsTheSignalAndALongOneLosesIt(logger as Test.Logger) as Boolean {
        var heart = new HeartRate(Zones.fromMax(190));
        Test.assertEqual(heart.zoneNow(), -1);
        heart.sample(120);
        for (var i = 0; i < HeartRate.PATIENCE; i++) {
            heart.sample(null);
        }
        Test.assertEqual(heart.zoneNow(), 2);
        Test.assertEqual(heart.shown, 120);
        heart.sample(0);
        Test.assertEqual(heart.zoneNow(), -1);
        heart.sample(90);
        Test.assertEqualMessage(heart.shown, 90, "a signal found again starts afresh");
        return true;
    }

    (:test)
    function withoutASignalTimeCountsAndHeartRateDoesNot(logger as Test.Logger) as Boolean {
        var session = new Session(null);
        var heart = new HeartRate(Zones.fromMax(190));
        for (var i = 0; i < 10; i++) {
            heart.sample(null);
            session.tick(heart, 100);
        }
        Test.assertEqual(session.total, 10);
        Test.assertEqual(session.heartMean(), 0);
        Test.assertEqual(session.warnings, 0);
        Test.assertEqual(session.ring.zones[0], -1);
        return true;
    }

    (:test)
    function aLostSignalEndsTheWarning(logger as Test.Logger) as Boolean {
        var session = new Session(null);
        var heart = new HeartRate(Zones.fromMax(190));
        heart.sample(160);
        Test.assertEqual(session.tick(heart, 150), Session.WARNING_ON);
        for (var i = 0; i < HeartRate.PATIENCE; i++) {
            heart.sample(null);
            Test.assertEqual(session.tick(heart, 150), Session.NOTHING);
        }
        heart.sample(null);
        Test.assertEqual(session.tick(heart, 150), Session.WARNING_OFF);
        return true;
    }

    (:test)
    function aProgramMovesOnAndCompletes(logger as Test.Logger) as Boolean {
        var session = new Session(twoSteps());
        var heart = new HeartRate(Zones.fromMax(190));
        var events = [] as Array<Number>;
        for (var i = 0; i < 6; i++) {
            events.add(session.tick(heart, null));
        }
        Test.assertEqual(events.toString(), [0, 0, Session.MOVED | Session.LAP, 0, Session.COMPLETED, 0].toString());
        Test.assertEqual(session.total, 5);
        Test.assertEqual(session.rounds, 1);
        Test.assertEqualMessage(session.advance(), Session.NOTHING, "a completed session goes nowhere");
        session.finish();
        Test.assertEqual(session.rounds, 1);
        lapsEndOnce(session);
        return true;
    }

    // Premium counts the laps' ends (Session.marks); Lite keeps none.
    (:lite)
    function lapsEndOnce(session as Session) as Void {
    }

    (:premium)
    function lapsEndOnce(session as Session) as Void {
        Test.assertEqualMessage(session.marks.size(), 2, "its last lap ends once");
    }

    (:test)
    function theRingRescalesWhenATrackerPhaseRunsOver(logger as Test.Logger) as Boolean {
        var session = new Session(null);
        Test.assertEqual(session.turn(), 900);
        session.stepTime = 1000;
        Test.assertEqual(session.turn(), 1000);
        Test.assertEqual(new Session(twoSteps()).turn(), 3);
        return true;
    }

    (:test)
    function aLongHistoryIsThinnedNotGrown(logger as Test.Logger) as Boolean {
        var history = new History();
        for (var i = 0; i < 1000; i++) {
            history.add(i * 10 + (i % 7), i % 3);
        }
        Test.assert(history.size() <= History.MOST);
        Test.assertEqual(history.starts[0], 0);
        for (var i = 1; i < history.size(); i++) {
            Test.assert(history.starts[i] > history.starts[i - 1]);
            Test.assert(history.zones[i] != history.zones[i - 1]);
        }
        return true;
    }

    (:test)
    function theProfilesZonesAreTakenOnlyWhenTheyRise(logger as Test.Logger) as Boolean {
        var given = [90, 110, 130, 150, 170, 188] as Array<Number>;
        Test.assertEqual(Zones.fromProfile(given).toString(), given.toString());
        var fallback = Zones.fromMax(Zones.DEFAULT_MAX).toString();
        Test.assertEqual(Zones.fromProfile(null).toString(), fallback);
        Test.assertEqual(Zones.fromProfile([0, 0, 0, 0, 0, 0] as Array<Number>).toString(), fallback);
        Test.assertEqual(Zones.fromProfile([90, 110] as Array<Number>).toString(), fallback);
        return true;
    }

    (:test)
    function everyBuiltInProgramLoads(logger as Test.Logger) as Boolean {
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            var program = Program.load(i);
            Test.assertMessage(program != null, BuiltIns.NAMES[i] + " does not load");
            if (program != null) {
                Test.assertEqual(program.name, BuiltIns.NAMES[i]);
                Test.assertEqual(program.total, BuiltIns.TOTALS[i]);
                Test.assertEqual(program.rounds, BuiltIns.ROUNDS[i]);
            }
        }
        return true;
    }

    (:test)
    function whatIsNoProgramIsRefused(logger as Test.Logger) as Boolean {
        Test.assert(Program.parse(null) == null);
        Test.assert(Program.parse("program") == null);
        Test.assert(Program.parse({ "id" => "x", "rev" => 1, "name" => "x", "steps" => [] }) == null);
        Test.assert(Program.parse({ "id" => "x", "rev" => 1, "name" => "x", "steps" => [["warm", 60, 1, "a", "b"]] }) == null);
        Test.assert(Program.parse({ "id" => "x", "rev" => 1, "name" => "x", "steps" => [["heat", 0, 1, "a", "b"]] }) == null);
        Test.assert(Program.parse({ "id" => "x", "rev" => 1, "name" => "x", "steps" => [["heat", 60, 1, "a", "b"]] }) != null);
        return true;
    }

}
