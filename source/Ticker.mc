import Toybox.Lang;


// Whole seconds out of a timer that comes late or early: the session counts real time, not calls.
// A session played faster than real time (Inputs.pace: the replay, Sauna Demo) counts pace of its
// seconds for each real one, and the app then looks at the clock as often as it plays one.
class Ticker {

    // At most this many seconds are handed out at once, the rest at the next call, so that a long
    // gap is caught up without running past the watchdog.
    static const MOST = 20;

    // How often the app looks at the clock, in ms: once a second, or faster while the warning flashes
    // or a banner is up (Flow.lively). During a faster session, once for each of its seconds, so that
    // each is drawn and a warning that comes and goes between two real seconds is still seen; never
    // more often than FASTEST.
    static const CALM = 1000;
    static const LIVELY = 250;
    static const FASTEST = 50;

    // The session's seconds in each real one.
    var pace as Number = 1;

    private var _last as Number? = null;
    private var _owed as Number = 0;
    private var _held as Number = 0;

    function initialize() {
    }

    // Seconds count from now on.
    function restart(now as Number) as Void {
        _last = now;
        _owed = 0;
    }

    // The session pauses: the part of a second it had run is kept for when it goes on, so that
    // pauses do not eat time.
    function pause() as Void {
        _held = _owed;
    }

    function resume(now as Number) as Void {
        _last = now;
        _owed = _held;
    }

    // The timer's period, as the screen is now.
    static function every(lively as Boolean, running as Boolean, pace as Number) as Number {
        var ms = lively ? LIVELY : CALM;
        if (running && pace > 1) {
            ms = ms / pace;
            if (ms < FASTEST) {
                ms = FASTEST;
            }
        }
        return ms;
    }

    // Plays this many of the session's seconds, each with the sensors' reading for it. The warning's
    // vibration is asked for after each, so that one that comes and goes among them is still felt
    // (DemoTest, aWarningWithinOneRealSecondIsFelt).
    static function play(flow as Flow, sensors as Sensors, count as Number, now as Number) as Void {
        for (var n = count; n > 0; n--) {
            var reading = sensors.heartRate(now);
            flow.second(reading, now);
            flow.pulse(now);
            Probe.second(flow, sensors, reading);
        }
    }

    // The whole seconds since the last call, what is left over being kept.
    function due(now as Number) as Number {
        var last = _last;
        _last = now;
        if (last == null) {
            return 0;
        }
        // System.getTimer wraps round after 25 days.
        if (now > last) {
            _owed += (now - last) * pace;
        }
        var seconds = _owed / 1000;
        if (seconds > MOST) {
            seconds = MOST;
        }
        _owed -= seconds * 1000;
        return seconds;
    }

}
