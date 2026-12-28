import Toybox.Lang;


// Which screen the app is on, and what its buttons do there (design/design.md §5.1, §5.2): the
// simulator's press() without its watch face and activity list, which are the system's. It draws
// nothing and reads no clock: times are milliseconds given to it.
//
// How a session ends is the edition's: Lite records nothing, so its pause menu offers Resume and
// End, and End shows the summary; Premium's offers Resume, Save and Discard. Premium's part is in
// the (:premium) declarations, which Lite's build leaves out; they act as Lite's when premium is
// false, as it is in the development build switched to Lite, or in a test.
class Flow {

    enum {
        MODES,
        PROGRAMS,
        PROGRAM,
        READY,
        RUNNING,
        PAUSED,
        DISCARDING,     // Premium's
        SUMMARY,
        NOTICE,         // what the watch is rated for, before it is first worn in a sauna
        NOTICE_MORE     // the notice's details, on DOWN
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
        END,            // Lite's
        SAVE,           // Premium's
        DISCARD
    }

    // How long the next step's banner stays, and how often the warning vibrates, in ms.
    static const BANNER = 2200;
    static const BUZZ = 2500;

    // How long the large layout's step page shows by itself, at the start and at every step or phase
    // change, in ms: real time, paused or not (design/design.md §5.4.1).
    static const AUTO_PAGE = 6000;

    // The large layout's pages: the timer and the heart rate, the step, and the session's totals. The
    // packed layout's are everything, and the totals.
    enum {
        NOW_PAGE,
        STEP_PAGE
    }

    // How many steps the program's detail shows at once. Its list scrolls until the last step is the
    // first row (design/design.md §5.1, The program screen).
    static const STEP_ROWS = 3;

    var screen as Number = MODES;
    var settings as Settings;
    var heart as HeartRate;
    var warnAt as Number? = null;

    // The selected row of each list, kept while the app is open.
    var mode as Number = 0;
    var listed as Number = 0;
    var row as Number = 0;

    var program as Program? = null;
    private var _opened as Number = -1;     // the built-in program open, by index; -1 for none
    var scroll as Number = 0;
    var session as Session? = null;
    // The running screen's page, from 0; showing() settles it first.
    var page as Number = 0;
    var saved as Boolean = true;
    var recording as Boolean = true;

    // Whether the session is recorded, saved or discarded, as in Premium; or ended, as in Lite and
    // Sauna Demo.
    var premium as Boolean = false;

    // The wearer has seen what the watch is rated for, and chose to wear it (§18).
    var noticed as Boolean = false;

    // The app is to close.
    var over as Boolean = false;

    private var _recorder as Recorder;
    private var _signals as Signals;
    private var _bannerAt as Number? = null;
    private var _buzzedAt as Number? = null;
    // Since when the step page has been showing by itself, null when it is not; and the page it goes
    // back to.
    private var _autoAt as Number? = null;
    private var _autoBack as Number = 0;

    // When the warning last came on, in ms: its flash is lit from then (Screens), so that a short one,
    // as in Sauna Demo, flashes at once.
    var warnedAt as Number = 0;

    function initialize(settings as Settings, zones as Array<Number>, recorder as Recorder, signals as Signals) {
        self.settings = settings;
        premium = Edition.records();
        heart = new HeartRate(zones);
        _recorder = recorder;
        _signals = signals;
        apply(settings, zones);
    }

    // The development build's switch moved, before a session. The new edition's settings follow
    // (App.onEditionChanged), and apply closes a program open before only if the new edition does
    // not list it (Lite has five of Premium's ten), as for any change of settings (design/design.md §8).
    (:dev)
    function edition(premium as Boolean, recorder as Recorder) as Void {
        self.premium = premium;
        _recorder = recorder;
    }

    // The settings as they are now, at the start and after a change. A change of layout starts again
    // on page 1, since the layouts' pages differ, and ends a step page showing by itself and the packed
    // layout's banner alike (design/design.md §8).
    function apply(settings as Settings, zones as Array<Number>) as Void {
        if (settings.layout != self.settings.layout) {
            page = 0;
            _autoAt = null;
            _bannerAt = null;
        }
        self.settings = settings;
        heart.setZones(zones);
        warnAt = Zones.warning(settings.warnAt, zones, settings.warnBpm);
        keepListed();
        var s = session;
        if (s != null && !s.complete) {
            _recorder.describe(s, settings);
        }
    }

