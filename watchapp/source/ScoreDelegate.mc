import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

//! Buttons:
//!   START        start the game / pause (opens Resume, Save, Discard)
//!   UP           +1 Us
//!   hold UP      list of bigger scores (touchdown +6, 3-pointer, try, wicket...)
//!                in sports that have them
//!   DOWN         +1 Them (solo sports: -1)
//!   BACK         undo the last point (before the game: back to the sport list;
//!                after the game: close the app)
//!
//! Touch screen (fenix 8, Venu, vivoactive and others):
//!   tap the left (Us) or right (Them) half       +1 to that team
//!   double-tap the left or right half            -1 from that team
//!   long press the left or right half            that team's list of bigger
//!                                                scores (sports that have one)
//!   swipes                                       ignored
//!
//! How input arrives: the watch first calls the behavior method (onSelect,
//! onPreviousPage, ...). Only if that returns false does it call the matching
//! raw-input method (onKey for a button, onTap / onSwipe for a touch). A tap
//! and the START button both arrive as onSelect, so every behavior returns
//! false here and the real handling happens in onKey, onTap and onSwipe.
class ScoreDelegate extends WatchUi.BehaviorDelegate {

    const DOUBLE_TAP_MS = 400;
    const SIDE_US = 1;
    const SIDE_THEM = 2;

    hidden var _game as Game;

    // A single tap waits DOUBLE_TAP_MS to see if a second tap follows.
    hidden var _tapTimer as Timer.Timer;
    hidden var _pendingSide as Number = 0;   // 0 = no tap waiting

    function initialize(game as Game) {
        BehaviorDelegate.initialize();
        _game = game;
        _tapTimer = new Timer.Timer();
    }

    // ---- Behaviors: pass through to onKey / onTap / onSwipe ------------------

    function onSelect() as Boolean { return false; }
    // After the game, UP/DOWN or a swipe either way opens the goal log / GPS track.
    // During the game they pass through to onKey (buttons score) / onSwipe (ignored).
    function onPreviousPage() as Boolean { return afterGamePage(); }
    function onNextPage() as Boolean { return afterGamePage(); }

    hidden function afterGamePage() as Boolean {
        if (_game.state == STATE_SAVED) {
            showAfterGame();
            return true;
        }
        return false;
    }
    function onBack() as Boolean { return false; }
    function onMenu() as Boolean { return false; }

    // ---- Buttons -------------------------------------------------------------

    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ENTER) {
            return onStartButton();
        } else if (key == WatchUi.KEY_UP) {
            _game.scoreUs();
            WatchUi.requestUpdate();
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            if (_game.state == STATE_SAVED) {
                showAfterGame();
                return true;
            }
            if (_game.solo()) {
                // No opponent (golf): DOWN takes a point off instead.
                _game.removePoint(true);
            } else {
                _game.scoreThem();
            }
            WatchUi.requestUpdate();
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            return onBackButton();
        } else if (key == WatchUi.KEY_MENU) {
            // Holding UP: the list of bigger scores, for both sides.
            openScoringList(0);
            return true;
        }
        return false;
    }

    // ---- Touch -----------------------------------------------------------------

    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        // After the game, a swipe in any direction shows the GPS track.
        // During the game swipes are ignored so they never score, undo or
        // leave the game.
        if (_game.state == STATE_SAVED) {
            showAfterGame();
        }
        return true;
    }

    //! After the game: the goal log, then the GPS track. With no goals, straight
    //! to the track.
    hidden function showAfterGame() as Void {
        if (_game.goalCount() > 0) {
            showGoals(_game, true);
        } else {
            showTrack();
        }
    }

    hidden function showTrack() as Void {
        // trackOpen stops a quick double tap/swipe from opening it twice.
        if (_game.hasTrack() && !_game.trackOpen) {
            _game.trackOpen = true;
            WatchUi.pushView(makeTrackView(_game), new TrackDelegate(_game), WatchUi.SLIDE_UP);
        }
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        if (_game.state == STATE_SAVED) {
            // After the game a tap anywhere opens the goal log (then the GPS track).
            showAfterGame();
            return true;
        }
        if (!_game.isActive()) {
            return true;
        }
        var x = evt.getCoordinates()[0];
        // Solo sports (golf) have one score, so the whole screen is yours.
        var side = (_game.solo() || x < System.getDeviceSettings().screenWidth / 2) ? SIDE_US : SIDE_THEM;

        if (_pendingSide == side) {
            // Second tap on the same side: double tap = take a point off.
            _tapTimer.stop();
            _pendingSide = 0;
            _game.removePoint(side == SIDE_US);
            WatchUi.requestUpdate();
            return true;
        }
        if (_pendingSide != 0) {
            // A tap on the other side settles the earlier one as a single tap.
            _tapTimer.stop();
            onTapTimeout();
        }
        _pendingSide = side;
        _tapTimer.start(method(:onTapTimeout), DOUBLE_TAP_MS, false);
        return true;
    }

    //! Long press on one side: that side's list of bigger scores.
    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        if (!_game.isActive()) {
            return true;
        }
        var x = evt.getCoordinates()[0];
        var side = (_game.solo() || x < System.getDeviceSettings().screenWidth / 2) ? SIDE_US : SIDE_THEM;
        openScoringList(side);
        return true;
    }

    //! side: SIDE_US or SIDE_THEM for one side's list, 0 for both.
    hidden function openScoringList(side as Number) as Void {
        if (!_game.isActive() || _game.scoringList() == null) {
            return;
        }
        if (_pendingSide != 0) {
            // A tap still waiting to count: count it now.
            _tapTimer.stop();
            onTapTimeout();
        }
        showScoringList(_game, side != SIDE_THEM, side != SIDE_US);
    }

    //! No second tap came: it was a single tap, so add the point.
    function onTapTimeout() as Void {
        var side = _pendingSide;
        _pendingSide = 0;
        if (side == SIDE_US) {
            _game.scoreUs();
        } else if (side == SIDE_THEM) {
            _game.scoreThem();
        }
        WatchUi.requestUpdate();
    }

    // ---- Button actions ------------------------------------------------------

    hidden function onStartButton() as Boolean {
        var state = _game.state;
        if (state == STATE_READY) {
            _game.start();
        } else if (state == STATE_RUNNING) {
            _game.pause();
            showPauseMenu(_game, tr(Rez.Strings.Paused));
        } else if (state == STATE_PAUSED) {
            showPauseMenu(_game, tr(Rez.Strings.Paused));
        } else {
            System.exit();
        }
        WatchUi.requestUpdate();
        return true;
    }

    hidden function onBackButton() as Boolean {
        var state = _game.state;
        if (_game.isActive()) {
            _game.undo();
            WatchUi.requestUpdate();
        } else if (state == STATE_READY) {
            // Back to the sport list to pick again.
            _game.stopGps();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            // Saved or discarded: done.
            System.exit();
        }
        return true;
    }

}

