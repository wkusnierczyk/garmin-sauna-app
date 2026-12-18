using Toybox.Application;
using Toybox.Application.Properties;
using Toybox.WatchUi;

import Toybox.Lang;


// The settings on the watch: the system's own menu, one row per setting in the order of the phone's
// screen (resources/settings/settings.xml), its value under its name. Select steps to the next
// value; the programs have a menu of their own; About comes last. A setting added to one goes to
// the other in the same change (design/design.md §8).
module SettingsMenu {

    const PROGRAMS = "programs";
    const ABOUT = "about";

    // The rows that step through a list, each with its values' names, in the property's order.
    function names(key as String) as Array<ResourceId>? {
        switch (key) {
            case "wear":
                return [Rez.Strings.WearWrist, Rez.Strings.WearStrap] as Array<ResourceId>;
            case "zoneSource":
                return [Rez.Strings.ZonesWatch, Rez.Strings.ZonesCustom] as Array<ResourceId>;
            case "warnAt":
                return [Rez.Strings.WarnOff, Rez.Strings.WarnZone5, Rez.Strings.WarnMax, Rez.Strings.WarnCustom] as Array<ResourceId>;
            case "zoneStrip":
                return [Rez.Strings.StripPerZone, Rez.Strings.StripTimeline, Rez.Strings.StripBoth] as Array<ResourceId>;
            case "defaultSaunaType":
                return [Rez.Strings.SaunaFinnish, Rez.Strings.SaunaLoyly, Rez.Strings.SaunaSteam, Rez.Strings.SaunaInfrared] as Array<ResourceId>;
            case "recordAs":
                return [Rez.Strings.RecordGeneric, Rez.Strings.RecordCardio] as Array<ResourceId>;
        }
        return null;
    }

    function rows() as Array<[String, ResourceId]> {
        return [
            ["wear", Rez.Strings.SettingWear],
            ["zoneSource", Rez.Strings.SettingZoneSource],
            ["maxHr", Rez.Strings.SettingMaxHr],
            ["warnAt", Rez.Strings.SettingWarnAt],
            ["warnBpm", Rez.Strings.SettingWarnBpm],
            ["zoneStrip", Rez.Strings.SettingZoneStrip],
            ["defaultSaunaType", Rez.Strings.SettingSaunaType],
            ["defaultSaunaTemp", Rez.Strings.SettingSaunaTemp],
            ["recordAs", Rez.Strings.SettingRecordAs]
        ] as Array<[String, ResourceId]>;
    }

    function value(key as String, s as Settings) as Number {
        switch (key) {
            case "wear":
                return s.wear;
            case "zoneSource":
                return s.zoneSource;
            case "maxHr":
                return s.maxHr;
            case "warnAt":
                return s.warnAt;
            case "warnBpm":
                return s.warnBpm;
            case "zoneStrip":
                return s.zoneStrip;
            case "defaultSaunaType":
                return s.saunaType;
            case "defaultSaunaTemp":
                return s.saunaTemp;
        }
        return s.recordAs;
    }

    // What select sets the row to.
    function next(key as String, s as Settings) as Number {
        var now = value(key, s), list = names(key);
        if (list != null) {
            return (now + 1) % list.size();
        }
        if (key.equals("maxHr")) {
            return Steps.after(now, 140, 210, 5, true);
        }
        return key.equals("warnBpm") ? Steps.after(now, 120, 200, 5, false) : Steps.after(now, 40, 110, 5, false);
    }

    function say(id as ResourceId) as String {
        return Application.loadResource(id) as String;
    }

    // The value as the row shows it.
    function shown(key as String, s as Settings) as String {
        var now = value(key, s), list = names(key);
        if (list != null) {
            return say(list[now]);
        }
        if (key.equals("maxHr") && now == 0) {
            return say(Rez.Strings.MaxHrProfile);
        }
        return Lang.format(say(key.equals("defaultSaunaTemp") ? Rez.Strings.Degrees : Rez.Strings.Bpm), [now]);
    }

    function programs(s as Settings) as String {
        return Lang.format(say(Rez.Strings.ProgramsOf), [s.programs.size(), BuiltIns.COUNT]);
    }

}


class SettingsView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => SettingsMenu.say(Rez.Strings.SettingsTitle) });
        var settings = new Settings(), rows = SettingsMenu.rows();
        for (var i = 0; i < rows.size(); i++) {
            var key = rows[i][0];
            addItem(new WatchUi.MenuItem(SettingsMenu.say(rows[i][1]), SettingsMenu.shown(key, settings), key, null));
        }
        addItem(new WatchUi.MenuItem(SettingsMenu.say(Rez.Strings.SettingPrograms), SettingsMenu.programs(settings),
            SettingsMenu.PROGRAMS, null));
        addItem(new WatchUi.MenuItem(SettingsMenu.say(Rez.Strings.AboutTitle), null, SettingsMenu.ABOUT, null));
    }

    // Back from the programs' menu, or changed on the phone meanwhile.
    function onShow() as Void {
        Menu2.onShow();
        var settings = new Settings(), rows = SettingsMenu.rows();
        for (var i = 0; i < rows.size(); i++) {
            var item = getItem(i);
            if (item != null) {
                item.setSubLabel(SettingsMenu.shown(rows[i][0], settings));
            }
        }
        var programs = getItem(rows.size());
        if (programs != null) {
            programs.setSubLabel(SettingsMenu.programs(settings));
        }
    }

}


class SettingsDelegate extends WatchUi.Menu2InputDelegate {

    private var _app as App;

    function initialize(app as App) {
        Menu2InputDelegate.initialize();
        _app = app;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var key = item.getId() as String;
        if (key.equals(SettingsMenu.PROGRAMS)) {
            WatchUi.pushView(new ProgramsView(), new ProgramsDelegate(_app), WatchUi.SLIDE_LEFT);
            return;
        }
        if (key.equals(SettingsMenu.ABOUT)) {
            WatchUi.pushView(new AboutView(), new AboutDelegate(), WatchUi.SLIDE_LEFT);
            return;
        }
        Properties.setValue(key, SettingsMenu.next(key, new Settings()));
        _app.onSettingsChanged();
        item.setSubLabel(SettingsMenu.shown(key, new Settings()));
        WatchUi.requestUpdate();
    }

}


// Which of the built-in programs are listed on the watch.
class ProgramsView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => SettingsMenu.say(Rez.Strings.SettingPrograms) });
        var listed = new Settings().programs;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            var size = Lang.format(SettingsMenu.say(Rez.Strings.ProgramSize), [BuiltIns.ROUNDS[i], Clock.minutes(BuiltIns.TOTALS[i])]);
            addItem(new WatchUi.ToggleMenuItem(BuiltIns.NAMES[i], size, i, listed.indexOf(i) >= 0, null));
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
        if (on && new Settings().programs.size() >= BuiltIns.MOST) {
            item.setEnabled(false);
            WatchUi.requestUpdate();
            return;
        }
        Properties.setValue(BuiltIns.PROPERTIES[item.getId() as Number], on);
        _app.onSettingsChanged();
    }

}
