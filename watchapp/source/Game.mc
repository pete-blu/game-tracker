import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.ActivityRecording;
import Toybox.Application;
import Toybox.Attention;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.System;
import Toybox.WatchUi;

//! Sports the app can record as. Each entry:
//!   [name, FIT sport, FIT sub-sport outdoors, FIT sub-sport indoors, solo]
//! solo = only your own score is kept (golf): no opponent.
//! FIT numbers are used directly so older devices (whose API predates some of
//! the named constants) record the same sport types.
//!   1 = running (45 = indoor running), 70 = team sport, 7 = soccer,
//!   6 = basketball, 73 = hockey, 74 = lacrosse, 72 = rugby, 75 = volleyball,
//!   25 = golf, 69 = disc golf, 0 = generic.
//! FIT has no floorball, so floorball is recorded as soccer.
//! Ultimate is recorded as a run: Strava has no Ultimate type (team sport
//! arrives there as a generic "Workout"), and Garmin Connect only showed it as
//! "Team Sports" anyway.
//! The name is a string resource, so it shows in the watch's language.
const SPORTS = [
    [Rez.Strings.SportUltimate, 1, 0, 45, false],
    [Rez.Strings.SportSoccer, 7, 0, 0, false],
    [Rez.Strings.SportFloorball, 7, 0, 0, false],
    [Rez.Strings.SportBasketball, 6, 0, 0, false],
    [Rez.Strings.SportHockey, 73, 0, 0, false],
    [Rez.Strings.SportLacrosse, 74, 0, 0, false],
    [Rez.Strings.SportRugby, 72, 0, 0, false],
    [Rez.Strings.SportVolleyball, 75, 0, 0, false],
    [Rez.Strings.SportGolf, 25, 0, 0, true],
    [Rez.Strings.SportDiscGolf, 69, 0, 0, true],
    [Rez.Strings.SportTeam, 70, 0, 0, false]
];

//! A string resource in the watch's language.
function tr(id as ResourceId) as String {
    return WatchUi.loadResource(id) as String;
}

//! Name of sport i, in the watch's language.
function sportLabel(i as Number) as String {
    return tr(SPORTS[i][0] as ResourceId);
}

enum GameState {
    STATE_READY,      // app open, activity not started
    STATE_RUNNING,    // recording
    STATE_PAUSED,     // timer stopped, can resume / save / discard
    STATE_SAVED,      // finished and saved
    STATE_DISCARDED   // finished and thrown away
}

//! Everything about one game: the activity recording, the score and the stats.
class Game {

    const SCORED_US = 1;
    const SCORED_THEM = 2;

    var state as GameState = STATE_READY;
    var us as Number = 0;
    var them as Number = 0;
    hidden var _history as Array<Number> = [] as Array<Number>;
    //! Activity timer (ms) when each point in _history was scored.
    hidden var _goalTimes as Array<Number> = [] as Array<Number>;

    // Settings
    var sportIndex as Number = 0;
    var useGps as Boolean = true;
    var usName as String = "";
    var themName as String = "";
    hidden var _vibrate as Boolean = true;
    var forgotAlerts as Boolean = true;

    // GPS status: one of Position.QUALITY_* (or -1 before any fix)
    var gpsQuality as Number = -1;

    hidden var _session as ActivityRecording.Session?;
    hidden var _fitUs as FitContributor.Field?;
    hidden var _fitThem as FitContributor.Field?;
    hidden var _fitFinalUs as FitContributor.Field?;
    hidden var _fitFinalThem as FitContributor.Field?;

    // Steps taken since the game started (handles the daily count resetting at midnight).
    hidden var _stepBase as Number = 0;
    hidden var _stepOffset as Number = 0;
    hidden var _lastSteps as Number = 0;

