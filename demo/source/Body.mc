using Toybox.Math;
using Toybox.System;

import Toybox.Lang;


// The made-up person Sauna Demo reads in the sensors' place: the watch simulator's model
// (design/simulations/watch.html, tickHR and sensorTick), of a heart that warms in the heat, takes a
// shock in the cold and settles in the rest, sampled with noise. The person is the simulator's: a
// resting heart rate of 62, a maximum of 175, and the typical response to heat (its RESPONSE).
class Body {

    static const REST = 62;
    static const MOST = 175;

    // The typical response: the plateau in the heat, as a share of the reserve (the maximum less the
    // resting rate), and how fast the heart climbs to it, in s. An infrared or steam room warms less.
    static const GAIN = 0.65;
    static const CLIMB = 420.0;
    static const INFRARED = 0.55;
    static const STEAM = 0.76;

    // The cold shock: this far above the resting rate in the first seconds, then less.
    static const SHOCK = 46;
    static const SHOCK_SECONDS = 25;

    // The heart, before the sensor's noise, in beats a minute: the simulator's starting value.
    var rate as Float = 64.0;

    // The temperature inside the watch, °C. The simulator draws none, and nothing on the demo's
    // screens shows it: a first-order model of the same kind, warming in the heat and cooling in the
    // cold, so that what reads it reads a temperature.
    var temperature as Float = 33.0;

    function initialize() {
        // Another noise at every start, as the simulator's.
        Math.srand(System.getTimer());
    }

    // Moves the body on by this many seconds, in a step of this kind and label, `into` seconds into
    // it; kind null for no session under way.
    function tick(seconds as Float, kind as Number?, into as Number, label as String) as Void {
        var target = REST + 2.0, tau = 60.0, warm = 33.0;
        if (kind == Kinds.HEAT) {
            var room = label.equals("Infrared") ? INFRARED : (label.equals("Steam") ? STEAM : 1.0);
            target = REST + (MOST - REST) * GAIN * room * (1 - decay(into, CLIMB));
            tau = 30.0;
            warm = 44.0;
        } else if (kind == Kinds.COLD) {
            var shock = into < SHOCK_SECONDS;
            target = REST + (shock ? SHOCK : 8.0);
            tau = shock ? 6.0 : 15.0;
            warm = 24.0;
        } else if (kind == Kinds.REST) {
            target = REST + 4.0;
            tau = 70.0;
        }
        rate += (target - rate) * (1 - decay(seconds, tau));
        temperature += (warm - temperature) * (1 - decay(seconds, 240.0));
    }

    // e^(-t / tau): Toybox.Math has no exp.
    private static function decay(t as Numeric, tau as Float) as Float {
        return Math.pow(Math.E, -t / tau).toFloat();
    }

    // What the sensor reads of the heart: it, with the simulator's noise, a sum of three uniform draws
    // about nothing, of a few beats at most.
    function reading() as Number {
        var noise = (uniform() + uniform() + uniform() - 1.5) * 2.2;
        return Math.round(rate + noise).toNumber();
    }

    // In [0, 1).
    private static function uniform() as Float {
        return Math.rand() / 2147483648.0;
    }

}
