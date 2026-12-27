# Game Tracker

Keep score on a Garmin watch, while it records the activity with your time,
heart rate, distance and steps: team games (Ultimate, soccer, football,
basketball, cricket, hockey and more), racket sports (pickleball, padel,
squash...) or just your own score (golf, disc golf, bowling, fishing...). The score is also written into the activity's file
(see [What gets saved](#what-gets-saved)).

## Using it

### Starting a game

1. Open the apps list (press **START** on most watches) and choose
   **Game Tracker**.
2. Pick the **sport** (see [Sports](#sports) for the full list and how each
   is saved).
3. Pick **Outdoor** (GPS on, for distance) or **Indoor** (GPS off). The game
   starts recording straight away. The watch buzzes and the timer starts.
   Outdoors, "No GPS" shows at the bottom until the watch has a GPS fix.

Your last sport and location are highlighted next time, so usually you just
press START twice. If you picked the wrong sport, press START, choose
**Discard**, and open the app again.

### Sports

| Group | Sports | Saved in Garmin as |
|---|---|---|
| Team | Ultimate | **Run** (Indoor: indoor run), because Strava has no Ultimate type and turns team sports into a generic "Workout" |
| | Soccer, Football (American), Baseball, Basketball, Cricket, Field Hockey, Ice Hockey, Lacrosse, Rugby, Softball, Volleyball | that sport (softball as slow pitch) |
| | Floorball | Soccer (Garmin has no floorball) |
| | Team Sport | Team sport (for anything else) |
| Racket (point count) | Badminton, Padel, Pickleball, Platform Tennis, Racquetball, Squash, Table Tennis | that sport (Racket) |
| Solo | Golf, Disc Golf, Climbing (Indoor: indoor climbing), Fishing, Target Shooting | that sport |
| | Mini Golf | Golf |
| | Archery | Shooting (Garmin has no archery) |
| | Bowling, Darts, Solo Sport | Generic activity, with the sport's name |

A watch too old to know a sport type saves it as a generic activity, still
named after the sport.

Racket sports keep a plain point count (no games or sets).

### Bigger scores: hold UP

In sports where one score is worth more than a point, **hold UP** for a list
of them, for either team (on a touch screen, a long press on a team's half
shows that team's list). Pick one and its points are added and logged as one
score. "Hold UP: scores" shows at the bottom for the first seconds of the game
as a reminder.

| Sport | List |
|---|---|
| Football | Touchdown +6, Field goal +3, 2-pt conversion +2, Safety +2, Extra point +1 |
| Basketball | 3-pointer, 2-pointer, Free throw |
| Rugby | Try +5, Conversion +2, Penalty goal +3, Drop goal +3 |
| Cricket | +1, +2, +3, Four, Six, Wicket |
| Baseball, Softball | +2, +3, +4 |

**Cricket** shows runs and wickets, like 145/6. BACK undoes the last score
(all its points, or the wicket). A double tap takes one point off that team's
latest score, so a 3-pointer becomes a 2.

### Solo sports

There's no opponent: the screen shows one score, labeled SCORE, in the
middle. **UP** or a tap anywhere adds a point, **DOWN** or a double tap takes
one off, and BACK undoes the last change, as usual. The goal log, the pause
menu and the saved activity have just your score.

### During the game

| Button                    | What happens                                        | Vibration        |
|---------------------------|-----------------------------------------------------|------------------|
| **UP**                    | +1 Us                                               | 1 short buzz     |
| **DOWN**                  | +1 Them                                             | 2 short buzzes   |
| **BACK**                  | Undo: −1 from whichever team scored last            | 1 long buzz      |
| **START**                 | Pause, then choose **Resume**, **Save**, **Goals** or **Discard** | 1 buzz |

The screen shows:
- time of day, at the top
- the score
- the activity timer, which turns yellow while paused
- heart rate, distance and steps, in a row along the bottom. Distance is in miles or km, following the
  watch's units setting. Numbers are written the way the watch's language
  writes them: 11,240 and 2.36 in English, 11.240 and 2,36 in German,
  11 240 and 2,36 in French

**Saving:** press **START**, then choose **Save**. The menu shows the final
score. The watch buzzes three times. Press **BACK** to close the app.

**Goal log:** every point is logged with the activity time it was scored,
who scored, and the score after it, for example `23:41  US  5-3`.
- **During the game:** press **START** and choose **Goals** from the pause menu.
- **After the game:** tap the score screen (or swipe, or press **UP**/**DOWN**).
- Long games take more than one page: **DOWN** or swipe up for the next
  rows, **UP** or swipe down for the previous rows. **BACK** returns.
- Undoing a point removes it from the log too.
- The log lives on the watch while the app is open. Garmin Connect has the
  **Score** charts, which show the same thing over time (Store installs only;
  see [What gets saved](#what-gets-saved)).

**GPS track:** after saving an outdoor game, go past the last page of the goal
log (tap, or swipe up) to see the route you covered. With no goals, a tap on
the score screen goes straight to the track. Tap, swipe or press any button to
return to the score. On the score screen, **BACK** closes the app. Indoor
games have no track.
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
  example "<town> Running" or "Afternoon Run". Type the score into the notes
  yourself if you want it there.
- **Because Ultimate is saved as a run,** it counts toward your running totals
  in Garmin Connect, and Garmin may use it for running estimates such as
  VO2 max and race predictions.

- **Steps** count everything since you pressed START, including while paused.
- **Distance** comes from GPS. With **Indoor** selected, distance may stay at
  `--` or 0, depending on the watch.
- If the watch closes the app mid-game (for example, the battery runs very
  low), the game is saved rather than lost.

---

## Languages

The app shows its text in the watch's language. It's translated into 35
languages: English, German, French, Spanish, Italian, Portuguese, Dutch,
Danish, Swedish, Norwegian, Finnish, Polish, Czech, Slovak, Hungarian,
Romanian, Croatian, Slovenian, Estonian, Latvian, Lithuanian, Russian,
Ukrainian, Bulgarian, Greek, Turkish, Japanese, Korean, Chinese (simplified
and traditional), Indonesian, Malay, Vietnamese, Thai, Hebrew and Arabic.
Any other language shows English.

The translations were written without a native speaker's review, so
corrections are welcome. Each language's text is in
`watchapp/resources-<language>/strings/strings.xml` (English is in
`watchapp/resources/strings/strings.xml`). The team names default to the
watch's language too, unless you set your own in the settings.

## Settings (phone app or Garmin Express)

| Setting                                | Default |
|----------------------------------------|---------|
| Your team name (up to 8 characters)    | US      |
| Opponent name (up to 8 characters)     | THEM    |
| Vibrate to confirm                     | On      |
| Warn if driving or not moving          | On      |

**If you installed from the Connect IQ Store,** change these in the Connect IQ
phone app: open **Game Tracker**, then **Settings**.

**If you sideloaded it** (copied the `.prg` yourself), the phone can't reach
the settings. Edit `watchapp/resources/settings/properties.xml`,
then build and copy it again.

## What gets saved

The activity itself (time, heart rate, distance, steps, GPS track) is saved
like any other Garmin activity and syncs to Garmin Connect and Strava.

The app also writes the score into the activity's FIT file:

- **Final Score - Us** and **Final Score - Them**, once for the whole game
- **Score - Us** and **Score - Them**, every second, showing how the score
  moved through the game

**Where you can see the score:**

| Where                                       | Shows the score? |
|---------------------------------------------|------------------|
| Garmin Connect, app installed from the Connect IQ Store | Yes: Final Score in the stats, and Score charts |
| Garmin Connect, app sideloaded (`.prg` copied by hand) | **No.** Garmin Connect only shows extra fields from apps it knows from the Store |
| Strava                                      | No. Strava ignores extra app fields |
| The FIT file itself                         | Yes, in any case |

To read the score from a sideloaded game: in Garmin Connect on the web, open
the activity, then **⚙ → Export Original**. Unzip the download and open the
`.fit` file in a FIT viewer (for example fitfileviewer.com). The score fields
are listed as developer data.

To see the score in Garmin Connect, publish the app to the Connect IQ Store
and install it from there. If you don't want it public, the store also takes
**beta apps**, which only you can install.

> **Title and notes:** Connect IQ apps can't set an activity's title, notes or
> description, and Garmin gives them no way to. To have the score in the
> notes, type it in after the game.

---

## Supported devices

The list was generated from the device files in Garmin's SDK Manager.

**134 watches.** These are watches that run Connect IQ apps on
Connect IQ 3.0 or newer and have UP/DOWN buttons or a touch screen. That
includes the fenix 5 and later, epix, enduro, Forerunner 55 and later, Venu,
vivoactive 3 and later, Instinct, MARQ, Descent, Approach and D2.

Left out:
- Edge bike computers and handheld GPS units
- watches too old for the app (fenix 3, Forerunner 230/235/630/735XT/920XT,
  vivoactive HR and the like)

To change the list, open the `watchapp` folder in VS Code and run **Monkey C: Edit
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
   git clone https://github.com/pete-blu/game-tracker.git
   ```

2. In VS Code use **File → Open Folder…** and open **`game-tracker/watchapp`**
   (not the top-level `game-tracker` folder).
3. Command palette, then **Monkey C: Build for Device**. Pick your watch.
### Try it in the simulator (optional)

Command palette, then **Monkey C: Run**, and click the simulated watch's
buttons.

### Install on the watch (sideloading)

1. Plug the watch into your computer.
   - **Windows:** it appears in File Explorer as a device.
   - **Mac:** use [OpenMTP](https://openmtp.ganeshrvel.com/). Quit Garmin
     Express first, because it holds onto the watch.
2. Copy the `.prg` file into **`GARMIN/APPS`**.
3. Eject the watch and unplug it. It loads the app on its own.

### Updating later

Build again with the **same developer key** and copy the new `.prg` over the
old one.

---

## Sharing it: the Connect IQ Store

Publishing is free. Other people can then install from the Connect IQ phone
app, with no VS Code or USB needed, and change the settings from their phone.
1. Open the `watchapp` folder in VS Code and run **Monkey C: Export Project**. This
   builds a `.iq` file for every device in the manifest. Each device must be
   downloaded in the SDK Manager first.
2. Sign in to the developer dashboard at <https://apps-developer.garmin.com>
   and choose **Upload an App**.
3. Upload the `.iq` file. Then add a description, screenshots (the simulator
   can take them), a category (**Apps**) and an icon.
4. Garmin reviews it, usually within a few days.

Use the **same developer key** for every upload. The store refuses updates
signed with a different key.

## Versions and releases

Versions are the release date, `YYYY-MM-DD`. Another release on the same day
adds a letter: `YYYY-MM-DDa`, then `YYYY-MM-DDb` and so on. The first Store release was **2026-12-06**. Every release is
listed in [CHANGELOG.md](CHANGELOG.md) and tagged in git with its version, so
GitHub shows exactly what code went into each Store upload (**Tags** on the
repo page). The installed version shows at the bottom of the watch's sport
list ("dev" for a build that didn't come from the release script).

To make a release:

1. Add a `## <version>` section at the top of `CHANGELOG.md` saying what
   changed, and commit it.
2. Run, from the `game-tracker` folder:

   ```bash
   GARMIN_KEY=/path/to/developer_key.der tools/release.sh
   ```

   It stamps the version into the app, builds
   `dist/<version>/GameTracker-<version>.iq` (for the store) and `.prg` (for
   your fenix 8), then commits, tags and pushes to GitHub. It finds the SDK
   that the SDK Manager installed; if it can't, set `MONKEYC` to the SDK's
   `bin/monkeyc`. `tools/release.sh` explains its other options at the top.
3. In the developer dashboard, upload the `.iq` as an update, enter the same
   version, and paste the changelog section into "What's new".

Built files (`dist/`, `.prg`, `.iq`) and keys never go into the `main`
branch. The store file for each release is kept on the separate
[`downloads`](https://github.com/pete-blu/game-tracker/tree/downloads) branch,
in a folder named after the version, so it can be downloaded from GitHub.

## License

Game Tracker is free software under the
[GNU General Public License v3](LICENSE): anyone may use, study, change and
share it, and anything they distribute that's based on it must also be GPL v3
with its source code available.

---

## Project layout

```
CHANGELOG.md                      what changed in each version
LICENSE                           GPL v3
tools/release.sh                  builds, versions and tags a release
store/                            store icon, screenshot, listing text

watchapp/                         the app
  manifest.xml                    app id, supported watches, permissions
  source/GameTrackerApp.mc        app entry point
  source/Game.mc                  the game: recording, score, undo, stats, GPS
  source/ScoreView.mc             the game screen
  source/TrackMapView.mc          GPS track on the map (watches with maps)
  source/TrackView.mc             GPS track as a plain line (other watches)
  source/PickMenus.mc             sport and Outdoor/Indoor lists shown on opening
  source/ScoreDelegate.mc         buttons, touch, pause menu
  source/GoalsView.mc             goal log screen
  resources/                      English text, settings, icon, Garmin Connect labels
  resources-<language>/           translated text (35 languages)
```
