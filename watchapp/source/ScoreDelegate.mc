import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Buttons:
//!   START        start the game / pause (opens Resume, Save, Discard)
//!   UP           +1 Us
//!   DOWN         +1 Them
//!   BACK         undo the last point (before the game: exit the app)
//!   MENU         settings, before the game starts (hold UP on most watches)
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

    // Physical buttons. Handled here (not as behaviors) so that swipes on
    // touch screens can't change the score by accident.
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ENTER) {
            return onStartButton();
        } else if (key == WatchUi.KEY_UP) {
            _game.scoreUs();
            WatchUi.requestUpdate();
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            _game.scoreThem();
            WatchUi.requestUpdate();
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            return onBackButton();
        } else if (key == WatchUi.KEY_MENU) {
            return onMenuButton();
        }
        return false;
    }

    // Behaviors that still arrive without a key press (touch gestures, or a
    // MENU hold that some watches report only as a behavior).
    function onBack() as Boolean {
        return onBackButton();
    }

    function onMenu() as Boolean {
        return onMenuButton();
    }

    function onSelect() as Boolean {
        return true;
    }

    function onNextPage() as Boolean {
        return true;
    }

    function onPreviousPage() as Boolean {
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
        if (_game.isActive()) {
            _game.undo();
            WatchUi.requestUpdate();
            return true;
        }
        // Before or after the game: let BACK close the app.
        return false;
    }

    hidden function onMenuButton() as Boolean {
        if (_game.state == STATE_READY) {
            showSettingsMenu();
        }
        return true;
    }

    hidden function showPauseMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => "Paused" });
        menu.addItem(new WatchUi.MenuItem("Resume", null, :resume, null));
        menu.addItem(new WatchUi.MenuItem("Save", _game.us.format("%d") + " - " + _game.them.format("%d"), :save, null));
        menu.addItem(new WatchUi.MenuItem("Discard", null, :discard, null));
        WatchUi.pushView(menu, new PauseMenuDelegate(_game), WatchUi.SLIDE_UP);
    }

    hidden function showSettingsMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => "Settings" });
        menu.addItem(new WatchUi.MenuItem("Sport", _game.sportName(), :sport, null));
        menu.addItem(new WatchUi.MenuItem("Location", locationText(_game), :gps, null));
        WatchUi.pushView(menu, new SettingsMenuDelegate(_game), WatchUi.SLIDE_UP);
    }
}

function locationText(game as Game) as String {
    return game.useGps ? "Outdoor (GPS)" : "Indoor";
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

//! Sport and indoor/outdoor, changeable before the game starts.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        Menu2InputDelegate.initialize();
        _game = game;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :sport) {
            _game.nextSport();
            item.setSubLabel(_game.sportName());
        } else if (id == :gps) {
            _game.toggleGps();
            item.setSubLabel(locationText(_game));
        }
        WatchUi.requestUpdate();
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
