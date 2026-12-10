using Toybox.Math;

import Toybox.Lang;


// The heart rate between the sensor and the screen (design/design.md §6.1), fed once a second.
//
//   sensor -> smoothed (6 s) -> displayed whole number -> displayed zone
//          -> fast estimate (2 s) -> the warning
class HeartRate {

    // The share of the way to a new reading each estimate moves in a second: 1 - e^(-1/6) and
    // 1 - e^(-1/2).
    static const SMOOTH = 0.15351827510938595d;
    static const FAST = 0.3934693402873666d;

    // The displayed number moves only when the smoothed one is this far from it.
    static const STEP = 0.8d;

    // The displayed zone, and the warning, let go this far below where they start.
    static const HOLD = 2;

    // With no reading for longer than this many seconds, the signal is lost.
    static const PATIENCE = 4;

    var zones as Array<Number>;

    // The displayed heart rate and its zone; meaningless without a signal.
    var shown as Number = 0;
    var zone as Number = 0;
    var fast as Double = 0.0d;
    var smooth as Double = 0.0d;

    var signal as Boolean = false;
    private var _missed as Number = 0;

    function initialize(zones as Array<Number>) {
        self.zones = zones;
    }

    // New cutoffs, after a change of the settings.
    function setZones(zones as Array<Number>) as Void {
        self.zones = zones;
        zone = Zones.of(shown, zones);
    }

    // One second's reading, or null when the sensor had none. After a lost signal it starts from
    // the new reading: the old estimate says nothing about now.
    function sample(reading as Number?) as Void {
        if (reading == null || reading <= 0) {
            _missed++;
            if (_missed > PATIENCE) {
                signal = false;
            }
            return;
        }
        _missed = 0;
        if (!signal) {
            signal = true;
            smooth = reading.toDouble();
            fast = smooth;
            shown = reading;
            zone = Zones.of(shown, zones);
            return;
        }
        smooth += (reading - smooth) * SMOOTH;
        fast += (reading - fast) * FAST;
        if ((smooth - shown).abs() >= STEP) {
            shown = Math.round(smooth).toNumber();
        }
        var now = Zones.of(shown, zones);
        if (zone > 0 && now < zone && shown >= zones[zone - 1] - HOLD) {
            now = zone;
        }
        zone = now;
    }

    // The displayed zone, -1 without a signal.
    function zoneNow() as Number {
        return signal ? zone : -1;
    }

}
