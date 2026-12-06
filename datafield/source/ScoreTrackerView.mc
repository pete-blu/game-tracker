import Toybox.Activity;
import Toybox.Application;
import Toybox.Attention;
import Toybox.FitContributor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Score Tracker: a score-keeping data field for any sport.
//!
//! Connect IQ data fields cannot see the UP/DOWN/START buttons; the only
//! button they are told about is LAP. So the score is driven by LAP presses:
//!
//!   1 press            -> +1 Us
//!   2 quick presses    -> +1 Them
//!   3+ quick presses   -> undo (-1 from whichever team scored last)
//!
//! Presses count as "quick" if each comes within the press window (a setting,
//! 2.5 s by default) of the previous one. The watch vibrates once / twice /
//! long to confirm.
//!
//! Auto Lap: on newer devices (Connect IQ 5.2.2+, e.g. fenix 8) the watch says
//! what caused each lap, and anything other than a button press is ignored.
//! On older devices Auto Lap looks exactly like a press, so it must be off.
class ScoreTrackerView extends WatchUi.DataField {

    const DEFAULT_WINDOW_MS = 2500;

    const STORE_US = "us";
    const STORE_THEM = "them";
    const STORE_HISTORY = "history";

    const SCORED_US = 1;
    const SCORED_THEM = 2;

    // Settings
    hidden var _usName as String = "US";
    hidden var _themName as String = "THEM";
    hidden var _windowMs as Number = DEFAULT_WINDOW_MS;
    hidden var _vibrate as Boolean = true;

    // Score
    hidden var _us as Number = 0;
    hidden var _them as Number = 0;
    // Order in which points were scored, so "undo" knows which team to take from.
    hidden var _history as Array<Number> = [] as Array<Number>;

    hidden var _pending as Number = 0;     // lap presses waiting to be resolved
    hidden var _lastPress as Number = 0;   // System.getTimer() of last lap press

    hidden var _fitUs as FitContributor.Field?;
    hidden var _fitThem as FitContributor.Field?;
    hidden var _fitFinalUs as FitContributor.Field?;
    hidden var _fitFinalThem as FitContributor.Field?;

    function initialize() {
        DataField.initialize();
        loadSettings();

        _fitUs = createField("score_us", 0, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
        _fitThem = createField("score_them", 1, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
        _fitFinalUs = createField("final_us", 2, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "pts" });
        _fitFinalThem = createField("final_them", 3, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "pts" });

        // If the field is (re)started while an activity is already running,
        // pick the score back up. Otherwise start a fresh game at 0-0.
        var info = Activity.getActivityInfo();
        var timer = (info != null) ? info.timerTime : null;
        if (timer != null && timer > 0) {
            restore();
        } else {
            clearStore();
        }
        writeFit();
    }

    // ---- Settings -----------------------------------------------------------

    function loadSettings() as Void {
        _usName = readName("usName", "US");
        _themName = readName("themName", "THEM");

        var w = readProperty("pressWindow");
        _windowMs = (w instanceof Number && w >= 500 && w <= 6000) ? w : DEFAULT_WINDOW_MS;

        var v = readProperty("vibrate");
        _vibrate = (v instanceof Boolean) ? v : true;
    }

    hidden function readName(key as String, fallback as String) as String {
        var v = readProperty(key);
        if (v instanceof String && v.length() > 0) {
            return v.toUpper();
        }
        return fallback;
    }

    hidden function readProperty(key as String) as Application.Properties.ValueType or Null {
        try {
            return Application.Properties.getValue(key);
        } catch (e) {
            return null;
        }
    }

    // ---- Activity timer events ------------------------------------------

    //! Newer devices call this instead of onTimerLap() and say what caused the
    //! lap. Only count LAP button presses (trigger 0 = LAP_TRIGGER_MANUAL);
    //! ignore Auto Lap and every other automatic lap.
    function onTimerLap2(trigger) as Boolean {
        var t = (trigger instanceof Dictionary) ? trigger[:lapTrigger] : null;
        if (t == null || t == 0) {
            countPress();
        }
        return true;
    }

    //! Older devices: every lap, including Auto Lap, arrives here.
    function onTimerLap() as Void {
        countPress();
    }

    hidden function countPress() as Void {
        _pending += 1;
        _lastPress = System.getTimer();
        WatchUi.requestUpdate();
    }

    //! Activity saved or discarded: get ready for the next game.
    function onTimerReset() as Void {
        _us = 0;
        _them = 0;
        _history = [] as Array<Number>;
        _pending = 0;
        clearStore();
    }

    // ---- Called once per second while the activity is open -----------------

    function compute(info as Activity.Info) as Void {
        if (_pending > 0 && System.getTimer() - _lastPress >= _windowMs) {
            resolvePresses();
        }
        writeFit();
    }

    hidden function resolvePresses() as Void {
        var presses = _pending;
        _pending = 0;

        if (presses == 1) {
            _us += 1;
            _history.add(SCORED_US);
            buzz([[100, 250]]);
        } else if (presses == 2) {
            _them += 1;
            _history.add(SCORED_THEM);
            buzz([[100, 200], [0, 150], [100, 200]]);
        } else {
            undoLast();
            buzz([[100, 900]]);
        }
        save();
    }