    function initialize() {
        var s = Application.Storage.getValue("sport");
        if (s instanceof Number && s >= 0 && s < SPORTS.size()) {
            sportIndex = s;
        }
        var g = Application.Storage.getValue("gps");
        if (g instanceof Boolean) {
            useGps = g;
        }
        loadProperties();
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE] as Array<Sensor.SensorType>);
    }

    function loadProperties() as Void {
        // "US" / "THEM" are the settings' defaults: show them in the watch's language.
        usName = readName("usName", "US", tr(Rez.Strings.DefaultUs));
        themName = readName("themName", "THEM", tr(Rez.Strings.DefaultThem));
        var v = readProperty("vibrate");
        _vibrate = (v instanceof Boolean) ? v : true;
        var a = readProperty("forgotAlerts");
        forgotAlerts = (a instanceof Boolean) ? a : true;
    }

    // ---- Settings (changed from the watch before a game starts) --------------

    //! Only your own score is kept (golf): no opponent.
    function solo() as Boolean {
        return SPORTS[sportIndex][4] as Boolean;
    }

    function sportName() as String {
        return sportLabel(sportIndex);
    }

    function locationName() as String {
        return tr(useGps ? Rez.Strings.Outdoor : Rez.Strings.Indoor);
    }

    //! Picked from the sport list when the app opens.
    function chooseSport(index as Number) as Void {
        sportIndex = index;
        Application.Storage.setValue("sport", sportIndex);
    }

    //! Picked right after the sport. Outdoor turns GPS on so it can get a fix
    //! while you wait on the ready screen.
    function chooseLocation(outdoor as Boolean) as Void {
        useGps = outdoor;
        Application.Storage.setValue("gps", useGps);
        if (useGps) {
            startGps();
        } else {
            stopGps();
        }
    }

    // ---- GPS ----------------------------------------------------------------

    function startGps() as Void {
        if (useGps) {
            Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        }
    }

    function stopGps() as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
        gpsQuality = -1;
        _indoorGpsOn = false;
    }

    function onPosition(info as Position.Info) as Void {
        gpsQuality = info.accuracy;
        if (info.accuracy >= Position.QUALITY_USABLE && info.speed != null) {
            _gpsSpeed = info.speed as Float;
            _gpsSpeedAt = System.getTimer();
        }
        recordTrackPoint(info);
    }

    // ---- GPS track (shown on its own screen after the game) -----------------

    //! Most points kept. When full, every other point is dropped and points are
    //! taken half as often, so a game of any length fits in a fixed amount of memory.
    const MAX_TRACK_POINTS = 400;

    var trackLat as Array<Float> = [] as Array<Float>;   // radians
    var trackLon as Array<Float> = [] as Array<Float>;   // radians
    hidden var _trackEveryMs as Number = 2000;
    hidden var _lastTrackMs as Number = 0;

    //! True while the track screen is showing (so it's never opened twice).
    var trackOpen as Boolean = false;

    function hasTrack() as Boolean {
        return trackLat.size() >= 2;
    }

    hidden function recordTrackPoint(info as Position.Info) as Void {
        if (!useGps || state != STATE_RUNNING || info.accuracy < Position.QUALITY_USABLE || info.position == null) {
            return;
        }
        var now = System.getTimer();
        if (trackLat.size() > 0 && now - _lastTrackMs < _trackEveryMs) {
            return;
        }
        _lastTrackMs = now;
        var rad = (info.position as Position.Location).toRadians();
        trackLat.add(rad[0].toFloat());
        trackLon.add(rad[1].toFloat());

        if (trackLat.size() >= MAX_TRACK_POINTS) {
            var lat = [] as Array<Float>;
            var lon = [] as Array<Float>;
            for (var i = 0; i < trackLat.size(); i += 2) {
                lat.add(trackLat[i]);
                lon.add(trackLon[i]);
            }
            trackLat = lat;
            trackLon = lon;
            _trackEveryMs *= 2;
        }
    }

    // ---- Activity lifecycle -------------------------------------------------

    function isActive() as Boolean {
        return state == STATE_RUNNING || state == STATE_PAUSED;
    }

    function start() as Void {
        if (state == STATE_PAUSED) {
            resume();
            return;
        }
        if (state != STATE_READY) {
            return;
        }
        var sport = SPORTS[sportIndex];
        _session = ActivityRecording.createSession({
            :name => sportName(),
            :sport => sport[1] as Activity.Sport,
            :subSport => (useGps ? sport[2] : sport[3]) as Activity.SubSport
        });
        var session = _session as ActivityRecording.Session;
        _fitUs = session.createField("score_us", 0, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
        _fitFinalUs = session.createField("final_us", 2, FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "pts" });
        if (!solo()) {
            // Solo sports (golf) have no opponent, so no "Them" fields.
            _fitThem = session.createField("score_them", 1, FitContributor.DATA_TYPE_UINT8,
                { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
            _fitFinalThem = session.createField("final_them", 3, FitContributor.DATA_TYPE_UINT8,
                { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "pts" });
        }
        writeFit();
        session.start();

        _stepBase = currentDailySteps();
        _lastSteps = _stepBase;
        _stepOffset = 0;

        state = STATE_RUNNING;
        resetForgotChecks();
        buzz([[100, 400]]);
    }

    function pause() as Void {
        if (state == STATE_RUNNING && _session != null) {
            _session.stop();
            state = STATE_PAUSED;
            indoorGps(false);
            buzz([[100, 400]]);
        }
    }

    function resume() as Void {
        if (state == STATE_PAUSED && _session != null) {
            _session.start();
            state = STATE_RUNNING;
            resetForgotChecks();
            buzz([[100, 400]]);
        }
    }

    function save() as Void {
        var session = _session;
        if (session == null) {
            return;
        }
        writeFit();
        if (session.isRecording()) {
            session.stop();
        }
        session.save();
        _session = null;
        state = STATE_SAVED;
        stopGps();
        buzz([[100, 300], [0, 150], [100, 300], [0, 150], [100, 300]]);
    }

    function discard() as Void {
        var session = _session;
        if (session == null) {
            return;
        }
        if (session.isRecording()) {
            session.stop();
        }
        session.discard();
        _session = null;
        state = STATE_DISCARDED;
        stopGps();
    }

    //! The app is being closed by the system mid-game: keep the game rather than lose it.
    function onAppStop() as Void {
        if (_session != null) {
            save();
        }
        stopGps();
    }

    // ---- "Did you forget to stop?" checks ------------------------------------

    //! Driving: GPS speed above this (m/s) for DRIVE_SECS in a row.
    //! 6.7 m/s = 15 mph / 24 km/h; top sprinters only hold more for a few seconds.
    const DRIVE_SPEED = 6.7;
    const DRIVE_SECS = 20;
    //! Not moving: fewer than IDLE_STEPS steps in IDLE_MS.
    const IDLE_STEPS = 30;
    const IDLE_MS = 900000;   // 15 minutes (longer than a halftime break)

    //! Indoors: after this long with no steps, GPS is switched on just to
    //! watch for driving (it can't get a fix inside, so nothing is recorded
    //! during the game). Back off again as soon as you start moving.
    const INDOOR_GPS_AFTER_MS = 120000;   // 2 minutes

    hidden var _fastSecs as Number = 0;
    hidden var _gpsSpeed as Float = 0.0;
    hidden var _gpsSpeedAt as Number = 0;
    hidden var _indoorGpsOn as Boolean = false;
    hidden var _idleSince as Number = 0;
    hidden var _idleSteps as Number = 0;

    hidden function resetForgotChecks() as Void {
        _fastSecs = 0;
        _gpsSpeedAt = 0;
        indoorGps(false);
        _idleSince = System.getTimer();
        var s = steps();
        _idleSteps = (s != null) ? s : 0;
    }

    //! Called once a second during the game. If it looks like the game is over
    //! but the activity is still recording, pauses the activity, alerts, and
    //! returns the question to show ("Driving?" / "Still playing?").
    function checkForgotToStop() as String? {
        if (state != STATE_RUNNING || !forgotAlerts) {
            return null;
        }

        var now = System.getTimer();

        // Driving: GPS speed (outdoor games, or indoor once GPS is on - see below).
        if (_gpsSpeedAt != 0 && now - _gpsSpeedAt < 3000 && _gpsSpeed > DRIVE_SPEED) {
            _fastSecs += 1;
        } else {
            _fastSecs = 0;
        }
        if (_fastSecs >= DRIVE_SECS) {
            return forgotToStop(tr(Rez.Strings.Driving));
        }

        var s = steps();
        if (s == null) {
            return null;   // no step counter: skip the not-moving checks
        }
        if (s - _idleSteps >= IDLE_STEPS) {
            _idleSteps = s;
            _idleSince = now;
            indoorGps(false);
        } else if (now - _idleSince >= IDLE_MS) {
            return forgotToStop(tr(Rez.Strings.StillPlaying));
        } else if (!useGps && now - _idleSince >= INDOOR_GPS_AFTER_MS) {
            indoorGps(true);
        }
        return null;
    }

    //! Indoor games only: GPS on/off for the driving check.
    hidden function indoorGps(on as Boolean) as Void {
        if (useGps || on == _indoorGpsOn) {
            return;
        }
        _indoorGpsOn = on;
        if (on) {
            Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        } else {
            stopGps();
        }
    }

    hidden function forgotToStop(question as String) as String {
        pause();
        buzz([[100, 600], [0, 200], [100, 600], [0, 200], [100, 600], [0, 200], [100, 600]]);
        if (Attention has :playTone) {
            Attention.playTone(Attention.TONE_ALARM);
        }
        return question;
    }

    // ---- Scoring ------------------------------------------------------------

    function scoreUs() as Void {
        if (!isActive()) { return; }
        us += 1;
        _history.add(SCORED_US);
        _goalTimes.add(timerMs());
        writeFit();
        buzz([[100, 250]]);
    }

    function scoreThem() as Void {
        if (!isActive() || solo()) { return; }
        them += 1;
        _history.add(SCORED_THEM);
        _goalTimes.add(timerMs());
        writeFit();
        buzz([[100, 200], [0, 150], [100, 200]]);
    }

    function undo() as Void {
        if (!isActive()) { return; }
        var n = _history.size();
        if (n > 0) {
            var last = _history[n - 1];
            _history = _history.slice(0, n - 1);
            _goalTimes = _goalTimes.slice(0, n - 1);
            if (last == SCORED_US && us > 0) {
                us -= 1;
            } else if (last == SCORED_THEM && them > 0) {
                them -= 1;
            }
            writeFit();
        }
        buzz([[100, 900]]);
    }

    //! Take a point off one team (double tap on that team's side). Also removes
    //! that team's most recent point from the undo history.
    function removePoint(fromUs as Boolean) as Void {
        if (!isActive()) { return; }
        var team = fromUs ? SCORED_US : SCORED_THEM;
        var score = fromUs ? us : them;
        if (score > 0) {
            if (fromUs) { us -= 1; } else { them -= 1; }
            for (var i = _history.size() - 1; i >= 0; i--) {
                if (_history[i] == team) {
                    _history = _history.slice(0, i).addAll(_history.slice(i + 1, null));
                    _goalTimes = _goalTimes.slice(0, i).addAll(_goalTimes.slice(i + 1, null));
                    break;
                }
            }
            writeFit();
        }
        buzz([[100, 900]]);
    }

    //! Number of points in the goal log.
    function goalCount() as Number {
        return _history.size();
    }

    //! Point i of the goal log (0 = first point of the game):
    //! [scored by us?, activity timer in ms, us score after it, them score after it].
    function goal(i as Number) as Array {
        var u = 0;
        var t = 0;
        for (var j = 0; j <= i; j++) {
            if (_history[j] == SCORED_US) { u += 1; } else { t += 1; }
        }
        return [_history[i] == SCORED_US, _goalTimes[i], u, t];
    }

    // ---- Stats ---------------------------------------------------------------

    // Last values seen while the game was on, so the finished screen can show them.
    hidden var _lastTimer as Number = 0;
    hidden var _lastDistance as Float? = null;

    //! Activity timer in milliseconds (excludes paused time).
    function timerMs() as Number {
        if (isActive()) {
            var info = Activity.getActivityInfo();
            var t = (info != null) ? info.timerTime : null;
            if (t != null) {
                _lastTimer = t;
            }
        }
        return _lastTimer;
    }

    function heartRate() as Number? {
        var info = Activity.getActivityInfo();
        return (info != null) ? info.currentHeartRate : null;
    }

    //! Distance in meters, or null if there is none yet.
    function distance() as Float? {
        if (isActive()) {
            var info = Activity.getActivityInfo();
            var d = (info != null) ? info.elapsedDistance : null;
            if (d != null) {
                _lastDistance = d;
            }
        }
        return _lastDistance;
    }

    function steps() as Number? {
        if (state == STATE_READY) { return null; }
        if (isActive()) {
            var cur = currentDailySteps();
            if (cur < _lastSteps) {
                // Daily step count reset at midnight.
                _stepOffset += _lastSteps - _stepBase;
                _stepBase = 0;
            }
            _lastSteps = cur;
        }
        return _stepOffset + (_lastSteps - _stepBase);
    }

    hidden function currentDailySteps() as Number {
        var info = ActivityMonitor.getInfo();
        var s = (info != null) ? info.steps : null;
        return (s != null) ? s : 0;
    }

    // ---- Helpers --------------------------------------------------------------

    hidden function writeFit() as Void {
        if (_fitUs != null) { _fitUs.setData(us); }
        if (_fitThem != null) { _fitThem.setData(them); }
        if (_fitFinalUs != null) { _fitFinalUs.setData(us); }
        if (_fitFinalThem != null) { _fitFinalThem.setData(them); }
    }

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

    hidden function readName(key as String, englishDefault as String, fallback as String) as String {
        var v = readProperty(key);
        if (v instanceof String && v.length() > 0 && !v.toUpper().equals(englishDefault)) {
            return v.toUpper();
        }
        return fallback.toUpper();
    }

    hidden function readProperty(key as String) as Application.Properties.ValueType or Null {
        try {
            return Application.Properties.getValue(key);
        } catch (e) {
            return null;
        }
    }
}
