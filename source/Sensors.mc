using Toybox.Sensor;
using Toybox.UserProfile;

import Toybox.Lang;


// What the watch measures, and what it knows of the wearer.
class Sensors {

    private var _info as Sensor.Info? = null;

    function initialize() {
    }

    // On the wrist, the watch's own sensor or a strap, whichever the system prefers; off it, the
    // strap alone, since the watch's own would read the bench (design/design.md §5.6).
    function start(wear as Number) as Void {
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
        _info = null;
    }

    function onSensor(info as Sensor.Info) as Void {
        _info = info;
    }

    // Beats a minute, null without a reading.
    function heartRate() as Number? {
        var info = _info;
        return info != null ? info.heartRate : null;
    }

    // The watch's internal temperature, °C: neither the skin's nor the air's (§18).
    function temperature() as Float? {
        var info = _info;
        return info != null ? info.temperature : null;
    }

    // The wearer's own zones, as Garmin Connect has them.
    static function profileZones() as Array<Number>? {
        return UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
    }

}
