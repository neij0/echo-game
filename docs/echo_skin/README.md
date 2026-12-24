# The Echo's soft skin: three options

Pearl-white skin with a very short, silky "peach fuzz" that shows only in how the surface
catches light. **Balanced was picked**; the round after it is in `fuzz/README.md`, where **"+ fine
fuzz" (Balanced, rim fix, fine strands) was picked and locked**: it is what the game wears. "Current" below is the look before.

| Option | What it does | Style |
|---|---|---|
| Current | the skin as it was | none |
| Subtle | the same white, a little velvet at the edges, a softer shadow edge, less cyan close up | `vfx/echo_skin_subtle.tres` |
| Balanced | warm white facing you, pearly blue at the edges, a silky sheen on cheeks, neck and shoulders | `vfx/echo_skin_balanced.tres` |
| Rich | the strongest velvet and the bluest edges; the cyan rim is nearly gone in close-ups | `vfx/echo_skin_rich.tres` |

## Try them

- Live: run `tools/lookdev_room.tscn` (F6) and press **G**.
- For good: set `skin_style` on `CharacterModel` in `scenes/characters/echo_final.tscn`
  (empty = the look before the soft skin).
- Side by side in motion: `docs/echo_skin/video/four_skins.avi` (22 s; local only, not in git).

## Boards (`sheets/`)

Every board holds one frame still and changes only the skin: same camera, light, exposure,
pose and background.

- **Start here**: `studio_grazing_1.jpg` (the clearest difference), `studio_soft_1.jpg`.
- `studio_*`: face, cheek, jaw, forehead, neck, shoulders, hands, back in a grey studio.
- `lights_*`: neutral, warm and cool light.
- `zone_A|B|C_game_camera.jpg`: the three Ocean zones in the dark, in a pulse and after it.
- `dark_A|B|C.jpg`: limbs against dark water. `close_in_game_*`: a close-up in the game's light.
- `motion_*`, `game_*`: consecutive frames (Idle, swim, turn, orbit, pulse, hurt, hurt in a
  pulse, reversal, downed).

## Numbers (`measurements/`)

- **Readability in the dark** (limbs minus water, 0-255). Every option is above Current in the
  same frame; `dark.txt` has all nine rows.

  | Zone, view | Current | Subtle | Balanced | Rich |
  |---|---|---|---|---|
  | A front | 74.8 | 79.2 | 81.3 | 82.4 |
  | B side | 69.6 | 75.5 | 76.6 | 75.8 |
  | C back (lowest) | 51.8 | 52.8 | 53.4 | 53.8 |

- **Cost** (RX 7800 XT, 1080p, no vsync): at most +0.011 ms a frame at the game camera and
  +0.014 ms with the head filling the picture. No extra draw calls, triangles or passes. Not
  measured on the 2018 mid-range target.
- **Flicker**: never more than 0.2 per 1000 pixels above Current in Idle, swim, turn and orbit.
- **Everything else**: the shared character shader draws the Guardian, creatures and the
  Echo's other parts exactly as the shader of db0e215 did (0 different pixels, dark and pulse).
- **World**: no more change outside her body than the drifting haze makes on its own.
- **Burnt white round her**: pulse and hurt as Current (at most 0.3 %); downed 4.3 % in all four.

## Known limits

- At the game camera the options are hardly distinguishable; they are for close-ups.
- Balanced and Rich give up most of the cyan rim close up, so in a dim close-up the shaded jaw
  and the back of the head blend a little more into the water.
- A close-up in the game's own light burns out the face with **any** skin, the current one
  included (51-61 % clipped, +3 to +6 points with the options): her `FaceLight` is set for the
  far camera. Cutscenes need their own light.
- Only the bare body changes. Crown, cheek tufts, ears, petals and antenna stalks keep their look.
- No fuzz detail is drawn in these options (see `fuzz/` for the ones that have it).
- The corners in the head's outline, the shadow streaks on the forehead and the lighter patch
  round the mouth are in the current look too.

## Make the pictures again

`godot --path . --fixed-fps 60 res://tools/echo_skin.tscn -- <folder> [studio lights motion zones
dark close sequence world]`; `bench` alone and without `--fixed-fps`; `video` with
`--fixed-fps 30 --write-movie <file.avi>`; `old <shader file>` compares with an older
`character.gdshader`.
