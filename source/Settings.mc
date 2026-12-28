import Toybox.Lang;


// The settings (design/design.md §8), read from the app's properties, each held to its range.
//
// Lite has four of them, wear, layout, warnAt, without a level of the wearer's own, and font; the
// others keep their defaults, fixed. Premium reads them all (readPremium), and declares their properties in
// premium/resources-base.
class Settings {

    // Where the watch is (§5.6).
    enum {
        WRIST,
        STRAP
    }

    // The running screen (§5.4): few things large over three pages, or everything on one.
    enum {
        LARGE,
        PACKED
    }

    enum {
        WATCH_ZONES,
        CUSTOM_ZONES
    }

    // The summary's strip (§5.5).
    enum {
        PER_ZONE,
        TIMELINE,
        BOTH
    }

    enum {
        GENERIC,
        CARDIO
    }

    // The typefaces of the app's own screens (§5.7): Sauuna, or Barlow (Barlow Semi Condensed and
    // Inconsolata).
    enum {
        SAUUNA,
        BARLOW
    }

    // The programs Lite lists: the first five built-in ones, the only ones it has.
    static const LITE_PROGRAMS = [0, 1, 2, 3, 4] as Array<Number>;

    var wear as Number = WRIST;
    var layout as Number = LARGE;
    var zoneSource as Number = WATCH_ZONES;
    var maxHr as Number = 0;            // 0: the profile's
    var warnAt as Number = Zones.WARN_ZONE_5;
    var warnBpm as Number = 165;
    var zoneStrip as Number = PER_ZONE;
    var saunaType as Number = 0;
    var saunaTemp as Number = 85;       // °C, stated
    var recordAs as Number = GENERIC;
    var programs as Array<Number> = LITE_PROGRAMS;  // the built-in programs listed, by index
    var font as Number = SAUUNA;

    function initialize() {
        read(Edition.isPremium());
    }

    // Lite's four settings, and Lite's fixed values for the others; with premium, Premium's read in
    // their place. Lite's Warn at offers off, zone 5 and the max heart rate: a level of the wearer's
    // own reads as the default, as any value out of range does.
    function read(premium as Boolean) as Void {
        wear = PropertyUtils.getChoice("wear", WRIST, 2);
        layout = PropertyUtils.getChoice("layout", LARGE, 2);
        warnAt = PropertyUtils.getChoice("warnAt", Zones.WARN_ZONE_5, 3);
        font = chosenFont();
        zoneSource = WATCH_ZONES;
        maxHr = 0;
        warnBpm = 165;
        zoneStrip = PER_ZONE;
        saunaType = 0;
        saunaTemp = 85;
        recordAs = GENERIC;
        programs = LITE_PROGRAMS;
        if (premium) {
            readPremium();
        }
    }

    (:lite)
    private function readPremium() as Void {
    }

    (:premium)
    private function readPremium() as Void {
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

    // The Font setting alone: what a view that draws needs, read without the rest.
    static function chosenFont() as Number {
        return PropertyUtils.getChoice("font", SAUUNA, 2);
    }

    // Every program switched on. The phone lets more be than the list takes; the first are listed.
    (:premium)
    static function chosen() as Array<Number> {
        var out = [] as Array<Number>;
        for (var i = 0; i < BuiltIns.COUNT; i++) {
            if (PropertyUtils.getBoolean(BuiltIns.PROPERTIES[i], i < LITE_PROGRAMS.size())) {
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
