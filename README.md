# Ultimate Score: a Garmin data field

Keeps the score of an Ultimate Frisbee game on a Garmin fenix 8, inside the
watch's built-in **Ultimate** activity. Heart rate, distance, time and the rest
keep recording as normal. The score shows on its own data screen and is saved
with the activity.

## How you use it during a game

Connect IQ data fields only learn about one button: **LAP** (the lower-right
button, also called BACK). Everything is done with LAP presses:

| Press LAP             | What happens                                  | Vibration          |
|-----------------------|-----------------------------------------------|--------------------|
| once                  | **+1 Us**                                     | 1 short buzz       |
| twice, quickly        | **+1 Them**                                   | 2 short buzzes     |
| 3 times, quickly      | **Undo**: −1 from whichever team scored last  | 1 long buzz        |

"Quickly" means each press comes within about 1.5 seconds of the one before.
The score updates 1.5 to 2.5 seconds after your last press. Until then, dots
at the bottom of the field show how many presses it has counted.

Every LAP press also starts a new lap in the activity. That's expected, and it
roughly gives you one lap per point.

The score starts at 0–0 for each new activity. If the field restarts during a
game, it picks the score back up. It resets when you save or discard the
activity.

## What gets saved to Garmin Connect

The field writes these values into the activity's FIT file:

- **Final Score - Us** and **Final Score - Them** appear in the activity's stats.
- **Score - Us** and **Score - Them** charts show how the score moved through
  the game.

> **Activity notes:** Connect IQ apps can't write the activity's notes,
> description or title. Garmin doesn't provide a way to do that. The final
> score appears in the stats instead, and you can copy it into the notes
> yourself if you want it there.

---

## Build it and put it on your watch

### One-time setup (on your computer)

1. Install **[Visual Studio Code](https://code.visualstudio.com/)**.
2. Install the **Connect IQ SDK Manager** from
   <https://developer.garmin.com/connect-iq/sdk/>. Open it, sign in with your
   Garmin account, download the latest SDK, and on the **Devices** tab download
   your fenix 8 model.
3. In VS Code, install the **Monkey C** extension (by Garmin).
4. In VS Code, open the command palette (`Ctrl/Cmd+Shift+P`), run
   **Monkey C: Verify Installation**, and let it create a **developer key**
   when it asks. Keep that key file. You need it to build updates later, and
   it must **never** be committed to git (the `.gitignore` already excludes it).

### Get the code

```bash
git clone https://github.com/<your-username>/ultimate-score.git
```

Then in VS Code use **File → Open Folder…** and pick the `ultimate-score` folder.

### Build

1. Command palette, then **Monkey C: Build for Device**.
2. Pick your watch model and an output folder. You get a file named
   `ultimate-score.prg`.

If the build says a product id is unknown, run **Monkey C: Edit Products**,
tick your exact fenix 8 model, and build again.

### Try it in the simulator first (optional)

Command palette, then **Monkey C: Run**. In the simulator, use
**Simulation → Data Fields → Timer → Start**, then **Lap** from the same menu
to test single, double and triple presses.

### Install on the watch (sideloading)

1. Plug the watch into your computer with the USB cable.
   - **Windows:** it appears in File Explorer as a device.
   - **Mac:** the fenix 8 uses MTP, which macOS doesn't open on its own.
     Use [OpenMTP](https://openmtp.ganeshrvel.com/) (free) to browse it.
2. Copy `ultimate-score.prg` into the watch's **`GARMIN/APPS`** folder.
3. Eject the watch and unplug it. It loads the app on its own.

### Add it to your Ultimate activity

On the watch:

1. Press **START**, scroll to **Ultimate** (Ultimate Disc), and hold
   **MENU** (or open the activity's settings).
2. Go to **Data Screens → Add New → Custom data** (or edit an existing screen).
3. Choose **1 field** for a big full-screen scoreboard, or put it in one cell
   of a screen you already use.
4. For that field choose **Connect IQ → Ultimate Score**.
5. Make sure the activity's **Lap Key** setting is on.

Menu names differ a little between firmware versions, but it is always under
the activity's **Data Screens** settings.

### Updating later

Pull the new code, build again with the **same developer key**, and copy the
new `.prg` over the old one in `GARMIN/APPS`.

---

## Project layout

```
manifest.xml                              app id, supported watches, permissions
monkey.jungle                             build config
source/UltimateScoreApp.mc                app entry point
source/UltimateScoreView.mc               all the logic: LAP handling, drawing, FIT output
resources/fitcontributions/...xml         how the saved score appears in Garmin Connect
resources/strings, resources/drawables    text and the launcher icon
```

Change `PRESS_WINDOW_MS` in `UltimateScoreView.mc` if you want a longer or
shorter window for counting quick presses.
