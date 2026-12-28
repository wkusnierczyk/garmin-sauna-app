using Toybox.Application;
using Toybox.Application.Properties;
using Toybox.WatchUi;

import Toybox.Lang;


// The settings on the watch: the system's own menu, one row per setting of the edition in the order
// of the phone's screen (settings.xml), its value under its name. Select steps to the next value;
// Premium's programs have a menu of their own (premium/source/ProgramsMenu.mc); About comes last.
// A setting added to one goes to the other in the same change (design/design.md §8).
//
// Lite's rows are Watch, Running screen, Warn at and Font. Premium's (:premium) declarations add the others; in the
// development build they do so when its switch is on Premium. Sauna Demo's are Premium's but two.
module SettingsMenu {

    const ABOUT = "about";

    function liteRows() as Array<[String, ResourceId]> {
        return [
            ["wear", Rez.Strings.SettingWear],
            ["layout", Rez.Strings.SettingLayout],
            ["warnAt", Rez.Strings.SettingWarnAt],
            ["font", Rez.Strings.SettingFont]
        ] as Array<[String, ResourceId]>;
    }

    (:lite)
    function rows() as Array<[String, ResourceId]> {
        return liteRows();
    }

    // The values of Lite's rows, Warn at without a level of the wearer's own.
    function liteNames(key as String) as Array<ResourceId>? {
        switch (key) {
            case "wear":
                return [Rez.Strings.WearWrist, Rez.Strings.WearStrap] as Array<ResourceId>;
            case "layout":
                return [Rez.Strings.LayoutLarge, Rez.Strings.LayoutPacked] as Array<ResourceId>;
            case "warnAt":
                return [Rez.Strings.WarnOff, Rez.Strings.WarnZone5, Rez.Strings.WarnMax] as Array<ResourceId>;
            case "font":
                return [Rez.Strings.FontSauuna, Rez.Strings.FontBarlow] as Array<ResourceId>;
        }
        return null;
    }

    // The rows that step through a list, each with its values' names, in the property's order.
    (:lite)
    function names(key as String) as Array<ResourceId>? {
        return liteNames(key);
    }

    (:lite)
    function value(key as String, s as Settings) as Number {
        if (key.equals("wear")) {
            return s.wear;
        }
        if (key.equals("layout")) {
            return s.layout;
        }
        return key.equals("font") ? s.font : s.warnAt;
    }

    // What select sets the row to.
    function next(key as String, s as Settings) as Number {
        var now = value(key, s), list = names(key);
        if (list != null) {
            return (now + 1) % list.size();
        }
        return nextNumber(key, now);
    }

    // Lite has no number to step through.
    (:lite)
    function nextNumber(key as String, now as Number) as Number {
        return now;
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
        return shownNumber(key, now);
    }

    (:lite)
    function shownNumber(key as String, now as Number) as String {
        return now.toString();
    }

    // Whether select on the row opens a menu of its own, which it then does.
    (:lite)
    function opens(key as String, app as App) as Boolean {
        return false;
    }

    // ---- Premium's

    (:premium)
    const PROGRAMS = "programs";

    (:premium :nodemo)
    function rows() as Array<[String, ResourceId]> {
        return Edition.isPremium() ? premiumRows() : liteRows();
    }

    // Sauna Demo's rows are these less Watch and Record as (demo/source/SettingsMenu.mc).
    (:premium)
    function premiumRows() as Array<[String, ResourceId]> {
        return [
            ["wear", Rez.Strings.SettingWear],
            ["layout", Rez.Strings.SettingLayout],
            ["zoneSource", Rez.Strings.SettingZoneSource],
            ["maxHr", Rez.Strings.SettingMaxHr],
            ["warnAt", Rez.Strings.SettingWarnAt],
            ["warnBpm", Rez.Strings.SettingWarnBpm],
            ["zoneStrip", Rez.Strings.SettingZoneStrip],
            ["defaultSaunaType", Rez.Strings.SettingSaunaType],
            ["defaultSaunaTemp", Rez.Strings.SettingSaunaTemp],
            ["recordAs", Rez.Strings.SettingRecordAs],
            ["font", Rez.Strings.SettingFont],
            [PROGRAMS, Rez.Strings.SettingPrograms]
        ] as Array<[String, ResourceId]>;
    }

