import Toybox.Lang;


// Seconds as text.
module Clock {

    // 12:34, or 1:02:03 from an hour on: the timers and the totals.
    function full(seconds as Number) as String {
        var s = seconds < 0 ? 0 : seconds;
        var h = s / 3600, m = s % 3600 / 60;
        if (h > 0) {
            return h + ":" + m.format("%02d") + ":" + (s % 60).format("%02d");
        }
        return m + ":" + (s % 60).format("%02d");
    }

    // A step's length: 12′, or 1:30 when it is no whole number of minutes.
    function brief(seconds as Number) as String {
        var s = seconds % 60;
        return s == 0 ? (seconds / 60) + "′" : (seconds / 60) + ":" + s.format("%02d");
    }

    // Whole minutes, halves up.
    function minutes(seconds as Number) as Number {
        return (seconds + 30) / 60;
    }

}
