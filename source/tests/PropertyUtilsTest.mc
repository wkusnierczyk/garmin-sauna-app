using Toybox.Test;

import Toybox.Lang;


// These test that resources/properties/properties.xml declares a property at all, more than they
// test the helper: without one they report ERROR, not FAIL, as the app would end.
(:test)
module PropertyUtilsTest {

    (:test)
    function anUnknownPropertyIsTheDefault(logger as Test.Logger) as Boolean {
        Test.assertEqual(PropertyUtils.getPropertyElseDefault("noSuchProperty", 42) as Object, 42);
        return true;
    }

    (:test)
    function aDeclaredPropertyComesBack(logger as Test.Logger) as Boolean {
        var value = PropertyUtils.getPropertyElseDefault("settingsSchema", "the key did not resolve");
        Test.assert(value instanceof Lang.Number);
        return true;
    }

    (:test)
    function aValueOfAnotherTypeIsTheDefault(logger as Test.Logger) as Boolean {
        Test.assertEqual(PropertyUtils.getBoolean("settingsSchema", true), true);
        Test.assertEqual(PropertyUtils.getNumber("settingsSchema", 7, 5, 9), 7);
        return true;
    }

}
