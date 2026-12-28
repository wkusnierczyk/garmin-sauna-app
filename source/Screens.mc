using Toybox.Application;
using Toybox.Graphics;

import Toybox.Lang;


// Draws the screen the flow is on, as design/simulations/watch.html draws it. Positions are in
// 454ths of the screen (Canvas). What only Premium draws (the recording's screens, the choice of
// zone strip) is in (:premium) declarations, which Lite's build leaves out.
class Screens {

    private var _c as Canvas;
    private var _p as Palette;
    private var _texts as Dictionary<ResourceId, String> = {} as Dictionary<ResourceId, String>;

    function initialize(width as Number, font as Number) {
        _c = new Canvas(width, font);
        _p = _c.palette;
    }

    // A string, loaded once.
    private function say(id as ResourceId) as String {
        var text = _texts[id];
        if (text == null) {
            text = Application.loadResource(id) as String;
            _texts[id] = text;
        }
        return text;
    }

    private function format(id as ResourceId, values as Array) as String {
        return Lang.format(say(id), values);
    }

    // The fonts follow the Font setting: changed, the other set is loaded here.
    function draw(dc as Graphics.Dc, flow as Flow, now as Number) as Void {
        _c.use(flow.settings.font);
        _c.begin(dc);
        switch (flow.screen) {
            case Flow.MODES:
                drawModes(flow);
                break;
            case Flow.PROGRAMS:
                drawPrograms(flow);
                break;
            case Flow.PROGRAM:
                drawProgram(flow);
                break;
            case Flow.READY:
                drawReady(flow);
                break;
            case Flow.RUNNING:
                drawRunning(flow, now);
                break;
            case Flow.PAUSED:
                drawPaused(flow);
                break;
            case Flow.DISCARDING:
                drawDiscarding(flow);
                break;
            case Flow.SUMMARY:
                drawSummary(flow);
                break;
            case Flow.NOTICE:
                drawNotice();
                break;
            case Flow.NOTICE_MORE:
                drawNoticeMore();
                break;
        }
        _c.end();
    }

    // ---- lists

    // A row: its label, the line under it or null, its icon, and the icon's colour.
    typedef Row as [String, String?, Number, Number];

    // Up to three rows, the selected one large in the middle.
    private function drawList(title as String, titleColour as Number, at as Number, rows as Array<Row>) as Void {
        _c.centred(title, 66, Canvas.MEDIUM, titleColour);
        for (var d = -1; d <= 1; d++) {
            var i = at + d;
            if (i < 0 || i >= rows.size()) {
                continue;
            }
            var label = rows[i][0], sub = rows[i][1], y = 240 + d * 104;
            if (d != 0) {
                _c.icon(rows[i][2], 116, y, 20, rows[i][3], true);
                _c.left(_c.fit(label, Canvas.MEDIUM, 236), 154, y, Canvas.MEDIUM, _p.dim);
                continue;
            }
            _c.pill(44, y - 48, 366, 96, 48, _p.selected);
            _c.icon(rows[i][2], 96, y, 30, rows[i][3], false);
            if (sub == null) {
                _c.left(_c.fit(label, Canvas.LARGE, 246), 144, y, Canvas.LARGE, _p.text);
            } else {
                _c.left(_c.fit(label, Canvas.LARGE, 256), 144, y - 14, Canvas.LARGE, _p.text);
                _c.left(_c.fit(sub, Canvas.SMALL, 256), 144, y + 20, Canvas.SMALL, _p.dimOnSelected);
            }
        }
        _c.scrollBar(rows.size(), at);
    }

    private function drawModes(flow as Flow) as Void {
        var heat = _p.kinds[Kinds.HEAT];
        drawList(say(Rez.Strings.ModesTitle), heat, flow.mode, [
            [say(Rez.Strings.Tracker), say(Rez.Strings.TrackerSub), Icons.TRACKER, heat],
            [say(Rez.Strings.Program), format(Rez.Strings.ProgramCount, [flow.settings.programs.size()]), Icons.PROGRAM, heat]
        ] as Array<Row>);
        _c.startHint(heat);
    }

