import Toybox.Lang;


// A run of zones over time, as the stretches of one zone: the ring of a step, the timeline of a
// session (design/design.md §5.5, §6.4). Zone -1 is no signal.
class History {

    // So that a long session cannot grow it without end.
    static const MOST = 160;

    // When each stretch starts, in seconds, and its zone.
    var starts as Array<Number> = [] as Array<Number>;
    var zones as Array<Number> = [] as Array<Number>;

    function size() as Number {
        return starts.size();
    }

    // The zone from second t on.
    function add(t as Number, zone as Number) as Void {
        var n = zones.size();
        if (n > 0 && zones[n - 1] == zone) {
            return;
        }
        if (n >= MOST) {
            thin();
        }
        starts.add(t);
        zones.add(zone);
    }

    // Gives the shortest stretch's time to the one before it, and joins what then has one zone.
    // The first has none before it, and the last may still be growing.
    private function thin() as Void {
        var shortest = 1;
        for (var i = 2; i < starts.size() - 1; i++) {
            if (starts[i + 1] - starts[i] < starts[shortest + 1] - starts[shortest]) {
                shortest = i;
            }
        }
        remove(shortest);
        if (zones[shortest] == zones[shortest - 1]) {
            remove(shortest);
        }
    }

    private function remove(at as Number) as Void {
        starts = (starts.slice(0, at) as Array<Number>).addAll(starts.slice(at + 1, null));
        zones = (zones.slice(0, at) as Array<Number>).addAll(zones.slice(at + 1, null));
    }

}
