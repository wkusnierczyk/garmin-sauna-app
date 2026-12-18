using Toybox.Application;

import Toybox.Lang;


// The app's colours, by name. resources/palette holds them, and resources-mip/palette those for the
// 64-colour screens, which the build puts in its place (monkey.jungle).
class Palette {

    var text as Number, dim as Number, faint as Number, selected as Number, dimOnSelected as Number;
    var track as Number, good as Number, bad as Number, flash as Number, panel as Number, back as Number;

    // By kind of step, and by zone, 0 being below zone 1.
    var kinds as Array<Number>;
    var zones as Array<Number>;

    private var _table as Dictionary<String, String>;

    function initialize() {
        _table = Application.loadResource(Rez.JsonData.Palette) as Dictionary<String, String>;
        text = named("text");
        dim = named("dim");
        faint = named("faint");
        selected = named("selected");
        dimOnSelected = named("dimOnSelected");
        track = named("track");
        good = named("good");
        bad = named("bad");
        flash = named("flash");
        panel = named("panel");
        back = named("back");
        kinds = [named("heat"), named("cold"), named("rest")] as Array<Number>;
        zones = [named("below"), named("zone1"), named("zone2"), named("zone3"), named("zone4"), named("zone5")] as Array<Number>;
        _table = {} as Dictionary<String, String>;
    }

    private function named(name as String) as Number {
        var value = (_table[name] as String).toNumberWithBase(16);
        return value != null ? value : 0xFFFFFF;
    }

    // A zone's stretch of the ring or a strip: no signal is faint.
    function ring(zone as Number) as Number {
        return zone < 0 ? faint : zones[zone];
    }

    // A zone's number: below zone 1 is plain text.
    function rate(zone as Number) as Number {
        return zone < 0 ? dim : (zone == 0 ? text : zones[zone]);
    }

    // A colour a share of the way up from black, for what the simulator draws half transparent
    // over it. In the palette's own steps on a 64-colour screen, where the rest snaps to them.
    static function faded(colour as Number, share as Float) as Number {
        var r = ((colour >> 16 & 0xFF) * share).toNumber();
        var g = ((colour >> 8 & 0xFF) * share).toNumber();
        var b = ((colour & 0xFF) * share).toNumber();
        return r << 16 | g << 8 | b;
    }

}