//! Resume / Save / Discard. Shown when START pauses the game, or when the app
//! thinks you forgot to stop ("Driving?", "Still playing?").
function showPauseMenu(game as Game, title as String) as Void {
    var menu = new WatchUi.Menu2({ :title => title });
    menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Resume), null, :resume, null));
    var score = game.scoreText();
    menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Save), score, :save, null));
    if (game.goalCount() > 0) {
        var n = game.goalCount();
        menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Goals), game.scoringList() == null ? pointsText(n) : null, :goals, null));
    }
    menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Discard), null, :discard, null));
    WatchUi.pushView(menu, new PauseMenuDelegate(game), WatchUi.SLIDE_UP);
}

//! Resume / Save / Discard, shown when the game is paused.
class PauseMenuDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        Menu2InputDelegate.initialize();
        _game = game;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :resume) {
            _game.resume();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :save) {
            _game.save();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :goals) {
            showGoals(_game, false);
        } else if (id == :discard) {
            WatchUi.pushView(new WatchUi.Confirmation(tr(Rez.Strings.DiscardConfirm)),
                new DiscardConfirmDelegate(_game), WatchUi.SLIDE_IMMEDIATE);
        }
    }

    //! BACK from the menu: stay paused on the score screen.
    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class DiscardConfirmDelegate extends WatchUi.ConfirmationDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        ConfirmationDelegate.initialize();
        _game = game;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _game.discard();
            // Close the pause menu underneath the confirmation as well.
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
        return true;
    }
}

//! The track screen: on the map where the watch has maps, a plain line elsewhere.
(:maps)
function makeTrackView(game as Game) as WatchUi.View {
    if (WatchUi has :MapView) {
        return new TrackMapView(game);
    }
    return new TrackView(game);
}

(:nomaps)
function makeTrackView(game as Game) as WatchUi.View {
    return new TrackView(game);
}

//! The list of bigger scores (touchdown +6, field goal +3...). Each item says
//! what it is worth and for which side: "+6  US".
function showScoringList(game as Game, forUs as Boolean, forThem as Boolean) as Void {
    var list = game.scoringList() as Array;
    var menu = new WatchUi.Menu2({ :title => tr(Rez.Strings.ScoreLabel) });
    for (var side = 0; side < 2; side++) {
        var byUs = side == 0;
        if ((byUs && !forUs) || (!byUs && (!forThem || game.solo()))) {
            continue;
        }
        var team = byUs ? game.usName : game.themName;
        for (var i = 0; i < list.size(); i++) {
            var entry = list[i] as Array;
            var label = entry[0];
            var points = entry[1] as Number;
            var value = points < 0 ? "" : "+" + points.format("%d");
            var title = (label == null) ? value : tr(label as ResourceId);
            var sub = (label == null || points < 0) ? team : value + "  " + team;
            // id: side * 100 + points + 1 (points -1 = wicket)
            menu.addItem(new WatchUi.MenuItem(title, sub, (byUs ? 100 : 200) + points + 1, null));
        }
    }
    WatchUi.pushView(menu, new ScoringListDelegate(game), WatchUi.SLIDE_UP);
}

class ScoringListDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        Menu2InputDelegate.initialize();
        _game = game;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as Number;
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        _game.addScore(id < 200, id % 100 - 1);
        WatchUi.requestUpdate();
    }
}
