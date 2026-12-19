# Verification of the external QA report (01-QA.md)

Checked on branch `3d` on 2026-12-19 against the real project, with Godot 4.7.2,
headless (`--fixed-fps 60`). The report came from another AI tool that ran on a copy of
the project. Every claim was treated as unverified. Each one was reproduced on the unfixed
code with my own script (a throwaway scene, deleted afterwards), or read against the code
and CLAUDE.md. `02-Design.md`, `03-Roadmap.md` and `Echo-Master.md` are ideas only: they
are kept here for reference and are not decisions.

The files in this folder are copied from the tool's output folder
(`Documents/Codex/2026-12-17/qa-engine-godot-4-7-2-6/outputs/`). Its HTML, CSV files and
`work/` scripts were left out.

## Bugs (01-QA.md, "confirmed defects")

| # | Claim | Verdict | My repro (unfixed code) | Fix | Regression test |
|---|---|---|---|---|---|
| Q01 (High) | The stage summary says "Progress saved" when the write failed | **CONFIRMED** | Save path in a missing folder, `_complete_stage(true)` from the menus: `Game: could not write the save (File not found)`, the file does not exist, yet "Progress saved" shows | `SaveData.write` writes to `<path>.tmp`, checks the file's error, reads the text back, then moves it over the save; it returns OK only then, and a failed write leaves no temp file. `Game.write_save()` returns the result and keeps it in `Game.last_save_written`. The summary shows "Progress saved" only when written, else the amber warning "Progress could not be saved" (EN + AR, `progress_not_saved`). Continue tries the write once more. The progress in memory is kept either way. | `test_save`: failed write, overwrite, no temp file left, `last_save_written`. `test_game`: "the stage summary tells whether the save was written" |
| Q02 (High) | Both players downed while a level fades in: no defeat, the game goes on | **CONFIRMED** | Paused (as the pause menu does), `restart_level_faded()`, both downed once the game runs again under the lifting black: after 100 frames both are downed, `is_over` false, no screen, the pause menu still opens | `StageManager._end_if_everyone_down()`: the defeat check, also run when each faded level change ends (defeat retry, Restart level, next level). Downed signals during the change are still ignored, so the defeat comes as soon as the fade is done. | `test_game`: "both downed while a level fades in" |
| Q03 (High) | The room plans leak each time the game scene is left | **CONFIRMED** | 3 enter / leave cycles: all 9 plan chunks still alive after freeing `game.tscn`, orphan nodes +172 per cycle (172, 344, 516), as in the report | `LevelBuilder._notification(NOTIFICATION_PREDELETE)` frees the last layout's chunks and landmarks (never in the tree). After the fix, orphans no longer grow over the cycles. | `test_game`: "the room plans are freed" (a rebuild and freeing the scene both free them) |
| Q04 (High) | The Guardian can hurt creatures without the Echo (Close Sense) | **NOT A BUG (design)** | Not repeated: the report itself says it follows CLAUDE.md | None. CloseSense is documented design: creatures within its radius show and are hittable with normal damage; only an Echo pulse makes them Exposed. | Already covered: `test_core` "the Guardian's close sense" |
| Q05 (Medium) | After a restart, the old pulse and cooldowns carry on | **CONFIRMED** | Pulse, then `restart_level()`: `Sonar.is_active()` true (the old wave keeps sweeping the new build from its old origin, with the old rock's occlusion rays) and 2.93 s of cooldown left | `Sonar.clear_pulses()` runs on every level build (old waves belong to the old geometry). On a retry or Restart level, the "restart_listeners" group gets `reset_for_restart()`: the pulse, the distress pulse and the active skill are ready (no ready cue). The Dash stops its burst marks, and a Lure decoy of the old attempt stops pinging. Cooldowns between normal levels are unchanged. | `test_game`: "a restart clears the pulses and cooldowns" |
| Q06 (Medium) | A save with stage -1 is accepted | **CONFIRMED** | `SaveData.from_dict({"stage": -1})` gives -1; completing it gives stage 0 (the first stage again) | `SaveData.from_dict` clamps the stage to 0 or more. The upper end was already handled by `can_play_current`. | `test_save`: "a negative stage index..." + completing it moves on to stage 2 |
| Q07 (Medium) | A failed build leaves the old level under the new number | **CONFIRMED** (injected: never happens with the shipped levels, which all validate) | `max_attempts = 0`, `_start_level(1)`: `level_index` 1 in both the StageManager and the LevelBuilder, the old light still there, playable | `LevelBuilder.build_level` puts its level fields back when no layout is found. `StageManager._start_level` returns whether it built; on a failure it changes nothing (number, players, `level_started` not sent) and logs an error. | `test_game`: "a failed build keeps the current level" |
| Q08 (Medium) | Active scenes reference archived `legacy2d/` scripts | **NOT A BUG (documented port state)** | Confirmed as described: the Ocean's boss and harmless-life scenes print load errors when `worlds/ocean.tres` loads | None. This is the documented interim state of the 3D port: `legacy2d/README.md` ("scenes that use these scripts stay where they are and do not load until their scripts are back") and CLAUDE.md ("Loading a world prints load errors ... harmless"). The LevelBuilder skips scenes that are not 3D, and boss levels end at the stand-in light until Phase D. They go away when those scripts are ported. | `tools/check_scripts.tscn` (active scripts parse; must stay 0) |
| Q09 (Medium) | The Echo's near light reveals creatures through rock | **CONFIRMED** | `test_core` arena, the Echo at (11, 0, 6), a creature at (13, 0, 6.8) behind the wall: `is_in_echo_light()` true, so revealed and hittable | `Creature.is_in_echo_light()` also needs a clear line from her (the same ray as the silhouette zone round it, which already respected rock: "her light casts shadows"). The 2D version had the same gap. | `test_core`: "the Echo's near light is blocked by rock" |

## Risks the report did not prove (R01-R05)

| # | Claim | Verdict | Notes |
|---|---|---|---|
| R01 | An interrupted save write can lose the last good save | **NOT REPRODUCED** (no interruption test), **covered by the Q01 fix** | The save is now written to a temp file, checked and then moved over the old file, so a write cut off part-way leaves the last good save in place |
| R02 | A late navigation-rebake signal can reach a new level | **NOT REPRODUCED** (code read) | The mesh is applied only if its level is still current. A rebake wanted meanwhile runs after the old one ends. At worst one extra `navigation_rebaked` signal (a repath). No change. |
| R03 | Missing resource contracts (a world without stages, an active scene that is not an `ActiveSkill`) | **NOT A BUG** with the current resources | The ActiveSkill case already warns. No shipped resource triggers either case. No change. |
| R04 | A creature entering a pulse's disc after the front passed is still revealed | **SPEC QUESTION, not changed** | Reproducible by reading `Sonar._check_targets` (the whole disc counts until the pulse's lifetime ends). The same as the 2D game. Whether only the front should count is a design decision for you. |
| R05 | Sonar / sword cost grows with the creature count | **NOT MEASURED** | No frame-time data in the report. Performance is checked by the FPS benchmarks (`-- shots`). No change. |

## Other notes in the report

- Tajawal "font not found" on a clean first import: an import-order message that does not
  recur (the report agrees). Not a bug.
- The bots losing in combat, and the escape-timer margins (3-2 has the tightest), are
  balance observations, not defects. Gameplay values are unchanged.
- RID / ObjectDB messages on exit: the plan leak (Q03) was one source of leaked nodes. No
  other leak was reproduced.

## Checks after the fixes (all headless)

| Check | Result |
|---|---|
| `tools/check_scripts.tscn` | 190 scripts, 0 fail to parse |
| `tools/test_save.gd` | SAVE/LOAD OK |
| `tools/test_core.tscn` | 61 checks, 0 failed |
| `tools/test_game.tscn` | 91 checks, 0 failed |
| `tools/test_menus.tscn` | 81 checks, 0 failed |
| `tools/test_levels.tscn` | 82 checks, 0 failed |
| `tools/test_characters.tscn` | 185 checks, 0 failed |
| `tools/test_walls.tscn` | 45 checks, 0 failed (348 s) |
