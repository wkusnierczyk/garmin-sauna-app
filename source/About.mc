using Toybox.Graphics;
using Toybox.WatchUi;

import Toybox.Lang;


// The version installed, the commit it was built from, and the typefaces' notices, which their
// licence asks every copy to carry: all three, whichever is set, in Barlow's small label font, since
// Sauuna has no ł or ś (design/design.md §5.7). The rest follows the Font setting. An app cannot
// read its own version, so make writes both into string resources before every build (STAMP in the
// Makefile).
class AboutView extends WatchUi.View {

    private var _canvas as Canvas? = null;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _canvas = new Canvas(dc.getWidth(), Settings.chosenFont());
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var c = _canvas;
        if (c == null) {
            return;
        }
        c.use(Settings.chosenFont());
        c.begin(dc);
        var p = c.palette;
        c.centred(SettingsMenu.say(Rez.Strings.AppName), 66, Canvas.LARGE, p.kinds[Kinds.HEAT]);
        c.centred(SettingsMenu.say(Rez.Strings.AboutVersion) + " " + SettingsMenu.say(Rez.Strings.AppVersion), 108, Canvas.MEDIUM, p.text);
        c.centred(SettingsMenu.say(Rez.Strings.AboutBuild) + " " + SettingsMenu.say(Rez.Strings.AppCommit), 140, Canvas.SMALL, p.dim);
        c.paragraph(SettingsMenu.say(Rez.Strings.AboutFonts), 184, 27, Canvas.CREDIT, p.dim);
        c.end();
    }

    // Barlow's small label font, loaded for the credit while Sauuna is the set, goes with About.
    function onHide() as Void {
        Typefaces.dropCredit();
    }

}


class AboutDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

}
