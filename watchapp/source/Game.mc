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

//! How a sport is scored (SPORTS entry field 5).
const KIND_TEAM = 0;     // two sides, Us and Them
const KIND_SOLO = 1;     // just your own score (golf, fishing): no opponent
const KIND_CRICKET = 2;  // two sides, runs and wickets (145/6)

//! Scoring lists, opened by holding UP (or a long press on a side of the
//! screen) in sports where one score is worth more than one point.
//! Each entry: [label (null = just "+N"), points]. Points -1 = a wicket.
const SCORES_FOOTBALL = [
    [Rez.Strings.ScTouchdown, 6], [Rez.Strings.ScFieldGoal, 3], [Rez.Strings.ScTwoPoint, 2],
    [Rez.Strings.ScSafety, 2], [Rez.Strings.ScExtraPoint, 1]
];
const SCORES_BASKETBALL = [
    [Rez.Strings.ScThree, 3], [Rez.Strings.ScTwo, 2], [Rez.Strings.ScFreeThrow, 1]
];
const SCORES_RUGBY = [
    [Rez.Strings.ScTry, 5], [Rez.Strings.ScConversion, 2], [Rez.Strings.ScPenalty, 3],
    [Rez.Strings.ScDropGoal, 3]
];
const SCORES_CRICKET = [
    [null, 1], [null, 2], [null, 3], [Rez.Strings.ScFour, 4], [Rez.Strings.ScSix, 6],
    [Rez.Strings.ScWicket, -1]
];
//! Baseball / softball: several runs at once (a home run with runners on).
const SCORES_RUNS = [[null, 2], [null, 3], [null, 4]];

//! Sports the app can record as, in the order they're listed. Each entry:
//!   [key, name, FIT sport, FIT sub-sport outdoors, FIT sub-sport indoors,
//!    kind, scoring list or null]
//! key is what's saved to remember the last sport (positions change when
//! sports are added). FIT numbers are used directly so older devices (whose
//! API predates some of the named constants) record the same sport types:
//!   0 generic, 1 running (sub 45 indoor), 6 basketball, 7 soccer,
//!   9 American football, 25 golf, 29 fishing, 31 rock climbing (sub 68
//!   indoor climbing), 49 baseball, 51 softball (slow pitch), 56 shooting,
//!   64 racket (subs 84 pickleball, 85 padel, 93 platform tennis, 94 squash,
//!   95 badminton, 96 racquetball, 97 table tennis), 69 disc golf,
//!   70 team sport, 71 cricket, 72 rugby, 73 hockey (subs 90 field, 91 ice),
//!   74 lacrosse, 75 volleyball.
//! FIT has no floorball, bowling, darts or archery: floorball is saved as
//! soccer, archery as shooting, bowling and darts as generic.
//! Ultimate is recorded as a run: Strava has no Ultimate type (team sport
//! arrives there as a generic "Workout"), and Garmin Connect only showed it as
//! "Team Sports" anyway.
//! The name is a string resource, so it shows in the watch's language.
const SPORTS = [
    // Team sports
    ["ultimate", Rez.Strings.SportUltimate, 1, 0, 45, KIND_TEAM, null],
    ["soccer", Rez.Strings.SportSoccer, 7, 0, 0, KIND_TEAM, null],
    ["football", Rez.Strings.SportAmericanFootball, 9, 0, 0, KIND_TEAM, SCORES_FOOTBALL],
    ["baseball", Rez.Strings.SportBaseball, 49, 0, 0, KIND_TEAM, SCORES_RUNS],
    ["basketball", Rez.Strings.SportBasketball, 6, 0, 0, KIND_TEAM, SCORES_BASKETBALL],
    ["cricket", Rez.Strings.SportCricket, 71, 0, 0, KIND_CRICKET, SCORES_CRICKET],
    ["fieldhockey", Rez.Strings.SportFieldHockey, 73, 90, 90, KIND_TEAM, null],
    ["floorball", Rez.Strings.SportFloorball, 7, 0, 0, KIND_TEAM, null],
    ["icehockey", Rez.Strings.SportIceHockey, 73, 91, 91, KIND_TEAM, null],
    ["lacrosse", Rez.Strings.SportLacrosse, 74, 0, 0, KIND_TEAM, null],
    ["rugby", Rez.Strings.SportRugby, 72, 0, 0, KIND_TEAM, SCORES_RUGBY],
    ["softball", Rez.Strings.SportSoftball, 51, 0, 0, KIND_TEAM, SCORES_RUNS],
    ["volleyball", Rez.Strings.SportVolleyball, 75, 0, 0, KIND_TEAM, null],
    ["team", Rez.Strings.SportTeam, 70, 0, 0, KIND_TEAM, null],
    // Racket sports (a plain point count)
    ["badminton", Rez.Strings.SportBadminton, 64, 95, 95, KIND_TEAM, null],
    ["padel", Rez.Strings.SportPadel, 64, 85, 85, KIND_TEAM, null],
    ["pickleball", Rez.Strings.SportPickleball, 64, 84, 84, KIND_TEAM, null],
    ["platform", Rez.Strings.SportPlatformTennis, 64, 93, 93, KIND_TEAM, null],
    ["racquetball", Rez.Strings.SportRacquetball, 64, 96, 96, KIND_TEAM, null],
    ["squash", Rez.Strings.SportSquash, 64, 94, 94, KIND_TEAM, null],
    ["tabletennis", Rez.Strings.SportTableTennis, 64, 97, 97, KIND_TEAM, null],
    // Solo: only your own score
    ["golf", Rez.Strings.SportGolf, 25, 0, 0, KIND_SOLO, null],
    ["discgolf", Rez.Strings.SportDiscGolf, 69, 0, 0, KIND_SOLO, null],
    ["minigolf", Rez.Strings.SportMiniGolf, 25, 0, 0, KIND_SOLO, null],
    ["archery", Rez.Strings.SportArchery, 56, 0, 0, KIND_SOLO, null],
    ["bowling", Rez.Strings.SportBowling, 0, 0, 0, KIND_SOLO, null],
    ["climbing", Rez.Strings.SportClimbing, 31, 0, 68, KIND_SOLO, null],
    ["darts", Rez.Strings.SportDarts, 0, 0, 0, KIND_SOLO, null],
    ["fishing", Rez.Strings.SportFishing, 29, 0, 0, KIND_SOLO, null],
    ["shooting", Rez.Strings.SportShooting, 56, 0, 0, KIND_SOLO, null],
    ["solo", Rez.Strings.SportSolo, 0, 0, 0, KIND_SOLO, null]
];

