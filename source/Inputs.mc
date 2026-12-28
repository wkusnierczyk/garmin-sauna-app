import Toybox.Lang;


// Where the app's readings come from, and how fast its seconds pass: the watch's sensors, in real
// time. The replay build (replay.jungle) leaves this module out and has one of its own, and so does
// Sauna Demo (demo.jungle).
(:live)
module Inputs {

    function sensors() as Sensors {
        return new Sensors();
    }

    // A session starts.
    function restart(session as Session?) as Void {
    }

    // It is paused, or goes on.
    function hold(paused as Boolean) as Void {
    }

    // How many of the session's seconds each real one counts for.
    function pace() as Number {
        return 1;
    }

}
