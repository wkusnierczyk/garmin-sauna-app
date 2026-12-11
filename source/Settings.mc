import Toybox.Lang;


// The settings (design/design.md §8), read from the app's properties, each held to its range.
class Settings {

    // Where the watch is (§5.6).
    enum {
        WRIST,
        STRAP
    }

    enum {
        WATCH_ZONES,
        CUSTOM_ZONES
    }

    // The saved summary's strip (§5.5).
    enum {
        PER_ZONE,
        TIMELINE,
        BOTH
    }

    enum {
        GENERIC,
        CARDIO
    }

    var wear as Number;
    var zoneSource as Number;
    var maxHr as Number;            // 0: the profile's
    var warnAt as Number;           // Zones.WARN_*
    var warnBpm as Number;
    var zoneStrip as Number;
    var saunaType as Number;
    var saunaTemp as Number;        // °C, stated
    var recordAs as Number;
    var programs as Array<Number>;  // the built-in programs listed, by index

    function initialize() {
        wear = PropertyUtils.getChoice("wear", WRIST, 2);
        zoneSource = PropertyUtils.getChoice("zoneSource", WATCH_ZONES, 2);
        maxHr = PropertyUtils.getNumber("maxHr", 0, 120, 220);
        warnAt = PropertyUtils.getChoice("warnAt", Zones.WARN_ZONE_5, 4);
        warnBpm = PropertyUtils.getNumber("warnBpm", 165, 100, 220);
        zoneStrip = PropertyUtils.getChoice("zoneStrip", PER_ZONE, 3);
        saunaType = PropertyUtils.getChoice("defaultSaunaType", 0, 4);
        saunaTemp = PropertyUtils.getNumber("defaultSaunaTemp", 85, 30, 120);
        recordAs = PropertyUtils.getChoice("recordAs", GENERIC, 2);
        programs = chosen();
        if (programs.size() > BuiltIns.MOST) {
            programs = programs.slice(0, BuiltIns.MOST) as Array<Number>;
        }
    }

    // Every program switched on. The phone lets more be than the list takes; the first are listed.
    static function chosen() as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            if (PropertyUtils.getBoolean(BuiltIns.PROPERTIES[i], i < 5)) {
                out.add(i);
            }
        }
        return out;
    }

    // The zones: the profile's, or the default shares of a maximum the wearer gave.
    function zones(profile as Array<Number>?) as Array<Number> {
        if (zoneSource == CUSTOM_ZONES) {
            return Zones.fromMax(maxHr > 0 ? maxHr : Zones.fromProfile(profile)[5]);
        }
        return Zones.fromProfile(profile);
    }

}
