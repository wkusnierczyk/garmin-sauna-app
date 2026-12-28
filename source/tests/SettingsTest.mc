using Toybox.Application.Properties;
using Toybox.Test;

import Toybox.Lang;


(:test)
module SettingsTest {

    // Select goes through every value of a row and comes back to where it was, staying in the
    // range Settings accepts.
    (:test)
    function everyRowStepsThroughItsValuesAndRound(logger as Test.Logger) as Boolean {
        var rows = SettingsMenu.rows();
        for (var i = 0; i < rows.size(); i++) {
            var key = rows[i][0];
            if (key.equals("programs")) {
                continue;   // Premium's menu of its own
            }
            var was = Properties.getValue(key) as Number;
            var first = SettingsMenu.next(key, new Settings()), count = 0, next = first;
            do {
                Properties.setValue(key, next);
                Test.assertEqualMessage(SettingsMenu.value(key, new Settings()), next, key + " takes " + next);
                Test.assert(SettingsMenu.shown(key, new Settings()).length() > 0);
                next = SettingsMenu.next(key, new Settings());
                count++;
            } while (next != first && count < 50);
            Properties.setValue(key, was);
            Test.assertMessage(count > 1 && count < 50, key + " comes round, after " + count);
        }
        return true;
    }

    // Lite's settings are Watch, Running screen, Warn at and Font; the others keep their defaults
    // (design/design.md §8).
    // Lite's build declares no property for them; where they are declared, PremiumSettingsTest
    // stores other values first and reads as Lite.
    (:test)
    function liteFixesAllButFour(logger as Test.Logger) as Boolean {
        var settings = new Settings();
        settings.read(false);
        Test.assertEqual(settings.zoneSource, Settings.WATCH_ZONES);
        Test.assertEqual(settings.maxHr, 0);
        Test.assertEqual(settings.warnBpm, 165);
        Test.assertEqual(settings.zoneStrip, Settings.PER_ZONE);
        Test.assertEqual(settings.saunaType, 0);
        Test.assertEqual(settings.saunaTemp, 85);
        Test.assertEqual(settings.recordAs, Settings.GENERIC);
        Test.assertEqual(settings.programs.toString(), [0, 1, 2, 3, 4].toString());
        return true;
    }

    // A level of the wearer's own is Premium's: Lite reads it as zone 5.
    (:test)
    function liteHasNoWarningLevelOfYourOwn(logger as Test.Logger) as Boolean {
        var was = Properties.getValue("warnAt") as Number;
        Properties.setValue("warnAt", Zones.WARN_CUSTOM);
        var settings = new Settings();
        settings.read(false);
        Properties.setValue("warnAt", was);
        Test.assertEqual(settings.warnAt, Zones.WARN_ZONE_5);
        return true;
    }

    // Each edition's menu has its own rows: Lite's four, or Premium's eleven and the programs. Running
    // screen comes right after Watch, and Font is the last setting, before the programs (design/design.md §8).
    // Sauna Demo's has two fewer (DemoTest).
    (:test :nodemo)
    function theMenuIsTheEditions(logger as Test.Logger) as Boolean {
        var rows = SettingsMenu.rows();
        Test.assertEqual(rows.size(), Edition.isPremium() ? 12 : 4);
        Test.assertEqual(rows[0][0], "wear");
        Test.assertEqual(rows[1][0], "layout");
        Test.assertEqual(rows[rows.size() - (Edition.isPremium() ? 2 : 1)][0], "font");
        var warn = SettingsMenu.names("warnAt");
        Test.assertEqual(warn != null ? warn.size() : 0, Edition.isPremium() ? 4 : 3);
        return true;
    }

    // Font is a setting in both editions, Sauuna by default; Lite reads it as Premium does.
    (:test)
    function theFontIsASettingInBothEditions(logger as Test.Logger) as Boolean {
        Test.assertEqual(new Settings().font, Properties.getValue("font") as Number);
        var was = Properties.getValue("font") as Number;
        Properties.setValue("font", Settings.BARLOW);
        var lite = new Settings(), premium = new Settings();
        lite.read(false);
        premium.read(true);
        Properties.setValue("font", 7);
        var wrong = new Settings();
        Properties.setValue("font", was);
        Test.assertEqual(lite.font, Settings.BARLOW);
        Test.assertEqual(premium.font, Settings.BARLOW);
        Test.assertEqualMessage(wrong.font, Settings.SAUUNA, "a value out of range is the default, Sauuna");
        Test.assertEqual(SettingsMenu.shown("font", lite), "Barlow");
        Test.assertEqual(SettingsMenu.next("font", lite), Settings.SAUUNA);
        return true;
    }

    // Running screen is a setting in both editions, the large layout by default; Lite reads it as
    // Premium does (design/design.md §5.4, §8).
    (:test)
    function theLayoutIsASettingInBothEditions(logger as Test.Logger) as Boolean {
        var was = Properties.getValue("layout") as Number;
        Test.assertEqualMessage(new Settings().layout, was, "read from its property");
        Properties.setValue("layout", Settings.PACKED);
        var lite = new Settings(), premium = new Settings();
        lite.read(false);
        premium.read(true);
        Properties.setValue("layout", 5);
        var wrong = new Settings();
        Properties.setValue("layout", was);
        Test.assertEqual(lite.layout, Settings.PACKED);
        Test.assertEqual(premium.layout, Settings.PACKED);
        Test.assertEqualMessage(wrong.layout, Settings.LARGE, "a value out of range is the default, large");
        Test.assertEqual(SettingsMenu.shown("layout", lite), "Packed");
        Test.assertEqual(SettingsMenu.next("layout", lite), Settings.LARGE);
        return true;
    }

    // The large layout is the default. Its property is declared at 0, which the watch cannot read back,
    // only the value now: make check-settings holds the declaration to it. Here, 0 is the large layout,
    // and a value the setting does not have reads as it.
    (:test)
    function theLargeLayoutIsTheDefault(logger as Test.Logger) as Boolean {
        Test.assertEqual(Settings.LARGE, 0);
        var was = Properties.getValue("layout") as Number;
        Properties.setValue("layout", -1);
        var wrong = new Settings();
        Properties.setValue("layout", was);
        Test.assertEqual(wrong.layout, Settings.LARGE);
        return true;
    }

    (:test)
    function aValueBetweenTwoStepsGoesOnToTheNext(logger as Test.Logger) as Boolean {
        Test.assertEqual(Steps.after(163, 120, 200, 5, false), 165);
        Test.assertEqual(Steps.after(165, 120, 200, 5, false), 170);
        Test.assertEqual(Steps.after(100, 120, 200, 5, false), 120);
        Test.assertEqual(Steps.after(200, 120, 200, 5, false), 120);
        Test.assertEqual(Steps.after(0, 140, 210, 5, true), 140);
        Test.assertEqual(Steps.after(212, 140, 210, 5, true), 0);
        return true;
    }

    (:test)
    function theZonesFollowTheirSource(logger as Test.Logger) as Boolean {
        var settings = new Settings(), profile = [90, 110, 130, 150, 170, 188] as Array<Number>;
        settings.zoneSource = Settings.WATCH_ZONES;
        settings.maxHr = 200;
        Test.assertEqual(settings.zones(profile).toString(), profile.toString());
        settings.zoneSource = Settings.CUSTOM_ZONES;
        Test.assertEqual(settings.zones(profile)[5], 200);
        settings.maxHr = 0;
        Test.assertEqualMessage(settings.zones(profile)[4], Zones.fromMax(188)[4], "the profile's maximum, Garmin's shares");
        return true;
    }

}