    (:premium)
    function names(key as String) as Array<ResourceId>? {
        switch (key) {
            case "zoneSource":
                return [Rez.Strings.ZonesWatch, Rez.Strings.ZonesCustom] as Array<ResourceId>;
            case "warnAt":
                return Edition.isPremium()
                    ? [Rez.Strings.WarnOff, Rez.Strings.WarnZone5, Rez.Strings.WarnMax, Rez.Strings.WarnCustom] as Array<ResourceId>
                    : liteNames(key);
            case "zoneStrip":
                return [Rez.Strings.StripPerZone, Rez.Strings.StripTimeline, Rez.Strings.StripBoth] as Array<ResourceId>;
            case "defaultSaunaType":
                return [Rez.Strings.SaunaFinnish, Rez.Strings.SaunaLoyly, Rez.Strings.SaunaSteam, Rez.Strings.SaunaInfrared] as Array<ResourceId>;
            case "recordAs":
                return [Rez.Strings.RecordGeneric, Rez.Strings.RecordCardio] as Array<ResourceId>;
        }
        return liteNames(key);
    }

    (:premium)
    function value(key as String, s as Settings) as Number {
        switch (key) {
            case "wear":
                return s.wear;
            case "layout":
                return s.layout;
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
            case "font":
                return s.font;
            case PROGRAMS:
                return s.programs.size();
        }
        return s.recordAs;
    }

    (:premium)
    function nextNumber(key as String, now as Number) as Number {
        if (key.equals("maxHr")) {
            return Steps.after(now, 140, 210, 5, true);
        }
        return key.equals("warnBpm") ? Steps.after(now, 120, 200, 5, false) : Steps.after(now, 40, 110, 5, false);
    }

    (:premium)
    function shownNumber(key as String, now as Number) as String {
        if (key.equals(PROGRAMS)) {
            return Lang.format(say(Rez.Strings.ProgramsOf), [now, BuiltIns.COUNT]);
        }
        if (key.equals("maxHr") && now == 0) {
            return say(Rez.Strings.MaxHrProfile);
        }
        return Lang.format(say(key.equals("defaultSaunaTemp") ? Rez.Strings.Degrees : Rez.Strings.Bpm), [now]);
    }

    (:premium)
    function opens(key as String, app as App) as Boolean {
        if (key.equals(PROGRAMS)) {
            WatchUi.pushView(new ProgramsView(), new ProgramsDelegate(app), WatchUi.SLIDE_LEFT);
            return true;
        }
        return false;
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
        Probe.menu(self);
        addItem(new WatchUi.MenuItem(SettingsMenu.say(Rez.Strings.AboutTitle), null, SettingsMenu.ABOUT, null));
    }

    // Back from a menu of its own, or changed on the phone meanwhile.
    function onShow() as Void {
        Menu2.onShow();
        var settings = new Settings(), rows = SettingsMenu.rows();
        for (var i = 0; i < rows.size(); i++) {
            var item = getItem(i);
            if (item != null) {
                item.setSubLabel(SettingsMenu.shown(rows[i][0], settings));
            }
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
        if (Probe.select(item, _app)) {
            return;
        }
        if (key.equals(SettingsMenu.ABOUT)) {
            WatchUi.pushView(new AboutView(), new AboutDelegate(), WatchUi.SLIDE_LEFT);
            return;
        }
        if (SettingsMenu.opens(key, _app)) {
            return;
        }
        Properties.setValue(key, SettingsMenu.next(key, new Settings()));
        _app.onSettingsChanged();
        item.setSubLabel(SettingsMenu.shown(key, new Settings()));
        WatchUi.requestUpdate();
    }

}
