using Toybox.Math;

import Toybox.Lang;


// The five heart rate zones (design/design.md §6.2), as six numbers: the lower cutoff of each, then
// the maximum heart rate. Below the first is zone 0.
module Zones {

    // Garmin's default cutoffs, as shares of the maximum heart rate. Doubles, and rounded as the
    // simulator rounds them.
    const SHARES = [0.5d, 0.6d, 0.7d, 0.8d, 0.9d] as Array<Double>;

    // Without a profile to ask.
    const DEFAULT_MAX = 190;

    // Where the heart rate warning starts (§7.1), in the setting's order.
    enum {
        WARN_OFF,
        WARN_ZONE_5,
        WARN_MAX,
        WARN_CUSTOM
    }

    function fromMax(most as Number) as Array<Number> {
        var out = new [6] as Array<Number>;
        for (var i = 0; i < 5; i++) {
            out[i] = Math.round(SHARES[i] * most).toNumber();
        }
        out[5] = most;
        return out;
    }

    // The wearer's own, as UserProfile.getHeartRateZones gives them: zone 1's minimum, then the
    // maximum of each zone, where the next one starts. Garmin's default where they are no use.
    function fromProfile(given as Array<Number>?) as Array<Number> {
        if (given == null || given.size() != 6 || given[0] <= 0) {
            return fromMax(DEFAULT_MAX);
        }
        for (var i = 1; i < 6; i++) {
            if (given[i] <= given[i - 1]) {
                return fromMax(DEFAULT_MAX);
            }
        }
        return given;
    }

    function of(rate as Number, zones as Array<Number>) as Number {
        var zone = 0;
        while (zone < 5 && rate >= zones[zone]) {
            zone++;
        }
        return zone;
    }

    // The heart rate the warning starts at, or null for none.
    function warning(mode as Number, zones as Array<Number>, custom as Number) as Number? {
        if (mode == WARN_ZONE_5) {
            return zones[4];
        }
        if (mode == WARN_MAX) {
            return zones[5];
        }
        return mode == WARN_CUSTOM ? custom : null;
    }

}
