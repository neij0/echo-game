# Playtest build 01: report

**Not ready: there is no executable yet.** Godot's export templates are not installed on this PC, so the release export stopped.
Everything else is prepared. The game's packed data was built and tested with the Godot editor program as its runner. That is not the same as testing `Echo.exe`.

**Missing:** the official **Godot 4.7.2.stable export templates** (standard, not .NET). The export looks for this file:

`C:\Users\NEIJ0\AppData\Roaming\Godot\export_templates\4.7.2.stable\windows_release_x86_64.exe`

## To finish the build

1. In Godot 4.7.2: Editor > Manage Export Templates > Download and Install.
2. Run `C:\Users\NEIJ0\echo-builds\_staging\export_playtest.cmd`. It installs nothing and stops if the template is missing.
3. Before a normal launch, check the save folder with a throwaway profile. In PowerShell:

   ```powershell
   $env:APPDATA = "C:\Users\NEIJ0\echo-builds\_first_run"
   New-Item -ItemType Directory -Force $env:APPDATA
   & "C:\Users\NEIJ0\echo-builds\playtest_01\Echo.exe"
   ```

   `EchoPlaytest01` must appear inside `_first_run`. Close that PowerShell window afterwards.
4. Do the checks on the executable listed at the end.

## The build

| | |
|---|---|
| Executable | `C:\Users\NEIJ0\echo-builds\playtest_01\Echo.exe` (**does not exist yet**) |
| Files players need | `Echo.exe` and `Echo.pck` in the same folder. Include `licences\` when you share it |
| Size | `Echo.pck` 17.4 MiB, measured on a test pack. The size of `Echo.exe` is unknown until it is exported |
| Source | branch `3d`, commit `4bc12c3867161bd99ea7eb377045fc3ff658868e` |
| Prepared copy | `C:\Users\NEIJ0\echo-builds\_staging\echo_playtest_01\`, outside the repo |

**Different from the game, in this copy only:**

- Its own save folder and the version name `playtest_01`.
- F1 no longer shows the debug lines. In the normal game F1 shows them even in a release build.
- An export preset that leaves out tools, tests, lookdev, `legacy2d`, docs, `art`, concepts and blockouts.

No gameplay value, input or script was changed.

**Contents, checked in the test pack:** 822 files. No study asset, development tool, lookdev room, private document, Blender file or blockout. A search for personal names, private paths, passwords and keys found nothing.

## Saves

| | Folder |
|---|---|
| Playtest | `C:\Users\NEIJ0\AppData\Roaming\EchoPlaytest01` |
| Your normal game | `C:\Users\NEIJ0\AppData\Roaming\Godot\app_userdata\Echo` |

The separate folder was confirmed on the prepared copy and on the packed data. Every test ran in a throwaway profile. Your 203 original files were compared before and after: all identical.

**New pair:** close the game and run `playtest_01\start_new_pair.cmd`. It renames the last pair's folder to `EchoPlaytest01_pair_<date>` and starts the game fresh. It deletes nothing. For the same pair again, start `Echo.exe` directly. The script was tested with a stand-in program, not the real one.

## Input

No controller was connected, so **nothing below is tested on real hardware**. "Simulated" means the game received artificial key and controller events.

| Setup | Simulated | Real hardware |
|---|---|---|
| Both on one keyboard | Works, also with six keys held at once | Untested. Some keyboards block certain key combinations |
| Echo controller, Guardian keyboard | Works if the title screen is passed **with the controller** | Untested |
| Echo keyboard, Guardian controller | Works if the title screen is passed **with a key or the mouse** | Untested |
| Two controllers | Works. The one pressed first is Echo's | Untested |
| Disconnect and reconnect | Works again if Windows gives it the same number. If not, it does nothing until a new press on the title screen | Untested |

- From reading the code: a disconnect neither pauses the game nor shows a message. The keyboard keys of both characters always work, so a pair can carry on.
- Only the left Shift and the right Ctrl work, but the prompts say just "Shift" and "Ctrl". Some laptops have no right Ctrl.
- Pressing Shift five times quickly can open Windows Sticky Keys. Turn that shortcut off first.

## What was tested

**On the packed data**, in a folder without the project, with a fresh profile, simulated keys and the editor program as runner:

- Splash, title, menus, Options, both languages, New Game and story.
- Both players moving, pulse, kill, damage, downed, revive, pause, restart, defeat and retry.
- All three levels of stage 1, the skill choices, the summary, the Journey, and the start of stage 2.
- A second start: save, skills and language were kept.

This was a scripted run, not real play: the script moved the players to the goals and set health in places.
The last version of the script passed every check, four runs in each language. Earlier failures were in the script, not the game.
No missing resource, shader error or script error appeared. Only Godot's naming warnings, and leak messages on quitting.
The export step itself lists errors for the bosses and sea life that are not ported to 3D yet. That is expected.

**Pictures looked at:** every screen of the session in Arabic, and in English all but the start of stage 2; six more at 1920 x 1080. Text was correct, and Arabic ran right to left.

**The project's own tests** on the prepared copy: scripts, save, menus (81), game (91), core (71) and levels (82) all passed. The wall, character, Echo model and atmosphere tests were not run, because nothing they cover changed.

**Not tested:** `Echo.exe` itself, real controllers, sound by ear, another PC or graphics card (only an RX 7800 XT), and real people playing.

## How long it takes

| | |
|---|---|
| **Measured** | The shortest swim through all three levels: 3:40 to 4:30. No fights, searching, stops or menus |
| **Estimated** | Stage 1 for a new pair: 15 to 30 minutes. No person has been timed |
| **Estimated** | After 20 minutes: in level 2 or 3, or at the end of stage 1 |

**The natural end is the "Stage 1 cleared" summary.** Then come the Journey screen and stage 2.
**Progress is saved only when a stage is completed.** A pair that stops in level 2 or 3 starts stage 1 again, so let them reach the summary if they are close.

## Unfinished content players will see

- **Stage 1 ends at a temporary Ancient Light in the boss arena.** There is no boss. Stages 2 and 3 end the same way.
- The Guardian is a plain capsule. Echo has her final model.
- The splash screen says "STUDIO NAME".
- Harmless sea life is missing, and landmarks are plain rock.
- After stage 3 comes the Ocean's ending text, then "coming soon". This is from the code and was not played in the pack.
- **Some skill cards name hidden rules** ("Exposed", "close sense"). That is the game's own text. Keep it in mind when you judge what players worked out alone.

## Other limits

- The window is 1280 x 720 with no fullscreen option. Enlarged, the text does not grow with it.
- It needs Windows 64-bit and a graphics card with Vulkan.
- The program is not signed, so Windows will probably show a SmartScreen warning.

## Readiness checklist

- [x] Isolated copy, export preset and separate save folder
- [x] Contents of the test pack checked
- [x] Full session on the packed data, in both languages
- [x] Your saves unchanged
- [x] [Controls page](controls.md), with a print version on one A4 page: `playtest_01\controls.pdf`
- [ ] Export templates installed and `Echo.exe` exported
- [ ] Save folder of `Echo.exe` confirmed with a throwaway profile
- [ ] Stage 1 played on `Echo.exe`: menus, both languages, pulse, combat, revive, pause, restart, skills, summary
- [ ] No debug text at the bottom left, and F1 does nothing
- [ ] The controllers you will use tested, unplugged and plugged in again
- [ ] Both players tested on the real keyboard at the same time
- [ ] Started once on another PC
- [ ] `start_new_pair.cmd` tried with the real program
