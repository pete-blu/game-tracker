# Score Tracker

Keep score of a game with two sides (Ultimate, soccer, hockey, lacrosse and
more) on a Garmin watch. The score is saved with the activity in Garmin
Connect.

There are two ways to use it. Pick whichever suits you, or install both:

|                         | **Watch app** (recommended)                         | **Data field**                                          |
|-------------------------|-----------------------------------------------------|---------------------------------------------------------|
| How you start it        | Open **Score Tracker**, pick sport and Outdoor/Indoor (starts at once) | Start your usual built-in activity (e.g. Ultimate)      |
| Scoring                 | **UP**/**DOWN** or tap a side; double-tap or **BACK** to undo | **LAP** once = Us, twice = Them, 3 times = undo         |
| Reliability             | One button per action, nothing to time              | Quick presses can be miscounted while the lap screen is up |
| Lap screen / lap buzz   | None                                                | Shows on every press (Garmin's, can't be turned off)    |
| Data screens            | One screen: score, timer, heart rate, distance, steps, time of day | All of your activity's own data screens |
| Devices                 | 134 watches                                         | 156 watches and Edge bike computers                     |
| Folder                  | `watchapp/`                                         | `datafield/`                                            |

---

## The watch app

### Starting a game

1. Open the apps list (press **START** on most watches) and choose
   **Score Tracker**.
2. Pick the **sport**: Ultimate, Soccer, Basketball, Hockey, Lacrosse, Rugby,
   Volleyball or Team Sport. **Ultimate is saved as a Run** (Indoor: indoor
   run), because Strava has no Ultimate type and turns team sports into a
   generic "Workout". The other sports are saved as that sport.
3. Pick **Outdoor** (GPS on, for distance) or **Indoor** (GPS off). The game
   starts recording straight away. The watch buzzes and the timer starts.
   Outdoors, "No GPS" shows at the bottom until the watch has a GPS fix.

Your last sport and location are highlighted next time, so usually you just
press START twice. If you picked the wrong sport, press START, choose
**Discard**, and open the app again.

### During the game

| Button                    | What happens                                        | Vibration        |
|---------------------------|-----------------------------------------------------|------------------|
| **UP**                    | +1 Us                                               | 1 short buzz     |
| **DOWN**                  | +1 Them                                             | 2 short buzzes   |
| **BACK**                  | Undo: −1 from whichever team scored last            | 1 long buzz      |
| **START**                 | Pause, then choose **Resume**, **Save** or **Discard** | 1 buzz        |

The screen shows:
- time of day, at the top
- the score
- the activity timer, which turns yellow while paused
- heart rate, distance and steps, in a row along the bottom

**Saving:** press **START**, then choose **Save**. The menu shows the final
score. The watch buzzes three times. Press **BACK** to close the app.

**GPS track:** after saving an outdoor game, **tap the screen** (or swipe any
direction, or press **UP**/**DOWN**) to see the route you covered. Tap, swipe
or press any button to return to the score. On the score screen, **BACK**
closes the app. Indoor games have no track.
- **On watches with maps** (fenix 7/8, epix, enduro 3, Forerunner 955/965/970,
  MARQ, D2, Descent and others), the track is drawn on the watch's map, with
  pins at the start and finish.
- **On other watches**, it's drawn as a line on a black screen with north up,
  with a green dot at the start and a red dot at the finish.

**Touch screen** (fenix 8, Venu, vivoactive and other touch watches):

| Touch                                | What happens      |
|--------------------------------------|-------------------|
| Tap the **left half** (US side)      | +1 Us             |
| Tap the **right half** (THEM side)   | +1 Them           |
| Double-tap the left half             | −1 Us             |
| Double-tap the right half            | −1 Them           |

A single tap scores about half a second after you tap, because the app waits
to see whether a second tap follows. Swipes are ignored, so they can't change
the score or stop the game. Touches before the game starts are also ignored.

### "Did you forget to stop?" warning

If it looks like the game is over but the activity is still recording, the
app **pauses the activity**, vibrates hard several times, beeps (on watches
that can), and asks **Driving?** or **Still playing?** with **Resume**,
**Save** and **Discard**. Because it pauses first, the drive home isn't added
to the game.

- **Driving:** GPS speed above 15 mph (24 km/h) for 20 seconds in a row.
  - **Outdoor games:** checked the whole time, using the GPS the game is
    already using.
  - **Indoor games:** GPS stays off while you play. After about 2 minutes
    without steps, the app turns GPS on just to watch for driving, and turns
    it off again as soon as you start walking. Inside a gym the watch can't
    get a GPS fix, so nothing changes in your game. Expect the warning about
    2 to 4 minutes into the drive (the watch needs time to find satellites).
    An indoor game saved after a drive may show a short stretch of road at
    the end.
