using Toybox.Graphics;
using Toybox.System;
using Toybox.Test;
using Toybox.WatchUi;

import Toybox.Lang;


// What the logo's view and delegate asked for: the mode list, or to leave the app.
(:test)
class SplashLog {

    var opened as Number = 0;
    var left as Number = 0;

    function initialize() {
    }

    function open() as Void {
        opened++;
    }

    function leave() as Void {
        left++;
    }

    function delegate() as SplashDelegate {
        return new SplashDelegate(method(:open), method(:leave));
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

    (:test)
    function startGoesPastTheLogo(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        press(delegate, WatchUi.KEY_ENTER);
        Test.assert(delegate.onSelect());
        Test.assertEqual(log.opened, 1);
        Test.assertEqual(log.left, 0);
        return true;
    }

    // A tap sends START's behaviour with no key, and a wet screen taps by itself.
    (:test)
    function aTapDoesNotGoPastTheLogo(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), delegate = log.delegate();
        Test.assert(delegate.onSelect());
        Test.assertEqual(log.opened, 0);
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
        Test.assertEqual(log.opened, 0);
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
        Test.assertEqual(log.opened, 0);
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
        Test.assertEqual(log.opened, 1);
        Test.assertEqual(log.left, 1);
        return true;
    }

    // The logo is loaded and the timer started as the view shows; at the timer's turn, the mode list.
    (:test)
    function theTimerOpensTheModeList(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), view = new SplashView(log.method(:open));
        Test.assert(!view.loaded() && !view.timing());
        view.onShow();
        Test.assert(view.loaded() && view.timing());
        Test.assertEqual(log.opened, 0);
        view.onTimer();
        Test.assertEqual(log.opened, 1);
        Test.assert(!view.timing());
        view.onHide();
        Test.assert(!view.loaded());
        return true;
    }

    // Gone before its time, by START or BACK, the view stops its timer and lets the bitmap go.
    (:test)
    function goingStopsTheTimer(logger as Test.Logger) as Boolean {
        var log = new SplashLog(), view = new SplashView(log.method(:open));
        view.onShow();
        view.onHide();
        Test.assert(!view.loaded() && !view.timing());
        Test.assertEqual(log.opened, 0);
        return true;
    }

}
