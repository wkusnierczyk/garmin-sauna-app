using Toybox.Application.Properties;

import Toybox.Lang;


// Reads a setting as the type and range it must have: anything else, a missing key included, is the
// default. The catch is for a key no resource declares; with no property table at all the call ends
// the app past any catch, which resources/properties/properties.xml's settingsSchema prevents.
module PropertyUtils {

    function getPropertyElseDefault(
        propertyName as String,
        defaultValue as Properties.ValueType
    ) as Properties.ValueType {
        try {
            var value = Properties.getValue(propertyName);
            return (value != null) ? value : defaultValue;
        } catch (_) {
            return defaultValue;
        }
    }

    function getBoolean(propertyName as String, defaultValue as Boolean) as Boolean {
        var value = getPropertyElseDefault(propertyName, defaultValue);
        return (value instanceof Lang.Boolean) ? value : defaultValue;
    }

    // A list setting, 0 to count - 1.
    function getChoice(propertyName as String, defaultValue as Number, count as Number) as Number {
        return getNumber(propertyName, defaultValue, 0, count - 1);
    }

    function getNumber(propertyName as String, defaultValue as Number, least as Number, most as Number) as Number {
        var value = getPropertyElseDefault(propertyName, defaultValue);
        return (value instanceof Lang.Number && value >= least && value <= most) ? value : defaultValue;
    }

}
