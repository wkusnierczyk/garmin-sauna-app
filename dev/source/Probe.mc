using Toybox.Application.Properties;
using Toybox.Math;
using Toybox.Sensor;
using Toybox.System;
using Toybox.WatchUi;

import Toybox.Lang;


// The development build's instruments (design/design.md §19, §20.2): what the M0 probes read. Hold UP
// during a session for the measurements page (ProbeView). A line goes to the log every EVERY
// seconds: on a watch into GARMIN/Apps/LOGS/SaunaAppDev.TXT, which make sideload creates, since
// without that file nothing is written.
module Probe {

    const EVERY = 10;
    const HEADER = "# t,raw,smooth,fast,shown,zone,watch_c,motion,draw_ms,battery,free";

    var raw as Number? = null;
    var temperature as Float? = null;

    // How much the acceleration varied over the last second, in milli-g: near nothing for a watch on
    // a bench, always something on a wrist (§5.6).
    var motion as Number? = null;

    var lastDraw as Number = 0;
    var longestDraw as Number = 0;
    var leastFree as Number = 0x7FFFFFFF;
    var smooth as Float = 0.0;
    var fast as Float = 0.0;
    var seconds as Number = 0;

    function start() as Void {
        System.println(HEADER);
        try {
            Sensor.registerSensorDataListener(new Lang.Method(Probe, :onMotion),
                { :period => 1, :accelerometer => { :enabled => true, :sampleRate => 25 } });
        } catch (e) {
            System.println("# no accelerometer: " + e.getErrorMessage());
        }
    }

    function stop() as Void {
        Sensor.unregisterSensorDataListener();
    }

    function onMotion(data as Sensor.SensorData) as Void {
        var a = data.accelerometerData;
        if (a != null) {
            motion = deviation(a.x, a.y, a.z);
        }
    }

    // The standard deviation of the three axes together.
    function deviation(x as Array<Number>, y as Array<Number>, z as Array<Number>) as Number? {
        var axes = [x, y, z] as Array<Array<Number>>, sum = 0.0;
        for (var i = 0; i < 3; i++) {
            var axis = axes[i], n = axis.size(), mean = 0.0;
            if (n == 0) {
                return null;
            }
            for (var k = 0; k < n; k++) {
                mean += axis[k];
            }
            mean /= n;
            for (var k = 0; k < n; k++) {
                sum += (axis[k] - mean) * (axis[k] - mean) / n;
            }
        }
        return Math.round(Math.sqrt(sum)).toNumber();
    }

    function second(flow as Flow, sensors as Sensors, reading as Number?) as Void {
        raw = reading;
        temperature = sensors.temperature(System.getTimer());
        smooth = flow.heart.smooth.toFloat();
        fast = flow.heart.fast.toFloat();
        var free = System.getSystemStats().freeMemory;
        if (free < leastFree) {
            leastFree = free;
        }
        seconds++;
        if (seconds % EVERY == 0) {
            var session = flow.session;
            System.println(line([session != null ? session.total : -1, raw, smooth, fast, flow.heart.shown, flow.heart.zoneNow(),
                temperature, motion, longestDraw, System.getSystemStats().battery, leastFree] as Array<Number or Float or Null>));
            longestDraw = 0;
        }
    }

    function line(values as Array<Number or Float or Null>) as String {
        var out = "";
        for (var i = 0; i < values.size(); i++) {
            out += (i > 0 ? "," : "") + text(values[i]);
        }
        return out;
    }

    function text(value as Number or Float or Null) as String {
        if (value == null) {
            return "";
        }
        return value instanceof Lang.Float ? value.format("%.1f") : value.toString();
    }

    function drawn(ms as Number) as Void {
        lastDraw = ms;
        if (ms > longestDraw) {
            longestDraw = ms;
        }
    }

    // Each button, tap and swipe as it arrives, with the time in ms and the key's number, -1 for
    // none: which events a watch sends for a press, a hold or water on the screen is for M0 to see.
    function event(name as String, key as Number) as Void {
        System.println("# " + System.getTimer() + " " + name + " " + key);
    }

    function open() as Void {
        WatchUi.pushView(new ProbeView(), new ProbeDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }

    // The edition switch, in the settings menu on the watch, where a sideloaded build has its only
    // settings: Lite, which records nothing, or Premium. It can be changed only before a session.
    const SWITCH = "devPremium";

    function menu(menu as WatchUi.Menu2) as Void {
        menu.addItem(new WatchUi.MenuItem("Dev: edition", Edition.isPremium() ? "Premium" : "Lite", SWITCH, null));
    }

    function select(item as WatchUi.MenuItem, app as App) as Boolean {
        if (!(item.getId() as String).equals(SWITCH)) {
            return false;
        }
        Properties.setValue(SWITCH, !Edition.isPremium());
        app.onEditionChanged();
        // The menu's rows are the edition's.
        WatchUi.switchToView(new SettingsView(), new SettingsDelegate(app), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

}
