# Playtest build 01: report

**The executable is built and passed the checks below on this PC.**
Still untested: real controllers, sound by ear, another PC, lower-end hardware and real players.

## The build

| | |
|---|---|
| Executable | `C:\Users\NEIJ0\echo-builds\playtest_01\Echo.exe` (release, 104.2 MiB) |
| Files players need | `Echo.exe` and `Echo.pck` (17.4 MiB) in the same folder. Include `licences\` when you share it |
| Also in the folder | `controls.pdf` (one A4 page), `start_new_pair.cmd` |
| Source | branch `3d`, commit `17c10c64294eaf048a0cedabb1b35460588c61c0` |
| SHA-256 (start) | `Echo.exe` `d34d36f3be1a6c49`, `Echo.pck` `a29632bcac1f1eaa` |
| Exported from | `C:\Users\NEIJ0\echo-builds\_staging\echo_playtest_01\`, outside the repo |

**Different from the repository, in the staging copy only:** its own save folder, the version
name `playtest_01`, and an export preset that leaves out tools, tests, lookdev, `legacy2d`,
docs, `art`, concepts and blockouts. The staging copy's own F1 override was removed, so the
build relies on the production fix.

## F1 fix

`scripts/hud.gd` ignores F1 unless `OS.is_debug_build()`. What shows at the start still
follows `OS.has_feature("editor")`. No other input or gameplay changed.

| Where | At start | 1st F1 | 2nd F1 |
|---|---|---|---|
| Editor run of the repository | shown | hidden | shown |
| Debug export | hidden | shown | hidden |
| Release export | hidden | hidden | hidden |

The debug export is `_staging\_debug\Echo.exe`. It is for this test only: do not share it.

## How it was tested

**Automated tests with simulated input, on the release `Echo.exe` in its own folder.**
A temporary `override.cfg` beside the exe loaded a test script, which was removed after each
run. It sends artificial key, mouse and controller events. It also moves characters, sets
health and makes players invulnerable to reach each situation. It is not real play.

| Run | Result |
|---|---|
| Full session to "Stage 1 cleared", then stage 2 start, English | 40 checks passed |
| The same in Arabic | 41 checks passed |
| Second start after each: save and language kept | 4 + 4 passed |
| Devices: keyboard, mouse click on the title, controllers, six keys at once, left / right Shift and Ctrl | 24 passed |
| Release F1 alone | passed |

The session covers: menus, Options, language, New Game, story, movement, pulse, a sword kill,
damage, downed, revive, pause, restart, defeat and retry, all three levels, the collapse, the
arena light, the skill choices, the summary with "Progress saved", and the Journey.

**Simulated real keyboard, normal launch (no override):** Windows key presses into the
running game: title, main menu, New Game, level 1, F1 (nothing appeared), pulse. No person
pressed the keys.

**Visual inspection:** I looked at the pictures of every screen of both sessions and of the
normal launch. No debug text, text correct, Arabic right to left. Not checked: sound, and
how movement feels.

**Repository tests after the fix:** `check_scripts` (210 scripts, 0 fail) and `test_game`
(91 checks, 0 failed). Only these two were run.

## Contents of the build

822 files in the pack, listed by the running exe. No study asset, tool, test, lookdev room,
document, Blender file or blockout. Neither file contains your user name, email address or
the project's folder names.

## Saves

| | Folder |
|---|---|
| Playtest | `%APPDATA%\EchoPlaytest01` |
| Your normal game | `%APPDATA%\Godot\app_userdata\Echo` |

- **Checked before any normal launch:** with a throwaway `APPDATA`, the release exe created
  `EchoPlaytest01` there and nothing else.
- Every run of the game used a throwaway `APPDATA`.
- Your 203 original files are identical before and after.
- `%APPDATA%\EchoPlaytest01` already exists, holding one empty folder. The export step
  created it. It has no save or settings; the first "new pair" run will set it aside.

## New pair

Close the game and run `playtest_01\start_new_pair.cmd`. For the same pair again, start
`Echo.exe`. Tested with the real program and a throwaway `APPDATA`:

- The pair with a finished stage 1 was renamed to `EchoPlaytest01_pair_<date>`. Its save and
  settings are byte-identical.
- The new game offered no Continue.
- With the game running, the script refused and changed nothing.
- A second run kept both earlier pairs.

## Performance

**This PC only: AMD RX 7800 XT, 240 Hz screen, release exe.** Three levels of stage 1,
scripted: swimming, 15 sonar pulses and sword combat against three creatures at a time.
Frame times in milliseconds.

| Size, vsync | Situation | Average | 99 % | Worst | Frames over 16.7 |
|---|---|---|---|---|---|
| 1280 x 720, off | First pulse after start | 1.5 | 2.1 | **26.3** | 1 |
| | Swimming | 1.7 | 2.2 | 3.4 | 0 |
| | Sonar pulses | 1.7 | 2.4 | 7.1 | 0 |
| | Combat | 1.8 | 2.5 | 4.9 | 0 |
| 1280 x 720, on | First pulse after start | 4.2 | 5.1 | **28.4** | 2 |
| | Swimming | 4.2 | 4.7 | 5.1 | 0 |
| | Sonar pulses | 4.2 | 5.0 | 7.4 | 0 |
| | Combat | 4.2 | 4.9 | 7.5 | 0 |
| 1920 x 1080, off | First pulse after start | 1.6 | 2.0 | **26.2** | 2 |
| | Swimming | 1.8 | 2.3 | 3.2 | 0 |
| | Sonar pulses | 1.7 | 2.4 | 6.1 | 0 |
| | Combat | 1.9 | 2.5 | 4.6 | 0 |
| 1920 x 1080, on | First pulse after start | 4.2 | 5.0 | **26.9** | 2 |
| | Swimming | 4.2 | 4.8 | 5.1 | 0 |
| | Sonar pulses | 4.2 | 4.9 | 7.3 | 0 |
| | Combat | 4.2 | 4.9 | 7.2 | 0 |

- The one spike is a short hitch at the first pulse after starting the game. Later pulses and
  combat had none.
- The graphics driver's own cache was not cleared, so the hitch may be longer on a PC that
  never ran the game.
- Level building is not measured: it happens behind the black fade.
- **Lower-end hardware: untested. Another PC: untested.**

## Needs real people

- Both players on the real keyboard at once. Some keyboards block key combinations.
- Real controllers, including unplugging. None was connected here.
- Sound by ear.
- Whether a new pair understands the game, and how long it takes.

Sticky Keys can pop up if Shift is pressed five times; the controls sheet says what to do.
See [known issues](known_issues.md).

## How long it takes

| | |
|---|---|
| **Measured** (earlier run on the packed data) | The shortest swim through all three levels: 3:40 to 4:30. No fights, searching, stops or menus |
| **Estimated** | Stage 1 for a new pair: 15 to 30 minutes. No person has been timed |

**The natural end is the "Stage 1 cleared" summary.** Progress is saved only when a stage is
completed, so a pair that stops in level 2 or 3 starts stage 1 again.

## Unfinished content players will see

- Stage 1 ends at a temporary Ancient Light in the boss arena. There is no boss.
- The Guardian is a plain capsule. Echo has her final model.
- The splash screen says "STUDIO NAME".
- Harmless sea life is missing, and landmarks are plain rock.
- After stage 3 comes the Ocean's ending text, then "coming soon" (from the code, not played).
- Some skill cards name hidden rules ("Exposed", "close sense"). Keep it in mind when you
  judge what players worked out alone.

## Other limits

- The window is 1280 x 720 with no fullscreen option.
- It needs Windows 64-bit and a graphics card with Vulkan.
- The program is not signed, so Windows will probably show a SmartScreen warning.

## Readiness checklist

- [x] `Echo.exe` exported
- [x] Save folder confirmed with a throwaway profile
- [x] Stage 1 on `Echo.exe`, both languages (simulated input)
- [x] No debug text, F1 does nothing
- [x] No study files, tools or private documents in the build
- [x] `start_new_pair.cmd` with the real program
- [x] [Controls page](controls.md) and `controls.pdf`
- [ ] The controllers you will use, unplugged and plugged in again
- [ ] Both players on the real keyboard at the same time
- [ ] Started once on another PC
- [ ] A real pair plays it