    hidden function undoLast() as Void {
        var n = _history.size();
        if (n == 0) {
            return;
        }
        var last = _history[n - 1];
        _history = _history.slice(0, n - 1);
        if (last == SCORED_US && _us > 0) {
            _us -= 1;
        } else if (last == SCORED_THEM && _them > 0) {
            _them -= 1;
        }
    }

    // ---- Drawing --------------------------------------------------------

    function onUpdate(dc as Graphics.Dc) as Void {
        var bg = getBackgroundColor();
        var dark = (bg == Graphics.COLOR_BLACK);
        var fg = dark ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
        var usColor = dark ? Graphics.COLOR_GREEN : Graphics.COLOR_DK_GREEN;
        var themColor = dark ? Graphics.COLOR_RED : Graphics.COLOR_DK_RED;

        dc.setColor(fg, bg);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        var labelFont = Graphics.FONT_XTINY;
        var labelH = dc.getFontHeight(labelFont);
        var showLabels = h >= labelH * 3;

        var numTop = showLabels ? labelH : 0;
        var numFont = pickNumberFont(dc, w / 2, h - numTop - (showLabels ? labelH / 2 : 0));
        var numY = numTop + (h - numTop) / 2;

        var leftX = w / 4;
        var rightX = (w * 3) / 4;

        if (showLabels) {
            var labelY = numTop / 2 + (h > 200 ? h / 10 : 0);
            // On a full round screen the label row is narrower near the top edge.
            var labelMaxW = (h > 200) ? (w * 3) / 10 : w / 2 - 4;
            dc.setColor(usColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(leftX, labelY, labelFont, fitText(dc, _usName, labelFont, labelMaxW), center);
            dc.setColor(themColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(rightX, labelY, labelFont, fitText(dc, _themName, labelFont, labelMaxW), center);
        }

        dc.setColor(usColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX, numY, numFont, _us.format("%d"), center);
        dc.setColor(themColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(rightX, numY, numFont, _them.format("%d"), center);

        // Divider
        dc.setColor(fg, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w / 2, numY - h / 6, w / 2, numY + h / 6);

        // Show lap presses that are still being counted (1 dot = Us, 2 = Them, 3 = undo)
        if (_pending > 0) {
            var r = (h > 120) ? 5 : 3;
            var dotsY = h - r * 3;
            var count = (_pending > 3) ? 3 : _pending;
            var startX = w / 2 - (count - 1) * r * 2;
            dc.setColor(fg, Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < count; i++) {
                dc.fillCircle(startX + i * r * 4, dotsY, r);
            }
        }
    }

    //! Largest font whose "88" fits in the given box.
    hidden function pickNumberFont(dc as Graphics.Dc, maxW as Number, maxH as Number) as Graphics.FontDefinition {
        var fonts = [
            Graphics.FONT_NUMBER_THAI_HOT,
            Graphics.FONT_NUMBER_HOT,
            Graphics.FONT_NUMBER_MEDIUM,
            Graphics.FONT_NUMBER_MILD,
            Graphics.FONT_LARGE,
            Graphics.FONT_MEDIUM,
            Graphics.FONT_SMALL
        ] as Array<Graphics.FontDefinition>;
        for (var i = 0; i < fonts.size(); i++) {
            var f = fonts[i];
            if (dc.getTextWidthInPixels("88", f) <= maxW * 0.85 && dc.getFontHeight(f) <= maxH) {
                return f;
            }
        }
        return Graphics.FONT_XTINY;
    }

    //! Shorten text one character at a time until it fits in maxW pixels.
    hidden function fitText(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, maxW as Number) as String {
        var t = text;
        while (t.length() > 1 && dc.getTextWidthInPixels(t, font) > maxW) {
            t = t.substring(0, t.length() - 1) as String;
        }
        return t;
    }

    // ---- Helpers -----------------------------------------------------------

    hidden function buzz(pattern as Array<Array<Number>>) as Void {
        if (!_vibrate || !(Attention has :vibrate)) {
            return;
        }
        var profile = [] as Array<Attention.VibeProfile>;
        for (var i = 0; i < pattern.size(); i++) {
            profile.add(new Attention.VibeProfile(pattern[i][0], pattern[i][1]));
        }
        Attention.vibrate(profile);
    }

    hidden function writeFit() as Void {
        if (_fitUs != null) { _fitUs.setData(_us); }
        if (_fitThem != null) { _fitThem.setData(_them); }
        if (_fitFinalUs != null) { _fitFinalUs.setData(_us); }
        if (_fitFinalThem != null) { _fitFinalThem.setData(_them); }
    }

    hidden function save() as Void {
        Application.Storage.setValue(STORE_US, _us);
        Application.Storage.setValue(STORE_THEM, _them);
        Application.Storage.setValue(STORE_HISTORY, _history as Array<Application.Storage.ValueType>);
    }

    hidden function restore() as Void {
        var us = Application.Storage.getValue(STORE_US);
        var them = Application.Storage.getValue(STORE_THEM);
        var history = Application.Storage.getValue(STORE_HISTORY);
        _us = (us instanceof Number) ? us : 0;
        _them = (them instanceof Number) ? them : 0;
        _history = (history instanceof Array) ? history as Array<Number> : [] as Array<Number>;
    }

    hidden function clearStore() as Void {
        Application.Storage.deleteValue(STORE_US);
        Application.Storage.deleteValue(STORE_THEM);
        Application.Storage.deleteValue(STORE_HISTORY);
    }
}
