using Toybox.Test;

import Toybox.Lang;


// A recorder that writes down what it is asked for, and can refuse to save.
(:test)
class LoggingRecorder extends Recorder {

    var log as Array<String> = [] as Array<String>;
    var saves as Boolean = true;
    var seconds as Number = 0;

    function initialize() {
        Recorder.initialize();
    }

    function begin(session as Session, settings as Settings) as Boolean {
        log.add("begin");
        return true;
    }

    function pause() as Void {
        log.add("pause");
    }

    function resume() as Boolean {
        log.add("resume");
        return true;
    }

    function second(session as Session, heart as HeartRate) as Void {
        seconds++;
    }

    function lap(session as Session) as Void {
        log.add("lap");
    }

    function describe(session as Session, settings as Settings) as Void {
        log.add("describe");
    }

    function save(session as Session) as Boolean {
        log.add("save");
        return saves;
    }

    function discard() as Void {
        log.add("discard");
    }

}


(:test)
class CountingSignals extends Signals {

    var moves as Number = 0;
    var warnings as Number = 0;

    function initialize() {
        Signals.initialize();
    }

    function moved() as Void {
        moves++;
    }

    function warning() as Void {
        warnings++;
    }

}


// The buttons on each screen (design/design.md §5.1, §5.2), and what they set off.
(:test)
module FlowTest {

    function made(recorder as Recorder, signals as Signals) as Flow {
        var settings = new Settings();
        settings.programs = [0, 2, 3] as Array<Number>;
        settings.warnAt = Zones.WARN_ZONE_5;
        settings.wear = Settings.WRIST;
        var flow = new Flow(settings, Zones.fromMax(175), recorder, signals);
        flow.noticed = true;
        return flow;
    }

    function press(flow as Flow, buttons as Array<Number>) as Void {
        for (var i = 0; i < buttons.size(); i++) {
            flow.press(buttons[i], 0);
        }
    }

    (:test)
    function theListsWrapRound(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        press(flow, [Flow.UP] as Array<Number>);
        Test.assertEqual(flow.mode, Flow.PROGRAM_MODE);
        press(flow, [Flow.START, Flow.UP] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAMS);
        Test.assertEqual(flow.listed, 2);
        press(flow, [Flow.DOWN, Flow.BACK, Flow.BACK] as Array<Number>);
        Test.assertEqual(flow.listed, 0);
        Test.assert(flow.over);
        return true;
    }

    (:test)
    function aProgramOpensScrollsAndGoesBack(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        var program = flow.program;
        Test.assert(program != null && program.name.equals("Quick contrast"));
        for (var i = 0; i < 20; i++) {
            press(flow, [Flow.DOWN] as Array<Number>);
        }
        Test.assertEqual(flow.scroll, 10);
        press(flow, [Flow.UP, Flow.BACK] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAMS);
        return true;
    }

    // DOWN scrolls a step at a time until the last step is the first row, and no further; UP back
    // to the first step (design/design.md §5.1, The program screen).
    (:test)
    function theLastStepCanBeTheFirstRow(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        press(flow, [Flow.DOWN, Flow.START, Flow.START] as Array<Number>);
        var program = flow.program;
        Test.assert(program != null);
        var last = (program as Program).steps.size() - 1;
        Test.assert(last >= Flow.STEP_ROWS);
        for (var i = 1; i <= last; i++) {
            press(flow, [Flow.DOWN] as Array<Number>);
            Test.assertEqualMessage(flow.scroll, i, "DOWN moves one step");
        }
        press(flow, [Flow.DOWN] as Array<Number>);
        Test.assertEqualMessage(flow.scroll, last, "the last step stays the first row");
        for (var i = 0; i <= last; i++) {
            press(flow, [Flow.UP] as Array<Number>);
        }
        Test.assertEqualMessage(flow.scroll, 0, "UP stops at the first step");
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        return true;
    }