    private function drawPrograms(flow as Flow) as Void {
        var heat = _p.kinds[Kinds.HEAT], listed = flow.settings.programs;
        if (listed.size() == 0) {
            _c.centred(say(Rez.Strings.ProgramsTitle), 66, Canvas.MEDIUM, heat);
            _c.centred(say(Rez.Strings.NoPrograms), 220, Canvas.MEDIUM, _p.text);
            _c.centred(say(Rez.Strings.NoProgramsHint), 256, Canvas.SMALL, _p.dim);
            return;
        }
        var rows = [] as Array<Row>;
        for (var i = 0; i < listed.size(); i++) {
            var n = listed[i];
            rows.add([BuiltIns.NAMES[n], size(BuiltIns.ROUNDS[n], BuiltIns.TOTALS[n]), Icons.PROGRAM, heat] as Row);
        }
        drawList(say(Rez.Strings.ProgramsTitle), heat, flow.listed, rows);
        _c.startHint(heat);
    }

    private function size(rounds as Number, seconds as Number) as String {
        return format(Rez.Strings.ProgramSize, [rounds, Clock.minutes(seconds)]);
    }

    private function drawPaused(flow as Flow) as Void {
        var s = flow.session;
        if (s == null) {
            return;
        }
        var rows = [] as Array<Row>, offered = flow.choices();
        for (var i = 0; i < offered.size(); i++) {
            rows.add(choice(offered[i]));
        }
        var title = s.complete ? say(Rez.Strings.CompleteTitle) : say(Rez.Strings.PausedTitle) + " · " + Clock.full(s.total);
        drawList(title, s.complete ? _p.good : _p.dim, flow.row, rows);
        _c.startHint(_p.kinds[Kinds.HEAT]);
    }

    // The pause menu's rows: Resume, and End (Lite) or Save and Discard (Premium).
    private function liteChoice(choice as Number) as Row {
        return (choice == Flow.RESUME ? [say(Rez.Strings.Resume), null, Icons.RESUME, _p.good]
            : [say(Rez.Strings.End), null, Icons.SAVE, _p.good]) as Row;
    }

    (:lite)
    private function choice(choice as Number) as Row {
        return liteChoice(choice);
    }

    (:premium)
    private function choice(choice as Number) as Row {
        if (choice == Flow.SAVE) {
            return [say(Rez.Strings.Save), null, Icons.SAVE, _p.good] as Row;
        }
        if (choice == Flow.DISCARD) {
            return [say(Rez.Strings.Discard), null, Icons.DISCARD, _p.bad] as Row;
        }
        return liteChoice(choice);
    }

    (:lite)
    private function drawDiscarding(flow as Flow) as Void {
    }

    (:premium)
    private function drawDiscarding(flow as Flow) as Void {
        drawList(say(Rez.Strings.DiscardTitle), _p.bad, flow.row, [
            [say(Rez.Strings.No), null, Icons.BACK, _p.back],
            [say(Rez.Strings.YesDiscard), null, Icons.DISCARD, _p.bad]
        ] as Array<Row>);
        _c.startHint(_p.kinds[Kinds.HEAT]);
    }

    // ---- before a session

    // The program before it begins (design/design.md §5.1, The program screen): its name, its rounds
    // and length, its timeline, and its steps three at a time, large. A red triangle under the timeline
    // points at the centre of the first row's segment. The step's name says its kind, so the rows carry
    // no dot or round; the detail shows only where it can show more than its first letters.
    private function drawProgram(flow as Flow) as Void {
        var p = flow.program;
        if (p == null) {
            return;
        }
        _c.centred(_c.fit(p.name, Canvas.LARGE, 300), 80, Canvas.LARGE, _p.text);
        _c.centred(size(p.rounds, p.total), 118, Canvas.MEDIUM, _p.dim);
        drawPlan(p);
        var seg = span(p, PLAN_X, PLAN_W, flow.scroll);
        _c.triangle(seg[0] + seg[1] / 2, 176, 189, 8, _p.bad);
        var left = 80, right = 374;
        for (var k = 0; k < Flow.STEP_ROWS && flow.scroll + k < p.steps.size(); k++) {
            var st = p.steps[flow.scroll + k], y = 226 + k * 54;
            var length = Clock.brief(st.seconds), lengthWide = _c.wide(length, Canvas.LARGE);
            var label = _c.fit(st.label, Canvas.LARGE, right - left - lengthWide - 16);
            var labelWide = _c.wide(label, Canvas.LARGE);
            _c.left(label, left, y, Canvas.LARGE, _p.text);
            var room = right - left - labelWide - lengthWide - 28;
            if (room >= 60) {
                _c.left(short(st.detail, room), left + labelWide + 10, y + 3, Canvas.SMALL, _p.dim);
            }
            _c.right(length, right, y, Canvas.LARGE, _p.text);
        }
        _c.scrollBar(p.steps.size(), flow.scroll);
        _c.startHint(_p.kinds[Kinds.HEAT]);
    }

