using Toybox.Math;

import Toybox.Lang;


// Angles as Dc.drawArc takes them. It cuts them to whole degrees, and draws a whole circle where the
// two are then equal, so a stretch of less than a degree would paint the whole ring its colour.
module Arcs {

    // The start and the end for a clockwise arc, in Garmin's degrees, anticlockwise from three
    // o'clock, 0 to 359. from and to are clockwise from twelve. Widened to the whole degrees around
    // it, so never empty; the next stretch, drawn over it, starts where it should. Null for a whole
    // circle.
    function whole(from as Numeric, to as Numeric) as [Number, Number]? {
        var a = Math.floor(from).toNumber(), b = Math.ceil(to).toNumber();
        if (b - a >= 360) {
            return null;
        }
        return [garmin(a), garmin(b > a ? b : a + 1)];
    }

    function garmin(clockwise as Number) as Number {
        return ((90 - clockwise) % 360 + 360) % 360;
    }

}
