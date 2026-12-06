import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ScoreTrackerApp extends Application.AppBase {

    hidden var _view as ScoreTrackerView?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        _view = new ScoreTrackerView();
        return [ _view ];
    }

    //! Called when settings are changed from the phone app or Garmin Express.
    function onSettingsChanged() as Void {
        if (_view != null) {
            _view.loadSettings();
        }
        WatchUi.requestUpdate();
    }
}
