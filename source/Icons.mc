using Toybox.Graphics;

import Toybox.Lang;


// The round icons: a white sign on a disc of one colour, as the simulator draws them. The signs'
// points are in hundredths of the disc's radius.
module Icons {

    enum {
        HEAT,       // the first three are the kinds' (Kinds)
        COLD,
        REST,
        TRACKER,
        PROGRAM,
        RESUME,
        SAVE,
        DISCARD,
        BACK
    }

    // Lines, as x0, y0, x1, y1. The heat's waves are six-piece curves.
    function lines(icon as Number) as Array<Number> {
        switch (icon) {
            case COLD:
                return [-50, 0, 50, 0, -25, -43, 25, 43, 25, -43, -25, 43] as Array<Number>;
            case TRACKER:
                return [0, -32, 0, -50, 0, 8, 20, -10] as Array<Number>;
            case PROGRAM:
                return [-12, -30, 46, -30, -12, 0, 46, 0, -12, 30, 46, 30] as Array<Number>;
            case SAVE:
                return [-38, 2, -10, 30, -10, 30, 40, -26] as Array<Number>;
            case DISCARD:
                return [-30, -30, 30, 30, 30, -30, -30, 30] as Array<Number>;
            case BACK:
                return [10, -36, -26, 0, -26, 0, 10, 36] as Array<Number>;
        }
        return [] as Array<Number>;
    }

    const WAVE = [0, 48, 9, 32, 9, 16, 0, 0, -9, -16, -9, -32, 0, -48] as Array<Number>;

    // About x, y, radius r, all in pixels. faded draws it at half strength, for a row not selected.
    function draw(dc as Graphics.Dc, icon as Number, x as Number, y as Number, r as Number, colour as Number, faded as Boolean) as Void {
        var white = faded ? 0x808080 : 0xFFFFFF;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, r);
        dc.setColor(white, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(r * 13 / 100 > 2 ? r * 13 / 100 : 2);
        var points = lines(icon);
        for (var i = 0; i < points.size(); i += 4) {
            dc.drawLine(x + points[i] * r / 100, y + points[i + 1] * r / 100, x + points[i + 2] * r / 100, y + points[i + 3] * r / 100);
        }
        if (icon == HEAT) {
            for (var w = -36; w <= 36; w += 36) {
                for (var i = 0; i + 3 < WAVE.size(); i += 2) {
                    dc.drawLine(x + (w + WAVE[i]) * r / 100, y + WAVE[i + 1] * r / 100,
                        x + (w + WAVE[i + 2]) * r / 100, y + WAVE[i + 3] * r / 100);
                }
            }
        } else if (icon == REST) {
            dc.fillCircle(x, y, r * 42 / 100);
            dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x + r * 22 / 100, y - r * 16 / 100, r * 36 / 100);
        } else if (icon == TRACKER) {
            dc.drawCircle(x, y + r * 8 / 100, r * 40 / 100);
        } else if (icon == PROGRAM) {
            for (var row = -30; row <= 30; row += 30) {
                dc.fillCircle(x - r * 36 / 100, y + row * r / 100, r * 8 / 100 > 1 ? r * 8 / 100 : 1);
            }
        } else if (icon == RESUME) {
            dc.fillPolygon([[x - r * 22 / 100, y - r * 38 / 100], [x + r * 40 / 100, y], [x - r * 22 / 100, y + r * 38 / 100]] as Array<Graphics.Point2D>);
        }
        dc.setPenWidth(1);
    }

}
