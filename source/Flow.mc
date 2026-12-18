import Toybox.Lang;


// Which screen the app is on, and what its buttons do there (design/design.md §5.1, §5.2): the
// simulator's press() without its watch face and activity list, which are the system's. It draws
// nothing and reads no clock: times are milliseconds given to it.
class Flow {

    enum {
        MODES,
        PROGRAMS,
        PROGRAM,
        READY,
        RUNNING,
        PAUSED,
        DISCARDING,
        SAVED,
        NOTICE          // what the watch is rated for, before it is first worn in a sauna
    }

    enum {
        START,
        BACK,
        UP,
        DOWN
    }

    // The rows of the lists, by what they do.
    enum {
        TRACKER_MODE,
        PROGRAM_MODE
    }
    enum {
        RESUME,
        SAVE,
        DISCARD
    }

    // How long the next step's banner stays, and how often the warning vibrates, in ms.
    static const BANNER = 2200;
    static const BUZZ = 2500;

    // How many steps the program's detail shows at once.
    static const STEP_ROWS = 4;

    var screen as Number = MODES;
    var settings as Settings;
    var heart as HeartRate;
    var warnAt as Number? = null;

    // The selected row of each list, kept while the app is open.
    var mode as Number = 0;
    var listed as Number = 0;
    var row as Number = 0;

    var program as Program? = null;
    var scroll as Number = 0;
    var session as Session? = null;
    var page as Number = 0;
    var saved as Boolean = true;
    var recording as Boolean = true;

    // The wearer has seen what the watch is rated for, and chose to wear it (§18).
    var noticed as Boolean = false;

    // The app is to close.
    var over as Boolean = false;

    private var _recorder as Recorder;
    private var _signals as Signals;
    private var _bannerAt as Number? = null;
    private var _buzzedAt as Number? = null;

    function initialize(settings as Settings, zones as Array<Number>, recorder as Recorder, signals as Signals) {
        self.settings = settings;
        heart = new HeartRate(zones);
        _recorder = recorder;
        _signals = signals;
        apply(settings, zones);
    }

    // The settings as they are now, at the start and after a change.
    function apply(settings as Settings, zones as Array<Number>) as Void {
        self.settings = settings;
        heart.setZones(zones);
        warnAt = Zones.warning(settings.warnAt, zones, settings.warnBpm);
        if (listed >= settings.programs.size()) {
            listed = 0;
        }
        var s = session;
        if (s != null && !s.complete) {
            _recorder.describe(s, settings);
        }
    }

    // ---- time

    // A second has passed, with this reading, null for none.
    function second(reading as Number?, now as Number) as Void {
        heart.sample(reading);
        var s = session;
        if (s == null || screen != RUNNING) {
            return;
        }
        _recorder.second(s, heart);
        react(s, s.tick(heart, warnAt), now);
    }

    private function react(s as Session, events as Number, now as Number) as Void {
        if ((events & Session.WARNING_ON) != 0) {
            _buzzedAt = null;
        }
        if ((events & Session.MOVED) != 0) {
            if ((events & Session.LAP) != 0) {
                _recorder.lap(s);
            } else {
                _recorder.describe(s, settings);
            }
            _bannerAt = now;
            _signals.moved();
        }
        if ((events & Session.COMPLETED) != 0) {
            _recorder.pause();
            row = 0;
            screen = PAUSED;
            _signals.moved();
        }
    }

    // Between seconds, while lively(): the warning's vibration.
    function pulse(now as Number) as Void {
        if (!warning()) {
            return;
        }
        var last = _buzzedAt;
        if (last == null || now - last >= BUZZ) {
            _buzzedAt = now;
            _signals.warning();
        }
    }

    function warning() as Boolean {
        var s = session;
        return s != null && screen == RUNNING && s.warning;
    }

    // Whether the next step's banner is up.
    function banner(now as Number) as Boolean {
        var at = _bannerAt;
        return at != null && screen == RUNNING && now - at < BANNER;
    }

    // Whether the screen changes faster than once a second.
    function lively(now as Number) as Boolean {
        return warning() || banner(now);
    }

    // ---- buttons

    // Whether holding UP opens the settings here: everywhere before a session.
    function takesMenu() as Boolean {
        return screen <= READY;
    }

