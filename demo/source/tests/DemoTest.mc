using Toybox.Test;

import Toybox.Lang;


// Sauna Demo (design/design.md §20.2): the made-up person, the faster clock, and what it does not
// do. On the demo's sourcePath alone, so they run in make test DEMO=1.
(:test)
module DemoTest {

    // Seconds of a body in a step of this kind, from `from` seconds into it.
    function lived(body as Body, kind as Number?, from as Number, count as Number, label as String) as Void {
        for (var i = 0; i < count; i++) {
            body.tick(1.0, kind, from + i + 1, label);
        }
    }

    (:test)
    function theHeartWarmsInTheHeatAndLessInInfrared(logger as Test.Logger) as Boolean {
        var sauna = new Body(), infrared = new Body();
        lived(sauna, Kinds.HEAT, 0, 900, "Sauna");
        lived(infrared, Kinds.HEAT, 0, 900, "Infrared");
        // The simulator's plateau after 15 minutes: 62 + 113 x 0.65 x (1 - e^(-900/420)), about 126.
        Test.assertMessage(sauna.rate > 120 && sauna.rate < 128, "15 minutes of heat: " + sauna.rate);
        Test.assertMessage(infrared.rate > 90 && infrared.rate < sauna.rate - 20, "infrared warms less: " + infrared.rate);
        Test.assertMessage(sauna.temperature > 40, "the watch warms too: " + sauna.temperature);
        return true;
    }

    (:test)
    function theColdIsAShockAndTheRestSettlesIt(logger as Test.Logger) as Boolean {
        var body = new Body();
        lived(body, Kinds.REST, 0, 600, "Rest");
        Test.assertMessage((body.rate - (Body.REST + 4)).abs() < 1, "rested: " + body.rate);
        lived(body, Kinds.COLD, 0, 20, "Plunge");
        Test.assertMessage(body.rate > Body.REST + 35, "20 seconds into the cold: " + body.rate);
        lived(body, Kinds.COLD, 20, 100, "Plunge");
        Test.assertMessage(body.rate < Body.REST + 12, "and down again within two minutes: " + body.rate);
        lived(body, Kinds.REST, 0, 600, "Rest");
        Test.assertMessage((body.rate - (Body.REST + 4)).abs() < 1, "settled in the rest: " + body.rate);
        return true;
    }

    // Out of a session the person rests, in real time.
    (:test)
    function outOfASessionThePersonRests(logger as Test.Logger) as Boolean {
        var body = new Body();
        body.rate = 120.0;
        for (var i = 0; i < 60 * Inputs.PACE; i++) {
            body.tick(1.0 / Inputs.PACE, null, 0, "");
        }
        // A minute at the simulator's tau of 60 s: two thirds of the way to 64.
        Test.assertMessage(body.rate > 80 && body.rate < 88, "a minute after: " + body.rate);
        return true;
    }

    // The sensor's reading is the heart and a little noise: three uniform draws about nothing, at
    // most 3.3 beats either way.
    (:test)
    function theReadingIsTheHeartWithALittleNoise(logger as Test.Logger) as Boolean {
        var body = new Body(), apart = false;
        body.rate = 100.0;
        for (var i = 0; i < 200; i++) {
            var reading = body.reading();
            Test.assertMessage(reading >= 96 && reading <= 104, "a reading of " + reading);
            apart = apart || reading != 100;
        }
        Test.assertMessage(apart, "the readings vary");
        return true;
    }

    // The sensors are the model's, ticking the session under way; the zones are the person's.
    (:test)
    function theSensorsReadTheSessionsStep(logger as Test.Logger) as Boolean {
        var sensors = Inputs.sensors(), session = new Session(null);
        sensors.start(Settings.STRAP);
        Inputs.restart(session);
        var before = Inputs.load().rate;
        for (var i = 0; i < 300; i++) {
            Test.assert(sensors.heartRate(0) != null);
            session.stepTime++;
        }
        Test.assertMessage(Inputs.load().rate > before + 20, "five minutes of the first phase, heat");
        Inputs.hold(true);
        Test.assert(sensors.temperature(0) != null);
        Inputs.restart(null);
        Test.assertEqual((Sensors.profileZones() as Array<Number>).toString(), Zones.fromMax(175).toString());
        return true;
    }