    // A step's detail in a narrow place: its first part alone ("85°C" of "85°C · Finnish") where the
    // whole does not fit.
    private function short(detail as String, most as Numeric) as String {
        var cut = detail.find(" · ");
        if (cut != null && _c.wide(detail, Canvas.SMALL) > most) {
            return _c.fit(detail.substring(0, cut) as String, Canvas.SMALL, most);
        }
        return _c.fit(detail, Canvas.SMALL, most);
    }

    // The timeline: the whole program as one bar, from PLAN_X, PLAN_W wide, its top at PLAN_Y, each
    // step as wide as it is long, PLAN_GAP apart, and none narrower than PLAN_LEAST.
    static const PLAN_X = 77.0;
    static const PLAN_Y = 160;
    static const PLAN_W = 300.0;
    static const PLAN_GAP = 2;
    static const PLAN_LEAST = 2.0;

    private function drawPlan(p as Program) as Void {
        var room = PLAN_W - PLAN_GAP * (p.steps.size() - 1), x = PLAN_X;
        for (var i = 0; i < p.steps.size(); i++) {
            var st = p.steps[i], w = segment(p, room, i);
            _c.box(x, PLAN_Y, w, 12, st.kind == Kinds.REST ? Palette.faded(_p.kinds[st.kind], 0.45) : _p.kinds[st.kind]);
            x += w + PLAN_GAP;
        }
    }

    // Where step i's segment lies on a timeline drawn from x, w wide: its left edge and its width, in
    // units (the simulator's timelineSpan).
    static function span(p as Program, x as Float, w as Float, i as Number) as [Float, Float] {
        var room = w - PLAN_GAP * (p.steps.size() - 1), at = x;
        for (var k = 0; k < i; k++) {
            at += segment(p, room, k) + PLAN_GAP;
        }
        return [at, segment(p, room, i)];
    }

    private static function segment(p as Program, room as Float, i as Number) as Float {
        var w = room * p.steps[i].seconds.toFloat() / p.total;
        return w < PLAN_LEAST ? PLAN_LEAST : w;
    }

    private function rate(heart as HeartRate) as String {
        return heart.signal ? heart.shown.toString() : "--";
    }

    private function drawReady(flow as Flow) as Void {
        var heat = _p.kinds[Kinds.HEAT], heart = flow.heart, wrist = flow.settings.wear == Settings.WRIST;
        _c.icon(Icons.TRACKER, Canvas.MIDDLE, 108, 32, heat, false);
        _c.centred(say(Rez.Strings.Tracker), 178, Canvas.LARGE, _p.text);
        _c.centred(say(Rez.Strings.TrackerPhases), 220, Canvas.SMALL, _p.dim);
        _c.centred(say(Rez.Strings.TrackerHint), 252, Canvas.SMALL, _p.dim);
        _c.heart(181, 310, 26, _p.bad);
        _c.left(rate(heart), 203, 312, Canvas.NUMBER_MEDIUM, _p.rate(heart.zoneNow()));
        var status = heart.signal ? (wrist ? Rez.Strings.WristReady : Rez.Strings.StrapReady)
            : (wrist ? Rez.Strings.WristWaiting : Rez.Strings.StrapWaiting);
        var half = (_c.wide(say(status), Canvas.SMALL) + 14) / 2;
        _c.disc(Canvas.MIDDLE - half, 358, 6, heart.signal ? _p.good : _p.faint);
        _c.left(say(status), Canvas.MIDDLE - half + 14, 358, Canvas.SMALL, _p.dim);
        _c.centred(say(Rez.Strings.StartHint), 400, Canvas.SMALL, heat);
        _c.startHint(heat);
    }

    // It says what the manual says, and leaves the choice to the wearer: short and large, with the
    // details on DOWN (design/design.md §18). No small labels: they are hard to read here.
    private function drawNotice() as Void {
        var heat = _p.kinds[Kinds.HEAT];
        _c.icon(Icons.HEAT, Canvas.MIDDLE, 66, 24, heat, false);
        _c.centred(format(Rez.Strings.NoticeTitle, [say(Rez.Strings.RatedMax)]), 124, Canvas.LARGE, _p.text);
        _c.centred(say(Rez.Strings.NoticeShort1), 180, Canvas.MEDIUM, _p.text);
        _c.centred(say(Rez.Strings.NoticeShort2), 214, Canvas.MEDIUM, _p.text);
        _c.centred(say(Rez.Strings.NoticeMore), 268, Canvas.MEDIUM, _p.dim);
        _c.centred(say(Rez.Strings.NoticeStart), 336, Canvas.MEDIUM, heat);
        _c.centred(say(Rez.Strings.NoticeBack), 374, Canvas.MEDIUM, _p.dim);
        _c.startHint(heat);
        _c.arc(221, 6, 216, 228, _p.dim);
    }

