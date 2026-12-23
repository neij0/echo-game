# Echo Idle pose pass: validation (2026-12-21)

**Two comparisons are kept here.** Folders `01`-`05` compare the original T-like Idle with
the first new Idle (commit b30ef7a). Folder `06_petal_gap/` compares b30ef7a with the final,
locked Idle; see "Petal gap tweak" at the end. The numbers up to there describe b30ef7a.

The Idle's arms read as a T-pose from the game camera. The fix changes only the animation:
the arm pose, the hands, more asymmetry, and a new 6 s layered loop. No shape, no face and no
triangle changed. The script is `tools/blender/make_echo_idle.py` (see `art/echo/README.md`,
"Arm pose + 6 s loop").

All pictures here come from the real `game.tscn`: Ocean level 1, spawn seed 4242, creatures
frozen, the game darkness, the game camera held at its normal size (14). "Before" is the old
animation library (`tools/echo_pose_fix_before.res`) swapped onto the same model in the same
scene, so both sides share the same light and the same frame. Made by:

```
godot --path . --fixed-fps 60 res://tools/echo_pose_fix.tscn -- docs/echo_pose_fix
godot --path . --fixed-fps 30 --write-movie <file.avi> res://tools/echo_pose_fix.tscn -- <folder> video
```

## Why it read as a T
In Blender, seen from the front, the old arms angled down 51 degrees from vertical. They were
nearly straight (elbow 7 degrees, wrist 12) and swept back. The game camera looks down at 45
degrees, which shortens the downward part, so only the sideways spread showed.

## The new pose (Idle frame 1)
| | left arm | right arm |
|---|---|---|
| upper arm from straight down | 24 deg | 27 deg |
| elbow bend | ~17 deg | ~21 deg |
| wrist bend | ~15 deg | ~24 deg |

- The shoulders are lowered, and the upper arms point slightly forward.
- Each finger has its own curl and fan.
- The head tilts 1 degree.
- The legs are as before: one raised, with the knee relaxed and the toes pointed.

## Measured in the game
The widest arm on screen is measured as the angle between the arm (shoulder to middle
fingertip) and her body line (head to hips). 0 means along the body, 90 means a T. It is taken
on every frame of a whole loop, for each of 8 facings.

| facing (from screen right, clockwise) | 0 | 45 | 90 | 135 | 180 | 225 | 270 | 315 | worst |
|---|---|---|---|---|---|---|---|---|---|
| before (3.29 s Idle) | 96-122 | 95-117 | 70-80 | 95-117 | 96-122 | 70-82 | 46-52 | 70-82 | **122** |
| after (6.00 s Idle) | 51 | 47 | 31 | 46 | 57 | 40 | 61 | 47 | **61** |

- **After:** each value repeats exactly one loop later.
- **Before:** each value is a range, because the reading one loop later came out lower. The
  old loop is 197.5 frames at 60 fps, so it is not a whole number of frames. Its arms also
  point almost along the view in some facings, which makes the on-screen angle sensitive.
  Either way, the old arms were at or past a T in 4 of the 8 facings.
- **The 61 degrees after** are the back view (270). There the arms sit mostly behind her body
  and skirt (`02_eight_directions/after_widest.jpg`, picture 7).

## Folders
- `01_before_after/`: before (left) and after (right). (a) standing alone, (b) beside the
  Guardian, (c) 0.5 s after a Stop. Each comes as a game-distance crop, a crop enlarged x2
  (`_x2`) and both full frames.
- `02_eight_directions/`: the stationary Idle facing 8 ways:
  - `<before|after>_phase_<0-3>`: at 0, 1/4, 1/2 and 3/4 of the loop;
  - `<before|after>_widest`: at the moment the arms read widest;
  - `before_vs_after_widest`: top row before, bottom row after.
- `03_close/`: the real camera brought close (size 3.2) and framing her alone: front, side,
  three-quarter and back three-quarter, before | after, 1 s into the Idle.
- `04_idle_strip/`: one picture every 0.5 s of the loop, from Idle frame 1, at game distance
  and close. The last picture is the first again.
- `05_regressions/`: tracked sequences: Stop -> Idle, Idle -> Swim, an interrupted Stop, rapid
  restarts, a sonar pulse while standing, downed from the Idle, revive and back to the Idle.