    // 20 seconds of a session for each real one: the simulator's DEMO_SPEED.
    (:test)
    function aSessionPlaysTwentyTimesAsFast(logger as Test.Logger) as Boolean {
        Test.assertEqual(Inputs.pace(), 20);
        var ticker = new Ticker();
        ticker.pace = Inputs.pace();
        ticker.restart(1000);
        Test.assertEqualMessage(ticker.due(2000), 20, "what App.pass counts in a real second");
        // The longest program, Slow evening's 93 minutes, in under five.
        var longest = 0;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            var p = Program.load(i);
            if (p != null && p.total > longest) {
                longest = p.total;
            }
        }
        Test.assertMessage(longest > 0 && longest / Inputs.pace() < 300, "the longest takes " + longest / Inputs.pace() + " s");
        return true;
    }

    // And in steps of a second, not of twenty: the timer runs once for each of the session's seconds
    // while one is under way, and once a second before and after it.
    (:test)
    function aSecondOfTheSessionTakesAFractionOfARealOne(logger as Test.Logger) as Boolean {
        var ticker = new Ticker();
        ticker.pace = Inputs.pace();
        ticker.restart(0);
        Test.assertEqual(ticker.due(49), 0);
        Test.assertEqualMessage(ticker.due(50), 1, "a twentieth of a second is one of the session's");
        Test.assertEqual(ticker.due(75), 0);
        Test.assertEqual(ticker.due(100), 1);
        Test.assertEqualMessage(ticker.due(1000), 18, "the rest of the real second");
        Test.assertEqual(Ticker.every(false, true, Inputs.pace()), Ticker.FASTEST);
        Test.assertEqualMessage(Ticker.every(true, true, Inputs.pace()), Ticker.FASTEST, "no faster while lively");
        Test.assertEqualMessage(Ticker.every(false, false, Inputs.pace()), Ticker.CALM, "no session, no hurry");
        return true;
    }

    // A warning that comes and goes within one real second, 20 of the session's, is still felt: App.pass
    // asks for its vibration after each second, as here.
    (:test)
    function aWarningWithinOneRealSecondIsFelt(logger as Test.Logger) as Boolean {
        var signals = new CountingSignals(), settings = new Settings();
        settings.wear = Settings.WRIST;
        settings.warnAt = Zones.WARN_CUSTOM;
        settings.warnBpm = 110;
        var flow = new Flow(settings, Zones.fromMax(Body.MOST), new Recorder(), signals);
        FlowTest.press(flow, [Flow.START, Flow.START] as Array<Number>);
        var rates = [100, 100, 100, 140, 140, 140, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90] as Array<Number>;
        var on = false;
        for (var i = 0; i < rates.size(); i++) {
            flow.second(rates[i], 5000);
            flow.pulse(5000);
            on = on || flow.warning();
        }
        Test.assertMessage(on && !flow.warning(), "it came and went within the twenty seconds");
        Test.assertEqual(signals.warnings, 1);
        return true;
    }

    // Premium's rows less Watch and Record as, the simulator's shownRows.
    (:test)
    function theMenuIsPremiumsLessWatchAndRecordAs(logger as Test.Logger) as Boolean {
        var rows = SettingsMenu.rows(), keys = [] as Array<String>;
        for (var i = 0; i < rows.size(); i++) {
            keys.add(rows[i][0]);
        }
        Test.assertEqual(keys.toString(), ["zoneSource", "maxHr", "warnAt", "warnBpm", "zoneStrip", "defaultSaunaType",
            "defaultSaunaTemp", "font", SettingsMenu.PROGRAMS].toString());
        Test.assertEqual(SettingsMenu.premiumRows().size(), rows.size() + 2);
        Test.assertEqualMessage((SettingsMenu.names("warnAt") as Array<ResourceId>).size(), 4, "Premium's Warn at, with a level of your own");
        return true;
    }

    // As a session would start on the watch: the flow as App makes it, with the recorder it gives.
    function made() as Flow {
        var settings = new Settings();
        settings.wear = Settings.WRIST;
        return new Flow(settings, settings.zones(Sensors.profileZones()), new Recorder(), new Signals());
    }

    // No notice of what the watch is rated for: on the wrist, never noticed, it starts at once.
    (:test)
    function noNoticeShows(logger as Test.Logger) as Boolean {
        var flow = made();
        Test.assert(!flow.noticed);
        FlowTest.press(flow, [Flow.START, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.RUNNING);
        var program = made();
        FlowTest.press(program, [Flow.DOWN, Flow.START, Flow.START, Flow.START] as Array<Number>);
        Test.assertEqualMessage(program.screen, Flow.RUNNING, "nor before a program");
        return true;
    }

    // It records nothing: pause offers Resume and End, as Lite's, and End shows the summary.
    (:test)
    function pauseOffersResumeAndEnd(logger as Test.Logger) as Boolean {
        var flow = made();
        Test.assert(!flow.premium);
        FlowTest.press(flow, [Flow.START, Flow.START] as Array<Number>);
        flow.second(90, 1000);
        FlowTest.press(flow, [Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.PAUSED);
        Test.assertEqual(flow.choices().toString(), [Flow.RESUME, Flow.END].toString());
        FlowTest.press(flow, [Flow.DOWN, Flow.START] as Array<Number>);
        Test.assertEqual(flow.screen, Flow.SUMMARY);
        Test.assert(flow.saved);
        FlowTest.press(flow, [Flow.START] as Array<Number>);
        Test.assert(flow.over);
        return true;
    }

}
