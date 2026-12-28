import Toybox.Lang;


// Sauna Demo's sensors, in the place of source/Sensors.mc, which is (:nodemo): it reads none, and
// asks for no permission to (manifest-demo.xml). The heart rate is Body's, through Inputs, and the
// zones are the made-up person's, not the wearer's. It has no temperature: only the recording and the
// development build's probe read one, and the demo has neither.
class Sensors {

    function initialize() {
    }

    function start(wear as Number) as Void {
    }

    function stop() as Void {
    }

    // Asked once for each of the app's seconds, so it is what moves the person on.
    function heartRate(now as Number) as Number? {
        return Inputs.beat();
    }

    function temperature(now as Number) as Float? {
        return null;
    }

    // The person's zones, as Garmin Connect would give them for a maximum of 175, the simulator's.
    static function profileZones() as Array<Number>? {
        return Zones.fromMax(Body.MOST);
    }

}
