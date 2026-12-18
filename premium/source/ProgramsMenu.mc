using Toybox.Application.Properties;
using Toybox.WatchUi;

import Toybox.Lang;


// Premium's: which of the built-in programs are listed on the watch (design/design.md §8, §10.5).
class ProgramsView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => SettingsMenu.say(Rez.Strings.SettingPrograms) });
        var on = Settings.chosen();
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            var size = Lang.format(SettingsMenu.say(Rez.Strings.ProgramSize), [BuiltIns.ROUNDS[i], Clock.minutes(BuiltIns.TOTALS[i])]);
            addItem(new WatchUi.ToggleMenuItem(BuiltIns.NAMES[i], size, i, on.indexOf(i) >= 0, null));
        }
    }

}


class ProgramsDelegate extends WatchUi.Menu2InputDelegate {

    private var _app as App;

    function initialize(app as App) {
        Menu2InputDelegate.initialize();
        _app = app;
    }

    // At most eight fit the list (design/design.md §10.5): a ninth switches itself off again.
    function onSelect(item as WatchUi.MenuItem) as Void {
        if (!(item instanceof WatchUi.ToggleMenuItem)) {
            return;
        }
        var on = item.isEnabled();
        if (on && Settings.chosen().size() >= BuiltIns.MOST) {
            item.setEnabled(false);
            WatchUi.requestUpdate();
            return;
        }
        Properties.setValue(BuiltIns.PROPERTIES[item.getId() as Number], on);
        _app.onSettingsChanged();
    }

}
