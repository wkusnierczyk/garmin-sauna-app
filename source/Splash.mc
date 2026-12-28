using Toybox.Graphics;
using Toybox.Timer;
using Toybox.WatchUi;

import Toybox.Lang;


// The logo when the app starts (design/design.md §5.1): the Sauuna logo for dark grounds alone,
// centred, on black, for SHOWN ms, then the mode list. Its bitmap is drawn at 0.62 of the screen's
// width, one per screen size (resources-round-<size>/drawables, make logo), and is loaded only while
// the logo shows: from onShow to onHide. The timer stops when the view goes, by its own turn, by
// START or by BACK, so it cannot open the mode list later.
class SplashView extends WatchUi.View {

    static const SHOWN = 3000;

    private var _done as Method() as Void;
    private var _timer as Timer.Timer? = null;
    private var _logo as WatchUi.BitmapResource or Graphics.BitmapReference or Null = null;

    // done opens the mode list.
    function initialize(done as Method() as Void) {
        View.initialize();
        _done = done;
    }

    function onShow() as Void {
        stop();
        _logo = WatchUi.loadResource(Rez.Drawables.Logo) as WatchUi.BitmapResource or Graphics.BitmapReference;
        var timer = new Timer.Timer();
        timer.start(method(:onTimer), SHOWN, false);
        _timer = timer;
    }

    function onHide() as Void {
        stop();
        _logo = null;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var logo = _logo;
        if (logo != null) {
            dc.drawBitmap((dc.getWidth() - logo.getWidth()) / 2, (dc.getHeight() - logo.getHeight()) / 2, logo);
        }
    }

    // SHOWN ms have gone by.
    function onTimer() as Void {
        stop();
        _done.invoke();
    }

    // Whether the logo is loaded, and whether its timer runs: for the tests.
    function loaded() as Boolean {
        return _logo != null;
    }

    function timing() as Boolean {
        return _timer != null;
    }

    private function stop() as Void {
        var timer = _timer;
        if (timer != null) {
            timer.stop();
            _timer = null;
        }
    }

}


// The logo's buttons: START, its key pressed, goes past it at once; BACK leaves the app, by its key
// or a swipe, as on the mode list; UP and DOWN do nothing, and neither does holding UP.
class SplashDelegate extends KeyDelegate {

    private var _open as Method() as Void;
    private var _leave as Method() as Void;

    function initialize(open as Method() as Void, leave as Method() as Void) {
        KeyDelegate.initialize();
        _open = open;
        _leave = leave;
    }

    function onSelect() as Boolean {
        Probe.event("onSelect", -1);
        if (pressed(WatchUi.KEY_ENTER)) {
            _open.invoke();
        }
        return true;
    }

    function onBack() as Boolean {
        Probe.event("onBack", -1);
        _leave.invoke();
        return true;
    }

    function onPreviousPage() as Boolean {
        return true;
    }

    function onNextPage() as Boolean {
        return true;
    }

    function onMenu() as Boolean {
        return true;
    }

    // A watch whose START or BACK has no behaviour of its own sends the key here.
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        return key(event.getKey());
    }

    function key(key as WatchUi.Key) as Boolean {
        if (key == WatchUi.KEY_ENTER) {
            _open.invoke();
            return true;
        }
        if (key == WatchUi.KEY_ESC) {
            _leave.invoke();
            return true;
        }
        return false;
    }

}
