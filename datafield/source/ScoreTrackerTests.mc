import Toybox.Activity;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

// Unit tests. Only compiled into test builds (monkeyc --unit-test), never into
// the app you install. Run them from VS Code with "Monkey C: Run Tests".

//! Gives the tests a way to finish a burst of LAP presses immediately (instead
//! of waiting for the press window) and to read the score.
(:test)
class TestableScoreView extends ScoreTrackerView {
    function initialize() {
        ScoreTrackerView.initialize();
    }
    function laps(n as Number) as Void {
        for (var i = 0; i < n; i++) {
            onTimerLap();
        }
        resolvePresses();
    }
    function us() as Number { return _us; }
    function them() as Number { return _them; }
    function pending() as Number { return _pending; }
    function reload() as Void { restore(); }
}

(:test)
function oneLapScoresForUs(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(1);
    return v.us() == 1 && v.them() == 0;
}

(:test)
function twoLapsScoreForThem(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(2);
    return v.us() == 0 && v.them() == 1;
}

(:test)
function threeLapsUndoTheLastPoint(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(1);   // 1-0
    v.laps(2);   // 1-1
    v.laps(1);   // 2-1
    v.laps(2);   // 2-2
    v.laps(3);   // undo Them -> 2-1
    if (v.us() != 2 || v.them() != 1) { return false; }
    v.laps(3);   // undo Us -> 1-1
    if (v.us() != 1 || v.them() != 1) { return false; }
    v.laps(3);   // undo Them -> 1-0
    return v.us() == 1 && v.them() == 0;
}

(:test)
function moreThanThreeLapsAlsoUndo(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(1);
    v.laps(5);
    return v.us() == 0 && v.them() == 0;
}

(:test)
function undoAtZeroDoesNothing(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(3);
    return v.us() == 0 && v.them() == 0;
}

(:test)
function lapsWaitForThePressWindow(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.onTimerLap();
    // compute() runs straight away, well inside the press window: nothing scored yet.
    v.compute(Activity.getActivityInfo());
    return v.pending() == 1 && v.us() == 0;
}

(:test)
function resetStartsANewGame(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(1);
    v.laps(2);
    v.onTimerReset();
    return v.us() == 0 && v.them() == 0 && v.pending() == 0;
}

(:test)
function scoreSurvivesARestart(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.laps(1);
    v.laps(1);
    v.laps(2);   // 2-1, saved to storage
    var restarted = new TestableScoreView();
    restarted.reload();
    if (restarted.us() != 2 || restarted.them() != 1) { return false; }
    restarted.laps(3);   // undo history came back too: undo Them -> 2-0
    return restarted.us() == 2 && restarted.them() == 0;
}

(:test)
function autoLapsAreIgnored(logger as Logger) as Boolean {
    var v = new TestableScoreView();
    v.onTimerLap2({ :lapTrigger => 2 as WatchUi.DataField.LapTriggerType });   // distance Auto Lap
    v.onTimerLap2({ :lapTrigger => 1 as WatchUi.DataField.LapTriggerType });   // time Auto Lap
    if (v.pending() != 0) { return false; }
    v.onTimerLap2({ :lapTrigger => 0 as WatchUi.DataField.LapTriggerType });   // LAP button
    return v.pending() == 1;
}
