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
            var key = rows[i][0], was = Properties.getValue(key) as Number;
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
    function aValueOutOfRangeIsTheDefault(logger as Test.Logger) as Boolean {
        var was = Properties.getValue("warnBpm") as Number;
        Properties.setValue("warnBpm", 20);
        Test.assertEqual(new Settings().warnBpm, 165);
        Properties.setValue("warnBpm", was);
        return true;
    }

    (:test)
    function noMoreProgramsThanFitAreListed(logger as Test.Logger) as Boolean {
        var was = [] as Array<Boolean>;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            was.add(Properties.getValue(BuiltIns.PROPERTIES[i]) as Boolean);
            Properties.setValue(BuiltIns.PROPERTIES[i], true);
        }
        var listed = new Settings().programs;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            Properties.setValue(BuiltIns.PROPERTIES[i], was[i]);
        }
        Test.assertEqual(listed.size(), BuiltIns.MOST);
        Test.assertEqual(listed[0], 0);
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
