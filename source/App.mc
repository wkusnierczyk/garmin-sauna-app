using Toybox.Application;
using Toybox.Application.Storage;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

import Toybox.Lang;


class App extends Application.AppBase {

    // Set once the wearer has read what the watch is rated for (Flow.NOTICE, NOTICE_MORE).
    private const NOTICED = "noticed";

    private var _flow as Flow? = null;
    private var _sensors as Sensors = Inputs.sensors();
    private var _ticker as Ticker = new Ticker();
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _pace as Number = 0;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var settings = new Settings();
        var flow = new Flow(settings, settings.zones(Sensors.profileZones()), recorder(), new Signals());
        flow.noticed = Storage.getValue(NOTICED) != null;
        _flow = flow;
        _sensors.start(settings.wear);
        Probe.start();
        _ticker.pace = Inputs.pace();
        _ticker.restart(System.getTimer());
        pace(Ticker.CALM);
        var launch = new Launch(method(:show), method(:leave));
        return [new SplashView(launch, new SplashTimer()), new SplashDelegate(launch)];
    }

    // Past the logo, by its timer or by START, to the mode list; Launch.open asks for it once,
    // whichever comes first.
    function show() as Void {
        var flow = _flow;
        if (flow != null) {
            WatchUi.switchToView(new SaunaView(flow), new SaunaDelegate(flow, self), WatchUi.SLIDE_IMMEDIATE);
        }
    }

    // BACK on the logo: the app closes, as from the mode list.
    function leave() as Void {
        System.exit();
    }

    // What a session leaves in Garmin Connect: nothing in Lite, which asks for no permission to
    // record (design/design.md §13.1); a Garmin activity in Premium.
    (:lite)
    private function recorder() as Recorder {
        return new Recorder();
    }

    (:premium :nodemo)
    private function recorder() as Recorder {
        return Edition.isPremium() ? new ActivityRecorder(_sensors) : new Recorder();
    }

    // Sauna Demo has Premium's screens and records nothing, as Lite: it asks for no permission to.
    (:demo)
    private function recorder() as Recorder {
        return new Recorder();
    }

    // The development build's switch moved, before a session: the flow is the other edition's from
    // now on.
    (:dev)
    function onEditionChanged() as Void {
        var flow = _flow;
        if (flow != null) {
            flow.edition(Edition.isPremium(), recorder());
        }
        onSettingsChanged();
    }

    function onStop(state as Dictionary?) as Void {
        var flow = _flow;
        if (flow != null) {
            _timer.stop();
            flow.close();
            Probe.stop();
            _sensors.stop();
        }
    }

    // The settings were changed, on the phone or on the watch.
    function onSettingsChanged() as Void {
        var flow = _flow;
        if (flow != null) {
            var settings = new Settings();
            if (settings.wear != flow.settings.wear) {
                _sensors.start(settings.wear);
            }
            flow.apply(settings, settings.zones(Sensors.profileZones()));
            WatchUi.requestUpdate();
        }
    }

    private function pace(ms as Number) as Void {
        if (ms != _pace) {
            _pace = ms;
            _timer.stop();
            _timer.start(method(:onTimer), ms, true);
        }
    }

    function onTimer() as Void {
        var flow = _flow;
        if (flow == null) {
            return;
        }
        var now = System.getTimer();
        pass(flow, now);
        flow.pulse(now);
        pace(Ticker.every(flow.lively(now), flow.screen == Flow.RUNNING, _ticker.pace));
        WatchUi.requestUpdate();
    }

    // The seconds gone by since the last look at the clock. The warning's vibration is asked for after
    // each, so that one that comes and goes among them is felt (DemoTest).
    private function pass(flow as Flow, now as Number) as Void {
        for (var n = _ticker.due(now); n > 0; n--) {
            var reading = _sensors.heartRate(now);
            flow.second(reading, now);
            flow.pulse(now);
            Probe.second(flow, _sensors, reading);
        }
    }

    // A button, from the delegate. The time before it belongs to what it ends.
    function press(button as Number) as Void {
        var flow = _flow;
        if (flow == null) {
            return;
        }
        var now = System.getTimer();
        pass(flow, now);
        var was = flow.screen, noticed = flow.noticed;
        flow.press(button, now);
        if (flow.noticed && !noticed) {
            Storage.setValue(NOTICED, true);
        }
        if (flow.over) {
            System.exit();
        }
        if (flow.screen == Flow.RUNNING && was == Flow.PAUSED) {
            _ticker.resume(now);
            Inputs.hold(false);
        } else if (flow.screen == Flow.RUNNING && was != Flow.RUNNING) {
            // The session's seconds start here, not at the timer's next turn.
            _ticker.restart(now);
            Inputs.restart(flow.session);
        } else if (was == Flow.RUNNING && flow.screen != Flow.RUNNING) {
            _ticker.pause();
            Inputs.hold(true);
        }
        pace(Ticker.every(flow.lively(now), flow.screen == Flow.RUNNING, _ticker.pace));
        WatchUi.requestUpdate();
    }

}


class SaunaView extends WatchUi.View {

    private var _flow as Flow;
    private var _screens as Screens?;

    function initialize(flow as Flow) {
        View.initialize();
        _flow = flow;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _screens = new Screens(dc.getWidth(), _flow.settings.font);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var screens = _screens;
        if (screens != null) {
            var now = System.getTimer();
            screens.draw(dc, _flow, now);
            Probe.drawn(System.getTimer() - now);
        }
    }

}
