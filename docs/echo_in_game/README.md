# The Echo in the real game (2026-12-21)

The Echo now plays as her approved hand-made model (`scenes/characters/echo_final.tscn` is her
`Body` in `scenes/echo.tscn`). The Guardian is still the placeholder capsule. Every picture
here comes from the real `game.tscn`: Ocean stage 1 level 1, spawn seed 4242, the real game
camera, darkness, HUD and lights, 1920 x 1080
(`godot --path . --fixed-fps 60 res://tools/echo_in_game.tscn -- docs/echo_in_game`).
Creatures are frozen and hidden except where a picture brings one back, so runs can be
compared. Sequences are sheets: crops round the Echo enlarged x2 (nearest pixels), frames
left to right, top to bottom. `motion_log.txt` has the numbers for every sequence.

## Folders

- `01_before_after/`: the stand-in capsule (the old look, same `CapsuleBody` settings)
  beside the model, in the **same paused frame**: start beside the Guardian, a pulse,
  swimming, alone in the dark. `*_capsule_vs_model.jpg` (crops), `*_close_x2.jpg`, and both
  full frames.
- `02_movement/`: idle, swimming toward the camera / away / right / left, the Stop, a
  90-degree turn, a 180-degree reversal, a slow analog push, eight directions (screen right,
  then every 45 degrees clockwise), repeated start / stop, into a wall and along it, a pulse
  while swimming.
- `03_abilities/`: the sonar before / during / after (full frames + a sheet), the pulse
  flare up close, the hurt flash (the red screen edge: there is no flash on the body, there
  never was), a pulse followed at once by a hit, a hit while swimming.
- `04_cooperation/`: beside the Guardian, separated, downed while swimming, downed, the
  distress pulse, the Guardian reviving her (a sheet + a full frame), moving and pulsing
  right after the revival.
- `05_environment/`: near rock, behind rock with the cut-away open (openness 0.80), a dark
  room far from the start, beside a creature in her light, a fight (she pulses, the Guardian
  swings).
- `06_diagnostics/`: the crystal (game distance x4; the real camera brought close: dark,
  the pulse's impact flash at 0.12 s, the glow flare at 0.45 s, moving), and the two earlier
  review findings (`A_*`, `B_*`, `report.txt`, made by
  `tools/blender/diagnose_echo_findings.py`, read only).

## What was checked, and what was found

- **Movement** (`motion_log.txt`): no bone pops in any sequence (the rule of
  `test_characters`); largest turn step 7.6 degrees a frame (the limit is 8.0); a reversal
  swings round one side only; she keeps swimming through it (blend at least 0.62); the Stop
  plays when she lets go (45 of 60 frames) and hands over to the Idle; a slow push swims
  slowly (blend up to 0.46); no Dart (the Echo has no Dash; blend never above 1.0); facing
  error at the end of every move under 0.5 degrees; feet 16-25 cm above the floor while
  swimming. She floats, so there is no foot sliding to look for.
- **Defect found and fixed: downed.** The downed tilt (70 degrees) turns the model about its
  feet, so her 1.3 m body lay in front of her position, outside the revive ring the
  Guardian has to reach. `CharacterModel.downed_centered` (on for the Echo) moves it back by
  half its drawn height x the tilt's sine: the middle of her body is now 0.13 m from her
  position. The downed change also eases now (smootherstep, same duration): the linear
  ramp started and stopped the tilt at full speed (the pop check flagged both ends; now 0).
- **Effects recover**: after a hurt, a pulse + hit, a hit while swimming, and down + revive
  + pulse, all 17 surfaces of the model are back to their rest glow / rim values.
- **Lights**: one PlayerLight, one FaceLight (no second one). The level round her is lit the
  same with the model as with the capsule (`01_before_after`); the model throws no shadow
  from her own light (layer 11 is outside its mask).
- **Crystal**: faceted shape, cyan and separation from the white body hold in the dark, while
  moving and during the glow flare. The white disc at 0.12 s is the pulse's own impact
  flash (it covers the capsule the same way), not the crystal. No material was changed.
- **Readability**: the Echo (small, pale, glowing cyan points) and the Guardian (tall gold
  capsule) never read alike; her heading reads from the head, antennae and the trailing
  tails; downed she lies flat inside the ring. Her ears, antennae and tails reach beyond the
  0.28 m collision capsule (the drawn body is 1.3 m tall; the tails trail well behind her
  while swimming): only looks, the collision is unchanged, so a tail over a rock or a
  creature never means contact. At speed the three tails stream as close, thin parallel
  lines; they read as one trail rather than three, which does not hide her position or
  heading.
- **Restarts and deaths** (3 restarts + 3 down / revive): still one model, one AnimationTree,
  one AnimationPlayer, two lights, one connection to the pulse signal, 17 materials; the node
  count grows by 15 in both the capsule baseline and with the model (the level rebuild, not
  the Echo).
- **A. Raised foot and tails** (`docs/anim/idle/idle_side_f40.jpg`): no triangle of either
  foot crosses a tail on any Idle frame. Closest: 21.2 mm (frame 7, the middle tail and the
  right foot); 51.8 mm at frame 40. The side camera lines them up: a harmless near-contact
  (`A_f40_*`, `A_f07_*`: side, other side, back, below, 3/4).
- **B. Line above the thighs** (`docs/echo_face/final/final_body_front.jpg`): a crease at
  0.522 m. Its darkness (a dip down the thighs, 0-1): as is 0.163, no shadows 0.140, no
  skirt 0.139, neither 0.141, flat material colours 0.021, plain geometry (matcap: no lights,
  no shadows, no materials) 0.236, plain geometry without the skirt 0.238. So it is the body
  mesh's own fold where the hips turn into the legs. It is not a cast shadow (shadows add
  0.02), a material edge or skirt penetration (the skirt roots do sit inside the body, but
  higher, at 0.58-0.69 m, by design). `B_sheet_band_x2.jpg` shows the band in all seven.
  Changing it means changing the locked body: a separate task if wanted.