    private function drawNoticeMore() as Void {
        var heat = _p.kinds[Kinds.HEAT];
        // A line step of 31 from 98: room for eight lines above START's, which Sauuna needs (design/simulations/watch.html).
        _c.paragraph(format(Rez.Strings.NoticeText, [say(Rez.Strings.RatedMax)]), 98, 31, Canvas.MEDIUM, _p.text);
        _c.centred(say(Rez.Strings.NoticeStart), 350, Canvas.MEDIUM, heat);
        _c.centred(say(Rez.Strings.NoticeBack), 388, Canvas.MEDIUM, _p.dim);
        _c.startHint(heat);
    }

    // ---- a session

    // The running screen in its layout (§5.4): the large one's three pages, or the packed one's two. The
    // flash, the ring and the page dots are on every page, and the last page is the session's totals.
    private function drawRunning(flow as Flow, now as Number) as Void {
        var s = flow.session;
        if (s == null) {
            return;
        }
        var page = flow.showing(now), pages = flow.pages();
        // 2 Hz, under the limit of 3 flashes a second for photosensitive wearers (§7.1).
        if (s.warning && (now - flow.warnedAt) / 250 % 2 == 0) {
            _c.fill(_p.flash);
        }
        drawRing(s);
        for (var i = 0; i < pages; i++) {
            _c.disc(30, Canvas.MIDDLE - 9 * (pages - 1) + i * 18, 4, i == page ? _p.text : _p.faint);
        }
        if (flow.totals()) {
            drawTotals(s);
        } else if (!flow.large()) {
            drawStep(s, flow.heart, flow.recording);
        } else if (page == Flow.NOW_PAGE) {
            drawLargeNow(s, flow.heart, flow.recording);
        } else {
            drawLargeStep(s, flow.recording, flow.shownByItself(now));
        }
        if (flow.banner(now)) {
            drawBanner(s);
        }
    }

    // One turn is the step, in the zones' colours, and a white mark is now (§6.4).
    private function drawRing(s as Session) as Void {
        var turn = s.turn().toFloat(), ring = s.ring;
        _c.arc(217, 16, 0, 360, _p.track);
        for (var i = 0; i < ring.size(); i++) {
            var to = i + 1 < ring.size() ? ring.starts[i + 1] : s.stepTime;
            _c.arc(217, 16, ring.starts[i] / turn * 360, to / turn * 360, _p.ring(ring.zones[i]));
        }
        _c.spoke(s.stepTime / turn * 360, 205, 226, 3, _p.text);
    }

    private function upper(kind as Number) as String {
        return say(([Rez.Strings.UpperHeat, Rez.Strings.UpperCold, Rez.Strings.UpperRest] as Array<ResourceId>)[kind]);
    }

    private function phase(kind as Number) as String {
        return say(([Rez.Strings.PhaseHeat, Rez.Strings.PhaseCold, Rez.Strings.PhaseRest] as Array<ResourceId>)[kind]);
    }

    private function drawStep(s as Session, heart as HeartRate, recording as Boolean) as Void {
        var st = s.step(), p = s.program;
        _c.centred(st != null ? st.label.toUpper() : upper(s.kind), 82, Canvas.LARGE, _p.kinds[s.kind]);
        if (s.warning) {
            _c.pill(109, 102, 236, 38, 19, _p.bad);
            _c.centred(say(Rez.Strings.HighHeartRate), 122, Canvas.SMALL, Graphics.COLOR_BLACK);
        } else if (!recording) {
            drawNotRecording(120);
        } else {
            _c.centred(st != null ? _c.fit(st.detail, Canvas.SMALL, 280) : format(Rez.Strings.Lap, [s.lap]), 120, Canvas.SMALL, _p.dim);
        }
        drawTimer(Clock.full(st != null ? st.seconds - s.stepTime : s.stepTime));
        if (st != null && p != null) {
            _c.centred(format(Rez.Strings.RoundStep, [st.round, p.rounds, s.index + 1, p.steps.size()]), 288, Canvas.SMALL, _p.dim);
        } else {
            _c.right(say(Rez.Strings.Total), 219, 288, Canvas.SMALL, _p.dim);
            _c.left(Clock.full(s.total), 229, 289, Canvas.NUMBER, _p.dim);
        }
        drawHeart(heart);
        var next = s.nextStep(), then = say(Rez.Strings.LastStep);
        if (next != null) {
            then = format(Rez.Strings.Next, [next.label + " " + Clock.brief(next.seconds)]);
        } else if (p == null) {
            then = format(Rez.Strings.Next, [phase(Kinds.next(s.kind))]);
        }
        _c.centred(then, 398, Canvas.SMALL, _p.dim);
    }

