import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

//! The one screen of the app: score, activity timer, heart rate, distance,
//! steps and time of day.
class ScoreView extends WatchUi.View {

    hidden var _game as Game;
    hidden var _timer as Timer.Timer?;

    hidden var _usColor as Number = Graphics.COLOR_GREEN;
    hidden var _themColor as Number = Graphics.COLOR_RED;
    hidden var _pauseColor as Number = Graphics.COLOR_YELLOW;

    function initialize(game as Game) {
        View.initialize();
        _game = game;
    }

    function onShow() as Void {
        _timer = new Timer.Timer();
        _timer.start(method(:onTick), 1000, true);
    }

    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function onTick() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var state = _game.state;
        if (state == STATE_READY) {
            drawReady(dc);
        } else if (state == STATE_DISCARDED) {
            drawMessage(dc, "Discarded", "BACK to close");
        } else {
            drawGame(dc);
        }
    }

    // ---- Before the game starts ---------------------------------------------

    hidden function drawReady(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 12 / 100, Graphics.FONT_XTINY, clockText(), c);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 25 / 100, Graphics.FONT_SMALL, _game.locationName(), c);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 36 / 100, Graphics.FONT_MEDIUM, _game.sportName(), c);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 52 / 100, Graphics.FONT_LARGE, "START", c);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 62 / 100, Graphics.FONT_XTINY, "to begin", c);

        if (_game.useGps) {
            var ready = _game.gpsQuality >= Position.QUALITY_GOOD;
            dc.setColor(ready ? Graphics.COLOR_GREEN : Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 74 / 100, Graphics.FONT_SMALL, ready ? "GPS ready" : "Finding GPS...", c);
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 86 / 100, Graphics.FONT_XTINY, "BACK: change sport", c);
    }

    // ---- During and after the game -------------------------------------------

    hidden function drawGame(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var paused = _game.state == STATE_PAUSED;
        var saved = _game.state == STATE_SAVED;

        // Time of day
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 9 / 100, Graphics.FONT_XTINY, clockText(), c);

        // Team names
        var labelFont = Graphics.FONT_XTINY;
        var labelMax = w * 32 / 100;
        dc.setColor(_usColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 30 / 100, h * 19 / 100, labelFont, fitText(dc, _game.usName, labelFont, labelMax), c);
        dc.setColor(_themColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 70 / 100, h * 19 / 100, labelFont, fitText(dc, _game.themName, labelFont, labelMax), c);

        // Score
        var scoreFont = pickFont(dc,
            [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM,
             Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE] as Array<Graphics.FontDefinition>,
            "88", w * 30 / 100, h * 20 / 100);
        var scoreY = h * 33 / 100;
        dc.setColor(_usColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 30 / 100, scoreY, scoreFont, _game.us.format("%d"), c);
        dc.setColor(_themColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 70 / 100, scoreY, scoreFont, _game.them.format("%d"), c);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, scoreY, Graphics.FONT_MEDIUM, "-", c);

        // Activity timer
        var timerFont = pickFont(dc,
            [Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE,
             Graphics.FONT_MEDIUM] as Array<Graphics.FontDefinition>,
            "0:00:00", w * 62 / 100, h * 13 / 100);
        dc.setColor(paused ? _pauseColor : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 52 / 100, timerFont, timerText(_game.timerMs()), c);

        // Heart rate | distance | steps
        var valueFont = pickFont(dc,
            [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY,
             Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>,
            "12345", w * 25 / 100, h * 9 / 100);
        var valueY = h * 67 / 100;
        var labelY = h * 76 / 100;
        var cols = [w * 24 / 100, w / 2, w * 76 / 100];

        var hr = _game.heartRate();
        drawStat(dc, cols[0], valueY, labelY, valueFont,
            (hr != null && !saved) ? hr.format("%d") : "--", "BPM", Graphics.COLOR_RED);

        var dist = _game.distance();
        var metric = System.getDeviceSettings().distanceUnits == System.UNIT_METRIC;
        var distText = "--";
        if (dist != null) {
            distText = (metric ? dist / 1000.0 : dist / 1609.344).format("%.2f");
        }
        drawStat(dc, cols[1], valueY, labelY, valueFont, distText, metric ? "KM" : "MI", Graphics.COLOR_BLUE);

        var steps = _game.steps();
        drawStat(dc, cols[2], valueY, labelY, valueFont,
            (steps != null) ? steps.format("%d") : "--", "STEPS", Graphics.COLOR_ORANGE);

        // Status line
        var status = null;
        var statusColor = Graphics.COLOR_LT_GRAY;
        if (paused) {
            status = "PAUSED";
            statusColor = _pauseColor;
        } else if (saved) {
            status = "SAVED - BACK to close";
            statusColor = Graphics.COLOR_GREEN;
        } else if (_game.useGps && _game.gpsQuality < Position.QUALITY_POOR) {
            status = "No GPS";
        }
        if (status != null) {
            dc.setColor(statusColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 85 / 100, Graphics.FONT_XTINY, status, c);
        }

        // Very bottom: the sport, or after an outdoor game, how to see the track
        var bottom = _game.sportName();
        var bottomColor = Graphics.COLOR_LT_GRAY;
        if (saved && _game.hasTrack()) {
            bottom = "DOWN: GPS track";
            bottomColor = Graphics.COLOR_WHITE;
        }
        dc.setColor(bottomColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 93 / 100, Graphics.FONT_XTINY, bottom, c);
    }

    hidden function drawStat(dc as Graphics.Dc, x as Number, valueY as Number, labelY as Number,
            font as Graphics.FontDefinition, value as String, label as String, color as Number) as Void {
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, valueY, font, value, c);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, labelY, Graphics.FONT_XTINY, label, c);
    }

    hidden function drawMessage(dc as Graphics.Dc, title as String, hint as String) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 45 / 100, Graphics.FONT_MEDIUM, title, c);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 60 / 100, Graphics.FONT_XTINY, hint, c);
    }

    // ---- Formatting ------------------------------------------------------------

    hidden function clockText() as String {
        var t = System.getClockTime();
        var hour = t.hour;
        if (!System.getDeviceSettings().is24Hour) {
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
        }
        var text = hour.format("%d") + ":" + t.min.format("%02d");
        if (!System.getDeviceSettings().is24Hour) {
            text += (t.hour < 12) ? " AM" : " PM";
        }
        return text;
    }

    hidden function timerText(ms as Number) as String {
        var secs = ms / 1000;
        var hrs = secs / 3600;
        var mins = (secs / 60) % 60;
        var s = secs % 60;
        if (hrs > 0) {
            return hrs.format("%d") + ":" + mins.format("%02d") + ":" + s.format("%02d");
        }
        return mins.format("%d") + ":" + s.format("%02d");
    }

    //! First font in the list whose sample text fits in the box.
    hidden function pickFont(dc as Graphics.Dc, fonts as Array<Graphics.FontDefinition>,
            sample as String, maxW as Number, maxH as Number) as Graphics.FontDefinition {
        for (var i = 0; i < fonts.size(); i++) {
            var f = fonts[i];
            if (dc.getTextWidthInPixels(sample, f) <= maxW && dc.getFontHeight(f) <= maxH) {
                return f;
            }
        }
        return fonts[fonts.size() - 1];
    }

    hidden function fitText(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, maxW as Number) as String {
        var t = text;
        while (t.length() > 1 && dc.getTextWidthInPixels(t, font) > maxW) {
            t = t.substring(0, t.length() - 1) as String;
        }
        return t;
    }
}