- **Known, not fixed**: downed, her feet go about 5.6 cm under the sand (`downed_height` 0.02
  with the Idle's pointed toes); barely visible at the game camera (the feet are dim and
  inside the ring). A look value, left for a decision.

## Performance (largest Ocean level, 1920 x 1080, vsync off)

`godot --path . res://tools/level_test.tscn -- shots <folder> bench runs N [ab] seed 4242`
(world level 7: 16 rooms, 13 creatures; the same layout every run, build seed 951072660;
2 s warm-up, then 8 s measured (`bench_time`) while both players swim and the Echo pulses;
AMD Radeon RX 7800 XT, Vulkan). GPU clock states make single runs jump (runs of both kinds
range from about 2.0 to 2.9 ms), so `ab` alternates the model and a stand-in capsule in one
session, swapping which goes first, and the fair comparison is pair by pair.

| session | Echo | runs | avg FPS | 1 % low | frame | render CPU | GPU | > 16.7 ms / run | draw calls | primitives | objects | static / video memory |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| before (old code) | capsule | 3 | 383.3 | 120.7 | 2.61 ms | 0.58 ms | 1.19 ms | 0.3 | 203 | 131,155 | 637 | 97.6 / 229.1 MB |
| A/B 1 | model | 3 | 375.5 | 133.2 | 2.68 ms | 0.65 ms | 1.16 ms | 0.3 | 232 | 100,367 | 666 | 101.0 / 231.0 MB |
| A/B 1 | capsule | 3 | 408.1 | 161.5 | 2.51 ms | 0.58 ms | 1.12 ms | 0.3 | 203 | 131,182 | 637 | 101.0 / 231.0 MB |
| A/B 2 | model | 5 | 381.7 | 143.8 | 2.63 ms | 0.65 ms | 1.17 ms | 0.2 | 232 | 100,428 | 666 | 101.0 / 231.3 MB |
| A/B 2 | capsule | 5 | 437.2 | 170.6 | 2.34 ms | 0.58 ms | 1.03 ms | 0.2 | 203 | 131,140 | 637 | 101.0 / 231.3 MB |

- Pair by pair (model minus capsule, frame time, 8 pairs): +0.09, +0.07, +0.37, +0.25,
  +0.10, +0.13, +0.11, +0.89 ms; median about **+0.12 ms** (the pairs in the same clock
  state: +0.10 to +0.13). That is under 1 % of the 16.7 ms a 60 FPS frame has. The averages
  above differ by more (0.17-0.29 ms) because a few capsule runs fell into the fast clock
  state (2.0 ms).
- Render CPU +0.07 ms; draw calls +29, objects +29 (the model's surfaces and its outline
  pass); primitives drop by about 31,000. Likely reason, not measured pass by pass: the
  capsule is on layer 1 and was drawn into her light's shadow passes; the model's layer 11 is
  outside that light's mask.
- Memory: no difference inside one session (the stand-in only hides the loaded model).
  Against the old-code session: static 97.6 -> 101.0 MB, video 229.1 -> 231.3 MB (a
  different session, so part of it may be other noise).
- Frames over 16.7 ms: 0-1 a run for both (one-off stalls up to 40 ms, seen with the capsule
  too).
- Not measured: the model's own triangle count per frame (the counter covers every pass), GPU
  time per pass.
