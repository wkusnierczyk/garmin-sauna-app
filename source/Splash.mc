using Toybox.Graphics;
using Toybox.Timer;
using Toybox.WatchUi;

import Toybox.Lang;


// Where the logo leads: the mode list, once, whichever of its timer and START comes first; or out
// of the app, by BACK. show and leave do it (App.show, App.leave; a test's own in the tests).
class Launch {

    private var _show as Method() as Void;
    private var _leave as Method() as Void;
    private var _shown as Boolean = false;

    function initialize(show as Method() as Void, leave as Method() as Void) {
        _show = show;
        _leave = leave;
    }

    function open() as Void {
        if (!_shown) {
            _shown = true;
            _show.invoke();
        }
    }

    function leave() as Void {
        _leave.invoke();
    }

}


// The logo's timer: a Timer.Timer, or a test's stand-in that records what it is asked.
class SplashTimer {

    private var _timer as Timer.Timer? = null;

    function initialize() {
    }

    function start(callback as Method() as Void, ms as Number, repeat as Boolean) as Void {
        stop();
        var timer = new Timer.Timer();
        timer.start(callback, ms, repeat);
        _timer = timer;
    }

    function stop() as Void {
        var timer = _timer;
        if (timer != null) {
            timer.stop();
            _timer = null;
        }
    }

}


// The logo when the app starts (design/design.md §5.1): the Sauuna logo for dark grounds alone, on
// black, its wordmark centred, for SHOWN ms, then the mode list. Its bitmap is drawn at 0.62 of the screen's
// width, one per screen size (resources-round-<size>/drawables, make logo), and is loaded only while
// the logo shows: from onShow to onHide. The timer stops when the view goes, by its own turn, by
// START or by BACK, so it cannot open the mode list later.
class SplashView extends WatchUi.View {

    static const SHOWN = 3000;

    // The wordmark's middle, below the logo's top, in widths of the logo: the splash centres the
    // wordmark, the steam above it (design/design.md §5.1). The simulator's LOGO_TEXT, its ink's top
    // and bottom in the viewBox; make logo writes this from it and make check-logo holds it there.
    static const TEXT_MIDDLE = 0.31505;

    private var _launch as Launch;
    private var _timer as SplashTimer;
    private var _timing as Boolean = false;
    private var _logo as WatchUi.BitmapResource or Graphics.BitmapReference or Null = null;

    function initialize(launch as Launch, timer as SplashTimer) {
        View.initialize();
        _launch = launch;
        _timer = timer;
    }

    function onShow() as Void {
        _logo = WatchUi.loadResource(Rez.Drawables.Logo) as WatchUi.BitmapResource or Graphics.BitmapReference;
        _timer.start(method(:onTimer), SHOWN, false);
        _timing = true;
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
            dc.drawBitmap((dc.getWidth() - logo.getWidth()) / 2, top(dc.getHeight(), logo.getWidth()), logo);
        }
    }

    // Where the logo's top goes on a screen this high, the logo this wide: its wordmark's middle on
    // the screen's, to the nearest pixel.
    static function top(height as Number, width as Number) as Number {
        return height / 2 - (width * TEXT_MIDDLE + 0.5).toNumber();
    }

    // SHOWN ms have gone by. A turn that comes once the view has hidden, its timer stopped, opens
    // nothing: the view does not count on the timer never firing late.
    function onTimer() as Void {
        if (!_timing) {
            return;
        }
        stop();
        _launch.open();
    }

    // Whether the logo is loaded, and whether its timer runs: for the tests.
    function loaded() as Boolean {
        return _logo != null;
    }

    function timing() as Boolean {
        return _timing;
    }

    private function stop() as Void {
        if (_timing) {
            _timer.stop();
            _timing = false;
        }
    }

}


// The logo's buttons: START, its key pressed, goes past it at once; BACK leaves the app, by its key
// or a swipe, as on the mode list; UP and DOWN do nothing, and neither does holding UP.
class SplashDelegate extends KeyDelegate {

    private var _launch as Launch;

    function initialize(launch as Launch) {
        KeyDelegate.initialize();
        _launch = launch;
    }

    function onSelect() as Boolean {
        Probe.event("onSelect", -1);
        if (pressed(WatchUi.KEY_ENTER)) {
            _launch.open();
        }
        return true;
    }

    function onBack() as Boolean {
        Probe.event("onBack", -1);
        _launch.leave();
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
            _launch.open();
            return true;
        }
        if (key == WatchUi.KEY_ESC) {
            _launch.leave();
            return true;
        }
        return false;
    }

}