- **Not moving:** fewer than 30 steps in 15 minutes (longer than a halftime
  break). Works indoors and outdoors.

To turn it off, use the **Warn if driving or not moving** setting (see
[Settings](#settings-phone-app-or-garmin-express)).

### Good to know

- **Titles and notes:** Garmin doesn't let watch apps set an activity's title
  or notes. Garmin Connect and Strava name the activity themselves, for
  example "<town> Running" or "Afternoon Run". The score is saved in the
  activity's stats in Garmin Connect (see below).
- **Because Ultimate is saved as a run,** it counts toward your running totals
  in Garmin Connect, and Garmin may use it for running estimates such as
  VO2 max and race predictions.

- **Steps** count everything since you pressed START, including while paused.
- **Distance** comes from GPS. With **Indoor** selected, distance may stay at
  `--` or 0, depending on the watch.
- If the watch closes the app mid-game (for example, the battery runs very
  low), the game is saved rather than lost.

---

## The data field

It runs inside the watch's built-in activity, so all of your normal data
screens stay. The score is driven by **LAP** presses, because that's the only
button Garmin lets a data field hear:

| Press LAP             | What happens                                  | Vibration          |
|-----------------------|-----------------------------------------------|--------------------|
| once                  | **+1 Us**                                     | 1 short buzz       |
| twice, quickly        | **+1 Them**                                   | 2 short buzzes     |
| 3 times, quickly      | **Undo**: −1 from whichever team scored last  | 1 long buzz        |

"Quickly" means each press comes within **2.5 seconds** of the one before.
You can change that time in the settings. The score updates once that time
has passed after your last press. Until then, dots at the bottom of the field
show how many presses it has counted.

**Limits you should know about:**
- Every press also makes the watch show its own lap screen, buzz, and
  (unless turned off) announce the lap. Apps can't turn that screen off. The
  lap buzz gets mixed in with the score buzzes.
- Quick double and triple presses can be miscounted while the lap screen is up.
- Every press also adds a lap to the activity.

If any of that bothers you, use the watch app instead.

**Auto Lap:**
- On newer watches (Connect IQ 5.2.2 or later, including the fenix 8), the
  field ignores Auto Lap and other automatic laps, and only LAP presses count.
- On older watches, an automatic lap looks exactly like a press, so turn
  **Auto Lap off** in every activity you use the field in.

### Turning off the spoken lap announcement

In the Garmin Connect phone app, go to **Devices → your watch → Audio Prompts**
and turn off **Lap Alert**.

### Adding it to an activity

On the watch, for each activity you want it in:
1. Open the activity's settings, then **Data Screens → Add New**.
2. Choose a layout. **1 field** gives a big full-screen scoreboard.
3. Pick **Connect IQ → Score Tracker**.
4. Check that **Lap Key** is on.

---

## Settings (phone app or Garmin Express)

| Setting                                | App | Field | Default |
|----------------------------------------|-----|-------|---------|
| Your team name (up to 8 characters)    | ✓   | ✓     | US      |
| Opponent name (up to 8 characters)     | ✓   | ✓     | THEM    |
| Vibrate to confirm                     | ✓   | ✓     | On      |
| Warn if driving or not moving          | ✓   |       | On      |
| Time allowed between quick LAP presses |     | ✓     | 2.5 s (1.5 to 3.5 s) |

**If you installed from the Connect IQ Store,** change these in the Connect IQ
phone app: open **Score Tracker**, then **Settings**.

**If you sideloaded it** (copied the `.prg` yourself), the phone can't reach
the settings. Edit `resources/settings/properties.xml` in the app's folder,
then build and copy it again.

## What gets saved to Garmin Connect

Both versions write the same values into the activity's FIT file:

- **Final Score - Us** and **Final Score - Them** appear in the activity's stats.
- **Score - Us** and **Score - Them** charts show how the score moved through
  the game.

> **Activity notes:** Connect IQ apps can't write an activity's notes,
> description or title. Garmin doesn't provide a way to do that. The final
> score appears in the stats instead, and you can copy it into the notes
> yourself if you want it there.

---

## Supported devices

Both lists were generated from the device files in Garmin's SDK Manager.

**Watch app: 134 watches.** These are watches that run Connect IQ apps on
Connect IQ 3.0 or newer and have UP/DOWN buttons or a touch screen. That
includes the fenix 5 and later, epix, enduro, Forerunner 55 and later, Venu,
vivoactive 3 and later, Instinct, MARQ, Descent, Approach and D2.

Left out:
- Edge bike computers and handheld GPS units
- watches too old for the app (fenix 3, Forerunner 230/235/630/735XT/920XT,
  vivoactive HR and the like)

**Data field: 156 devices.** These are devices that run Connect IQ data fields
on Connect IQ 2.4 or newer and have a LAP button, or a BACK button that marks
laps during an activity. That includes Edge bike computers.

Left out:
- handheld GPS units
- single-button watches (vivoactive 3)
- watches older than Connect IQ 2.4

Both apps compile cleanly for every device on their lists. Neither has been
run on real hardware except your fenix 8 (the data field, which works on it).

To change a list, open that app's folder in VS Code and run **Monkey C: Edit
Products**.

---

## Build it and put it on your watch

### One-time setup (on your computer)

1. Install **[Visual Studio Code](https://code.visualstudio.com/)**.
2. Install the **Connect IQ SDK Manager** from
   <https://developer.garmin.com/connect-iq/sdk/>. Sign in, download the
   latest SDK, and on the **Devices** tab download your watch.
3. In VS Code, install the **Monkey C** extension (by Garmin).
4. In VS Code, open the command palette (`Ctrl/Cmd+Shift+P`), run
   **Monkey C: Verify Installation**, and let it create a **developer key**
   when it asks. Keep that key file. You need it for every future build, and
   it must **never** be committed to git (`.gitignore` already excludes it).

### Build

1. Get the code:

   ```bash
   git clone https://github.com/<your-username>/score-tracker.git
   ```

2. In VS Code use **File → Open Folder…** and open **`score-tracker/watchapp`**
   for the watch app, or **`score-tracker/datafield`** for the data field. Open
   the app's own folder, not the top-level `score-tracker` folder.
3. Command palette, then **Monkey C: Build for Device**. Pick your watch.
4. **Rename the output** so the two apps don't overwrite each other on the
   watch, e.g. `score-tracker-app.prg` and `score-tracker-field.prg`.

### Try it in the simulator (optional)

Command palette, then **Monkey C: Run**.
- **Watch app:** click the simulated watch's buttons.
- **Data field:** use **Simulation → Data Fields → Timer → Start**, then
  **Lap** from the same menu.

### Run the tests (optional)

`datafield/source/ScoreTrackerTests.mc` tests the data field's scoring logic:
single, double and triple presses, undo, reset, picking the score back up
after a restart, and ignoring Auto Lap. Open the `datafield` folder and run
**Monkey C: Run Tests**.

### Install on the watch (sideloading)

1. Plug the watch into your computer.
   - **Windows:** it appears in File Explorer as a device.
   - **Mac:** use [OpenMTP](https://openmtp.ganeshrvel.com/). Quit Garmin
     Express first, because it holds onto the watch.
2. Copy the `.prg` file(s) into **`GARMIN/APPS`**.
3. Eject the watch and unplug it. It loads the app on its own.

### Updating later

Build again with the **same developer key** and copy the new `.prg` over the
old one.

---

## Sharing it: the Connect IQ Store

Publishing is free. Other people can then install from the Connect IQ phone
app, with no VS Code or USB needed, and change the settings from their phone.
The watch app and data field are published as **two separate store listings**.

For each app:
1. Open its folder in VS Code and run **Monkey C: Export Project**. This
   builds a `.iq` file for every device in the manifest. Each device must be
   downloaded in the SDK Manager first.
2. Sign in at <https://apps.garmin.com/developer/> and choose **Upload an App**.
3. Upload the `.iq` file. Then add a description, screenshots (the simulator
   can take them), a category (**Apps** or **Data Fields**) and an icon.
4. Garmin reviews it, usually within a few days.

Use the **same developer key** for every upload. The store refuses updates
signed with a different key.

---

## Project layout

```
watchapp/                         the watch app
  manifest.xml                    app id, supported watches, permissions
  source/ScoreTrackerApp.mc        app entry point
  source/Game.mc                  the game: recording, score, undo, stats, GPS
  source/ScoreView.mc             the game screen
  source/TrackMapView.mc          GPS track on the map (watches with maps)
  source/TrackView.mc             GPS track as a plain line (other watches)
  source/PickMenus.mc             sport and Outdoor/Indoor lists shown on opening
  source/ScoreDelegate.mc         buttons, touch, pause menu
  resources/                      strings, settings, icon, Garmin Connect labels

datafield/                        the data field
  manifest.xml                    app id, supported devices, permissions
  source/ScoreTrackerApp.mc        app entry point, reloads settings
  source/ScoreTrackerView.mc       LAP handling, drawing, FIT output
  source/ScoreTrackerTests.mc      unit tests (test builds only)
  resources/                      strings, settings, icon, Garmin Connect labels
```
