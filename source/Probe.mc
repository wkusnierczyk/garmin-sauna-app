import Toybox.Lang;


// Where the development build measures (dev/source/Probe.mc). In a store build it does nothing.
(:store)
module Probe {

    function start() as Void {
    }

    function stop() as Void {
    }

    // A second of the session, or of the screens before it, was dealt with; the sensor had this
    // heart rate for it.
    function second(flow as Flow, sensors as Sensors, reading as Number?) as Void {
    }

    // A screen took this many ms to draw.
    function drawn(ms as Number) as Void {
    }

    // An input event arrived, under the name the system calls it by.
    function event(name as String, key as Number) as Void {
    }

    // UP held during a session.
    function open() as Void {
    }

}
