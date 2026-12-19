using Toybox.Math;

import Toybox.Lang;


// A session as it runs (design/design.md §5.3): where it is, and what it has added up. It knows
// nothing of the screen, the sensors or the recording. tick() moves it on by a second and advance()
// to the next step or phase; each says what happened.
class Session {

    // What a tick or an advance did, added together.
    enum {
        NOTHING = 0,
        MOVED = 1,          // on to another step or phase
        COMPLETED = 2,      // the program's last step ended
        WARNING_ON = 4,
        WARNING_OFF = 8,
        LAP = 16            // with MOVED: a lap ended. Not where the step was left in its first second.
    }

    // Null in Tracker mode.
    var program as Program?;

    var index as Number = 0;            // the program's step
    var kind as Number = Kinds.HEAT;
    var lap as Number = 1;
    var stepTime as Number = 0;
    var total as Number = 0;
    var complete as Boolean = false;

    // Seconds in heat, cold and rest, and in zones 0 to 5.
    var kindTimes as Array<Number> = [0, 0, 0] as Array<Number>;
    var zoneTimes as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;

    // The zones over this step or phase, for the ring.
    var ring as History = new History();

    // Premium's: the zones over the session, and when each lap ended, for the summary's timeline
    // (§5.5), which only Premium draws. Lite keeps neither.
    (:premium)
    var timeline as History = new History();
    (:premium)
    var marks as Array<Number> = [] as Array<Number>;

    // Rounds with heat in them (Program), or heat laps (Tracker), that have ended.
    var rounds as Number = 0;

    var heartMost as Number = 0;
    private var _heartSum as Number = 0;
    private var _heartTime as Number = 0;

    var warning as Boolean = false;
    var warnings as Number = 0;
    var warningTime as Number = 0;

    function initialize(program as Program?) {
        self.program = program;
        if (program != null) {
            kind = program.steps[0].kind;
        }
    }

    function step() as Step? {
        var p = program;
        return p != null ? p.steps[index] : null;
    }

    // What follows this step: null after a program's last one, and in Tracker mode.
    function nextStep() as Step? {
        var p = program;
        return (p != null && index + 1 < p.steps.size()) ? p.steps[index + 1] : null;
    }

    // How long one turn of the ring is: the planned step, or in Tracker mode the phase's reference
    // length until the phase runs over it (§5.4).
    function turn() as Number {
        var s = step();
        if (s != null) {
            return s.seconds;
        }
        var reference = Kinds.reference(kind);
        return stepTime > reference ? stepTime : reference;
    }

    function heartMean() as Number {
        return _heartTime > 0 ? Math.round(_heartSum.toDouble() / _heartTime).toNumber() : 0;
    }

    // One second, with the heart rate already sampled for it. warnAt is the heart rate the warning
    // starts at, null for none.
    function tick(heart as HeartRate, warnAt as Number?) as Number {
        if (complete) {
            return NOTHING;
        }
        var zone = heart.zoneNow();
        ring.add(stepTime, zone);
        keep(zone);
        stepTime++;
        total++;
        kindTimes[kind]++;
        if (zone >= 0) {
            zoneTimes[zone]++;
            _heartSum += heart.shown;
            _heartTime++;
            if (heart.shown > heartMost) {
                heartMost = heart.shown;
            }
        }
        var events = warn(heart, zone >= 0 ? warnAt : null);
        var s = step();
        if (s != null && stepTime >= s.seconds) {
            events |= advance();
        }
        return events;
    }

    // On at the level, off HOLD below it; a lost signal ends it (§7.1).
    private function warn(heart as HeartRate, level as Number?) as Number {
        var events = NOTHING;
        if (!warning && level != null && heart.fast >= level) {
            warning = true;
            warnings++;
            events = WARNING_ON;
        } else if (warning && (level == null || heart.fast < level - HeartRate.HOLD)) {
            warning = false;
            events = WARNING_OFF;
        }
        if (warning) {
            warningTime++;
        }
        return events;
    }

    // To the next step or phase: at the end of a planned step, or when BACK is pressed.
    function advance() as Number {
        if (complete) {
            return NOTHING;
        }
        var ended = endLap() ? LAP : NOTHING;
        var p = program;
        if (p == null) {
            kind = Kinds.next(kind);
            lap++;
        } else if (index + 1 < p.steps.size()) {
            index++;
            kind = p.steps[index].kind;
        } else {
            complete = true;
            return COMPLETED;
        }
        stepTime = 0;
        ring = new History();
        return MOVED | ended;
    }

    // Whether there was one: a step or phase left in its first second leaves no lap, here or in the
    // recording.
    private function endLap() as Boolean {
        if (stepTime == 0) {
            return false;
        }
        mark();
        if (kind == Kinds.HEAT) {
            var s = step();
            rounds = s == null ? rounds + 1 : (s.round > rounds ? s.round : rounds);
        }
        return true;
    }

    (:lite)
    private function keep(zone as Number) as Void {
    }

    (:lite)
    private function mark() as Void {
    }

    (:premium)
    private function keep(zone as Number) as Void {
        timeline.add(total, zone);
    }

    (:premium)
    private function mark() as Void {
        marks.add(total);
    }

    // Stops for good, before the session is saved: the lap under way ends here.
    function finish() as Void {
        if (!complete) {
            endLap();
            complete = true;
        }
        warning = false;
    }

}