    function press(button as Number, now as Number) as Void {
        switch (screen) {
            case MODES:
                pressModes(button);
                break;
            case PROGRAMS:
                pressPrograms(button);
                break;
            case PROGRAM:
                pressProgram(button, now);
                break;
            case READY:
                if (button == BACK) {
                    screen = MODES;
                } else if (button == START) {
                    start(null, now);
                }
                break;
            case RUNNING:
                pressRunning(button, now);
                break;
            case PAUSED:
                pressPaused(button);
                break;
            case DISCARDING:
                pressDiscarding(button);
                break;
            case SAVED:
                // One that could not be saved is tried again with START, and given up with BACK.
                if (button == START && !saved) {
                    retry();
                } else if (button == START || button == BACK) {
                    over = true;
                }
                break;
            case NOTICE:
                if (button == START) {
                    noticed = true;
                    begin(program, now);
                } else if (button == BACK) {
                    screen = program != null ? PROGRAM : READY;
                }
                break;
        }
    }

    private static function moved(at as Number, count as Number, button as Number) as Number {
        if (count < 1) {
            return 0;
        }
        return (at + (button == DOWN ? 1 : count - 1)) % count;
    }

    private function pressModes(button as Number) as Void {
        if (button == UP || button == DOWN) {
            mode = moved(mode, 2, button);
        } else if (button == BACK) {
            over = true;
        } else {
            screen = mode == TRACKER_MODE ? READY : PROGRAMS;
        }
    }

    private function pressPrograms(button as Number) as Void {
        var count = settings.programs.size();
        if (button == UP || button == DOWN) {
            listed = moved(listed, count, button);
        } else if (button == BACK) {
            screen = MODES;
        } else if (count > 0) {
            program = Program.load(settings.programs[listed]);
            scroll = 0;
            if (program != null) {
                screen = PROGRAM;
            }
        }
    }

    private function pressProgram(button as Number, now as Number) as Void {
        var p = program;
        if (button == BACK || p == null) {
            program = null;
            screen = PROGRAMS;
        } else if (button == UP) {
            scroll = scroll > 0 ? scroll - 1 : 0;
        } else if (button == DOWN) {
            scroll = scroll < p.steps.size() - STEP_ROWS ? scroll + 1 : scroll;
        } else {
            start(p, now);
        }
    }

    // Says first what the watch is rated for, until the wearer has chosen to wear it.
    private function start(p as Program?, now as Number) as Void {
        program = p;
        if (settings.wear == Settings.WRIST && !noticed) {
            screen = NOTICE;
        } else {
            begin(p, now);
        }
    }

    private function begin(p as Program?, now as Number) as Void {
        var s = new Session(p);
        session = s;
        page = 0;
        screen = RUNNING;
        _buzzedAt = null;
        _bannerAt = now;
        recording = _recorder.begin(s, settings);
        _signals.moved();
    }

    private function pressRunning(button as Number, now as Number) as Void {
        var s = session;
        if (s == null) {
            return;
        }
        if (button == START) {
            _recorder.pause();
            row = 0;
            screen = PAUSED;
        } else if (button == BACK) {
            react(s, s.advance(), now);
        } else {
            page = 1 - page;
        }
    }

    // What the pause menu offers: no going on after the last step.
    function choices() as Array<Number> {
        var s = session;
        return (s != null && s.complete ? [SAVE, DISCARD] : [RESUME, SAVE, DISCARD]) as Array<Number>;
    }

    private function pressPaused(button as Number) as Void {
        var s = session;
        var offered = choices();
        if (s == null) {
            return;
        }
        if (button == UP || button == DOWN) {
            row = moved(row, offered.size(), button);
            return;
        }
        var choice = button == BACK ? RESUME : offered[row];
        if (choice == RESUME) {
            if (!s.complete) {
                recording = _recorder.resume();
                screen = RUNNING;
            }
        } else if (choice == SAVE) {
            save(s);
            _signals.moved();
            screen = SAVED;
        } else {
            row = 0;
            screen = DISCARDING;
        }
    }

    private function save(s as Session) as Void {
        s.finish();
        saved = _recorder.save(s);
    }

    private function retry() as Void {
        var s = session;
        if (s != null) {
            saved = _recorder.save(s);
        }
    }

    // No, the first row, or BACK keeps the session.
    private function pressDiscarding(button as Number) as Void {
        if (button == UP || button == DOWN) {
            row = moved(row, 2, button);
        } else if (button == BACK || row == 0) {
            row = 0;
            screen = PAUSED;
        } else {
            _recorder.discard();
            session = null;
            over = true;
        }
    }

    // The app stops, whoever stopped it: a session not yet saved or discarded is saved as it is.
    function close() as Void {
        var s = session;
        if (s != null && (screen == RUNNING || screen == PAUSED || screen == DISCARDING)) {
            save(s);
            screen = SAVED;
        } else if (s != null && screen == SAVED && !saved && !over) {
            retry();
        }
    }

}
