import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! "1 point" / "12 points" in the watch's language.
function pointsText(n as Number) as String {
    return (n == 1) ? tr(Rez.Strings.OnePoint) : Lang.format(tr(Rez.Strings.NPoints), [n]);
}

//! Activity time as m:ss, or h:mm:ss after an hour.
function formatTime(ms as Number) as String {
    var secs = ms / 1000;
    var hrs = secs / 3600;
    var mins = (secs / 60) % 60;
    var s = secs % 60;
    if (hrs > 0) {
        return hrs.format("%d") + ":" + mins.format("%02d") + ":" + s.format("%02d");
    }
    return mins.format("%d") + ":" + s.format("%02d");
}

//! Separators for the watch's language, from the NumberFormat string: the
//! thousands separator then the decimal separator, "_" meaning a space.
//! English ",." (11,240 and 2.36), German ".," (11.240 and 2,36), French "_,"
//! (11 240 and 2,36).
function numberSeparators() as Array<String> {
    var f = tr(Rez.Strings.NumberFormat);
    var thousands = f.substring(0, 1) as String;
    if (thousands.equals("_")) {
        thousands = " ";
    }
    return [thousands, f.substring(1, 2) as String];
}

//! A whole number with thousands separators: 11,240 / 11.240 / 11 240.
function formatNumber(n as Number) as String {
    var digits = n.abs().format("%d");
    var sep = numberSeparators()[0];
    var out = "";
    var len = digits.length();
    for (var i = 0; i < len; i++) {
        if (i > 0 && (len - i) % 3 == 0) {
            out += sep;
        }
        out += digits.substring(i, i + 1);
    }
    return n < 0 ? "-" + out : out;
}

//! A number with two decimals in the watch's style: 2.36 / 2,36.
function formatDecimal(x as Float) as String {
    var text = x.format("%.2f");
    var dot = text.find(".");
    if (dot == null) {
        return text;
    }
    var whole = text.substring(0, dot) as String;
    var frac = text.substring(dot + 1, text.length()) as String;
    return formatNumber(whole.toNumber() as Number) + numberSeparators()[1] + frac;
}

//! The goal log: every point in order, with the activity time it was scored,
//! who scored, and the score after it. Opened from the pause menu, or by
//! tapping / swiping the score screen after the game.
class GoalsView extends WatchUi.View {

    hidden var _game as Game;
    hidden var _first as Number = 0;      // index of the first row shown
    hidden var _perPage as Number = 6;    // rows that fit, worked out when drawn

    function initialize(game as Game) {
        View.initialize();
        _game = game;
    }

    //! Show the next rows. False if already showing the last ones.
    function nextPage() as Boolean {
        if (_first + _perPage >= _game.goalCount()) {
            return false;
        }
        _first += _perPage;
        WatchUi.requestUpdate();
        return true;
    }

