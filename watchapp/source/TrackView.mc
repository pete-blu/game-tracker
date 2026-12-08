import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

//! After an outdoor game: the GPS track drawn as a line (no map), scaled to fit
//! the screen with north up. Green dot = start, red dot = finish.
class TrackView extends WatchUi.View {

    hidden var _game as Game;

    function initialize(game as Game) {
        View.initialize();
        _game = game;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.drawText(w / 2, h * 10 / 100, Graphics.FONT_XTINY, tr(Rez.Strings.TrackTitle), c);

        var lat = _game.trackLat;
        var lon = _game.trackLon;
        var n = lat.size();
        if (n < 2) {
            dc.drawText(w / 2, h / 2, Graphics.FONT_SMALL, tr(Rez.Strings.NoTrack), c);
            return;
        }

        // Flat projection: x = longitude scaled by cos(latitude), y = latitude.
        // Fine for the size of a playing field.
        var cosLat = Math.cos(lat[0]).toFloat();
        var minX = lon[0] * cosLat;
        var maxX = minX;
        var minY = lat[0];
        var maxY = minY;
        for (var i = 1; i < n; i++) {
            var x = lon[i] * cosLat;
            var y = lat[i];
            if (x < minX) { minX = x; }
            if (x > maxX) { maxX = x; }
            if (y < minY) { minY = y; }
            if (y > maxY) { maxY = y; }
        }

        // Fit inside a square in the middle of the screen (keeps clear of a
        // round screen's edges), same scale both ways so the shape is true.
        var box = ((w < h) ? w : h) * 60 / 100;
        var spanX = maxX - minX;
        var spanY = maxY - minY;
        var span = (spanX > spanY) ? spanX : spanY;
        if (span <= 0.0) {
            span = 0.000001;
        }
        var scale = box / span;
        var cx = w / 2;
        var cy = h * 50 / 100;
        var midX = (minX + maxX) / 2.0;
        var midY = (minY + maxY) / 2.0;

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((w >= 300) ? 4 : 2);
        var px = cx + ((lon[0] * cosLat - midX) * scale).toNumber();
        var py = cy - ((lat[0] - midY) * scale).toNumber();
        var startX = px;
        var startY = py;
        for (var i = 1; i < n; i++) {
            var qx = cx + ((lon[i] * cosLat - midX) * scale).toNumber();
            var qy = cy - ((lat[i] - midY) * scale).toNumber();
            dc.drawLine(px, py, qx, qy);
            px = qx;
            py = qy;
        }
        dc.setPenWidth(1);

        var r = (w >= 300) ? 7 : 4;
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(startX, startY, r);
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px, py, r);

        // Distance under the track
        var dist = _game.distance();
        if (dist != null) {
            var metric = System.getDeviceSettings().distanceUnits == System.UNIT_METRIC;
            var text = (metric ? dist / 1000.0 : dist / 1609.344).format("%.2f") + (metric ? " km" : " mi");
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 86 / 100, Graphics.FONT_SMALL, text, c);
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var hint = tr(Rez.Strings.TapBack);
        while (hint.length() > 1 && dc.getTextWidthInPixels(hint, Graphics.FONT_XTINY) > w * 46 / 100) {
            hint = hint.substring(0, hint.length() - 1) as String;
        }
        dc.drawText(w / 2, h * 94 / 100, Graphics.FONT_XTINY, hint, c);
    }
}

//! Any button, tap or swipe returns to the score screen.
class TrackDelegate extends WatchUi.BehaviorDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        BehaviorDelegate.initialize();
        _game = game;
    }

    // Buttons and gestures that arrive as behaviors (UP/DOWN, swipe up/down,
    // BACK, swipe right, START, tap).
    function onPreviousPage() as Boolean { return back(); }
    function onNextPage() as Boolean { return back(); }
    function onBack() as Boolean { return back(); }
    function onSelect() as Boolean { return back(); }

    // Anything that doesn't arrive as a behavior (e.g. a swipe left).
    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean { return back(); }
    function onTap(evt as WatchUi.ClickEvent) as Boolean { return back(); }

    hidden function back() as Boolean {
        if (_game.trackOpen) {
            _game.trackOpen = false;
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }
}
