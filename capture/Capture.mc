using Toybox.Application;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

import Toybox.Lang;


// The app's screens one after another, each held for HOLD ms, drawn by the app's own code from
// sessions run at once from made-up heart rates. Lite's capture build (capture.jungle) poses every
// screen Lite has, for the sheets and Lite's store images; Premium's (capture-premium.jungle) the five
// of Premium's store images, its (:premium) poses.
class CaptureApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new CaptureView()];
    }

}


class CaptureView extends WatchUi.View {

    // How long a pose is held, and how often its sessions are moved on until it is ready, in ms: a
    // call may run only so long before the watchdog ends the app.
    static const HOLD = 4000;
    static const WORK = 50;
    static const SECONDS = 100;

    private var _screens as Screens? = null;
    private var _flow as Flow? = null;
    private var _ready as Flow? = null;
    private var _pose as Number = 0;
    private var _shown as Number = 0;
    private var _acts as Array<Act> = [] as Array<Act>;
    private var _held as Number = HOLD;
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _screens = new Screens(dc.getWidth(), Settings.chosenFont());
        take(0);
        _timer.start(method(:onTimer), WORK, true);
    }

    private function take(pose as Number) as Void {
        _pose = pose;
        _flow = Poses.flow(pose);
        _acts = Poses.acts(pose);
    }

    function onTimer() as Void {
        var flow = _flow;
        _held += WORK;
        if (flow == null) {
            return;
        }
        if (_acts.size() > 0) {
            if (Poses.play(flow, _acts[0], SECONDS)) {
                _acts = _acts.slice(1, null);
            }
        } else if (_held >= HOLD) {
            _held = 0;
            _ready = flow;
            _shown = _pose;
            take((_pose + 1) % Poses.COUNT);
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var screens = _screens, flow = _ready;
        if (screens != null && flow != null) {
            screens.draw(dc, flow, Poses.now(_shown));
        }
    }

}


// Something done to a flow: a button pressed, or seconds gone by while the heart rate goes from one
// value to another, both 0 for no signal.
class Act {

    var button as Number?;
    var from as Number;
    var to as Number;
    var seconds as Number;
    var done as Number = 0;

    function initialize(button as Number?, from as Number, to as Number, seconds as Number) {
        self.button = button;
        self.from = from;
        self.to = to;
        self.seconds = seconds;
    }

}


// The simulator shakes its picture of the watch at a vibration, and the capture loses it.
class Silence extends Signals {

    function initialize() {
        Signals.initialize();
    }

    function moved() as Void {
    }

    function warning() as Void {
    }

}


module Poses {

    (:lite)
    const COUNT = 19;
    (:premium)
    const COUNT = 5;

    // When a pose is looked at, on the flow's clock: while the first step's page shows by itself, or
    // its banner is up, or long after; even quarters of a second, where the warning's flash is lit.
    (:lite)
    function now(pose as Number) as Number {
        return pose == 4 || pose == 18 ? 1000 : 100000;
    }

    // Premium's poses are all long after.
    (:premium)
    function now(pose as Number) as Number {
        return 100000;
    }

    // The running screen in the large layout (design/design.md §5.4.1), the default, but for 17 and
    // 18, in the packed one.
    (:lite)
    function flow(pose as Number) as Flow {
        var settings = new Settings();
        settings.layout = pose == 17 || pose == 18 ? Settings.PACKED : Settings.LARGE;
        if (pose >= 1 && pose <= 2 || pose >= 4 && pose <= 7 || pose >= 16) {
            settings.programs = [0, 1, 2, 3, 4] as Array<Number>;
        }
        var flow = new Flow(settings, Zones.fromMax(175), new Recorder(), new Silence());
        flow.noticed = pose != 14;
        return flow;
    }

    // Up to so many seconds of an act; whether it is over.
    function play(flow as Flow, act as Act, seconds as Number) as Boolean {
        var button = act.button;
        if (button != null) {
            flow.press(button, 0);
            return true;
        }
        for (var i = 0; i < seconds && act.done < act.seconds; i++) {
            act.done++;
            var rate = act.from + (act.to - act.from) * act.done / act.seconds;
            flow.second(rate > 0 ? rate : null, 50000);
        }
        return act.done >= act.seconds;
    }

    function press(button as Number) as Act {
        return new Act(button, 0, 0, 0);
    }

    function heart(from as Number, to as Number, seconds as Number) as Act {
        return new Act(null, from, to, seconds);
    }

