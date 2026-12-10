import Toybox.Lang;


// The three kinds of step, and what each is called and followed by in Tracker mode.
module Kinds {

    enum {
        HEAT,
        COLD,
        REST
    }

    const COUNT = 3;

    // The program model's words for them (design/design.md §9.1). Null for any other.
    function parse(word as Object?) as Number? {
        if (word instanceof Lang.String) {
            var words = ["heat", "cold", "rest"] as Array<String>;
            for (var i = 0; i < COUNT; i++) {
                if (words[i].equals(word)) {
                    return i;
                }
            }
        }
        return null;
    }

    // Tracker's order: Sauna, Cold, Rest, Sauna (§5.3).
    function next(kind as Number) as Number {
        return (kind + 1) % COUNT;
    }

    // Tracker's phases have no planned length: one turn of the ring is this long, in seconds,
    // until the phase runs over it (§5.4).
    function reference(kind as Number) as Number {
        return kind == COLD ? 180 : 900;
    }

}
