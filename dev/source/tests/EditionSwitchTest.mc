using Toybox.Test;

import Toybox.Lang;


// The development build's switch, moved in the settings menu before a session (Flow.edition).
(:test)
module EditionSwitchTest {

    // A program only Premium has, opened before the switch to Lite, is not what START begins after it.
    (:test)
    function aProgramOpenedBeforeTheSwitchIsClosed(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = FlowTest.made(recorder, new Signals());
        var premium = new Settings();
        premium.programs = [0, 5, 7] as Array<Number>;
        flow.premium = true;
        flow.apply(premium, Zones.fromMax(175));
        FlowTest.press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        var opened = flow.program;
        Test.assert(opened != null && opened.name.equals(BuiltIns.NAMES[5]));

        var lite = new Settings();
        lite.read(false);
        flow.edition(false, new Recorder());
        flow.apply(lite, Zones.fromMax(175));
        Test.assertEqual(flow.screen, Flow.PROGRAMS);
        Test.assert(flow.program == null);
        Test.assert(!flow.premium);

        FlowTest.press(flow, [Flow.START] as Array<Number>);
        var now = flow.program;
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        Test.assertMessage(now != null && now.name.equals(BuiltIns.NAMES[0]), "Lite's first program");
        Test.assertEqual(recorder.log.size(), 0);
        return true;
    }

    // One the new edition lists too stays open, and the list's selection follows it (design/design.md §8).
    (:test)
    function aProgramBothEditionsListStaysOpen(logger as Test.Logger) as Boolean {
        var flow = FlowTest.made(new Recorder(), new Signals());
        var premium = new Settings();
        premium.programs = [0, 2, 7] as Array<Number>;
        flow.premium = true;
        flow.apply(premium, Zones.fromMax(175));
        FlowTest.press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        var opened = flow.program;
        Test.assert(opened != null && opened.name.equals(BuiltIns.NAMES[2]));

        var lite = new Settings();
        lite.read(false);
        flow.edition(false, new Recorder());
        flow.apply(lite, Zones.fromMax(175));
        Test.assertEqual(flow.screen, Flow.PROGRAM);
        Test.assert(flow.program == opened);
        Test.assertEqual(flow.listed, 2);
        return true;
    }

}
