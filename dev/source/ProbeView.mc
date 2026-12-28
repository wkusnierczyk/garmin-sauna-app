using Toybox.Graphics;
using Toybox.System;
using Toybox.WatchUi;

import Toybox.Lang;


// Every figure of the probes on one screen, for the owner to photograph: the log may not be there
// to read (playbook, testing.md). The session goes on behind it.
class ProbeView extends WatchUi.View {

    private var _canvas as Canvas? = null;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _canvas = new Canvas(dc.getWidth(), Settings.chosenFont());
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var c = _canvas;
        if (c == null) {
            return;
        }
        c.use(Settings.chosenFont());
        var stats = System.getSystemStats();
        var labels = ["HR raw", "HR smooth, fast", "Inside watch °C", "Motion mg", "Drawing ms", "Battery %", "Memory used KB", "Least free KB"] as Array<String>;
        var values = [
            Probe.text(Probe.raw),
            Probe.text(Probe.smooth) + " " + Probe.text(Probe.fast),
            Probe.text(Probe.temperature),
            Probe.text(Probe.motion),
            Probe.lastDraw + " / " + Probe.longestDraw,
            Probe.text(stats.battery),
            (stats.usedMemory / 1024).toString(),
            (Probe.leastFree / 1024).toString()
        ] as Array<String>;
        c.begin(dc);
        c.centred("MEASUREMENTS", 60, Canvas.SMALL, c.palette.kinds[Kinds.HEAT]);
        for (var i = 0; i < labels.size(); i++) {
            var y = 104 + i * 36;
            c.left(labels[i], 84, y, Canvas.SMALL, c.palette.dim);
            c.right(values[i], 370, y, Canvas.SMALL, c.palette.text);
        }
        c.end();
    }

}


class ProbeDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

}
