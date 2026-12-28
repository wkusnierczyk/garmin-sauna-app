using Toybox.Activity;
using Toybox.ActivityRecording;
using Toybox.Application;
using Toybox.FitContributor;
using Toybox.System;

import Toybox.Lang;


// Records the session as a Garmin activity, in Premium alone (Lite records nothing): a lap for every
// step or phase, and developer fields for what Garmin has no field for (design/design.md §13.1).
// premium/resources-base/fit/fit.xml says how Garmin Connect shows them, by the same ids. Ids are
// never reused or renumbered, so that older activities keep their meaning. Not in Sauna Demo, which
// records nothing and asks for no permission to (demo.jungle).
(:nodemo)
class ActivityRecorder extends Recorder {

    enum {
        // Every second.
        KIND = 0,               // 0 heat, 1 cold, 2 rest (Kinds)
        ZONE = 1,               // as displayed; -1 without a signal
        WATCH_TEMPERATURE = 2,  // °C, the watch's internal sensor
        // Each lap.
        LAP_NAME = 3,
        LAP_STEP = 4,           // the program's step from 1; 0 in Tracker mode
        LAP_AMBIENT = 5,        // °C, the room or the water
        LAP_AMBIENT_SOURCE = 6, // "stated", or "none" (§13.3)
        LAP_WEAR = 7,           // "wrist" or "strap", as the wearer set it
        LAP_ROOM = 15,          // what the program says of the step, or the wearer's usual sauna
        // The session.
        PROGRAM_ID = 8,
        ROUNDS = 9,
        HEAT_MINUTES = 10,
        COLD_MINUTES = 11,
        REST_MINUTES = 12,
        WARNINGS = 13,
        WARNING_SECONDS = 14
    }

    // What the FIT format writes in a signed 16-bit field that holds nothing.
    static const NO_TEMPERATURE = 0x7FFF;

    // The longest texts, in bytes with the end mark.
    private const NAME_SIZE = 24;
    private const WORD_SIZE = 8;
    private const ID_SIZE = 32;

    private var _sensors as Sensors;
    private var _settings as Settings? = null;
    private var _activity as ActivityRecording.Session? = null;
    private var _fields as Dictionary<Number, FitContributor.Field> = {} as Dictionary<Number, FitContributor.Field>;

    function initialize(sensors as Sensors) {
        Recorder.initialize();
        _sensors = sensors;
    }

    function begin(session as Session, settings as Settings) as Boolean {
        var cardio = settings.recordAs == Settings.CARDIO;
        var activity = ActivityRecording.createSession({
            :name => Application.loadResource(Rez.Strings.ActivityName) as String,
            :sport => cardio ? Activity.SPORT_TRAINING : Activity.SPORT_GENERIC,
            :subSport => cardio ? Activity.SUB_SPORT_CARDIO_TRAINING : Activity.SUB_SPORT_GENERIC
        });
        _activity = activity;
        _fields = {} as Dictionary<Number, FitContributor.Field>;

        var record = FitContributor.MESG_TYPE_RECORD, lap = FitContributor.MESG_TYPE_LAP, whole = FitContributor.MESG_TYPE_SESSION;
        var small = FitContributor.DATA_TYPE_UINT8, words = FitContributor.DATA_TYPE_STRING, real = FitContributor.DATA_TYPE_FLOAT;
        add(activity, KIND, "kind", small, record, 1, "");
        add(activity, ZONE, "zone", FitContributor.DATA_TYPE_SINT8, record, 1, "");
        add(activity, WATCH_TEMPERATURE, "watch_temperature", real, record, 1, "C");
        add(activity, LAP_NAME, "phase", words, lap, NAME_SIZE, "");
        add(activity, LAP_STEP, "step", small, lap, 1, "");
        add(activity, LAP_AMBIENT, "ambient", FitContributor.DATA_TYPE_SINT16, lap, 1, "C");
        add(activity, LAP_AMBIENT_SOURCE, "ambient_source", words, lap, WORD_SIZE, "");
        add(activity, LAP_WEAR, "wear", words, lap, WORD_SIZE, "");
        add(activity, LAP_ROOM, "room", words, lap, NAME_SIZE, "");
        add(activity, PROGRAM_ID, "program", words, whole, ID_SIZE, "");
        add(activity, ROUNDS, "rounds", small, whole, 1, "");
        add(activity, HEAT_MINUTES, "heat", real, whole, 1, "min");
        add(activity, COLD_MINUTES, "cold", real, whole, 1, "min");
        add(activity, REST_MINUTES, "rest", real, whole, 1, "min");
        add(activity, WARNINGS, "warnings", FitContributor.DATA_TYPE_UINT16, whole, 1, "");
        add(activity, WARNING_SECONDS, "warning_time", FitContributor.DATA_TYPE_UINT16, whole, 1, "s");

        describe(session, settings);
        set(ZONE, -1);
        return activity.start();
    }

