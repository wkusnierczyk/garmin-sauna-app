using Toybox.Application.Properties;
using Toybox.Test;

import Toybox.Lang;


// Premium's settings, read as Premium reads them, whichever edition the development build's switch
// is on.
(:test)
module PremiumSettingsTest {

    (:test)
    function aValueOutOfRangeIsTheDefault(logger as Test.Logger) as Boolean {
        var was = Properties.getValue("warnBpm") as Number;
        Properties.setValue("warnBpm", 20);
        var settings = new Settings();
        settings.read(true);
        Test.assertEqual(settings.warnBpm, 165);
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
        var settings = new Settings();
        settings.read(true);
        var listed = settings.programs;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            Properties.setValue(BuiltIns.PROPERTIES[i], was[i]);
        }
        Test.assertEqual(listed.size(), BuiltIns.MOST);
        Test.assertEqual(listed[0], 0);
        return true;
    }

    // Read as Lite, as the development build does when its switch is on Lite, Premium's settings
    // keep their defaults whatever is stored.
    (:test)
    function liteReadsNoneOfPremiumsSettings(logger as Test.Logger) as Boolean {
        var stored = {
            "zoneSource" => 1, "maxHr" => 180, "warnBpm" => 150, "zoneStrip" => 2,
            "defaultSaunaType" => 2, "defaultSaunaTemp" => 95, "recordAs" => 1,
            "showSteamAndPlunge" => true, "showClassicFinnish" => false
        } as Dictionary<String, Number or Boolean>;
        var keys = stored.keys(), was = {} as Dictionary<String, Properties.ValueType>;
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i] as String;
            was[key] = Properties.getValue(key);
            Properties.setValue(key, stored[key] as Number or Boolean);
        }
        var lite = new Settings(), premium = new Settings();
        lite.read(false);
        premium.read(true);
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i] as String;
            Properties.setValue(key, was[key] as Number or Boolean);
        }
        Test.assertEqual(lite.zoneSource, Settings.WATCH_ZONES);
        Test.assertEqual(lite.maxHr, 0);
        Test.assertEqual(lite.warnBpm, 165);
        Test.assertEqual(lite.zoneStrip, Settings.PER_ZONE);
        Test.assertEqual(lite.saunaType, 0);
        Test.assertEqual(lite.saunaTemp, 85);
        Test.assertEqual(lite.recordAs, Settings.GENERIC);
        Test.assertEqual(lite.programs.toString(), [0, 1, 2, 3, 4].toString());
        Test.assertMessage(premium.recordAs == Settings.CARDIO && premium.zoneStrip == Settings.BOTH, "the values were stored");
        Test.assertEqual(premium.programs.toString(), [1, 2, 3, 4, 5].toString());
        return true;
    }

    (:test)
    function premiumHasAWarningLevelOfYourOwn(logger as Test.Logger) as Boolean {
        var was = Properties.getValue("warnAt") as Number;
        Properties.setValue("warnAt", Zones.WARN_CUSTOM);
        var settings = new Settings();
        settings.read(true);
        Properties.setValue("warnAt", was);
        Test.assertEqual(settings.warnAt, Zones.WARN_CUSTOM);
        return true;
    }

}
