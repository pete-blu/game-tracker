import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Buttons:
//!   START        start the game / pause (opens Resume, Save, Discard)
//!   UP           +1 Us
//!   DOWN         +1 Them
//!   BACK         undo the last point (before the game: back to the sport list;
//!                after the game: close the app)
//!
//! Watches without UP/DOWN buttons (Venu, vivoactive): tap the left half of
//! the screen for Us, the right half for Them, and swipe right to undo.
class ScoreDelegate extends WatchUi.BehaviorDelegate {

    hidden var _game as Game;
    hidden var _touchScoring as Boolean;

    function initialize(game as Game) {
        BehaviorDelegate.initialize();
        _game = game;
        var buttons = System.getDeviceSettings().inputButtons;
        var upDown = System.BUTTON_INPUT_UP | System.BUTTON_INPUT_DOWN;
        _touchScoring = (buttons & upDown) != upDown;
    }

    // Watches report their buttons as behaviors:
    //   START -> onSelect, UP -> onPreviousPage, DOWN -> onNextPage,
    //   BACK -> onBack, hold UP (MENU) -> onMenu.
    // Touch screens report gestures as the same behaviors, so swipes and taps
    // are caught first in onSwipe/onTap below and never reach these.

    function onSelect() as Boolean {
        return onStartButton();
    }

    function onPreviousPage() as Boolean {
        _game.scoreUs();
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        _game.scoreThem();
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean {
        return onBackButton();
    }

    function onMenu() as Boolean {
        return onMenuButton();
    }

    //! Swipes must not score or start/pause anything. On watches without UP/DOWN
    //! buttons, a swipe right is let through as BACK (undo / exit).
    function onSwipe(evt as WatchUi.SwipeEvent) as Boolean {
        if (_touchScoring && evt.getDirection() == WatchUi.SWIPE_RIGHT) {
            return false;
        }
        return true;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        if (_touchScoring && _game.isActive()) {
            var x = evt.getCoordinates()[0];
            if (x < System.getDeviceSettings().screenWidth / 2) {
                _game.scoreUs();
            } else {
                _game.scoreThem();
            }
            WatchUi.requestUpdate();
        }
        return true;
    }

    // ---- Button actions ------------------------------------------------------

    hidden function onStartButton() as Boolean {
        var state = _game.state;
        if (state == STATE_READY) {
            _game.start();
        } else if (state == STATE_RUNNING) {
            _game.pause();
            showPauseMenu();
        } else if (state == STATE_PAUSED) {
            showPauseMenu();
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

    hidden function onMenuButton() as Boolean {
        return true;
    }

    hidden function showPauseMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => "Paused" });
        menu.addItem(new WatchUi.MenuItem("Resume", null, :resume, null));
        menu.addItem(new WatchUi.MenuItem("Save", _game.us.format("%d") + " - " + _game.them.format("%d"), :save, null));
        menu.addItem(new WatchUi.MenuItem("Discard", null, :discard, null));
        WatchUi.pushView(menu, new PauseMenuDelegate(_game), WatchUi.SLIDE_UP);
    }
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
        } else if (id == :discard) {
            WatchUi.pushView(new WatchUi.Confirmation("Discard this game?"),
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
