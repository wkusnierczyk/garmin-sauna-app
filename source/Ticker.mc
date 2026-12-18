import Toybox.Lang;


// Whole seconds out of a timer that comes late or early: the session counts real time, not calls.
class Ticker {

    // At most this many seconds are handed out at once, the rest at the next call, so that a long
    // gap is caught up without running past the watchdog.
    static const MOST = 20;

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

    // The whole seconds since the last call, what is left over being kept.
    function due(now as Number) as Number {
        var last = _last;
        _last = now;
        if (last == null) {
            return 0;
        }
        // System.getTimer wraps round after 25 days.
        if (now > last) {
            _owed += now - last;
        }
        var seconds = _owed / 1000;
        if (seconds > MOST) {
            seconds = MOST;
        }
        _owed -= seconds * 1000;
        return seconds;
    }

}