    private function add(activity as ActivityRecording.Session, id as Number, name as String, type as FitContributor.DataType,
            message as Number, size as Number, units as String) as Void {
        _fields[id] = activity.createField(name, id, type, { :mesgType => message, :count => size, :units => units });
    }

    private function set(id as Number, value as Number or Float or String) as Void {
        var field = _fields[id];
        if (field != null) {
            field.setData(value);
        }
    }

    function pause() as Void {
        var activity = _activity;
        if (activity != null && activity.isRecording()) {
            activity.stop();
        }
    }

    function resume() as Boolean {
        var activity = _activity;
        return activity != null && activity.start();
    }

    function second(session as Session, heart as HeartRate) as Void {
        set(ZONE, heart.zoneNow());
        var temperature = _sensors.temperature(System.getTimer());
        if (temperature != null) {
            set(WATCH_TEMPERATURE, temperature.toFloat());
        }
    }

    // A lap is written with what its fields hold when it ends, so the new one is described after.
    function lap(session as Session) as Void {
        var activity = _activity, settings = _settings;
        if (activity != null && settings != null) {
            activity.addLap();
            describe(session, settings);
        }
    }

    // A lap says what held at its end, so a change of the settings counts for the whole of it.
    function describe(session as Session, settings as Settings) as Void {
        _settings = settings;
        var step = session.step();
        var name = step != null ? step.label
            : Application.loadResource(([Rez.Strings.PhaseHeat, Rez.Strings.PhaseCold, Rez.Strings.PhaseRest] as Array<ResourceId>)[session.kind]) as String;
        var ambient = ambientOf(session, settings);
        set(KIND, session.kind);
        set(LAP_NAME, clipped(name, NAME_SIZE));
        set(LAP_STEP, step != null ? session.index + 1 : 0);
        set(LAP_AMBIENT, ambient != null ? ambient : NO_TEMPERATURE);
        set(LAP_AMBIENT_SOURCE, ambient != null ? "stated" : "none");
        set(LAP_ROOM, clipped(roomOf(session, settings), NAME_SIZE));
        set(LAP_WEAR, settings.wear == Settings.STRAP ? "strap" : "wrist");
    }

    // The temperature the program states for the step, or the wearer's usual sauna for a tracked
    // heat phase; nothing is known of a tracked cold or rest phase.
    static function ambientOf(session as Session, settings as Settings) as Number? {
        var step = session.step();
        if (step != null) {
            return step.tempC;
        }
        return session.kind == Kinds.HEAT ? settings.saunaTemp : null;
    }

    static function roomOf(session as Session, settings as Settings) as String {
        var step = session.step();
        if (step != null) {
            return step.detail;
        }
        var saunas = SettingsMenu.names("defaultSaunaType");
        return session.kind == Kinds.HEAT && saunas != null ? SettingsMenu.say(saunas[settings.saunaType]) : "";
    }

    // The text, short enough for a field of so many bytes. A character may take three of them.
    static function clipped(text as String, size as Number) as String {
        var out = text;
        while (out.toUtf8Array().size() > size - 1) {
            out = out.substring(0, out.length() - 1) as String;
        }
        return out;
    }

    function save(session as Session) as Boolean {
        var activity = _activity;
        if (activity == null) {
            return false;
        }
        pause();
        var program = session.program;
        set(PROGRAM_ID, clipped(program != null ? program.id : "tracker", ID_SIZE));
        set(ROUNDS, session.rounds);
        set(HEAT_MINUTES, session.kindTimes[Kinds.HEAT] / 60.0);
        set(COLD_MINUTES, session.kindTimes[Kinds.COLD] / 60.0);
        set(REST_MINUTES, session.kindTimes[Kinds.REST] / 60.0);
        set(WARNINGS, session.warnings);
        set(WARNING_SECONDS, session.warningTime);
        var saved = activity.save();
        if (saved) {
            drop();
        }
        return saved;
    }

    function discard() as Void {
        var activity = _activity;
        if (activity != null) {
            pause();
            activity.discard();
            drop();
        }
    }

    // Only one activity may exist at a time, and it is let go once saved or discarded.
    private function drop() as Void {
        _activity = null;
        _fields = {} as Dictionary<Number, FitContributor.Field>;
    }

}
