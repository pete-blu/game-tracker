import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.WatchUi;

//! After an outdoor game, on watches with maps: the GPS track drawn on the
//! watch's own map, zoomed to fit the track. Watches without maps use
//! TrackView (the plain line drawing) instead.
(:maps)
class TrackMapView extends WatchUi.MapView {

    hidden var _game as Game;

    function initialize(game as Game) {
        MapView.initialize();
        _game = game;

        var lat = game.trackLat;
        var lon = game.trackLon;
        var n = lat.size();

        var line = new WatchUi.MapPolyline();
        line.setColor(Graphics.COLOR_BLUE);
        line.setWidth(4);
        var minLat = lat[0];
        var maxLat = lat[0];
        var minLon = lon[0];
        var maxLon = lon[0];
        for (var i = 0; i < n; i++) {
            line.addLocation(location(lat[i], lon[i]));
            if (lat[i] < minLat) { minLat = lat[i]; }
            if (lat[i] > maxLat) { maxLat = lat[i]; }
            if (lon[i] < minLon) { minLon = lon[i]; }
            if (lon[i] > maxLon) { maxLon = lon[i]; }
        }
        setPolyline(line);

        var start = new WatchUi.MapMarker(location(lat[0], lon[0]));
        start.setIcon(WatchUi.MAP_MARKER_ICON_PIN, 0, 0);
        start.setLabel(tr(Rez.Strings.MapStart));
        var finish = new WatchUi.MapMarker(location(lat[n - 1], lon[n - 1]));
        finish.setIcon(WatchUi.MAP_MARKER_ICON_PIN, 0, 0);
        finish.setLabel(tr(Rez.Strings.MapFinish));
        setMapMarker([start, finish] as Array<WatchUi.MapMarker>);

        // Show the whole track with a margin around it (at least ~40 m each way,
        // so a short game isn't zoomed in absurdly far).
        var padLat = (maxLat - minLat) * 0.25;
        var padLon = (maxLon - minLon) * 0.25;
        var minPad = 0.0000063;   // ~40 m in radians
        if (padLat < minPad) { padLat = minPad; }
        if (padLon < minPad) { padLon = minPad; }
        setMapVisibleArea(location(maxLat + padLat, minLon - padLon),
                          location(minLat - padLat, maxLon + padLon));

        var settings = System.getDeviceSettings();
        setScreenVisibleArea(0, 0, settings.screenWidth, settings.screenHeight);
        setMapMode(WatchUi.MAP_MODE_PREVIEW);
    }

    hidden function location(lat as Float, lon as Float) as Position.Location {
        return new Position.Location({ :latitude => lat, :longitude => lon, :format => :radians });
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        MapView.onUpdate(dc);

        // Distance across the bottom, on a dark band so it reads over the map.
        var w = dc.getWidth();
        var h = dc.getHeight();
        var dist = _game.distance();
        if (dist != null) {
            var metric = System.getDeviceSettings().distanceUnits == System.UNIT_METRIC;
            var text = (metric ? dist / 1000.0 : dist / 1609.344).format("%.2f") + (metric ? " km" : " mi");
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
            dc.fillRectangle(0, h * 82 / 100, w, h * 18 / 100);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 88 / 100, Graphics.FONT_SMALL, text,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}