    // A program the list no longer shows is closed, from its detail or from the notice before it
    // starts, and the list starts at its top; one still listed stays open and selected (design/design.md
    // §8). Once a session is under way, its program is the session's.
    private function keepListed() as Void {
        var at = settings.programs.indexOf(_opened);
        if (program != null && (screen <= READY || noticing())) {
            if (at >= 0) {
                listed = at;
                return;
            }
            program = null;
            _opened = -1;
            scroll = 0;
            listed = 0;
            if (screen == PROGRAM || noticing()) {
                screen = PROGRAMS;
            }
        } else if (listed >= settings.programs.size()) {
            listed = 0;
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
            warnedAt = now;
        }
        if ((events & Session.MOVED) != 0) {
            if ((events & Session.LAP) != 0) {
                _recorder.lap(s);
            } else {
                _recorder.describe(s, settings);
            }
            announce(now);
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

    // ---- the running screen's pages (design/design.md §5.4)

    function large() as Boolean {
        return settings.layout == Settings.LARGE;
    }

    function pages() as Number {
        return large() ? 3 : 2;
    }

    // Whether the page is the session's totals, the last in either layout.
    function totals() as Boolean {
        return page == pages() - 1;
    }

    // The page to draw now: the step page that showed by itself goes back once its time is up.
    function showing(now as Number) as Number {
        var at = _autoAt;
        if (at != null && now - at > AUTO_PAGE) {
            page = _autoBack;
            _autoAt = null;
        }
        return page;
    }

    // Whether the step page is showing by itself, framed in the step's colour.
    function shownByItself(now as Number) as Boolean {
        showing(now);
        return _autoAt != null;
    }

    // At the start and at every step or phase change: the large layout shows the step page by itself,
    // the packed one the banner. A change while the page shows keeps the page it goes back to.
    private function announce(now as Number) as Void {
        if (!large()) {
            _bannerAt = now;
            return;
        }
        showing(now);
        if (_autoAt == null) {
            _autoBack = page;
        }
        _autoAt = now;
        page = STEP_PAGE;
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

    // The rated-temperature notice, short or in full (design/design.md §18).
    function noticing() as Boolean {
        return screen == NOTICE || screen == NOTICE_MORE;
    }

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
            case SUMMARY:
                pressSummary(button);
                break;
            case NOTICE:
                if (button == START) {
                    noticed = true;
                    begin(program, now);
                } else if (button == BACK) {
                    screen = program != null ? PROGRAM : READY;
                } else if (button == DOWN) {
                    screen = NOTICE_MORE;
                }
                break;
            case NOTICE_MORE:
                if (button == START) {
                    noticed = true;
                    begin(program, now);
                } else if (button == BACK) {
                    screen = NOTICE;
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
            _opened = settings.programs[listed];
            program = Program.load(_opened);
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
            scroll = scroll < p.steps.size() - 1 ? scroll + 1 : scroll;
        } else {
            start(p, now);
        }
    }

    // Says first what the watch is rated for, until the wearer has chosen to wear it; Sauna Demo,
    // which is not worn in a sauna, never does.
    private function start(p as Program?, now as Number) as Void {
        program = p;
        if (Edition.worn() && settings.wear == Settings.WRIST && !noticed) {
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
        _bannerAt = null;
        _autoAt = null;
        announce(now);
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
            // A press takes over from the step page showing by itself; the pages wrap round.
            showing(now);
            _autoAt = null;
            page = moved(page, pages(), button);
        }
    }

    // What the pause menu offers: no going on after the last step.
    function liteChoices() as Array<Number> {
        var s = session;
        return (s != null && s.complete ? [END] : [RESUME, END]) as Array<Number>;
    }

    (:lite)
    function choices() as Array<Number> {
        return liteChoices();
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
        } else if (choice == END) {
            s.finish();
            _signals.moved();
            screen = SUMMARY;
        } else {
            choose(choice, s);
        }
    }

    // Done with the summary.
    private function liteSummary(button as Number) as Void {
        if (button == START || button == BACK) {
            over = true;
        }
    }

    (:lite)
    private function pressSummary(button as Number) as Void {
        liteSummary(button);
    }

    (:lite)
    private function choose(choice as Number, s as Session) as Void {
    }

    (:lite)
    private function pressDiscarding(button as Number) as Void {
    }

    // The app stops, whoever stopped it. Lite keeps nothing, so nothing is left to do.
    (:lite)
    function close() as Void {
    }

    // ---- Premium's

    (:premium)
    function choices() as Array<Number> {
        var s = session;
        if (!premium) {
            return liteChoices();
        }
        return (s != null && s.complete ? [SAVE, DISCARD] : [RESUME, SAVE, DISCARD]) as Array<Number>;
    }

    (:premium)
    private function choose(choice as Number, s as Session) as Void {
        if (choice == SAVE) {
            save(s);
            _signals.moved();
            screen = SUMMARY;
        } else if (choice == DISCARD) {
            row = 0;
            screen = DISCARDING;
        }
    }

    // One that could not be saved is tried again with START, and given up with BACK.
    (:premium)
    private function pressSummary(button as Number) as Void {
        if (button == START && !saved) {
            retry();
        } else {
            liteSummary(button);
        }
    }

    (:premium)
    private function save(s as Session) as Void {
        s.finish();
        saved = _recorder.save(s);
    }

    (:premium)
    private function retry() as Void {
        var s = session;
        if (s != null) {
            saved = _recorder.save(s);
        }
    }

    // No, the first row, or BACK keeps the session.
    (:premium)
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
    (:premium)
    function close() as Void {
        var s = session;
        if (!premium || s == null) {
            return;
        }
        if (screen == RUNNING || screen == PAUSED || screen == DISCARDING) {
            save(s);
            screen = SUMMARY;
        } else if (screen == SUMMARY && !saved && !over) {
            retry();
        }
    }

}