- `motion_log.txt`: every number above, plus pops, blends and the foot heights.
- `video/echo_idle_preview.avi`: 21 s, 1280 x 720, MJPEG. It shows three facings, one whole
  loop each, with the HUD hidden. It is 25 MB, so it is not in git.
- The Blender pictures are in `docs/anim/idle/`:
  - front, side and game views of frames 1-127, every 18 frames;
  - a strip per view;
  - `idle_pose_against_drawing.jpg`.

## Checks
- **Blender, Idle:**
  - 165 bones keyed on every frame;
  - 0 clipping problems over 36 frames covering the loop;
  - the loop closes exactly;
  - at the seam, the step change is 1.97e-4 against a largest step of 2.69e-3, and the
    acceleration change is 3.1e-5 against a largest of 2.7e-4;
  - the lowest point is z -0.040 (old Idle -0.043).
- **Blender, swim:** the Stop was rebuilt. Its last frame equals Idle frame 1 (0.00), and its
  first frame equals Swim. Swim and Dart came out byte-identical. 0 clipping in Swim, Dart and
  Stop.
- **`check_model.py`:** 15,936 / 16,000 triangles, 0 problems.
- **In the game:** every sequence has 0 pops.
  - The Stop hands over to the Idle.
  - The rapid restarts blend up to 0.35.
  - After the sonar pulse, the materials return to their rest values.
  - Downed: the body middle is 0.14 m from her position.
  - Revived: she is back in the Idle, with the feet 0.196 m above the floor.
- **Headless tests:** all pass: `test_characters` (205, with the new length and seam-speed
  checks), `test_echo_model`, `test_core`, `test_game`, `test_levels`, `test_menus`,
  `test_save`, `test_walls`, `check_scripts`.

## Remaining weaknesses
- **Side and three-quarter facings:** the arms read as a forward-down diagonal. This is
  intended (slightly forward), but it is the widest silhouette left.
- **Exact front:** the hands come close to the outer skirt petal tips and touch them a
  little. Measured in Blender, nothing passes through them.
- **Downed:** her feet still go about 4.6 cm under the sand (before 5.6 cm). This is the
  known `downed_height` issue, which this pass does not change.
- **File sizes:** `echo_model.blend` grew from 2.4 to 3.7 MB, and `echo.glb` from 1.56 to
  1.77 MB, because every bone is keyed on all 145 frames.

## Petal gap tweak (2026-12-23): b30ef7a -> final, locked
Numbers only, in `make_echo_idle.py`. Same loop length, legs, torso, shoulders and head.
Made by (the picture sections may run separately):

```
godot --path . --fixed-fps 60 res://tools/echo_pose_fix.tscn -- docs/echo_pose_fix/06_petal_gap v2
```

| pose values, degrees | left, before | left, final | right, before | right, final |
|---|---|---|---|---|
| upper arm out | 21 | 28 | 18 | 20 |
| upper arm forward | 12 | 9 | 18 | 24 |
| elbow | 18 | 12 | 22 | 24 |
| forearm out | 9 | 10 | 12 | 15 |
| wrist out / back | 14 / 9 | 24 / 4 | 10 / 15 | 16 / 17 |

The wrist swings are 1.4-1.7 times larger and later, the finger waves 1.3 times.

| measured in Blender every 3rd frame of the loop (model size, x1.3 in the game) | before | final |
|---|---|---|
| hand to petals seen from the front, smallest: left / right | 0 / 0 mm | 29 / 17 mm |
| hand to petals seen from the game camera, facing it, smallest: left / right | 18 / 24 mm | 14 / 28 mm |
| left hand higher than right on screen, game camera, facing it | 13-20 mm | 35-50 mm |

- **Widest arm** (in the game, every frame): 74 degrees (was 61), the back view.
- **The 176 degrees in `motion_log.txt`** (facing 225) is not a wide arm. The right arm
  points straight into the screen there and is only 4-37 mm long on screen, so its angle
  means nothing.
- **Unavoidable overlap:** facing diagonally towards the camera, the near arm passes in
  front of the skirt.
- **Checks:** 0 clipping in Idle, Swim, Dart and Stop; the Stop ends exactly on Idle frame 1;
  Swim and Dart unchanged; 0 pops in every transition; `check_model.py`, `test_characters`,
  `test_echo_model` and `check_scripts` pass.
