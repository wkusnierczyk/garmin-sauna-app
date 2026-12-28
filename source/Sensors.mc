using Toybox.Sensor;
using Toybox.System;
using Toybox.UserProfile;

import Toybox.Lang;


// What the watch measures, and what it knows of the wearer. Sauna Demo, which reads no sensor and asks
// for no permission to, has a model of its own in this one's place (demo/source/Sensors.mc).
(:nodemo)
class Sensors {

    // A reading older than this is none, in ms: the events stop while the system has the app
    // hidden, and a heart rate that no longer comes must not stay on as if it did.
    static const FRESH = 2500;

    private var _rate as Number? = null;
    private var _temperature as Float? = null;
    private var _at as Number? = null;

    function initialize() {
    }

    // On the wrist, the watch's own sensor or a strap, whichever the system prefers; off it, the
    // strap alone, since the watch's own would read the bench (design/design.md §5.6).
    function start(wear as Number) as Void {
        _at = null;
        if (wear == Settings.STRAP) {
            Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE] as Array<Sensor.SensorType>);
            Sensor.disableSensorType(Sensor.SENSOR_ONBOARD_HEARTRATE);
        } else {
            Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE, Sensor.SENSOR_ONBOARD_HEARTRATE] as Array<Sensor.SensorType>);
        }
        Sensor.enableSensorEvents(method(:onSensor));
    }

    function stop() as Void {
        Sensor.enableSensorEvents(null);
        Sensor.setEnabledSensors([] as Array<Sensor.SensorType>);
        _at = null;
    }

    function onSensor(info as Sensor.Info) as Void {
        take(info.heartRate, info.temperature, System.getTimer());
    }

    function take(rate as Number?, temperature as Float?, now as Number) as Void {
        _rate = rate;
        _temperature = temperature;
        _at = now;
    }

    private function fresh(now as Number) as Boolean {
        var at = _at;
        return at != null && now - at >= 0 && now - at < FRESH;
    }

    // Beats a minute, null without a reading.
    function heartRate(now as Number) as Number? {
        return fresh(now) ? _rate : null;
    }

    // The watch's internal temperature, °C: neither the skin's nor the air's (§18).
    function temperature(now as Number) as Float? {
        return fresh(now) ? _temperature : null;
    }

    // The wearer's own zones, as Garmin Connect has them.
    static function profileZones() as Array<Number>? {
        return UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
    }

}
