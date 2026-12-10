using Toybox.System;
using Toybox.WatchUi;

import Toybox.Lang;


// The buttons, for the flow. START and BACK arrive as the behaviours a tap and a swipe send too, and
// a wet screen taps and swipes by itself in a sauna: so they count only when their key has just gone
// down. UP and DOWN are safe either way, and a swipe serves for them.
class SaunaDelegate extends WatchUi.BehaviorDelegate {

    // How long after its key went down a behaviour is still that key's, in ms. One held longer
    // than this does nothing.
    private const RECENT = 1500;

    private var _flow as Flow;
    private var _app as App;
    private var _key as WatchUi.Key? = null;
    private var _downAt as Number = 0;

    function initialize(flow as Flow, app as App) {
        BehaviorDelegate.initialize();
        _flow = flow;
        _app = app;
    }

    function onKeyPressed(event as WatchUi.KeyEvent) as Boolean {
        _key = event.getKey();
        _downAt = System.getTimer();
        return false;
    }

    // Whether this key has just gone down; asked once for each press.
    private function pressed(key as WatchUi.Key) as Boolean {
        var recent = _key == key && System.getTimer() - _downAt < RECENT;
        _key = null;
        return recent;
    }

    function onSelect() as Boolean {
        if (pressed(WatchUi.KEY_ENTER)) {
            _app.press(Flow.START);
        }
        return true;
    }

    // A swipe goes back through the lists, but never marks a lap or ends a pause.
    function onBack() as Boolean {
        if (pressed(WatchUi.KEY_ESC) || _flow.screen <= Flow.READY || _flow.screen == Flow.NOTICE) {
            _app.press(Flow.BACK);
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        _app.press(Flow.UP);
        return true;
    }

    function onNextPage() as Boolean {
        _app.press(Flow.DOWN);
        return true;
    }

    // UP held: the settings, before a session only, so that none is lost sight of.
    function onMenu() as Boolean {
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