    // As large as the ring leaves room for: an hour and more needs the smaller digits.
    private function drawTimer(time as String) as Void {
        _c.centred(time, 210, _c.wide(time, Canvas.NUMBER_LARGE) > 345 ? Canvas.NUMBER_LONG : Canvas.NUMBER_LARGE, _p.text);
    }

    // The heart, the number and the zone's badge, in a box wide enough for three digits and the
    // badge and centred once, filled from the right: only the heart moves when the number gains a
    // digit, and the badge's place is kept below zone 1 (§5.4).
    private function drawHeart(heart as HeartRate) as Void {
        var zone = heart.zoneNow(), text = rate(heart), colour = _p.rate(zone);
        var boxRight = Canvas.MIDDLE + (34 + 10 + _c.wide("188", Canvas.NUMBER_MEDIUM) + 12 + 52) / 2;
        var digits = boxRight - 52 - 12;
        _c.heart(digits - _c.wide(text, Canvas.NUMBER_MEDIUM) - 10 - 17, 340, 34,
            zone > 0 ? colour : (zone == 0 ? _p.bad : _p.faint));
        _c.right(text, digits, 340, Canvas.NUMBER_MEDIUM, colour);
        if (zone > 0) {
            _c.pill(boxRight - 52, 321, 52, 38, 10, colour);
            _c.text("Z" + zone, boxRight - 26, 341, Canvas.NUMBER, Graphics.COLOR_BLACK, Graphics.TEXT_JUSTIFY_CENTER);
        } else if (zone < 0) {
            _c.centred(say(Rez.Strings.NoSignal), 369, Canvas.SMALL, _p.dim);
        }
    }

    // ---- the large layout (§5.4.1): few things on a page, each of them large

    // Its first page's block, in units: the timer above the heart rate, the zone's pill left of its digits,
    // GAP from them; and "no signal" under them without a signal.
    static const LARGE_TIMER_Y = 168;
    static const LARGE_RATE_Y = 304;
    static const LARGE_PILL_Y = 280;
    static const LARGE_PILL_W = 66;
    static const LARGE_PILL_H = 44;
    static const LARGE_PILL_R = 11;
    static const LARGE_GAP = 16;
    static const LARGE_QUIET_Y = 380;
    // The widest the timer is drawn in its large digits, the step's name in its own, and the step page's
    // lines in theirs, before each drops to its smaller cut, and is then cut short where it still does
    // not fit; and the two cuts of each, the larger first (design/design.md §5.7).
    static const LARGE_TIMER_MOST = 360;
    static const LARGE_NAME_MOST = 300;
    static const LARGE_LINE_MOST = 340;
    static const LARGE_TIMER_FONTS = [Canvas.NUMBER_HUGE, Canvas.NUMBER_LONG] as Array<Number>;
    static const LARGE_NAME_FONTS = [Canvas.STEP, Canvas.LINE] as Array<Number>;
    static const LARGE_LINE_FONTS = [Canvas.LINE, Canvas.MEDIUM] as Array<Number>;
    // Page 1's phase label, and the warning's badge in its place: left, top, width, height, corner, and
    // its text's line. The step page's lines (its name, its detail, where in the session, what comes next,
    // its timer), its frame's radius and pen (just inside the zone ring), and its badge, as page 1's.
    static const LARGE_PHASE_Y = 74;
    static const LARGE_PHASE_FONT = Canvas.LARGE;
    static const LARGE_NOW_BADGE = [109, 52, 236, 40, 20, 73] as Array<Number>;
    static const LARGE_STEP_LINES = [118, 186, 250, 318, 382] as Array<Number>;
    static const LARGE_STEP_TIMER_FONT = Canvas.NUMBER_LINE;
    static const LARGE_FRAME = [203, 3] as Array<Number>;
    static const LARGE_STEP_BADGE = [109, 34, 236, 38, 19, 54] as Array<Number>;