    //! Show the previous rows. False if already at the top.
    function prevPage() as Boolean {
        if (_first == 0) {
            return false;
        }
        _first -= _perPage;
        if (_first < 0) {
            _first = 0;
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var c = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(w / 2, h * 11 / 100, Graphics.FONT_XTINY, tr(Rez.Strings.GoalsTitle), c);

        var n = _game.goalCount();
        if (n == 0) {
            dc.drawText(w / 2, h / 2, Graphics.FONT_SMALL, tr(Rez.Strings.NoGoals), c);
            return;
        }

        // Rows between 21% and 81% of the screen height (clear of a round
        // screen's narrow top and bottom).
        var solo = _game.solo();
        var xTime = w * 24 / 100;
        var xTeam = w * 50 / 100;
        var xScore = w * 78 / 100;
        var nameMax = w * 31 / 100;
        if (solo) {
            // No team column: time and score only.
            xTime = w * 35 / 100;
            xScore = w * 65 / 100;
        }

        // Rows use FONT_TINY, or the next size down if a team name (e.g. THEM)
        // wouldn't fit whole.
        var font = Graphics.FONT_TINY;
        if (!solo && (dc.getTextWidthInPixels(_game.usName, font) > nameMax
                || dc.getTextWidthInPixels(_game.themName, font) > nameMax)) {
            font = Graphics.FONT_XTINY;
        }
        var rowH = dc.getFontHeight(font) + 2;
        var top = h * 21 / 100;
        _perPage = (h * 60 / 100) / rowH;
        if (_perPage < 1) {
            _perPage = 1;
        }

        for (var row = 0; row < _perPage; row++) {
            var i = _first + row;
            if (i >= n) {
                break;
            }
            var g = _game.goal(i);
            var byUs = g[0] as Boolean;
            var y = top + row * rowH + rowH / 2;

            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(xTime, y, font, formatTime(g[1] as Number), c);

            if (solo) {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.drawText(xScore, y, font, (g[2] as Number).format("%d"), c);
            } else {
                dc.setColor(byUs ? Graphics.COLOR_GREEN : Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
                dc.drawText(xTeam, y, font, shorten(dc, byUs ? _game.usName : _game.themName, font, nameMax), c);

                // The score after it: "21-14", or in cricket the batting side's
                // runs and wickets, "145/6".
                var after = (g[2] as Number).format("%d") + "-" + (g[3] as Number).format("%d");
                if (_game.cricket()) {
                    after = (byUs ? g[2] as Number : g[3] as Number).format("%d") + "/"
                        + (byUs ? g[5] as Number : g[6] as Number).format("%d");
                }
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.drawText(xScore, y, font, after, c);
            }
        }

        // Which rows are showing, e.g. "1-6 of 21"
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var last = _first + _perPage;
        if (last > n) {
            last = n;
        }
        var footer = (n > _perPage)
            ? Lang.format(tr(Rez.Strings.PageOf), [_first + 1, last, n])
            : (_game.scoringList() == null ? pointsText(n) : "");
        dc.drawText(w / 2, h * 88 / 100, Graphics.FONT_XTINY, footer, c);
    }

    hidden function shorten(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, maxW as Number) as String {
        var t = text;
        while (t.length() > 1 && dc.getTextWidthInPixels(t, font) > maxW) {
            t = t.substring(0, t.length() - 1) as String;
        }
        return t;
    }
}

//! Goal log controls:
//!   DOWN / swipe up      next rows; past the last rows, the next screen
//!   UP / swipe down      previous rows; at the top, back
//!   tap / START / swipe left   next screen
//!   BACK / swipe right   back
//! After the game, "next screen" is the GPS track if there is one, otherwise
//! back to the score. From the pause menu it's always back.
class GoalsDelegate extends WatchUi.BehaviorDelegate {

    hidden var _game as Game;
    hidden var _view as GoalsView;
    hidden var _afterGame as Boolean;

    function initialize(game as Game, view as GoalsView, afterGame as Boolean) {
        BehaviorDelegate.initialize();
        _game = game;
        _view = view;
        _afterGame = afterGame;
    }

    function onNextPage() as Boolean {
        if (!_view.nextPage()) {
            advance();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        if (!_view.prevPage()) {
            close();
        }
        return true;
    }

    function onSelect() as Boolean { advance(); return true; }
    function onBack() as Boolean { close(); return true; }
    function onMenu() as Boolean { return true; }
    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean { advance(); return true; }
    function onTap(evt as WatchUi.ClickEvent) as Boolean { advance(); return true; }

    hidden function advance() as Void {
        if (_afterGame && _game.hasTrack()) {
            // Replace this screen with the track; leaving the track returns
            // to the score screen.
            WatchUi.switchToView(makeTrackView(_game), new TrackDelegate(_game), WatchUi.SLIDE_UP);
        } else {
            close();
        }
    }

    hidden function close() as Void {
        if (_game.trackOpen) {
            _game.trackOpen = false;
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }
}

//! Opens the goal log on top of the current screen.
function showGoals(game as Game, afterGame as Boolean) as Void {
    if (game.trackOpen) {
        return;   // already open (stops a quick double tap opening it twice)
    }
    game.trackOpen = true;
    var view = new GoalsView(game);
    WatchUi.pushView(view, new GoalsDelegate(game, view, afterGame), WatchUi.SLIDE_UP);
}
