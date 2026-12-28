using Toybox.Graphics;
using Toybox.Math;
using Toybox.System;
using Toybox.Test;
using Toybox.WatchUi;

import Toybox.Lang;


// What the logo led to: the mode list shown, or the app left.
(:test)
class SplashLog {

    var shown as Number = 0;
    var left as Number = 0;
    var launch as Launch;

    function initialize() {
        launch = new Launch(method(:show), method(:leave));
    }

    function show() as Void {
        shown++;
    }

    function leave() as Void {
        left++;
    }

    function delegate() as SplashDelegate {
        return new SplashDelegate(launch);
    }

}


// A timer that records what it is asked, and runs out when the test says so.
(:test)
class RecordingTimer extends SplashTimer {

    var starts as Array<Array<Number or Boolean> > = [] as Array<Array<Number or Boolean> >;
    var stops as Number = 0;
    var running as Boolean = false;
    private var _callback as (Method() as Void)? = null;

    function initialize() {
        SplashTimer.initialize();
    }

    function start(callback as Method() as Void, ms as Number, repeat as Boolean) as Void {
        starts.add([ms, repeat] as Array<Number or Boolean>);
        _callback = callback;
        running = true;
    }

    function stop() as Void {
        stops++;
        running = false;
    }

    // The time runs out: as a one-shot Timer.Timer, once, and only while it runs.
    function runOut() as Void {
        var callback = _callback;
        if (running && callback != null) {
            running = false;
            callback.invoke();
        }
    }

}


// The logo when the app starts (design/design.md §5.1).
(:test)
module SplashTest {

    function press(delegate as SplashDelegate, key as WatchUi.Key) as Void {
        delegate.down(key);
        delegate.up(key);
    }

    // 0.62 of the screen's width, its height the SVG's viewBox's (742.2 x 347.2) at that width.
    (:test)
    function theLogoIsSixtyTwoHundredthsOfTheScreenWide(logger as Test.Logger) as Boolean {
        var logo = WatchUi.loadResource(Rez.Drawables.Logo) as WatchUi.BitmapResource or Graphics.BitmapReference;
        var screen = System.getDeviceSettings().screenWidth;
        var width = (screen * 0.62 + 0.5).toNumber();
        Test.assertEqual(logo.getWidth(), width);
        Test.assertEqual(logo.getHeight(), (width * 347.2 / 742.2 + 0.5).toNumber());
        return true;
    }

    // The wordmark's middle, 274.83 in the viewBox (169.43 to 380.23), 233.83 below its top of 41.0,
    // on the screen's: the logo's top that many 742.2ths of its width above the centre.
    (:test)
    function theWordmarkIsCentred(logger as Test.Logger) as Boolean {
        var logo = WatchUi.loadResource(Rez.Drawables.Logo) as WatchUi.BitmapResource or Graphics.BitmapReference;
        var height = System.getDeviceSettings().screenHeight, width = logo.getWidth();
        Test.assertEqual(SplashView.top(height, width), height / 2 - Math.round(width * 233.83 / 742.2).toNumber());
        Test.assertEqual(SplashView.top(454, 281), 138);
        Test.assertEqual(SplashView.top(416, 258), 127);
        Test.assertEqual(SplashView.top(280, 174), 85);
        return true;
    }

    (:test)
    function startGoesPastTheLogo(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        press(delegate, WatchUi.KEY_ENTER);
        Test.assert(delegate.onSelect());
        Test.assertEqual(log.shown, 1);
        Test.assertEqual(log.left, 0);
        return true;
    }

    // A tap sends START's behaviour with no key, and a wet screen taps by itself.
    (:test)
    function aTapDoesNotGoPastTheLogo(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        Test.assert(delegate.onSelect());
        Test.assertEqual(log.shown, 0);
        return true;
    }

    // As on the mode list, by the key or by a swipe.
    (:test)
    function backLeavesTheApp(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        press(delegate, WatchUi.KEY_ESC);
        Test.assert(delegate.onBack());
        Test.assertEqual(log.left, 1);
        Test.assert(delegate.onBack());
        Test.assertEqual(log.left, 2);
        Test.assertEqual(log.shown, 0);
        return true;
    }

    (:test)
    function upAndDownDoNothing(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        press(delegate, WatchUi.KEY_UP);
        Test.assert(delegate.onPreviousPage());
        press(delegate, WatchUi.KEY_DOWN);
        Test.assert(delegate.onNextPage());
        press(delegate, WatchUi.KEY_UP);
        Test.assert(delegate.onMenu());
        Test.assertEqual(log.shown, 0);
        Test.assertEqual(log.left, 0);
        return true;
    }

    // A watch whose START or BACK has no behaviour of its own sends the key alone.
    (:test)
    function theKeysAloneDoTheSame(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        Test.assert(delegate.key(WatchUi.KEY_ENTER));
        Test.assert(delegate.key(WatchUi.KEY_ESC));
        Test.assert(!delegate.key(WatchUi.KEY_UP));
        Test.assertEqual(log.shown, 1);
        Test.assertEqual(log.left, 1);
        return true;
    }

    // Shown, the logo is loaded and its timer asked once for SHOWN ms, not repeating; at its
    // turn, the mode list.
    (:test)
    function theTimerOpensTheModeListOnceAfterThreeSeconds(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), timer = new RecordingTimer(), view = new SplashView(log.launch, timer);
        Test.assert(!view.loaded() && !view.timing());
        view.onShow();
        Test.assert(view.loaded() && view.timing());
        Test.assertEqual(SplashView.SHOWN, 3000);
        Test.assertEqual(timer.starts.size(), 1);
        Test.assertEqual(timer.starts[0][0], 3000);
        Test.assertEqual(timer.starts[0][1], false);
        Test.assertEqual(log.shown, 0);
        timer.runOut();
        Test.assertEqual(log.shown, 1);
        Test.assert(!view.timing());
        view.onHide();
        Test.assert(!view.loaded());
        timer.runOut();
        Test.assertEqual(log.shown, 1);
        return true;
    }

    // Gone before its time, the view stops its timer and lets the bitmap go: a turn of the timer
    // afterwards opens nothing, whether the timer keeps it or the view is called anyway.
    (:test)
    function hidingStopsTheTimer(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), timer = new RecordingTimer(), view = new SplashView(log.launch, timer);
        view.onShow();
        view.onHide();
        Test.assertEqual(timer.stops, 1);
        Test.assert(!timer.running);
        Test.assert(!view.loaded() && !view.timing());
        timer.runOut();
        Test.assertEqual(log.shown, 0);
        view.onTimer();
        Test.assertEqual(log.shown, 0);
        return true;
    }

    // START, then the timer's turn before the view has gone: the mode list once.
    (:test)
    function startThenTheTimerShowsTheModeListOnce(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), timer = new RecordingTimer(), view = new SplashView(log.launch, timer);
        var delegate = log.delegate();
        view.onShow();
        press(delegate, WatchUi.KEY_ENTER);
        delegate.onSelect();
        view.onTimer();
        Test.assertEqual(log.shown, 1);
        return true;
    }

    // The timer's turn, then START before the view has gone: the mode list once.
    (:test)
    function theTimerThenStartShowsTheModeListOnce(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), timer = new RecordingTimer(), view = new SplashView(log.launch, timer);
        var delegate = log.delegate();
        view.onShow();
        timer.runOut();
        press(delegate, WatchUi.KEY_ENTER);
        delegate.onSelect();
        Test.assert(delegate.key(WatchUi.KEY_ENTER));
        Test.assertEqual(log.shown, 1);
        return true;
    }

}