    // Whether a text this wide, in units, is drawn in its larger cut, given the widest that cut may be:
    // the one rule the simulator's drawLargeNow and drawLargeStep choose a cut by.
    static function larger(wide as Float, most as Number) as Boolean {
        return wide <= most;
    }

    // Of a text's two cuts, the one it is drawn in.
    private function cut(text as String, fonts as Array<Number>, most as Number) as Number {
        return larger(_c.wide(text, fonts[0]), most) ? fonts[0] : fonts[1];
    }

    // Where the block stands, the timer's width and the heart rate's given: the right edge the two lines
    // are aligned on, the wider of them centred, and the pill's left edge (the simulator's drawLargeNow).
    static function block(timerWide as Float, rateWide as Float, signal as Boolean) as [Float, Float] {
        var line = (signal ? LARGE_PILL_W + LARGE_GAP : 0) + rateWide;
        var right = Canvas.MIDDLE + (timerWide > line ? timerWide : line) / 2;
        return [right, right - rateWide - LARGE_GAP - LARGE_PILL_W];
    }

    // The warning's badge: a pill and its text, the one of page 1 or of the step page.
    private function drawBadge(at as Array<Number>) as Void {
        _c.pill(at[0], at[1], at[2], at[3], at[4], _p.bad);
        _c.centred(say(Rez.Strings.HighHeartRate), at[5], Canvas.SMALL, Graphics.COLOR_BLACK);
    }

    // Page 1: the timer and the heart rate, the same size, one above the other, under the phase label,
    // which the warning's badge or NOT RECORDING (Premium) replaces, the badge first (§5.4.3, §7.1).
    private function drawLargeNow(s as Session, heart as HeartRate, recording as Boolean) as Void {
        var st = s.step(), zone = heart.zoneNow(), signal = zone >= 0;
        if (s.warning) {
            drawBadge(LARGE_NOW_BADGE);
        } else if (!recording) {
            drawNotRecording(LARGE_PHASE_Y);
        } else {
            _c.centred(st != null ? st.label.toUpper() : upper(s.kind), LARGE_PHASE_Y, LARGE_PHASE_FONT, _p.kinds[s.kind]);
        }
        // An hour and more is too wide for the large digits.
        var time = Clock.full(st != null ? st.seconds - s.stepTime : s.stepTime);
        var timerFont = cut(time, LARGE_TIMER_FONTS, LARGE_TIMER_MOST);
        var text = rate(heart), rateWide = _c.wide(text, Canvas.NUMBER_HUGE);
        var at = block(_c.wide(time, timerFont), rateWide, signal), right = at[0];
        _c.right(time, right, LARGE_TIMER_Y, timerFont, _p.text);
        _c.box(Canvas.MIDDLE - 120, 234, 240, 2, _p.faint);
        if (signal) {
            // Below zone 1 the pill reads Z0, in light text on the ring's grey for it.
            _c.pill(at[1], LARGE_PILL_Y, LARGE_PILL_W, LARGE_PILL_H, LARGE_PILL_R, zone > 0 ? _p.rate(zone) : _p.ring(0));
            _c.text("Z" + zone, at[1] + LARGE_PILL_W / 2, LARGE_PILL_Y + 22, Canvas.NUMBER,
                zone > 0 ? Graphics.COLOR_BLACK : _p.rate(0), Graphics.TEXT_JUSTIFY_CENTER);
        }
        _c.right(text, right, LARGE_RATE_Y, Canvas.NUMBER_HUGE, _p.rate(zone));
        if (!signal) {
            _c.right(say(Rez.Strings.NoSignal), right, LARGE_QUIET_Y, Canvas.SMALL, _p.dim);
        }
    }

