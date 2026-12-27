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

    const ICON_NONE = 0;
    const ICON_HEART = 1;
    const ICON_FEET = 2;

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
        var question = _game.checkForgotToStop();
        if (question != null) {
            showPauseMenu(_game, question);
            return;
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var state = _game.state;
        if (state == STATE_DISCARDED) {
            drawMessage(dc, tr(Rez.Strings.Discarded), tr(Rez.Strings.BackToClose));
        } else {
            drawGame(dc);
        }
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

        // Team names and score
        var labelFont = Graphics.FONT_XTINY;
        var labelMax = w * 32 / 100;
        var scoreFont = pickFont(dc,
            [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM,
             Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE] as Array<Graphics.FontDefinition>,
            _game.cricket() ? "188/8" : "88", w * 30 / 100, h * 20 / 100);
        var scoreY = h * 33 / 100;
        if (_game.solo()) {
            // Golf and other one-sided sports: just your score, in the middle.
            dc.setColor(_usColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 19 / 100, labelFont, fitText(dc, tr(Rez.Strings.ScoreLabel), labelFont, w * 60 / 100), c);
            dc.drawText(w / 2, scoreY, scoreFont, _game.sideText(true), c);
        } else {
            dc.setColor(_usColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w * 30 / 100, h * 19 / 100, labelFont, fitText(dc, _game.usName, labelFont, labelMax), c);
            dc.setColor(_themColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w * 70 / 100, h * 19 / 100, labelFont, fitText(dc, _game.themName, labelFont, labelMax), c);

            dc.setColor(_usColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w * 30 / 100, scoreY, scoreFont, _game.sideText(true), c);
            dc.setColor(_themColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w * 70 / 100, scoreY, scoreFont, _game.sideText(false), c);
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, scoreY, Graphics.FONT_MEDIUM, "-", c);
        }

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
            "12,345", w * 25 / 100, h * 9 / 100);
        var valueY = h * 67 / 100;
        var labelY = h * 76 / 100;
        var cols = [w * 24 / 100, w / 2, w * 76 / 100];

        var hr = _game.heartRate();
        drawStat(dc, cols[0], valueY, labelY, valueFont,
            (hr != null && !saved) ? hr.format("%d") : "--", tr(Rez.Strings.LabelBpm), Graphics.COLOR_RED, ICON_HEART);

        var dist = _game.distance();
        var metric = System.getDeviceSettings().distanceUnits == System.UNIT_METRIC;
        var distText = "--";
        if (dist != null) {
            distText = formatDecimal((metric ? dist / 1000.0 : dist / 1609.344).toFloat());
        }
        drawStat(dc, cols[1], valueY, labelY, valueFont, distText, metric ? "KM" : "MI", Graphics.COLOR_BLUE, ICON_NONE);

        var steps = _game.steps();
        drawStat(dc, cols[2], valueY, labelY, valueFont,
            (steps != null) ? formatNumber(steps) : "--", tr(Rez.Strings.LabelSteps), Graphics.COLOR_ORANGE, ICON_FEET);

        // Status line
        var status = null;
        var statusColor = Graphics.COLOR_LT_GRAY;
        if (paused) {
            status = tr(Rez.Strings.StatusPaused);
            statusColor = _pauseColor;
        } else if (saved) {
            status = tr(Rez.Strings.StatusSaved);
            statusColor = Graphics.COLOR_GREEN;
        } else if (_game.useGps && _game.gpsQuality < Position.QUALITY_POOR) {
            status = tr(Rez.Strings.NoGps);
        }
        if (status != null) {
            dc.setColor(statusColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 85 / 100, Graphics.FONT_XTINY, fitText(dc, status, Graphics.FONT_XTINY, w * 68 / 100), c);
        }

        // Very bottom: the sport, or after an outdoor game, how to see the track
        var bottom = _game.sportName();
        var bottomColor = Graphics.COLOR_LT_GRAY;
        if (_game.scoringList() != null && _game.state == STATE_RUNNING && _game.timerMs() < 15000) {
            // First seconds of a football/basketball/rugby/cricket game: how to
            // add a touchdown, 3-pointer, try...
            bottom = tr(Rez.Strings.HoldUpHint);
            bottomColor = Graphics.COLOR_WHITE;
        }
        if (saved && _game.goalCount() > 0) {
            bottom = tr(Rez.Strings.TapGoals);
            bottomColor = Graphics.COLOR_WHITE;
        } else if (saved && _game.hasTrack()) {
            bottom = tr(Rez.Strings.TapTrack);
            bottomColor = Graphics.COLOR_WHITE;
        }
        dc.setColor(bottomColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 93 / 100, Graphics.FONT_XTINY, fitText(dc, bottom, Graphics.FONT_XTINY, w * 54 / 100), c);
    }

    //! A value with its label underneath. icon (a heart or footprints) is drawn
    //! in front of the label, in the label's color; the two are centered together.
    hidden function drawStat(dc as Graphics.Dc, x as Number, valueY as Number, labelY as Number,
            font as Graphics.FontDefinition, value as String, label as String, color as Number,
            icon as Number) as Void {
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, valueY, font, value, c);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);

        var labelFont = Graphics.FONT_XTINY;
        var colMax = dc.getWidth() * 27 / 100;
        if (icon == ICON_NONE) {
            dc.drawText(x, labelY, labelFont, fitText(dc, label, labelFont, colMax), c);
            return;
        }
        // Icon about as tall as the label's capital letters.
        var size = dc.getFontHeight(labelFont) * 55 / 100;
        if (size < 6) {
            size = 6;
        }
        var gap = size / 4 + 1;
        var text = fitText(dc, label, labelFont, colMax - size - gap);
        var textW = dc.getTextWidthInPixels(text, labelFont);
        var left = x - (size + gap + textW) / 2;
        var iconX = left + size / 2;
        if (icon == ICON_HEART) {
            drawHeart(dc, iconX, labelY, size);
        } else {
            drawFeet(dc, iconX, labelY, size);
        }
        dc.drawText(left + size + gap + textW / 2, labelY, labelFont, text, c);
    }

    //! A filled heart about size pixels wide, centered on (cx, cy).
    hidden function drawHeart(dc as Graphics.Dc, cx as Number, cy as Number, size as Number) as Void {
        var r = size / 4 + 1;                 // radius of the two top lobes
        var top = cy - size / 2 + r;          // centers of the lobes
        dc.fillCircle(cx - r + 1, top, r);
        dc.fillCircle(cx + r - 1, top, r);
        dc.fillPolygon([[cx - 2 * r + 1, top + 1], [cx + 2 * r - 1, top + 1], [cx, cy + size / 2]]
            as Array<[Numeric, Numeric]>);
    }

    //! Two footprints side by side, one a little ahead of the other.
    hidden function drawFeet(dc as Graphics.Dc, cx as Number, cy as Number, size as Number) as Void {
        size = size * 12 / 10;
        drawFoot(dc, cx - size / 4 - 1, cy + size / 8, size);
        drawFoot(dc, cx + size / 4 + 1, cy - size / 8, size);
    }

    //! One footprint: the ball of the foot with the heel below it.
    hidden function drawFoot(dc as Graphics.Dc, x as Number, y as Number, size as Number) as Void {
        var heel = size / 7 + 1;
        dc.fillEllipse(x, y - size / 8, size / 5 + 1, size / 4 + 1);
        dc.fillCircle(x, y + size / 4 + heel / 2, heel);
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
        return formatTime(ms);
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
