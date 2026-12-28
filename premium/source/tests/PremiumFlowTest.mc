using Toybox.Test;

import Toybox.Lang;


// Premium's end of a session (design/design.md §5.1): Save, Discard after a question, a save tried
// again, and a session saved when the app stops. They run in Premium's build and in the
// development build, whichever edition its switch is on, since the flow is told it is Premium's.
(:test)
module PremiumFlowTest {

    function made(recorder as Recorder, signals as Signals) as Flow {
        return FlowTest.made(recorder, signals);
    }

    function press(flow as Flow, buttons as Array<Number>) as Void {
        FlowTest.press(flow, buttons);
    }

    (:test)
    function aTrackerSessionIsRecordedLapByLap(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), signals = new CountingSignals(), flow = made(recorder, signals);
        flow.premium = true;
        flow.settings.layout = Settings.PACKED;
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.RUNNING);
        flow.second(90, 1000);
        press(flow, [Flow.BACK, Flow.DOWN] as Array<Number>);
        Test.assertEqual(flow.page, 1);
        flow.second(90, 2000);
        press(flow, [Flow.START] as Array<Number>);
        flow.second(90, 3000);
        Test.assertEqualMessage(recorder.seconds, 2, "no time passes while paused");
        press(flow, [Flow.BACK, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.SUMMARY);
        Test.assertEqual(recorder.log.toString(), ["begin", "lap", "pause", "resume", "pause", "save"].toString());
        Test.assertEqual(signals.moves, 3);
        Test.assert(flow.saved);
        press(flow, [Flow.UP, Flow.START] as Array<Number>);
        Test.assert(flow.over);
        flow.close();
        Test.assertEqualMessage(recorder.log.size(), 6, "a saved session is saved once");
        return true;
    }

    (:test)
    function aProgramEndsAtItsPauseMenuWithNoResume(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.premium = true;
        press(flow, [Flow.DOWN, Flow.START, Flow.DOWN, Flow.START, Flow.START] as Array<Number>);
        for (var i = 0; i < 11; i++) {
            press(flow, [Flow.BACK] as Array<Number>);
        }
        Test.assertEqual(flow.screen, Flow.PAUSED);
        Test.assertEqual(flow.choices().toString(), [Flow.SAVE, Flow.DISCARD].toString());
        press(flow, [Flow.BACK] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.PAUSED, "there is nothing to go back to");
        Test.assertEqualMessage(recorder.log.indexOf("lap"), -1, "steps skipped in their first second leave no laps");
        recorder.saves = false;
        press(flow, [Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.SUMMARY);
        Test.assert(!flow.saved);
        recorder.saves = true;
        press(flow, [Flow.START] as Array<Number>);
        Test.assertMessage(flow.saved && !flow.over, "START tries again, and stays to say so");
        return true;
    }

    (:test)
    function discardingAsksFirst(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.premium = true;
        press(flow, [Flow.START, Flow.START, Flow.START, Flow.UP, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.DISCARDING);
        press(flow, [Flow.START] as Array<Number>);
        Test.assertEqualMessage(flow.screen, Flow.PAUSED, "No is the first answer");
        press(flow, [Flow.UP, Flow.START, Flow.DOWN, Flow.START] as Array<Number>);
        Test.assert(flow.over);
        flow.close();
        Test.assertEqual(recorder.log.toString(), ["begin", "pause", "discard"].toString());
        return true;
    }

    (:test)
    function aSessionUnderWayIsSavedWhenTheAppStops(logger as Test.Logger) as Boolean {
        var recorder = new LoggingRecorder(), flow = made(recorder, new Signals());
        flow.premium = true;
        press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.second(90, 1000);
        flow.close();
        Test.assertEqual(recorder.log.toString(), ["begin", "save"].toString());
        return true;
    }

}