    // Page 2: what the step is, where in the session, and what comes next, framed in the step's colour
    // while it shows by itself. A warning's badge stays above the step, so that the page never hides it.
    private function drawLargeStep(s as Session, recording as Boolean, byItself as Boolean) as Void {
        var st = s.step(), p = s.program, colour = _p.kinds[s.kind], y = LARGE_STEP_LINES;
        if (byItself) {
            _c.arc(LARGE_FRAME[0], LARGE_FRAME[1], 0, 360, colour);
        }
        if (s.warning) {
            drawBadge(LARGE_STEP_BADGE);
        }
        // The name in its own cut, or in the lines' where it does not fit inside the frame, cut short only then.
        var name = st != null ? st.label.toUpper() : upper(s.kind), nameFont = cut(name, LARGE_NAME_FONTS, LARGE_NAME_MOST);
        _c.centred(_c.fit(name, nameFont, LARGE_NAME_MOST), y[0], nameFont, colour);
        if (!recording) {
            drawLargeLine(notRecording(), y[1], _p.bad);
        } else if (st == null) {
            drawLargeLine(format(Rez.Strings.Lap, [s.lap]), y[1], _p.text);
        } else if (st.detail.length() > 0) {
            drawLargeLine(st.detail, y[1], _p.text);
        }
        drawLargeLine(st != null && p != null ? format(Rez.Strings.RoundOf, [st.round, p.rounds])
            : format(Rez.Strings.TotalOf, [Clock.full(s.total)]), y[2], _p.text);
        var next = s.nextStep(), then = say(Rez.Strings.LastStep);
        if (next != null) {
            then = format(Rez.Strings.NextOf, [next.label + " " + Clock.brief(next.seconds)]);
        } else if (p == null) {
            then = format(Rez.Strings.NextOf, [phase(Kinds.next(s.kind))]);
        }
        drawLargeLine(then, y[3], _p.dim);
        _c.centred(Clock.full(st != null ? st.seconds - s.stepTime : s.stepTime), y[4], LARGE_STEP_TIMER_FONT, _p.dim);
    }

    // A line of the step page: large, smaller where it does not fit, and cut short where it still does not.
    private function drawLargeLine(text as String, y as Number, colour as Number) as Void {
        var font = cut(text, LARGE_LINE_FONTS, LARGE_LINE_MOST);
        _c.centred(_c.fit(text, font, LARGE_LINE_MOST), y, font, colour);
    }

    private function drawBanner(s as Session) as Void {
        var st = s.step(), colour = _p.kinds[s.kind];
        _c.pill(72, 158, 310, 144, 24, _p.panel);
        _c.frame(72, 158, 310, 144, 24, 4, colour);
        _c.icon(s.kind, 122, 210, 24, colour, false);
        _c.left(_c.fit(st != null ? st.label.toUpper() : upper(s.kind), Canvas.LARGE, 212), 158, 210, Canvas.LARGE, _p.text);
        var sub = say(Rez.Strings.PhaseStarted);
        if (st != null) {
            sub = Clock.brief(st.seconds) + " · " + st.detail;
        }
        _c.centred(_c.fit(sub, Canvas.SMALL, 270), 260, Canvas.SMALL, _p.dim);
    }

    private function drawTotals(s as Session) as Void {
        _c.centred(say(Rez.Strings.SessionTitle), 74, Canvas.MEDIUM, _p.dim);
        var labels = [Rez.Strings.Total, Rez.Strings.Heat, Rez.Strings.Cold, Rez.Strings.Rest, Rez.Strings.MaxHr] as Array<ResourceId>;
        var values = [Clock.full(s.total), Clock.full(s.kindTimes[Kinds.HEAT]), Clock.full(s.kindTimes[Kinds.COLD]),
            Clock.full(s.kindTimes[Kinds.REST]), s.heartMost > 0 ? s.heartMost.toString() : "--"] as Array<String>;
        var colours = [_p.text, _p.kinds[Kinds.HEAT], _p.kinds[Kinds.COLD], _p.kinds[Kinds.REST], _p.text] as Array<Number>;
        for (var i = 0; i < labels.size(); i++) {
            _c.left(say(labels[i]), 96, 128 + i * 54, Canvas.MEDIUM, _p.dim);
            _c.right(values[i], 358, 128 + i * 54, Canvas.NUMBER, colours[i]);
        }
    }

    // Lite starts no recording, so it is never refused one.
    (:lite)
    private function drawNotRecording(y as Number) as Void {
    }

    (:lite)
    private function notRecording() as String {
        return "";
    }

    // In the step detail's place (packed, at 120), or the phase label's (large, page 1), in the small
    // labels the warning's badge has.
    (:premium)
    private function drawNotRecording(y as Number) as Void {
        _c.centred(notRecording(), y, Canvas.SMALL, _p.bad);
    }

    (:premium)
    private function notRecording() as String {
        return say(Rez.Strings.NotRecording);
    }

    // ---- the summary (§5.5)

