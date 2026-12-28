import Toybox.Lang;


// Sauna Demo's inputs, in the sensors' place (source/Inputs.mc is (:live), which demo.jungle leaves
// out): the made-up person of Body, and seconds 20 times as fast as real ones, the simulator's
// DEMO_SPEED, so that a program of 77 minutes passes in about four. The step page and the banner keep
// to real time, as the simulator's do.
module Inputs {

    const PACE = 20;

    // Set on first use, never at load: a module variable made by a function of its own module fails
    // when the app starts (playbook, reference/build.md).
    var body as Body? = null;

    // The session under way, from its start; held while it is paused or after it.
    var session as Session? = null;
    var held as Boolean = false;

    function load() as Body {
        var b = body;
        if (b == null) {
            b = new Body();
            body = b;
        }
        return b;
    }

    function sensors() as Sensors {
        return new Sensors();
    }

    // The person goes into the session's first step.
    function restart(started as Session?) as Void {
        session = started;
        held = false;
    }

    function hold(paused as Boolean) as Void {
        held = paused;
    }

    function pace() as Number {
        return PACE;
    }

    // The heart rate for the next of the app's seconds, which it asks for once each: a second of the
    // session's step while one is under way; otherwise, as in the simulator, the person rests in real
    // time, a twentieth of a second at each.
    function beat() as Number {
        var b = load(), s = session;
        if (s != null && !held && !s.complete) {
            var step = s.step();
            // The second about to be counted: the simulator moves its clock before its heart.
            b.tick(1.0, s.kind, s.stepTime + 1, step != null ? step.label : "");
        } else {
            b.tick(1.0 / PACE, null, 0, "");
        }
        return b.reading();
    }

}
