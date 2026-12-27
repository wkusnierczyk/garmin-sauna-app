using Toybox.Application;
using Toybox.Graphics;
using Toybox.Test;

import Toybox.Lang;


// The two font sets (design/design.md §5.7) and where their texts sit.
(:test)
module CanvasTest {

    (:test)
    function eachSetHasItsOwnFonts(logger as Test.Logger) as Boolean {
        var sauuna = Canvas.ids(Settings.SAUUNA), narrow = Canvas.ids(Settings.NARROW);
        Test.assertEqual(sauuna.size(), Canvas.NUMBER_LARGE + 1);
        Test.assertEqual(narrow.size(), Canvas.NUMBER_LARGE + 1);
        Test.assertEqual(sauuna[Canvas.SMALL], Rez.Fonts.SauunaLabelSmall);
        Test.assertEqual(sauuna[Canvas.NUMBER_LARGE], Rez.Fonts.SauunaNumberLarge);
        Test.assertEqual(narrow[Canvas.SMALL], Rez.Fonts.LabelSmall);
        Test.assertEqual(narrow[Canvas.NUMBER_LARGE], Rez.Fonts.NumberLarge);
        return true;
    }

    // Barlow's labels go up, Narrow's numbers stay, Sauuna's texts go down, more as they are larger:
    // its line box holds its line gap (Canvas.SAUUNA_MIDDLE).
    (:test)
    function eachSetSitsWhereTheSimulatorDrawsIt(logger as Test.Logger) as Boolean {
        var label = Application.loadResource(Rez.Fonts.LabelLarge) as Graphics.FontType;
        var number = Application.loadResource(Rez.Fonts.NumberLarge) as Graphics.FontType;
        var small = Application.loadResource(Rez.Fonts.SauunaLabelSmall) as Graphics.FontType;
        var large = Application.loadResource(Rez.Fonts.SauunaNumberLarge) as Graphics.FontType;
        logger.debug("ups: Narrow " + Canvas.up(Settings.NARROW, Canvas.LARGE, label) + ", " + Canvas.up(Settings.NARROW, Canvas.NUMBER_LARGE, number)
            + "; Sauuna " + Canvas.up(Settings.SAUUNA, Canvas.SMALL, small) + ", " + Canvas.up(Settings.SAUUNA, Canvas.NUMBER_LARGE, large)
            + "; Sauuna's largest: ascent " + Graphics.getFontAscent(large) + ", height " + Graphics.getFontHeight(large));
        Test.assert(Canvas.up(Settings.NARROW, Canvas.LARGE, label) > 0);
        Test.assertEqual(Canvas.up(Settings.NARROW, Canvas.NUMBER_LARGE, number), 0);
        Test.assert(Canvas.up(Settings.SAUUNA, Canvas.SMALL, small) <= 0);
        Test.assert(Canvas.up(Settings.SAUUNA, Canvas.NUMBER_LARGE, large) < Canvas.up(Settings.SAUUNA, Canvas.SMALL, small));
        return true;
    }

    // A wrong value draws in the default set, Sauuna.
    (:test)
    function aWrongSetIsSauuna(logger as Test.Logger) as Boolean {
        Test.assertEqual(Canvas.ids(7)[Canvas.SMALL], Rez.Fonts.SauunaLabelSmall);
        return true;
    }

}