    private function drawSummary(flow as Flow) as Void {
        var s = flow.session;
        if (s == null) {
            return;
        }
        var p = s.program, signs = flow.saved ? _p.good : _p.bad;
        _c.icon(flow.saved ? Icons.SAVE : Icons.DISCARD, Canvas.MIDDLE, 70, 22, signs, false);
        var head = header(flow), headWide = _c.wide(head, Canvas.MEDIUM);
        var name = _c.fit(p != null ? p.name : say(Rez.Strings.Tracker), Canvas.MEDIUM, 300 - headWide);
        var x = Canvas.MIDDLE - (headWide + _c.wide(name, Canvas.MEDIUM)) / 2;
        _c.left(head, x, 120, Canvas.MEDIUM, _p.text);
        _c.left(name, x + headWide, 120, Canvas.MEDIUM, _p.dim);

        var labels = [Rez.Strings.Time, p != null ? Rez.Strings.Rounds : Rez.Strings.HeatLaps, Rez.Strings.Heat,
            Rez.Strings.Cold, Rez.Strings.MeanMaxHr] as Array<ResourceId>;
        var values = [Clock.full(s.total), s.rounds.toString(), Clock.full(s.kindTimes[Kinds.HEAT]),
            Clock.full(s.kindTimes[Kinds.COLD]), s.heartMost > 0 ? s.heartMean() + "/" + s.heartMost : "--"] as Array<String>;
        var colours = [_p.text, _p.text, _p.kinds[Kinds.HEAT], _p.kinds[Kinds.COLD], _p.text] as Array<Number>;
        if (s.warnings > 0) {
            labels[1] = Rez.Strings.Warnings;
            values[1] = s.warnings + "× " + Clock.full(s.warningTime);
            colours[1] = _p.bad;
        }
        for (var i = 0; i < labels.size(); i++) {
            var y = 170 + i * 40;
            _c.right(values[i], 356, y, Canvas.NUMBER, colours[i]);
            // The label takes what the value leaves, so the two never overlap.
            _c.left(_c.fit(say(labels[i]), Canvas.SMALL, 244 - _c.wide(values[i], Canvas.NUMBER)), 98, y, Canvas.SMALL, _p.dim);
        }
        drawStrip(flow, s);
        _c.startHint(_p.good);
    }

    // "Ended:" in Lite, which records nothing; "Saved:" or "Not saved:" in Premium.
    (:lite)
    private function header(flow as Flow) as String {
        return say(Rez.Strings.Ended);
    }

    // Lite's strip is the time in each zone.
    (:lite)
    private function drawStrip(flow as Flow, s as Session) as Void {
        drawZoneTimes(s, 366, 16);
    }

    (:premium)
    private function header(flow as Flow) as String {
        if (!flow.premium) {
            return say(Rez.Strings.Ended);
        }
        return say(flow.saved ? Rez.Strings.Saved : Rez.Strings.NotSaved);
    }

    (:premium)
    private function drawStrip(flow as Flow, s as Session) as Void {
        var strip = flow.settings.zoneStrip;
        if (!flow.saved) {
            _c.centred(say(Rez.Strings.SaveAgain), 376, Canvas.SMALL, _p.bad);
        } else if (strip == Settings.BOTH) {
            drawTimeline(s, 360, 12);
            drawZoneTimes(s, 377, 12);
        } else if (strip == Settings.TIMELINE) {
            drawTimeline(s, 366, 16);
        } else {
            drawZoneTimes(s, 366, 16);
        }
    }

    // The strips span the rows above them, 98 to 356.
    private function drawZoneTimes(s as Session, y as Number, h as Number) as Void {
        var all = 0, before = 0;
        for (var z = 0; z < 6; z++) {
            all += s.zoneTimes[z];
        }
        for (var z = 0; z < 6 && all > 0; z++) {
            if (s.zoneTimes[z] > 0) {
                _c.span(98 + 258.0 * before / all, 98 + 258.0 * (before + s.zoneTimes[z]) / all, y, h, _p.zones[z]);
                before += s.zoneTimes[z];
            }
        }
    }

    (:premium)
    private function drawTimeline(s as Session, y as Number, h as Number) as Void {
        var line = s.timeline;
        for (var i = 0; i < line.size(); i++) {
            var to = i + 1 < line.size() ? line.starts[i + 1] : s.total;
            _c.span(98 + 258.0 * line.starts[i] / s.total, 98 + 258.0 * to / s.total, y, h, _p.ring(line.zones[i]));
        }
        for (var i = 0; i < s.marks.size(); i++) {
            if (s.marks[i] > 0 && s.marks[i] < s.total) {
                _c.box(97 + 258.0 * s.marks[i] / s.total, y, 2, h, Graphics.COLOR_BLACK);
            }
        }
    }

}
