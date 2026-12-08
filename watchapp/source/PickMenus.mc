import Toybox.Lang;
import Toybox.WatchUi;

//! First screen when the app opens: "Game Tracker" with a list of sports.
//! The sport used last time is highlighted, so START picks it straight away.
function buildSportMenu(game as Game) as WatchUi.Menu2 {
    var menu = new WatchUi.Menu2({ :title => tr(Rez.Strings.AppName), :focus => game.sportIndex });
    for (var i = 0; i < SPORTS.size(); i++) {
        menu.addItem(new WatchUi.MenuItem(sportLabel(i), null, i, null));
    }
    // Last item: which version is installed (does nothing when picked).
    menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Version),
        WatchUi.loadResource(Rez.Strings.AppVersion) as String, :version, null));
    return menu;
}

class SportMenuDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        Menu2InputDelegate.initialize();
        _game = game;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :version) {
            return;
        }
        _game.chooseSport(item.getId() as Number);
        var menu = new WatchUi.Menu2({ :title => _game.sportName(), :focus => _game.useGps ? 0 : 1 });
        menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Outdoor), tr(Rez.Strings.OutdoorHint), :outdoor, null));
        menu.addItem(new WatchUi.MenuItem(tr(Rez.Strings.Indoor), tr(Rez.Strings.NoGps), :indoor, null));
        WatchUi.pushView(menu, new LocationMenuDelegate(_game), WatchUi.SLIDE_LEFT);
    }

    //! BACK on the sport list closes the app.
    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

//! Second screen: Outdoor (GPS) or Indoor. Picking one starts the game.
class LocationMenuDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _game as Game;

    function initialize(game as Game) {
        Menu2InputDelegate.initialize();
        _game = game;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        _game.chooseLocation(item.getId() == :outdoor);
        // Start recording straight away (no separate START screen).
        _game.start();
        WatchUi.switchToView(new ScoreView(_game), new ScoreDelegate(_game), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
