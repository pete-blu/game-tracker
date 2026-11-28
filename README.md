# Garmin Score

A Connect IQ data field that keeps score during any game with two sides:
Ultimate, soccer, hockey, lacrosse and more. It runs inside your watch's
built-in activity, so heart rate, distance, time and the rest keep recording
as normal. The score shows on a data screen and is saved with the activity.

## How you use it during a game

Connect IQ data fields only learn about one button: **LAP** (on most watches
the lower-right button, also called BACK). Everything is done with LAP presses:

| Press LAP             | What happens                                  | Vibration          |
|-----------------------|-----------------------------------------------|--------------------|
| once                  | **+1 Us**                                     | 1 short buzz       |
| twice, quickly        | **+1 Them**                                   | 2 short buzzes     |
| 3 times, quickly      | **Undo**: −1 from whichever team scored last  | 1 long buzz        |

"Quickly" means each press comes within 1.5 seconds of the one before. You can
change that time in the settings. The score updates shortly after your last
press. Until then, dots at the bottom of the field show how many presses it
has counted.

Every LAP press also starts a new lap in the activity. That's expected, and it
roughly gives you one lap per point.

The score starts at 0–0 for each new activity. If the field restarts during a
game, it picks the score back up. It resets when you save or discard the
activity.

> ⚠️ **Turn Auto Lap off.** If an activity has Auto Lap on (for example, a lap
> every 1 km), each automatic lap looks exactly like a LAP press and adds a
> point to Us. The field can't tell them apart. Turn Auto Lap off in every
> activity you use this field in. Also make sure the activity's **Lap Key**
> setting is on.

### Which sports it suits

- **Works well:** sports scored one point or goal at a time, such as Ultimate
  (indoor and outdoor), soccer, futsal, hockey, lacrosse, water polo, handball
  and dodgeball.
- **Awkward:** sports with mixed point values, such as basketball, rugby and
  American football. Every press is worth 1 point.
- **Not suited:** sports scored in sets, such as tennis, volleyball and
  pickleball.

## Settings

| Setting                                   | Default | Notes                                   |
|-------------------------------------------|---------|-----------------------------------------|
| Your team name                            | US      | Up to 8 characters, shown above the score |
| Opponent name                             | THEM    | Up to 8 characters                      |
| Time allowed between quick LAP presses    | 1.5 s   | 1.0, 1.5, 2.0 or 2.5 seconds            |
| Vibrate to confirm                        | On      |                                         |

**If you installed from the Connect IQ Store,** change these in the Connect IQ
phone app (or Garmin Express): open **Garmin Score**, then **Settings**.

**If you sideloaded it** (copied the `.prg` yourself), the phone app can't
reach its settings. Edit the defaults in
`resources/settings/properties.xml`, then build and copy it again.

## What gets saved to Garmin Connect

The field writes these values into the activity's FIT file:

- **Final Score - Us** and **Final Score - Them** appear in the activity's stats.
- **Score - Us** and **Score - Them** charts show how the score moved through
  the game.

> **Activity notes:** Connect IQ apps can't write the activity's notes,
> description or title. Garmin doesn't provide a way to do that. The final
> score appears in the stats instead, and you can copy it into the notes
> yourself if you want it there.

## Supported watches

The list is in `manifest.xml`. It covers the fenix 6/7/8, epix 2,
enduro 3, Forerunner 165/245/255/265/745/945/955/965, Venu 2/3,
vivoactive 4/5 and Instinct 2.

To add or remove watches, run **Monkey C: Edit Products** in VS Code and tick
or untick models. If a build complains about a product id, untick that model
there.

The layout adjusts to any screen size or shape, and to full-screen or smaller
data field slots.

---

## Build it and put it on your watch

### One-time setup (on your computer)

1. Install **[Visual Studio Code](https://code.visualstudio.com/)**.
2. Install the **Connect IQ SDK Manager** from
   <https://developer.garmin.com/connect-iq/sdk/>. Open it, sign in with your
   Garmin account, download the latest SDK, and on the **Devices** tab download
   your watch model.
3. In VS Code, install the **Monkey C** extension (by Garmin).
4. In VS Code, open the command palette (`Ctrl/Cmd+Shift+P`), run
   **Monkey C: Verify Installation**, and let it create a **developer key**
   when it asks. Keep that key file. You need it to build updates later, and
   it must **never** be committed to git (the `.gitignore` already excludes it).

### Get the code

```bash
git clone https://github.com/<your-username>/garmin-score.git
```

Then in VS Code use **File → Open Folder…** and pick the `garmin-score` folder.

### Build

1. Command palette, then **Monkey C: Build for Device**.
2. Pick your watch and an output folder. You get a file named
   `garmin-score.prg`.

### Try it in the simulator first (optional)

Command palette, then **Monkey C: Run**. In the simulator, use
**Simulation → Data Fields → Timer → Start**, then **Lap** from the same menu
to test single, double and triple presses. To test the settings, use **File →
Edit Persistent Storage → Edit Application.Properties data**.

### Install on the watch (sideloading)

1. Plug the watch into your computer with the USB cable.
   - **Windows:** it appears in File Explorer as a device.
   - **Mac:** most recent Garmin watches use MTP, which macOS doesn't open on
     its own. Use [OpenMTP](https://openmtp.ganeshrvel.com/) (free) to browse it.
2. Copy `garmin-score.prg` into the watch's **`GARMIN/APPS`** folder.
3. Eject the watch and unplug it. It loads the app on its own.

### Add it to an activity

On the watch, for each activity you want it in (Ultimate, Soccer, …):

1. Press **START**, scroll to the activity, and open its settings
   (hold **MENU** on most watches).
2. Go to **Data Screens → Add New → Custom data** (or edit an existing screen).
3. Choose **1 field** for a big full-screen scoreboard, or put it in one cell
   of a screen you already use.
4. For that field choose **Connect IQ → Garmin Score**.
5. Check that **Auto Lap is off** and **Lap Key is on** for that activity.

Menu names differ a little between watches and firmware versions, but it is
always under the activity's **Data Screens** settings.

### Updating later

Pull the new code, build again with the **same developer key**, and copy the
new `.prg` over the old one in `GARMIN/APPS`.

---

## Sharing it with others: the Connect IQ Store

Publishing is free, and other people can then install it from the Connect IQ
phone app, with no VS Code or USB needed. They can also change the settings
from the phone.

1. In VS Code, run **Monkey C: Export Project**. This builds a `.iq` package
   for every watch in the manifest. You need each of those watches downloaded
   in the SDK Manager first.
2. Sign in at <https://apps.garmin.com/developer/> and choose **Upload an App**.
3. Upload the `.iq` file, then add a description, screenshots (the simulator
   can take them), category (**Data Fields**) and an icon.
4. Garmin reviews it, usually within a few days.

> **About the name:** Garmin's store rules may not allow an app named with the
> "Garmin" trademark. If the review rejects the name, change `AppName` in
> `resources/strings/strings.xml` (for example to "Game Score") and upload
> again. Sideloaded copies are not affected.

Use the **same developer key** for every upload. The store refuses updates
signed with a different key.

---

## Project layout

```
manifest.xml                              app id, supported watches, permissions
monkey.jungle                             build config
source/GarminScoreApp.mc                  app entry point, reloads settings when they change
source/GarminScoreView.mc                 all the logic: LAP handling, drawing, FIT output
resources/settings/properties.xml         setting default values
resources/settings/settings.xml           settings screen shown in the phone app
resources/fitcontributions/...xml         how the saved score appears in Garmin Connect
resources/strings, resources/drawables    text and the launcher icon
```
