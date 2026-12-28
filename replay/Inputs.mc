using Toybox.Application;

import Toybox.Lang;


// The replay build's inputs: replay/resources/recording.json, faster than life. A recording is its pace
// and its rows of second, heart rate, watch temperature in tenths of a degree, and motion in milli-g,
// each held until the next row's second; a heart rate of 0 is no signal.
module Inputs {

    var recording as Recording? = null;

    function load() as Recording {
        var r = recording;
        if (r == null) {
            r = new Recording(Application.loadResource(Rez.JsonData.Recording) as Dictionary<String, Object>);
            recording = r;
        }
        return r;
    }

    function sensors() as Sensors {
        return new ReplaySensors(load());
    }

    // The recording starts with the session, however long the menus took.
    function restart(session as Session?) as Void {
        load().restart();
    }

    // And waits while it is paused, so that a pause changes nothing in what comes after it.
    function hold(paused as Boolean) as Void {
        load().held = paused;
    }

    function pace() as Number {
        return load().pace;
    }

}


class Recording {

    var pace as Number;
    private var _rows as Array<Array<Number>>;
    private var _at as Number = 0;
    private var _second as Number = 0;
    var held as Boolean = false;

    function initialize(data as Dictionary<String, Object>) {
        pace = data["pace"] as Number;
        _rows = data["rows"] as Array<Array<Number>>;
    }

    function restart() as Void {
        _at = 0;
        _second = 0;
        held = false;
    }

    // The row for the next second; the last one stays.
    function next() as Array<Number> {
        while (_at + 1 < _rows.size() && _rows[_at + 1][0] <= _second) {
            _at++;
        }
        if (!held) {
            _second++;
        }
        return _rows[_at];
    }

}


class ReplaySensors extends Sensors {

    private var _recording as Recording;
    private var _row as Array<Number>? = null;

    function initialize(recording as Recording) {
        Sensors.initialize();
        _recording = recording;
    }

    function start(wear as Number) as Void {
    }

    function stop() as Void {
    }

    // Read once for each of the app's seconds, so it is what moves the recording on.
    function heartRate(now as Number) as Number? {
        var row = _recording.next();
        _row = row;
        return row[1] > 0 ? row[1] : null;
    }

    function temperature(now as Number) as Float? {
        var row = _row;
        return row != null ? row[2] / 10.0 : null;
    }

}
