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
