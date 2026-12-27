# Changelog

Versions are release dates (`YYYY-MM-DD`). Another release on the same day
adds a letter: `2026-12-24a`, `2026-12-24b` and so on. (2026-12-07-2 was
numbered before this rule.) Each version is a git tag, and is the version
number typed into the Connect IQ Store when uploading.

`tools/release.sh` builds a release from the newest section below. Add a
section for the new version before running it.

## 2026-12-27a

- Steps and distance are written the way the watch's language writes
  numbers: 11,240 steps and 2.36 mi in English, 11.240 and 2,36 km in German,
  11 240 and 2,36 km in French.

## 2026-12-27

- 21 new sports, 31 in all:
  - Team: Football (American), Baseball, Cricket, Field Hockey, Floorball
    (saved as soccer), Ice Hockey (was Hockey), Softball.
  - Racket, as a point count: Badminton, Padel, Pickleball, Platform Tennis,
    Racquetball, Squash, Table Tennis.
  - **Solo**, keeping only your own score: Golf, Disc Golf, Mini Golf,
    Archery, Bowling, Climbing, Darts, Fishing, Target Shooting, Solo Sport.
    One score in the middle; UP or a tap adds a point, DOWN takes one off.
- **Hold UP** for bigger scores: touchdown, field goal, 3-pointer, try,
  cricket four, six and wicket, and +2 to +4 runs in baseball and softball.
  A long press on a team's half of the touch screen does the same.
- Cricket shows runs and wickets (145/6).
- The last sport is remembered by name, so new sports don't change which one
  is highlighted.
- Scores in the activity file can go past 255 (cricket).
- The goal log after the game now fits four-letter team names like THEM
  (wider name column, and a slightly smaller font when a name still won't fit).
- A heart in front of BPM and footprints in front of STEPS.

## 2026-12-08

- The app now shows its text in the watch's language: 35 languages, including
  German, French, Spanish, Italian, Portuguese, Dutch, the Nordic languages,
  Polish, Russian, Japanese, Korean and Chinese.
- The default team names (US / THEM) follow the watch's language.

## 2026-12-07-2

- Renamed from Score Tracker to **Game Tracker** (another store app already
  uses the old name). Same app, same settings: it updates in place.

## 2026-12-07

- **Goal log:** every point is listed with the activity time it was scored,
  who scored, and the score after it. Open it from the pause menu
  (**Goals**), or by tapping the score screen after the game.
- The installed version is shown at the bottom of the sport list.
- Licensed under GPL v3.

## 2026-12-06

First Connect IQ Store release.

- Pick the sport and Outdoor/Indoor on opening; recording starts straight away.
- Score with UP/DOWN or by tapping each side; BACK or double-tap to undo.
- One screen with the score, timer, heart rate, distance, steps and time of day.
- Ultimate saved as a run (indoor run indoors), so it shows properly on Strava.
- Pause menu: Resume / Save / Discard.
- GPS track after outdoor games, on the map on watches with maps.
- "Driving?" / "Still playing?" warning that pauses a forgotten activity.
- Final score and score charts written to the activity's FIT file.
- Settings: team names, vibration, driving / not-moving warning.