//! Versions up to 2026-12-08 saved the last sport as its position in this
//! older, shorter list.
const OLD_SPORT_KEYS = ["ultimate", "soccer", "basketball", "icehockey", "lacrosse", "rugby", "volleyball", "team"];

//! A string resource in the watch's language.
function tr(id as ResourceId) as String {
    return WatchUi.loadResource(id) as String;
}

//! Name of sport i, in the watch's language.
function sportLabel(i as Number) as String {
    return tr(SPORTS[i][1] as ResourceId);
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
    //! Cricket: wickets lost by each side.
    var usWickets as Number = 0;
    var themWickets as Number = 0;
    //! Every score in order: who scored (SCORED_US / SCORED_THEM), how many
    //! points (-1 = a wicket) and the activity timer (ms) at the time.
    hidden var _history as Array<Number> = [] as Array<Number>;
    hidden var _points as Array<Number> = [] as Array<Number>;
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
        var s = Application.Storage.getValue("sportKey");
        if (s == null) {
            // Saved by an older version as a position in its list.
            var old = Application.Storage.getValue("sport");
            if (old instanceof Number && old >= 0 && old < OLD_SPORT_KEYS.size()) {
                s = OLD_SPORT_KEYS[old];
            }
        }
        for (var i = 0; i < SPORTS.size(); i++) {
            if (SPORTS[i][0].equals(s)) {
                sportIndex = i;
            }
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

    //! Only your own score is kept (golf, fishing): no opponent.
    function solo() as Boolean {
        return SPORTS[sportIndex][5] == KIND_SOLO;
    }

    //! Cricket: runs and wickets.
    function cricket() as Boolean {
        return SPORTS[sportIndex][5] == KIND_CRICKET;
    }

    //! This sport's list of scores worth more than one point, or null.
    function scoringList() as Array? {
        return SPORTS[sportIndex][6] as Array?;
    }

    //! One side's score as shown: "12", or "145/6" in cricket.
    function sideText(ofUs as Boolean) as String {
        var runs = ofUs ? us : them;
        if (cricket()) {
            return runs.format("%d") + "/" + (ofUs ? usWickets : themWickets).format("%d");
        }
        return runs.format("%d");
    }

    //! The whole score: "13 - 8", "145/6 - 120/3", or just "72" when solo.
    function scoreText() as String {
        return solo() ? sideText(true) : sideText(true) + " - " + sideText(false);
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
        Application.Storage.setValue("sportKey", SPORTS[index][0]);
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
        try {
            _session = ActivityRecording.createSession({
                :name => sportName(),
                :sport => sport[2] as Activity.Sport,
                :subSport => (useGps ? sport[3] : sport[4]) as Activity.SubSport
            });
        } catch (e) {
            // An older watch that doesn't know this sport type: record it as a
            // generic activity, still with the sport's name.
            _session = ActivityRecording.createSession({
                :name => sportName(),
                :sport => 0 as Activity.Sport,
                :subSport => 0 as Activity.SubSport
            });
        }
        var session = _session as ActivityRecording.Session;
        _fitUs = session.createField("score_us", 0, FitContributor.DATA_TYPE_UINT16,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
        _fitFinalUs = session.createField("final_us", 2, FitContributor.DATA_TYPE_UINT16,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "pts" });
        if (!solo()) {
            // Solo sports (golf) have no opponent, so no "Them" fields.
            _fitThem = session.createField("score_them", 1, FitContributor.DATA_TYPE_UINT16,
                { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });
            _fitFinalThem = session.createField("final_them", 3, FitContributor.DATA_TYPE_UINT16,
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
        addScore(true, 1);
    }

    function scoreThem() as Void {
        addScore(false, 1);
    }

    //! A score of points (1 or more) for one side, or a wicket (points -1).
    function addScore(byUs as Boolean, points as Number) as Void {
        if (!isActive() || (!byUs && solo())) { return; }
        if (points < 0) {
            if (byUs) { usWickets += 1; } else { themWickets += 1; }
        } else if (byUs) {
            us += points;
        } else {
            them += points;
        }
        _history.add(byUs ? SCORED_US : SCORED_THEM);
        _points.add(points);
        _goalTimes.add(timerMs());
        writeFit();
        if (byUs) {
            buzz([[100, 250]]);
        } else {
            buzz([[100, 200], [0, 150], [100, 200]]);
        }
    }

    //! Takes back the last score (all of its points, or the wicket).
    function undo() as Void {
        if (!isActive()) { return; }
        var n = _history.size();
        if (n > 0) {
            takeBack(n - 1, _points[n - 1]);
            writeFit();
        }
        buzz([[100, 900]]);
    }

    //! Take one point off a side (double tap on that side, or DOWN when solo).
    //! Comes off that side's most recent score: a 3-pointer becomes a 2, a
    //! single point is removed from the goal log.
    function removePoint(fromUs as Boolean) as Void {
        if (!isActive()) { return; }
        var team = fromUs ? SCORED_US : SCORED_THEM;
        for (var i = _history.size() - 1; i >= 0; i--) {
            if (_history[i] == team && _points[i] > 0) {
                takeBack(i, 1);
                writeFit();
                break;
            }
        }
        buzz([[100, 900]]);
    }

    //! Takes amount points (or the wicket, amount -1) off score i, and drops
    //! the score from the log when nothing is left of it.
    hidden function takeBack(i as Number, amount as Number) as Void {
        var byUs = _history[i] == SCORED_US;
        if (amount < 0) {
            if (byUs) { usWickets -= 1; } else { themWickets -= 1; }
        } else if (byUs) {
            us -= amount;
        } else {
            them -= amount;
        }
        var left = _points[i] - amount;
        if (amount > 0 && left > 0) {
            _points[i] = left;
        } else {
            _history = _history.slice(0, i).addAll(_history.slice(i + 1, null));
            _points = _points.slice(0, i).addAll(_points.slice(i + 1, null));
            _goalTimes = _goalTimes.slice(0, i).addAll(_goalTimes.slice(i + 1, null));
        }
    }

    //! Number of scores in the goal log.
    function goalCount() as Number {
        return _history.size();
    }

    //! Score i of the goal log (0 = first of the game):
    //! [scored by us?, activity timer in ms, us score after it, them score after
    //!  it, points (-1 = wicket), us wickets after it, them wickets after it].
    function goal(i as Number) as Array {
        var u = 0;
        var t = 0;
        var uw = 0;
        var tw = 0;
        for (var j = 0; j <= i; j++) {
            var p = _points[j];
            var byUs = _history[j] == SCORED_US;
            if (p < 0) {
                if (byUs) { uw += 1; } else { tw += 1; }
            } else if (byUs) {
                u += p;
            } else {
                t += p;
            }
        }
        return [_history[i] == SCORED_US, _goalTimes[i], u, t, _points[i], uw, tw];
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
