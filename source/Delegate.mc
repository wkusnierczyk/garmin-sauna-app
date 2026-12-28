using Toybox.System;
using Toybox.WatchUi;

import Toybox.Lang;


// Which key sent a behaviour. START and BACK arrive as the behaviours a tap and a swipe send too, and
// a wet screen taps and swipes by itself in a sauna. So they count only when their key is down, or
// has just been let go: the system may take its time between the two, the more so when it is busy.
// The flow's delegate and the logo's both ask it.
class KeyDelegate extends WatchUi.BehaviorDelegate {

    // How long after its key was let go a behaviour is still that key's, and how long a key can be
    // down: one whose release the system kept to itself is not down for ever. In ms.
    private const AFTER = 1000;
    private const LONGEST = 10000;

    private var _key as WatchUi.Key? = null;
    private var _downAt as Number = 0;
    private var _upAt as Number? = null;

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onKeyPressed(event as WatchUi.KeyEvent) as Boolean {
        Probe.event("onKeyPressed", event.getKey());
        down(event.getKey());
        return false;
    }

    function onKeyReleased(event as WatchUi.KeyEvent) as Boolean {
        Probe.event("onKeyReleased", event.getKey());
        up(event.getKey());
        return false;
    }

    // A key went down, or up: the events' keys, apart so that a test can press one (it cannot make
    // a KeyEvent).
    function down(key as WatchUi.Key) as Void {
        _key = key;
        _downAt = System.getTimer();
        _upAt = null;
    }

    function up(key as WatchUi.Key) as Void {
        if (key == _key) {
            _upAt = System.getTimer();
        }
    }

    // Whether this key is what sent the behaviour; asked once for each press.
    protected function pressed(key as WatchUi.Key) as Boolean {
        var up = _upAt, now = System.getTimer();
        var mine = _key == key && (up != null ? now - up < AFTER : now - _downAt < LONGEST);
        _key = null;
        return mine;
    }

}


// The buttons, for the flow. Where UP and DOWN choose between keeping and ending a session they are
// held to their keys, as START and BACK are (KeyDelegate); elsewhere a swipe serves for them.
class SaunaDelegate extends KeyDelegate {

    private var _flow as Flow;
    private var _app as App;

    function initialize(flow as Flow, app as App) {
        KeyDelegate.initialize();
        _flow = flow;
        _app = app;
    }

    // Whether a swipe here could end a session by itself.
    private function deciding() as Boolean {
        return _flow.screen == Flow.PAUSED || _flow.screen == Flow.DISCARDING;
    }

    function onSelect() as Boolean {
        Probe.event("onSelect", -1);
        if (pressed(WatchUi.KEY_ENTER)) {
            _app.press(Flow.START);
        }
        return true;
    }

    // A swipe goes back through the lists, but never marks a lap or ends a pause.
    function onBack() as Boolean {
        Probe.event("onBack", -1);
        if (pressed(WatchUi.KEY_ESC) || _flow.screen <= Flow.READY || _flow.noticing()) {
            _app.press(Flow.BACK);
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        Probe.event("onPreviousPage", -1);
        if (pressed(WatchUi.KEY_UP) || !deciding()) {
            _app.press(Flow.UP);
        }
        return true;
    }

    function onNextPage() as Boolean {
        Probe.event("onNextPage", -1);
        if (pressed(WatchUi.KEY_DOWN) || !deciding()) {
            _app.press(Flow.DOWN);
        }
        return true;
    }

    // UP held: the settings, before a session only, so that none is lost sight of.
    function onMenu() as Boolean {
        Probe.event("onMenu", -1);
        if (_flow.takesMenu()) {
            WatchUi.pushView(new SettingsView(), new SettingsDelegate(_app), WatchUi.SLIDE_UP);
        } else {
            Probe.open();
        }
        return true;
    }

    // A watch whose START or BACK has no behaviour of its own sends the key here.
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var key = event.getKey();
        if (key == WatchUi.KEY_ENTER) {
            _app.press(Flow.START);
            return true;
        }
        if (key == WatchUi.KEY_ESC) {
            _app.press(Flow.BACK);
            return true;
        }
        return false;
    }

}
