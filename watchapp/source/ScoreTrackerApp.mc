import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ScoreTrackerApp extends Application.AppBase {

    hidden var _game as Game?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        _game = new Game();
        var game = _game as Game;
        // Opens on the sport list; the score screen comes after picking.
        return [ buildSportMenu(game), new SportMenuDelegate(game) ];
    }

    //! Closed by the system (low battery, another app) mid-game: save what we have.
    function onStop(state as Dictionary?) as Void {
        if (_game != null) {
            _game.onAppStop();
        }
    }

    //! Team names / vibration changed from the phone app or Garmin Express.
    function onSettingsChanged() as Void {
        if (_game != null) {
            _game.loadProperties();
        }
        WatchUi.requestUpdate();
    }
}
