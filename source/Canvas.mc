using Toybox.Application;
using Toybox.Graphics;
using Toybox.Math;

import Toybox.Lang;


// What the screens draw with: the fonts, the colours, and the shapes design/simulations/watch.html
// draws. Every length and position is in 454ths of the screen's width, the simulator's own unit, so
// that the two can be held side by side; px() turns it into pixels.
//
// The fonts are one of two sets, by the Font setting (design/design.md §5.7): Sauuna's, or Barlow's
// (Barlow Semi Condensed and Inconsolata). Only the chosen set is loaded; use() swaps it. CREDIT is
// Barlow's small label font whichever set is chosen, for About's credit: Sauuna has no ł or ś.
//
// The loaded fonts are the app's, not a canvas's: every view's canvas draws with the ones in Typefaces,
// so a view left hidden under another (the app's view under About, opened from the settings) holds no
// set of its own, and a change of the setting releases the old set wherever it was loaded.
module Typefaces {

    var set as Number = -1;
    var fonts as Array<Graphics.FontType> = [] as Array<Graphics.FontType>;
    var ups as Array<Number> = [] as Array<Number>;
    // Barlow's small label font while Sauuna is the set, loaded by About and released when it closes.
    var credit as Graphics.FontType? = null;

    // Loads the set's fonts, if they are not the ones loaded: the setting changed. The old ones go
    // first, so that the two sets are never held at once.
    function use(chosen as Number) as Void {
        chosen = chosen == Settings.BARLOW ? Settings.BARLOW : Settings.SAUUNA;
        if (chosen == set) {
            return;
        }
        fonts = [] as Array<Graphics.FontType>;
        ups = [] as Array<Number>;
        credit = null;
        set = chosen;
        var ids = Canvas.ids(chosen);
        for (var i = 0; i < ids.size(); i++) {
            var font = Application.loadResource(ids[i]) as Graphics.FontType;
            fonts.add(font);
            ups.add(Canvas.up(chosen, i, font));
        }
    }

    // About's credit font, the set's own small label font when the set is Barlow's.
    function creditFont() as Graphics.FontType {
        if (set == Settings.BARLOW) {
            return fonts[Canvas.SMALL];
        }
        var font = credit;
        if (font == null) {
            font = Application.loadResource(Rez.Fonts.LabelSmall) as Graphics.FontType;
            credit = font;
        }
        return font;
    }

    function dropCredit() as Void {
        credit = null;
    }

}

class Canvas {

    static const UNITS = 454;
    static const MIDDLE = 227;

    enum {
        SMALL,          // labels
        MEDIUM,
        LARGE,
        NUMBER,         // numbers, monospaced
        NUMBER_MEDIUM,
        NUMBER_LONG,
        NUMBER_LARGE,
        // The large running screen's (design/design.md §5.4.1, §5.7): the phase label over the timer,
        // the step page's name and lines (labels), its timer, and the timer and heart rate.
        PHASE,
        STEP,
        LINE,
        NUMBER_LINE,
        NUMBER_HUGE,
        CREDIT          // About's credit, in Barlow's SMALL
    }

    // How many fonts a set has: SMALL to NUMBER_HUGE.
    static const FONTS = NUMBER_HUGE + 1;

    // Where a text sits on the y it is drawn at, as a browser centres it (textBaseline middle) by its
    // em box, against the watch, which centres its line box. Barlow's line box (an em and a fifth,
    // all above or at its ascent) puts a label low: up by 0.056 of its height. Sauuna's (its line
    // gap is in it) puts a text high: its baseline goes a third of an em less 0.0047, 0.3281 em, below
    // the middle in Chrome, and the line box's height is its em times 1.2, rounded up, so the text
    // moves up by its ascent less 0.7734 of its height (0.5 + 0.3281 / 1.2), a negative number.
    static const BARLOW_UP = 0.056;
    static const SAUUNA_MIDDLE = 0.7734;

    var palette as Palette;
    var width as Number;
    private var _dc as Graphics.Dc?;

    // set: Settings.SAUUNA or Settings.BARLOW.
    function initialize(width as Number, set as Number) {
        self.width = width;
        palette = new Palette();
        use(set);
    }

    // A set's fonts, SMALL to NUMBER_HUGE.
    static function ids(set as Number) as Array<ResourceId> {
        if (set == Settings.BARLOW) {
            return [Rez.Fonts.LabelSmall, Rez.Fonts.LabelMedium, Rez.Fonts.LabelLarge, Rez.Fonts.NumberSmall,
                Rez.Fonts.NumberMedium, Rez.Fonts.NumberLong, Rez.Fonts.NumberLarge, Rez.Fonts.LabelPhase,
                Rez.Fonts.LabelStep, Rez.Fonts.LabelLine, Rez.Fonts.NumberLine, Rez.Fonts.NumberHuge] as Array<ResourceId>;
        }
        return [Rez.Fonts.SauunaLabelSmall, Rez.Fonts.SauunaLabelMedium, Rez.Fonts.SauunaLabelLarge, Rez.Fonts.SauunaNumberSmall,
            Rez.Fonts.SauunaNumberMedium, Rez.Fonts.SauunaNumberLong, Rez.Fonts.SauunaNumberLarge, Rez.Fonts.SauunaLabelPhase,
            Rez.Fonts.SauunaLabelStep, Rez.Fonts.SauunaLabelLine, Rez.Fonts.SauunaNumberLine, Rez.Fonts.SauunaNumberHuge] as Array<ResourceId>;
    }