    (:lite)
    function acts(pose as Number) as Array<Act> {
        var start = press(Flow.START), back = press(Flow.BACK), down = press(Flow.DOWN), rest = heart(71, 71, 3);
        var program = [rest, down, start, start] as Array<Act>;
        var round = [heart(74, pose == 13 ? 166 : 149, 700), back, heart(150, 92, 120), back, heart(92, 74, 600), back] as Array<Act>;
        switch (pose) {
            case 14:        // what the watch is rated for, before the first session on the wrist
                return [rest, start, start] as Array<Act>;
            case 15:        // a tracker's heat, below zone 1
                return [rest, start, start, heart(71, 80, 120)] as Array<Act>;
            case 16:        // the step page, chosen, with the warning
                return program.addAll([start, heart(71, 162, 560), press(Flow.UP), down] as Array<Act>);
            case 17:        // the packed layout, some way in
                return program.addAll([start, heart(71, 128, 400)] as Array<Act>);
            case 18:        // and its first step's banner
                return program.add(start);
            case 0:         // the modes
                return [rest] as Array<Act>;
            case 1:         // the programs
                return [rest, down, start, down, down, down] as Array<Act>;
            case 2:         // a program
                return program;
            case 3:         // the tracker, ready
                return [rest, start] as Array<Act>;
            case 4:         // a program's first step, its page showing by itself
                return program.add(start);
            case 5:         // and some way in
                return program.addAll([start, heart(71, 128, 400)] as Array<Act>);
            case 6:         // the warning
                return program.addAll([start, heart(71, 162, 560)] as Array<Act>);
            case 7:         // the cold step, without a signal
                return program.addAll([start, heart(71, 150, 720), heart(150, 110, 30), heart(0, 0, 20)] as Array<Act>);
            case 8:         // a tracker's third phase
            case 9:         // and the session's totals
                var acts = [rest, start, start, heart(71, 152, 660), press(Flow.BACK), heart(152, 96, 95), press(Flow.BACK), heart(96, 72, 420)] as Array<Act>;
                return pose == 9 ? acts.add(down) : acts;
        }
        // 10 paused, 11 with End chosen, 12 and 13 the summary, the last with a warning. Lite's: its
        // capture build excludes (:premium), as Lite does, and its gallery is Lite's.
        var all = [rest, start, start] as Array<Act>;
        for (var r = 0; r < (pose == 13 ? 2 : 1); r++) {
            all.addAll(round);
            round = [heart(74, 166, 700), press(Flow.BACK), heart(150, 92, 120), press(Flow.BACK), heart(92, 74, 600), press(Flow.BACK)] as Array<Act>;
        }
        all.add(press(Flow.START));
        if (pose >= 11) {
            all.add(press(Flow.DOWN));
        }
        if (pose >= 12) {
            all.add(press(Flow.START));
        }
        return all;
    }

    // ---- Premium's store images (docs/graphics.md, The store's images)

    // As a buyer may set Premium up: eight of the ten programs listed, the most the watch lists, four
    // of them Premium's alone; the large running screen; and both strips in the summary, which Lite
    // cannot choose.
    (:premium)
    function flow(pose as Number) as Flow {
        var settings = new Settings();
        settings.layout = Settings.LARGE;
        settings.programs = [0, 1, 2, 3, 5, 6, 7, 9] as Array<Number>;
        settings.zoneStrip = Settings.BOTH;
        var flow = new Flow(settings, Zones.fromMax(175), new Recorder(), new Silence());
        flow.noticed = true;
        return flow;
    }

    // What Premium has and Lite does not, on Löyly rounds, one of its own: 0 the list of programs on
    // it, between Steam and plunge and Slow evening, Premium's too; 1 the program; 2 its first step
    // some way in; 3 the program complete, with Save and Discard, Save chosen; 4 its summary, saved.
    (:premium)
    function acts(pose as Number) as Array<Act> {
        var start = press(Flow.START), up = press(Flow.UP), down = press(Flow.DOWN);
        var all = [heart(71, 71, 3), down, start, up, up, up] as Array<Act>;
        if (pose >= 1) {
            all.add(start);
        }
        if (pose == 2) {
            all.addAll([start, heart(71, 128, 400)] as Array<Act>);
        } else if (pose >= 3) {
            // Its four rounds as they are timed, 600 s of heat, 60 of cold and 600 of rest, each a
            // little hotter, staying below the warning's zone 5; the last rest runs over, and the
            // program completes on its own.
            all.add(start);
            var peaks = [142, 146, 150, 154] as Array<Number>;
            for (var r = 0; r < peaks.size(); r++) {
                all.addAll([heart(74, peaks[r], 600), heart(peaks[r], 102, 60), heart(102, 74, r == 3 ? 620 : 600)] as Array<Act>);
            }
            if (pose == 4) {
                all.add(start);
            }
        }
        return all;
    }

}