    // Where DOWN stops on a program of the given steps (kind, seconds and round
    // in turn), pressed more often than there are steps.
    function lastScroll(rows as Array<Number>) as Number {
        var flow = made(new Recorder(), new Signals());
        flow.program = GoldenTest.made(rows);
        flow.screen = Flow.PROGRAM;
        flow.scroll = 0;
        press(flow, [Flow.DOWN, Flow.DOWN, Flow.DOWN] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        return flow.scroll;
    }

    // Short programs: one step does not scroll, two scroll to the second.
    (:test)
    function aShortProgramScrollsToItsLastStep(logger as Test.Logger) as Boolean {
        Test.assertEqualMessage(lastScroll([Kinds.HEAT, 600, 1] as Array<Number>), 0, "one step");
        Test.assertEqualMessage(lastScroll([Kinds.HEAT, 600, 1, Kinds.COLD, 60, 1] as Array<Number>), 1, "two steps");
        return true;
    }

    // Not in Sauna Demo, which is not worn in a sauna (DemoTest).
    (:test :nodemo)
    function theRatedTemperatureIsShownBeforeTheFirstSessionOnTheWrist(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.noticed = false;
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.NOTICE);
        Test.assert(!flow.takesMenu());
        press(flow, [Flow.DOWN] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.NOTICE_MORE, "DOWN shows the details");
        Test.assert(!flow.takesMenu());
        press(flow, [Flow.UP, Flow.DOWN] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.NOTICE_MORE);
        press(flow, [Flow.BACK] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.NOTICE, "BACK from the details is the notice");
        press(flow, [Flow.UP, Flow.BACK] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.READY);
        Test.assertEqualMessage(recorder.log.size(), 0, "nothing has started");
        press(flow, [Flow.BACK, Flow.DOWN, Flow.START, Flow.START, Flow.START, Flow.BACK] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        press(flow, [Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.RUNNING, "START begins from the details too");
        Test.assert(flow.noticed);
        var session = flow.session;
        Test.assertMessage(session != null && session.program != null, "the program it was asked for");

        var off = made(recorder, new Signals());
        off.noticed = false;
        off.settings.wear = Settings.STRAP;
        press(off, [Flow.START, Flow.START] as Array<Number>);
        Test.assertEqualMessage(off.screen, Flow.RUNNING, "off the wrist there is nothing to say");
        return true;
    }

    // Switched off while open (design/design.md §8): closed, from its detail or the notice before it,
    // which Sauna Demo does not show.
    (:test :nodemo)
    function aProgramNoLongerListedIsClosed(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        var fewer = new Settings();
        fewer.programs = [0, 3] as Array<Number>;
        flow.apply(fewer, Zones.fromMax(175));
        Test.assertEqual(flow.screen, Flow.PROGRAMS);
        Test.assert(flow.program == null);
        Test.assertEqual(flow.listed, 0);
        press(flow, [Flow.START] as Array<Number>);
        var opened = flow.program;
        Test.assertMessage(opened != null && opened.name.equals(BuiltIns.NAMES[0]), "START opens what the list shows");

        var waiting = made(recorder, new Signals());
        waiting.noticed = false;
        press(waiting, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START, Flow.START] as Array<Number>);
        Test.assertEqual(waiting.screen, Flow.NOTICE);
        waiting.apply(fewer, Zones.fromMax(175));
        Test.assertEqualMessage(waiting.screen, Flow.PROGRAMS, "the start it waited for is called off");
        Test.assert(waiting.program == null);
        Test.assertEqual(recorder.log.size(), 0);

        var reading = made(recorder, new Signals());
        reading.noticed = false;
        press(reading, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START, Flow.START, Flow.DOWN] as Array<Number>);
        Test.assertEqual(reading.screen, Flow.NOTICE_MORE);
        reading.apply(fewer, Zones.fromMax(175));
        Test.assertEqualMessage(reading.screen, Flow.PROGRAMS, "called off from the details too");
        Test.assertEqual(recorder.log.size(), 0);
        return true;
    }