    // Whether the font is a label's, not a number's.
    static function label(font as Number) as Boolean {
        return font <= LARGE || (font >= PHASE && font <= LINE) || font == CREDIT;
    }

    // The set to draw with: Typefaces loads it, if it is not the one loaded.
    function use(set as Number) as Void {
        Typefaces.use(set);
    }

    // How far up a text in the font is moved from the line box's centre, in pixels (BARLOW_UP,
    // SAUUNA_MIDDLE). Barlow's numbers are not moved: the simulator draws them in a stand-in.
    static function up(set as Number, font as Number, f as Graphics.FontType) as Number {
        var height = Graphics.getFontHeight(f);
        if (set == Settings.SAUUNA) {
            return Math.round(Graphics.getFontAscent(f) - height * SAUUNA_MIDDLE).toNumber();
        }
        return label(font) ? Math.round(height * BARLOW_UP).toNumber() : 0;
    }

    // The font a text is drawn in, and how far up it is moved.
    private function face(font as Number) as Graphics.FontType {
        return font == CREDIT ? Typefaces.creditFont() : Typefaces.fonts[font];
    }

    private function lift(font as Number) as Number {
        return font == CREDIT ? up(Settings.BARLOW, CREDIT, face(CREDIT)) : Typefaces.ups[font];
    }

    // Everything below draws on dc, from the top of an update to its end.
    function begin(dc as Graphics.Dc) as Void {
        _dc = dc;
        dc.setAntiAlias(true);
        dc.setColor(palette.text, Graphics.COLOR_BLACK);
        dc.clear();
    }

    function end() as Void {
        _dc = null;
    }

    private function dc() as Graphics.Dc {
        return _dc as Graphics.Dc;
    }

    function px(units as Numeric) as Number {
        return Math.round(units.toFloat() * width / UNITS).toNumber();
    }

    private function ink(colour as Number) as Void {
        dc().setColor(colour, Graphics.COLOR_TRANSPARENT);
    }

    // ---- text

    // A text's width, in units.
    function wide(text as String, font as Number) as Float {
        return dc().getTextWidthInPixels(text, face(font)) * UNITS.toFloat() / width;
    }

