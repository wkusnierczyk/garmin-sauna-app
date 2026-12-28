using Toybox.Application;
using Toybox.Graphics;
using Toybox.Test;

import Toybox.Lang;


// The two font sets (design/design.md §5.7) and where their texts sit.
(:test)
module CanvasTest {

    (:test)
    function eachSetHasItsOwnFonts(logger as Test.Logger) as Boolean {
        var sauuna = Canvas.ids(Settings.SAUUNA), barlow = Canvas.ids(Settings.BARLOW);
        Test.assertEqual(sauuna.size(), Canvas.FONTS);
        Test.assertEqual(barlow.size(), Canvas.FONTS);
        Test.assertEqual(sauuna[Canvas.SMALL], Rez.Fonts.SauunaLabelSmall);
        Test.assertEqual(sauuna[Canvas.NUMBER_LARGE], Rez.Fonts.SauunaNumberLarge);
        Test.assertEqual(barlow[Canvas.SMALL], Rez.Fonts.LabelSmall);
        Test.assertEqual(barlow[Canvas.NUMBER_LARGE], Rez.Fonts.NumberLarge);
        Test.assertEqual(sauuna[Canvas.STEP], Rez.Fonts.SauunaLabelStep);
        Test.assertEqual(barlow[Canvas.NUMBER_HUGE], Rez.Fonts.NumberHuge);
        Test.assert(Canvas.label(Canvas.PHASE) && Canvas.label(Canvas.LINE) && Canvas.label(Canvas.CREDIT));
        Test.assert(!Canvas.label(Canvas.NUMBER_LINE) && !Canvas.label(Canvas.NUMBER_HUGE) && !Canvas.label(Canvas.NUMBER));
        return true;
    }

    // Barlow's labels go up, Barlow's numbers stay, Sauuna's texts go down, more as they are larger:
    // its line box holds its line gap (Canvas.SAUUNA_MIDDLE).
    (:test)
    function eachSetSitsWhereTheSimulatorDrawsIt(logger as Test.Logger) as Boolean {
        var label = Application.loadResource(Rez.Fonts.LabelLarge) as Graphics.FontType;
        var number = Application.loadResource(Rez.Fonts.NumberLarge) as Graphics.FontType;
        var small = Application.loadResource(Rez.Fonts.SauunaLabelSmall) as Graphics.FontType;
        var large = Application.loadResource(Rez.Fonts.SauunaNumberLarge) as Graphics.FontType;
        logger.debug("ups: Barlow " + Canvas.up(Settings.BARLOW, Canvas.LARGE, label) + ", " + Canvas.up(Settings.BARLOW, Canvas.NUMBER_LARGE, number)
            + "; Sauuna " + Canvas.up(Settings.SAUUNA, Canvas.SMALL, small) + ", " + Canvas.up(Settings.SAUUNA, Canvas.NUMBER_LARGE, large)
            + "; Sauuna's largest: ascent " + Graphics.getFontAscent(large) + ", height " + Graphics.getFontHeight(large));
        Test.assert(Canvas.up(Settings.BARLOW, Canvas.LARGE, label) > 0);
        Test.assertEqual(Canvas.up(Settings.BARLOW, Canvas.NUMBER_LARGE, number), 0);
        Test.assert(Canvas.up(Settings.SAUUNA, Canvas.SMALL, small) <= 0);
        Test.assert(Canvas.up(Settings.SAUUNA, Canvas.NUMBER_LARGE, large) < Canvas.up(Settings.SAUUNA, Canvas.SMALL, small));
        return true;
    }

    // A change of the setting releases the old set and the credit font, and loads the new set whole.
    (:test)
    function aChangeReleasesTheOldSet(logger as Test.Logger) as Boolean {
        Typefaces.use(Settings.SAUUNA);
        Typefaces.creditFont();
        Test.assert(Typefaces.credit != null);
        Typefaces.use(Settings.BARLOW);
        Test.assertEqual(Typefaces.set, Settings.BARLOW);
        Test.assertEqual(Typefaces.fonts.size(), Canvas.FONTS);
        Test.assertEqual(Typefaces.ups.size(), Canvas.FONTS);
        Test.assert(Typefaces.credit == null);
        return true;
    }

    // Every view's canvas draws with the one set loaded: a canvas made later for another set (About,
    // opened from the settings after a change) replaces it for all, and no view keeps its own.
    (:test)
    function canvasesShareOneSet(logger as Test.Logger) as Boolean {
        var behind = new Canvas(416, Settings.SAUUNA);
        Test.assertEqual(Typefaces.set, Settings.SAUUNA);
        var about = new Canvas(416, Settings.BARLOW);
        Test.assertEqual(Typefaces.set, Settings.BARLOW);
        behind.use(Settings.BARLOW);
        Test.assertEqual(Typefaces.set, Settings.BARLOW);
        Test.assertEqual(Typefaces.fonts.size(), Canvas.FONTS);
        return about != null;
    }

    // The credit font is loaded only when About asks for it while Sauuna is the set, and goes when About
    // closes; with Barlow's set it is that set's own small label font.
    (:test)
    function theCreditFontIsLoadedOnlyForAbout(logger as Test.Logger) as Boolean {
        Typefaces.use(Settings.BARLOW);
        Typefaces.use(Settings.SAUUNA);
        Test.assert(Typefaces.credit == null);
        Test.assert(Typefaces.creditFont() != null);
        Test.assert(Typefaces.credit != null);
        Typefaces.dropCredit();
        Test.assert(Typefaces.credit == null);
        Typefaces.use(Settings.BARLOW);
        Test.assertEqual(Typefaces.creditFont(), Typefaces.fonts[Canvas.SMALL]);
        Test.assert(Typefaces.credit == null);
        return true;
    }

    // A wrong value draws in the default set, Sauuna.
    (:test)
    function aWrongSetIsSauuna(logger as Test.Logger) as Boolean {
        Test.assertEqual(Canvas.ids(7)[Canvas.SMALL], Rez.Fonts.SauunaLabelSmall);
        Typefaces.use(Settings.BARLOW);
        Typefaces.use(7);
        Test.assertEqual(Typefaces.set, Settings.SAUUNA);
        return true;
    }

    // The path a change of the setting takes on the watch: App.onSettingsChanged gives the flow new
    // settings, and the next draw of the app's screens loads their set. Drawn on a bitmap of the
    // screen's size, off the screen.
    (:test)
    function theNextDrawLoadsTheChosenSet(logger as Test.Logger) as Boolean {
        var bitmap = Graphics.createBufferedBitmap({ :width => 416, :height => 416 }).get() as Graphics.BufferedBitmap;
        var dc = bitmap.getDc();
        var flow = FlowTest.made(new Recorder(), new Signals());
        // Sauuna to begin with, whatever the stored setting is.
        var first = new Settings();
        first.font = Settings.SAUUNA;
        flow.apply(first, Zones.fromMax(175));
        var screens = new Screens(416, Settings.SAUUNA);
        screens.draw(dc, flow, 0);
        Test.assertEqual(Typefaces.set, Settings.SAUUNA);
        var settings = new Settings();
        settings.font = Settings.BARLOW;
        flow.apply(settings, Zones.fromMax(175));
        screens.draw(dc, flow, 0);
        Test.assertEqual(Typefaces.set, Settings.BARLOW);
        settings = new Settings();
        settings.font = Settings.SAUUNA;
        flow.apply(settings, Zones.fromMax(175));
        screens.draw(dc, flow, 0);
        Test.assertEqual(Typefaces.set, Settings.SAUUNA);
        return true;
    }

}
