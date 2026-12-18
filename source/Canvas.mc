using Toybox.Application;
using Toybox.Graphics;
using Toybox.Math;

import Toybox.Lang;


// What the screens draw with: the fonts, the colours, and the shapes design/simulations/watch.html
// draws. Every length and position is in 454ths of the screen's width, the simulator's own unit, so
// that the two can be held side by side; px() turns it into pixels.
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
        NUMBER_LARGE
    }

    var palette as Palette;
    var width as Number;
    private var _dc as Graphics.Dc?;
    private var _fonts as Array<Graphics.FontType>;

    function initialize(width as Number) {
        self.width = width;
        palette = new Palette();
        var ids = [Rez.Fonts.LabelSmall, Rez.Fonts.LabelMedium, Rez.Fonts.LabelLarge, Rez.Fonts.NumberSmall,
            Rez.Fonts.NumberMedium, Rez.Fonts.NumberLong, Rez.Fonts.NumberLarge] as Array<ResourceId>;
        _fonts = [] as Array<Graphics.FontType>;
        for (var i = 0; i < ids.size(); i++) {
            _fonts.add(Application.loadResource(ids[i]) as Graphics.FontType);
        }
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
        return dc().getTextWidthInPixels(text, _fonts[font]) * UNITS.toFloat() / width;
    }

    // The text centred on y as a browser centres it, by the em box: a label's line box reaches a
    // fifth of an em below its baseline and none above its ascent, which sets it too low.
    function text(text as String, x as Numeric, y as Numeric, font as Number, colour as Number, justify as Graphics.TextJustification) as Void {
        var up = font <= LARGE ? Math.round(Graphics.getFontHeight(_fonts[font]) * 0.056).toNumber() : 0;
        ink(colour);
        dc().drawText(px(x), px(y) - up, _fonts[font], text, justify | Graphics.TEXT_JUSTIFY_VCENTER);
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
        ink(colour);
        dc().setPenWidth(px(pen));
        if (to - from >= 360) {
            dc().drawCircle(width / 2, width / 2, px(radius));
        } else {
            dc().drawArc(width / 2, width / 2, px(radius), Graphics.ARC_CLOCKWISE, degrees(from), degrees(to));
        }
        dc().setPenWidth(1);
    }

    // Garmin counts degrees anticlockwise from three o'clock.
    private function degrees(clockwise as Numeric) as Float {
        var d = 90.0 - clockwise.toFloat();
        return d < 0 ? d + 360.0 : d;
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