    // One still listed stays open, and the list's selection follows it.
    (:test)
    function aProgramStillListedStaysOpen(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.DOWN, Flow.START] as Array<Number>);
        var opened = flow.program;
        Test.assert(opened != null && opened.name.equals(BuiltIns.NAMES[3]));
        var fewer = new Settings();
        fewer.programs = [0, 3] as Array<Number>;
        flow.apply(fewer, Zones.fromMax(175));
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        Test.assert(flow.program == opened);
        Test.assertEqual(flow.listed, 1);
        return true;
    }

    (:test)
    function anEmptyListOpensNothing(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        flow.settings.programs = [] as Array<Number>;
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.UP, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAMS);
        return true;
    }

    // Lite records nothing: Resume and End, the summary, and nothing kept (design/design.md §5.1).
    (:test)
    function aLiteSessionEndsOnItsSummary(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), signals = new CountingSignals(), flow = made(recorder, signals);
        flow.premium = false;
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.second(90, 1000);
        press(flow, [Flow.START] as Array<Number>);
        Test.assertEqual(flow.choices().toString(), [Flow.RESUME, Flow.END].toString());
        press(flow, [Flow.DOWN, Flow.DOWN, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.SUMMARY);
        Test.assert(flow.saved);
        var session = flow.session;
        Test.assertMessage(session != null && session.complete, "finished, for the summary");
        Test.assertEqual(signals.moves, 2);
        press(flow, [Flow.UP, Flow.START] as Array<Number>);
        Test.assert(flow.over);
        flow.close();
        Test.assertEqualMessage(recorder.log.indexOf("save"), -1, "nothing is saved");
        Test.assertEqual(recorder.log.indexOf("discard"), -1);
        return true;
    }

    (:test)
    function aLiteProgramEndsAtItsPauseMenuWithEndAlone(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.premium = false;
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START, Flow.START] as Array<Number>);
        for (var i = 0; i < 11; i++) {
            press(flow, [Flow.BACK] as Array<Number>);
        }
        Test.assertEqual(flow.screen, Flow.PAUSED);
        Test.assertEqual(flow.choices().toString(), [Flow.END].toString());
        press(flow, [Flow.BACK, Flow.DOWN] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.PAUSED, "there is nothing to go back to");
        press(flow, [Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.SUMMARY);
        press(flow, [Flow.BACK] as Array<Number>);
        Test.assert(flow.over);
        Test.assertEqual(recorder.log.indexOf("save"), -1);
        return true;
    }

    (:test)
    function aLiteSessionUnderWayIsNotSavedWhenTheAppStops(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.premium = false;
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.second(90, 1000);
        flow.close();
        Test.assertEqual(recorder.log.toString(), ["begin"].toString());
        return true;
    }

    (:test)
    function theWarningBuzzesAgainEveryTwoAndAHalfSeconds(logger as Test.Logger) as Boolean {
        var signals = new CountingSignals(), flow = made(new Recorder(), signals);
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.second(165, 0);
        Test.assert(flow.warning() && flow.lively(5000));
        for (var now = 0; now <= 5000; now += 250) {
            flow.pulse(now);
        }
        Test.assertEqual(signals.warnings, 3);
        press(flow, [Flow.START] as Array<Number>);
        Test.assertMessage(!flow.warning(), "paused, it is quiet");
        return true;
    }

    (:test)
    function aNewWarningLevelCountsAtOnce(logger as Test.Logger) as Boolean {
        var flow = made(new Recorder(), new Signals());
        Test.assertEqual(flow.heart.zones[4], 158);
        var settings = new Settings();
        settings.warnAt = Zones.WARN_OFF;
        flow.apply(settings, Zones.fromMax(200));
        Test.assertEqual(flow.heart.zones[4], 180);
        Test.assertMessage(flow.warnAt == null, "off");
        return true;
    }

    (:test)
    function aChangeOfSettingsReachesTheLapUnderWay(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.apply(new Settings(), Zones.fromMax(175));
        Test.assertEqualMessage(recorder.log.size(), 0, "there is no session");
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.apply(new Settings(), Zones.fromMax(175));
        Test.assertEqual(recorder.log.toString(), ["begin", "describe"].toString());
        return true;
    }

    // ---- the running screen's pages (design/design.md §5.4)

    function running(layout as Number, signals as Signals) as Flow {
        var flow = made(new Recorder(), signals);
        flow.settings.layout = layout;
        flow.press(Flow.START, 0);
        flow.press(Flow.START, 0);
        Test.assertEqual(flow.screen, Flow.RUNNING);
        return flow;
    }

    // The large layout's first step opens on its page, by itself, for AUTO_PAGE ms; then page 1.
    (:test)
    function theLargeLayoutOpensOnTheStepPage(logger as Test.Logger) as Boolean {
        var flow = running(Settings.LARGE, new Signals());
        Test.assertEqual(flow.pages(), 3);
        Test.assertEqual(flow.showing(0), Flow.STEP_PAGE);
        Test.assert(flow.shownByItself(Flow.AUTO_PAGE));
        Test.assertMessage(!flow.banner(0), "no banner: the step page says it");
        Test.assertEqual(flow.showing(Flow.AUTO_PAGE + 1), Flow.NOW_PAGE);
        Test.assert(!flow.shownByItself(Flow.AUTO_PAGE + 1));
        Test.assert(!flow.totals());
        return true;
    }

    // A program's step that ends by itself shows the next one's page, and goes back to the page that
    // was showing.
    (:test)
    function aStepThatEndsShowsTheNextStepsPage(logger as Test.Logger) as Boolean {
        var signals = new CountingSignals(), flow = made(new Recorder(), signals);
        flow.settings.layout = Settings.LARGE;
        flow.program = GoldenTest.made([Kinds.HEAT, 3, 1, Kinds.COLD, 60, 1] as Array<Number>);
        flow.screen = Flow.PROGRAM;
        flow.press(Flow.START, 0);
        flow.press(Flow.DOWN, 3000);
        Test.assertEqualMessage(flow.showing(7000), 2, "DOWN from the step page");
        for (var t = 1; t <= 3; t++) {
            flow.second(90, 7000 + t * 1000);
        }
        var session = flow.session;
        Test.assert(session != null && session.index == 1);
        Test.assertEqual(flow.showing(10000), Flow.STEP_PAGE);
        Test.assert(flow.shownByItself(10000 + Flow.AUTO_PAGE));
        Test.assertEqualMessage(flow.showing(10001 + Flow.AUTO_PAGE), 2, "back to the totals");
        Test.assertEqual(signals.moves, 2);
        return true;
    }

    // UP and DOWN step through the three pages, both ways round.
    (:test)
    function theLargeLayoutsPagesWrapRound(logger as Test.Logger) as Boolean {
        var flow = running(Settings.LARGE, new Signals());
        flow.press(Flow.UP, 1000);
        Test.assertMessage(!flow.shownByItself(1000), "a press takes over");
        Test.assertEqual(flow.showing(1000), Flow.NOW_PAGE);
        flow.press(Flow.UP, 2000);
        Test.assertEqual(flow.showing(2000), 2);
        Test.assert(flow.totals());
        flow.press(Flow.DOWN, 3000);
        Test.assertEqual(flow.showing(3000), Flow.NOW_PAGE);
        Test.assertEqualMessage(flow.showing(100000), Flow.NOW_PAGE, "the page stays where the press put it");
        return true;
    }

    // The packed layout has two pages and the banner, as before the large one.
    (:test)
    function thePackedLayoutHasTwoPagesAndTheBanner(logger as Test.Logger) as Boolean {
        var flow = running(Settings.PACKED, new Signals());
        Test.assertEqual(flow.pages(), 2);
        Test.assertEqual(flow.showing(0), 0);
        Test.assert(flow.banner(0) && !flow.shownByItself(0));
        Test.assert(!flow.banner(Flow.BANNER));
        flow.press(Flow.DOWN, 5000);
        Test.assert(flow.totals());
        flow.press(Flow.DOWN, 6000);
        Test.assertEqual(flow.showing(6000), 0);
        flow.press(Flow.BACK, 7000);
        Test.assert(flow.banner(7000));
        Test.assertEqualMessage(flow.showing(7000), 0, "a phase change stays on the page");
        return true;
    }

    // A change of layout during a session starts again on page 1 and ends the step page showing by
    // itself; a change of anything else leaves the page alone (design/design.md §8).
    (:test)
    function aChangeOfLayoutStartsAgainOnPageOne(logger as Test.Logger) as Boolean {
        var flow = running(Settings.LARGE, new Signals());
        var same = new Settings();
        same.layout = Settings.LARGE;
        flow.apply(same, Zones.fromMax(175));
        Test.assertMessage(flow.shownByItself(1000), "the same layout keeps the step page");
        var packed = new Settings();
        packed.layout = Settings.PACKED;
        flow.apply(packed, Zones.fromMax(175));
        Test.assertEqual(flow.showing(1000), 0);
        Test.assert(!flow.shownByItself(1000));
        flow.press(Flow.DOWN, 2000);
        Test.assert(flow.totals());
        var warning = new Settings();
        warning.layout = Settings.PACKED;
        warning.warnAt = Zones.WARN_OFF;
        flow.apply(warning, Zones.fromMax(175));
        Test.assertMessage(flow.totals(), "another setting changed: the page stays");
        var large = new Settings();
        large.layout = Settings.LARGE;
        flow.apply(large, Zones.fromMax(175));
        Test.assertEqual(flow.showing(3000), Flow.NOW_PAGE);
        Test.assertEqual(flow.pages(), 3);
        return true;
    }

    // The packed layout's banner goes with it: switched to large while it is up, nothing draws it over
    // the large layout's page.
    (:test)
    function aChangeOfLayoutEndsTheBanner(logger as Test.Logger) as Boolean {
        var flow = running(Settings.PACKED, new Signals());
        Test.assert(flow.banner(1000));
        var large = new Settings();
        large.layout = Settings.LARGE;
        flow.apply(large, Zones.fromMax(175));
        Test.assertMessage(!flow.banner(1000), "no banner over the large layout");
        Test.assert(!flow.lively(1000));
        Test.assertEqual(flow.showing(1000), Flow.NOW_PAGE);
        return true;
    }

    (:test)
    function aPauseKeepsThePartOfASecondBeforeIt(logger as Test.Logger) as Boolean {
        var ticker = new Ticker();
        ticker.restart(0);
        Test.assertEqual(ticker.due(1700), 1);
        ticker.pause();
        Test.assertEqual(ticker.due(9900), 8);
        ticker.resume(20000);
        Test.assertEqualMessage(ticker.due(20299), 0, "0.7 s before, 0.299 s after");
        Test.assertEqual(ticker.due(20300), 1);
        return true;
    }

    // The watch's sensors, which Sauna Demo does not read.
    (:test :nodemo)
    function aReadingThatNoLongerComesIsNone(logger as Test.Logger) as Boolean {
        var sensors = new Sensors();
        Test.assert(sensors.heartRate(0) == null);
        sensors.take(120, 33.5, 1000);
        Test.assertEqual(sensors.heartRate(2000) as Object, 120);
        Test.assertMessage(sensors.heartRate(1000 + Sensors.FRESH) == null, "it is stale");
        Test.assert(sensors.temperature(1000 + Sensors.FRESH) == null);
        return true;
    }

    // drawArc draws a whole circle between two equal degrees.
    (:test)
    function noStretchOfTheRingIsTakenForAWholeCircle(logger as Test.Logger) as Boolean {
        for (var i = 0; i < 900; i++) {
            var ends = Arcs.whole(i * 360.0 / 900, (i + 1) * 360.0 / 900);
            Test.assertMessage(ends != null && ends[0] != ends[1], "second " + i);
            if (ends != null) {
                Test.assert(ends[0] >= 0 && ends[0] < 360 && ends[1] >= 0 && ends[1] < 360);
            }
        }
        Test.assert(Arcs.whole(0, 360) == null);
        Test.assertEqual((Arcs.whole(0, 90.0) as [Number, Number]).toString(), [90, 0].toString());
        return true;
    }

    (:test)
    function theTickerCountsRealSeconds(logger as Test.Logger) as Boolean {
        var ticker = new Ticker();
        ticker.restart(10000);
        Test.assertEqual(ticker.due(10990), 0);
        Test.assertEqual(ticker.due(12010), 2);
        Test.assertEqual(ticker.due(12990), 0);
        Test.assertEqual(ticker.due(13000), 1);
        Test.assertEqualMessage(ticker.due(43000), Ticker.MOST, "a long gap is caught up in parts");
        Test.assertEqual(ticker.due(43000), 10);
        Test.assertEqualMessage(ticker.due(-2147483648), 0, "the clock wrapped round");
        Test.assertEqual(Ticker.every(false, true, 1), Ticker.CALM);
        Test.assertEqualMessage(Ticker.every(true, true, 1), Ticker.LIVELY, "in real time, as it always was");
        return true;
    }

}
