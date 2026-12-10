using Toybox.Application;

import Toybox.Lang;


// One step of a program (design/design.md §9.2). tempC is the stated temperature of the room or the
// water, null where there is none.
class Step {

    var kind as Number;
    var seconds as Number;
    var round as Number;
    var label as String;
    var detail as String;
    var tempC as Number?;

    function initialize(kind as Number, seconds as Number, round as Number, label as String, detail as String, tempC as Number?) {
        self.kind = kind;
        self.seconds = seconds;
        self.round = round;
        self.label = label;
        self.detail = detail;
        self.tempC = tempC;
    }

}


// A program as the watch holds it, read from its compact form.
class Program {

    var id as String;
    var rev as Number;
    var name as String;
    var steps as Array<Step>;
    var rounds as Number = 0;
    var total as Number = 0;

    function initialize(id as String, rev as Number, name as String, steps as Array<Step>) {
        self.id = id;
        self.rev = rev;
        self.name = name;
        self.steps = steps;
        for (var i = 0; i < steps.size(); i++) {
            total += steps[i].seconds;
            if (steps[i].round > rounds) {
                rounds = steps[i].round;
            }
        }
    }

    // A built-in program, from its resource.
    static function load(index as Number) as Program? {
        return parse(Application.loadResource(BuiltIns.resource(index)) as Object?);
    }

    // Null for anything that is not a program: the same form is to come over the network (§12.2).
    static function parse(data as Object?) as Program? {
        if (!(data instanceof Lang.Dictionary)) {
            return null;
        }
        var id = data["id"], rev = data["rev"], name = data["name"], rows = data["steps"];
        if (!(id instanceof Lang.String && rev instanceof Lang.Number && name instanceof Lang.String
                && rows instanceof Lang.Array) || rows.size() == 0) {
            return null;
        }
        var steps = [] as Array<Step>;
        for (var i = 0; i < rows.size(); i++) {
            var step = parseStep(rows[i] as Object?);
            if (step == null) {
                return null;
            }
            steps.add(step);
        }
        return new Program(id, rev, name, steps);
    }

    private static function parseStep(row as Object?) as Step? {
        if (!(row instanceof Lang.Array) || row.size() < 5) {
            return null;
        }
        var kind = Kinds.parse(row[0] as Object?);
        var seconds = row[1], round = row[2], label = row[3], detail = row[4];
        var tempC = row.size() > 5 ? row[5] : null;
        if (kind == null || !(seconds instanceof Lang.Number) || seconds <= 0 || !(round instanceof Lang.Number)
                || !(label instanceof Lang.String) || !(detail instanceof Lang.String)) {
            return null;
        }
        return new Step(kind, seconds, round, label, detail, tempC instanceof Lang.Number ? tempC : null);
    }

}
