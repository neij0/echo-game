# The Echo's fur feel: four options on top of Balanced

**"+ fine fuzz" was picked: the skin is locked and the game wears it.** Balanced and the look
before the soft skin stay as fallbacks. The options:

| Option | What it does | Style |
|---|---|---|
| Balanced | untouched (fallback) | `vfx/echo_skin_balanced.tres` |
| + rim fix | a little pearl light on the outline in close-ups, so the shaded jaw and the back of the head part from dark water; no fuzz | `vfx/echo_skin_balanced_rim.tres` |
| **+ fine fuzz** (locked) | the rim fix and tiny strokes lying the way the fur runs, barely visible | `vfx/echo_skin_balanced_fuzz.tres` |
| + fuzz, stronger | the same, clearer on cheeks, jaw and shoulders; quiet round eyes, nose and lips | `vfx/echo_skin_balanced_fuzz_plus.tres` |

## Try them

- Live: `tools/lookdev_room.tscn` (F6), key **G** (also the look before the soft skin).
- For good: `skin_style` on `CharacterModel` in `scenes/characters/echo_final.tscn`.
- In motion, side by side: `docs/echo_skin/fuzz/video/four_skins.avi` (local only, not in git).

## Boards (`sheets/`)

One held moment per row, only the skin changes. **Start with `studio_grazing_1.jpg`** (cheek and
jaw), then `dim_back_light.jpg` (the rim fix) and `studio_grazing_2.jpg` (neck, shoulders).
`close_in_game_*` and `close_in_a_pulse` are close-ups in the game; `motion_*` and `game_*` are
consecutive frames; `zone_*` and `dark_*` are the game camera.

## How the fuzz stays on the skin

Each vertex looks up its own place at rest in a small table the model fills from its mesh when it
loads. The mesh, its UVs and the triangles are not touched. The strokes are laid out from that
place, so they are fixed to the skin however it bends. They run away from the face (up the
forehead, outward and down over the cheeks), down the neck and along the arms. They bend the light
only, never the colour. The stroke map (`tools/make_fuzz_strands.py`) is computed, not painted or
photographed; the texture reference was only looked at.

## Numbers (`measurements/`)

- **Attached** (`attach.txt`): points of the skin moved by their own bones, against what the
  shader looked up, in Idle, swim, turn and with the arms bent far past any animation. Shoulders,
  neck, head and chest: 0.2 mm off in the middle, 0.43 mm at most for 95 %. A pixel was 0.47 mm,
  so that is the reading's own limit.
- **Steady** (`steady.txt`): single points of skin followed frame by frame in close-ups. Against
  the rim fix alone the fuzz adds 0.04 to 0.37 levels of 255 (fine) and 0.06 to 0.56 (stronger,
  the most while swimming).
- **Game camera** (`far.txt`): all four are the same picture, value for value, from 0.005 world
  units a pixel on (the game is at 0.013 or more).
- **Rim fix** (`dim.txt`): the outline stands 10 to 20 levels higher above dark water, with less
  blue-over-red than Balanced.
- **Clean white** (`studio.txt`): the fuzz leaves the average brightness as it was (within 0.1).
- **Cost** (`bench.txt`, RX 7800 XT, 1080p): nothing measurable at the game camera; with the head
  filling the picture +0.05 ms GPU (stronger: +0.055). No triangles, passes or draw calls. The
  table and the map take about 1.5 MB. Not measured on the 2018 mid-range target.
- **Untouched** (`same.txt`, `old.txt`): Balanced against its first version: at most 1 value of 1.5
  million, by 1 of 255. Every other body in the game: 0 different pixels.

## Known limits

- The outline of the head stays a clean edge: strokes in the light cannot stick out past the
  mesh. The hairy outline of the reference would need extra geometry.
- With the whole face or more in the picture at 720 lines the strokes are close to one pixel, so
  they read as softness; single strokes show from a cheek or jaw close-up on.
- Where the jaw turns into the neck two directions cross over about a centimetre.
- A close-up in the game's own light burns out the face with any skin, and hides the fuzz there.

## Make the pictures again

`godot --path . --fixed-fps 60 res://tools/echo_skin.tscn -- <folder> fuzz [studio lights motion
dim attach steady far zones close dark sequence world]`; `fuzz bench`, `fuzz video` and `fuzz same
<shader file>` alone, as in `docs/echo_skin/README.md`.