    // The text centred on y as a browser centres it, by the em box (BARLOW_UP, SAUUNA_MIDDLE).
    function text(text as String, x as Numeric, y as Numeric, font as Number, colour as Number, justify as Graphics.TextJustification) as Void {
        ink(colour);
        dc().drawText(px(x), px(y) - lift(font), face(font), text, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function centred(text as String, y as Numeric, font as Number, colour as Number) as Void {
        self.text(text, MIDDLE, y, font, colour, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function left(text as String, x as Numeric, y as Numeric, font as Number, colour as Number) as Void {
        self.text(text, x, y, font, colour, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function right(text as String, x as Numeric, y as Numeric, font as Number, colour as Number) as Void {
        self.text(text, x, y, font, colour, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    // The text, cut with an ellipsis where it is wider than most.
    function fit(text as String, font as Number, most as Numeric) as String {
        if (wide(text, font) <= most) {
            return text;
        }
        var n = text.length() - 1;
        while (n > 1 && wide(text.substring(0, n) + "…", font) > most) {
            n--;
        }
        return text.substring(0, n) + "…";
    }

    // Lines of a text centred one under another from y, step apart, each as long as the round
    // screen lets it be there. Returns where the next line would go.
    function paragraph(text as String, y as Numeric, step as Numeric, font as Number, colour as Number) as Numeric {
        var rest = text;
        while (rest.length() > 0) {
            var line = rest, most = chord(y);
            while (wide(line, font) > most) {
                var cut = lastSpace(line);
                if (cut == null) {
                    line = fit(line, font, most);
                    break;
                }
                line = line.substring(0, cut) as String;
            }
            centred(line, y, font, colour);
            y += step;
            rest = line.length() < rest.length() ? rest.substring(line.length() + 1, rest.length()) as String : "";
        }
        return y;
    }

    // The room for text at a height, within a margin of the screen's edge.
    private function chord(y as Numeric) as Float {
        var off = (y - MIDDLE).abs() + 12.0, r = 206.0;
        return off < r ? 2 * Math.sqrt(r * r - off * off).toFloat() : 0.0;
    }

    private static function lastSpace(text as String) as Number? {
        for (var i = text.length() - 1; i > 0; i--) {
            if (" ".equals(text.substring(i, i + 1))) {
                return i;
            }
        }
        return null;
    }

    // ---- shapes

    function box(x as Numeric, y as Numeric, w as Numeric, h as Numeric, colour as Number) as Void {
        ink(colour);
        dc().fillRectangle(px(x), px(y), px(w), px(h));
    }

    // A stretch of a strip, from x0 to x1: ends on the pixel the next one starts on.
    function span(x0 as Numeric, x1 as Numeric, y as Numeric, h as Numeric, colour as Number) as Void {
        var from = px(x0), to = px(x1);
        ink(colour);
        dc().fillRectangle(from, px(y), to > from ? to - from : 1, px(h));
    }

    function pill(x as Numeric, y as Numeric, w as Numeric, h as Numeric, radius as Numeric, colour as Number) as Void {
        ink(colour);
        dc().fillRoundedRectangle(px(x), px(y), px(w), px(h), px(radius));
    }

    function frame(x as Numeric, y as Numeric, w as Numeric, h as Numeric, radius as Numeric, pen as Numeric, colour as Number) as Void {
        ink(colour);
        dc().setPenWidth(px(pen));
        dc().drawRoundedRectangle(px(x), px(y), px(w), px(h), px(radius));
        dc().setPenWidth(1);
    }

    function disc(x as Numeric, y as Numeric, radius as Numeric, colour as Number) as Void {
        ink(colour);
        dc().fillCircle(px(x), px(y), px(radius));
    }

    // A triangle pointing up: its apex at x, y apex, its base at y base, half wide either side.
    function triangle(x as Numeric, apex as Numeric, base as Numeric, half as Numeric, colour as Number) as Void {
        var u = width.toFloat() / UNITS, cx = x.toFloat() * u, top = apex.toFloat() * u, bottom = base.toFloat() * u, h = half.toFloat() * u;
        ink(colour);
        dc().fillPolygon([[cx, top], [cx + h, bottom], [cx - h, bottom]] as Array<Graphics.Point2D>);
    }

    // The whole screen: the warning's flash.
    function fill(colour as Number) as Void {
        ink(colour);
        dc().fillRectangle(0, 0, width, width);
    }

    // An arc about the screen's centre, clockwise between two angles from twelve o'clock, in degrees.
    function arc(radius as Numeric, pen as Numeric, from as Numeric, to as Numeric, colour as Number) as Void {
        if (to <= from) {
            return;
        }
        var ends = Arcs.whole(from, to);
        ink(colour);
        dc().setPenWidth(px(pen));
        if (ends == null) {
            dc().drawCircle(width / 2, width / 2, px(radius));
        } else {
            dc().drawArc(width / 2, width / 2, px(radius), Graphics.ARC_CLOCKWISE, ends[0], ends[1]);
        }
        dc().setPenWidth(1);
    }

    // A line from the centre's direction, across the ring: where the step is now.
    function spoke(angle as Numeric, from as Numeric, to as Numeric, pen as Numeric, colour as Number) as Void {
        var a = Math.toRadians(angle - 90.0);
        var c = Math.cos(a), s = Math.sin(a), r0 = from.toFloat() * width / UNITS, r1 = to.toFloat() * width / UNITS;
        var m = width / 2.0;
        ink(colour);
        dc().setPenWidth(px(pen));
        dc().drawLine(m + c * r0, m + s * r0, m + c * r1, m + s * r1);
        dc().setPenWidth(1);
    }

    // The mark beside the START button: it does something here.
    function startHint(colour as Number) as Void {
        arc(221, 6, 47, 63, colour);
    }

    // Where the list is, on the right, as Garmin's own lists show it.
    function scrollBar(count as Number, at as Number) as Void {
        if (count < 2) {
            return;
        }
        var part = 56.0 / count;
        arc(214, 4, 62, 118, palette.faint);
        arc(214, 6, 62 + at * part + 1, 62 + (at + 1) * part - 1, palette.text);
    }

    function icon(icon as Number, x as Numeric, y as Numeric, radius as Numeric, colour as Number, faded as Boolean) as Void {
        Icons.draw(dc(), icon, px(x), px(y), px(radius), faded ? Palette.faded(colour, 0.5) : colour, faded);
    }

    // The heart, size units wide and high, about its centre: two lobes and a point.
    function heart(x as Numeric, y as Numeric, size as Numeric, colour as Number) as Void {
        var u = size.toFloat() / 20 * width / UNITS;
        var cx = x.toFloat() * width / UNITS, cy = y.toFloat() * width / UNITS;
        ink(colour);
        var r = 4.9 * u;
        dc().fillCircle(cx - 4.1 * u, cy - 4.6 * u, r);
        dc().fillCircle(cx + 4.1 * u, cy - 4.6 * u, r);
        dc().fillPolygon([[cx - 8.6 * u, cy - 2.5 * u], [cx, cy - 6.5 * u], [cx + 8.6 * u, cy - 2.5 * u], [cx, cy + 8 * u]] as Array<Graphics.Point2D>);
    }

}
