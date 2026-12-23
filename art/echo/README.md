# Modelling the Echo in Blender

`echo_model.blend` is where the final Echo is modelled by hand. The scripts in
`tools/blender/` only prepare the file, check the model and export it: they never make or
change a shape. The one exception is the **refinement pass** you asked for on 2026-12-13
(`refine_echo_model.py`, see "The refinement pass" below): it ran once, and the file from
before it is kept in `backup/`.

All commands are run from the project folder (`C:\Users\NEIJ0\echo-game`) in a terminal.
`blender` below means:
`"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"`

## Open the file
Double-click `art/echo/echo_model.blend`, or in Blender: **File > Open**.

What is in it:
- **Echo** (collection, top right in the Outliner): empty, and the active one, so
  everything you add goes here. Only this collection is exported.
- **Reference** (not selectable): the front, side and back pictures, and a hidden
  wireframe of the old blockout ("Blockout scale guide"; click its eye icon to compare).
- Units: metres. 1 Blender metre = 1 unit in the game. The floor is z = 0: keep the soles
  on it. The Echo faces **-Y** (towards you in the front view).
- The pictures are sized so the top of her head is at 1.007 m, the blockout height. Since
  the refinement pass her legs are 8 % shorter, so the model now stands about 3 cm lower
  than the pictures from the hips up (crown top 0.98 m).

## Front, side and back views
Move the mouse over the 3D view, then press (number pad keys):
- **1**: front. **3**: side (right). **Ctrl + 1**: back. **7**: top.
- **5**: switch between orthographic and perspective. The pictures only show in the
  orthographic front / side / back views.
- No number pad? **Edit > Preferences > Input > Emulate Numpad** (then the top-row
  numbers work), or click the X / Y / Z circles at the top right of the 3D view.
- **Middle mouse drag**: turn the view, **Shift + middle mouse**: move it,
  **wheel**: zoom, **Home**: show everything.
- The pictures are half transparent. To change it: click the picture in the Outliner,
  then Properties (right) > Object Data tab (picture icon) > **Opacity**. Its eye icon
  in the Outliner hides it.

The side picture is centred on the legs (not the toes or the tail), so the body is over the origin in every view. The back picture is hidden by default (it sits on the same axis as the front one): toggle any reference picture with its **eye icon** in the Outliner (Reference collection).

Save often (**Ctrl + S**). Blender also writes `echo_model.blend1` backups: git ignores them.

## Check the model
```
blender --background art/echo/echo_model.blend --python tools/blender/check_model.py
```
It prints, for each mesh and bevelled curve in the Echo collection (after modifiers,
as exported): triangles (the total against a budget of 16,000), flipped normals, parts that are inside out, non-manifold edges (3+ faces
on one edge = a problem; open edges = a warning, fine on thin fins), loose vertices and
edges, unapplied scale / rotation (fix with **Ctrl + A > All Transforms**), the height,
and the file size. It ends with `CHECK: n problem(s), m warning(s)`. It only reports:
fix things yourself in Blender. Save in Blender first: it reads the saved file.

Another budget: `... --python tools/blender/check_model.py -- --budget 6000`

## Export to Godot
```
blender --background art/echo/echo_model.blend --python tools/blender/export_to_godot.py
```
writes `assets/models/characters/final/echo.glb` (everything in the Echo collection;
modifiers applied; Blender's Z-up becomes Godot's Y-up). It does not change or save the
.blend. Godot imports the new file the next time the editor opens. The game does not use
it yet: wiring it in comes after you are happy with the model.

**In-game size**: `scenes/characters/echo_final.tscn` sets `model_scale = 1.3`, the
chosen size (picked from `final_scales` in `tools/character_test.tscn`; key 9 there
starts at 1.30 and still cycles 1.0 / 1.15 / 1.3). It only scales how she is drawn; her
collision stays as it is. It applies wherever `echo_final.tscn` is used; the real game
does not use it yet (see above).

## The rig (EchoRig)
`EchoRig` (in the Echo collection) is the skeleton, made by
`tools/blender/rig_echo.py` (it refuses to run again once EchoRig exists). Every part is
parented to it and has an **Armature** modifier (after Mirror / Curve, before Subdivision /
Solidify). Bone names: `.L` = her left (+X), `.R` = her right. The body bones match
Godot's humanoid skeleton; the extras are the toes, three tails, antennae + lanterns,
ears, skirt leaves, crown and cheek tufts (`_end` bones only mark tips).
Two originals are kept, hidden, in the collection **Echo sources (not exported)**: the
Antenna curve (the Antenna is now a mesh of the same shape: curves cannot hold weights)
and the Eye with its Shrinkwrap (applied in the Eye; it would drag the eyes when the head
turns). Do not delete EchoRig's Armature modifiers.

`refit_hand_bones.py` and `weight_hand_root.py` were made for the hand from before the
refinement pass (its thumb bridged to a palm wall): **do not run them on the new hand**.
The new hand gets its bones and weights from `refine_echo_model.py` (`build_hand`,
`place_hand_bones`); after reshaping it by hand, fix its weights in Weight Paint (below).

Test poses (pictures + a list of spots that stretch; it saves nothing):
```
blender --background art/echo/echo_model.blend --python tools/blender/pose_test_echo.py -- docs/echo_refine/after/rig_poses
```
(Poses: arms down, knees bent, fist, a relaxed open hand, head turn, tail curl.)
(It compares against the rest pose itself, not a frame of the Idle, and its hand close-up
follows the Hand.L bone. The pictures from before the refinement pass are in
`docs/character_blockouts/final_echo/rig_poses/`.)

## The idle animation
The action **"Idle"** on `EchoRig` (frames 1-145 at 24 fps = 6 s, frame 145 repeats frame 1) is
made by:
```
blender --background art/echo/echo_model.blend --python tools/blender/make_echo_idle.py
... --python tools/blender/make_echo_idle.py -- --pictures docs/anim/idle
... --python tools/blender/make_echo_idle.py -- --no-save
```
It sets the base pose (from your drawing `docs/ref/echo_idle_pose.png`, the top-left
pair), adds the idle motion on top of it (float bob, breathing, the arms drifting after
the bob, and the tails, skirt leaves, ears, antennae and cheek tufts following through),
bakes **every frame** so the curves can be edited by hand, checks the posed mesh for new
clipping, and **saves the file** (`--no-save` tries it without saving). With
`--pictures <folder>` it also renders the front, side and game views of frames 1, 19, 37,
55, 73, 91, 109 and 127, a strip per view (`idle_strip_<view>.jpg`) and the comparison with
your drawing.

**Every value is tunable at the top of the script** (pose angles per bone, bob height,
phases and delays, how far each soft chain swings), and a run replaces the "Idle" action,
so: change a number, run it again, look at the pictures. To tune it by hand instead, open
the file, pick **Animation** at the top, select the bones and edit their curves in the
Graph Editor; a later run of the script would overwrite that work, so save a copy of the
action (its shield icon in the Action editor) or stop running the script.

It never changes a shape. After a run, export again (`export_to_godot.py`): the glTF
carries the action, and the game plays it through `CharacterModel.idle_animation`.

```
blender --background art/echo/echo_model.blend --python tools/blender/export_to_godot.py
```

**Posture pass (2026-12-20)**: she used to float leaning forward with her head tilted to
one side. Only the numbers at the top of `make_echo_idle.py` changed (`POSE`): the whole
body is turned back 3.5 degrees at the Hips (the rest skeleton leans that much from the
hips to the neck; the curve of her back stays yours), so the hips sit under the chest and
the line hips -> neck is vertical (within +/- 1 degree while she breathes); the neck is
straightened a little and the head's net turn is zero (level, no roll, no turn); the left
leg hangs plumb, the right one softly bent with the knee a little forward and the foot
drawn back. After a change to the Idle, run `make_echo_swim.py` again: its Stop is
rebuilt to end exactly on the new Idle frame 1. The file from before the pass:
`backup/echo_model_before_face.blend`.

**Arm pose + 6 s loop (2026-12-21)**: from the game camera (high, looking down) the old
arms read as a T: angled down 51 degrees from vertical, nearly straight and swept back, so
from above only the sideways spread showed. Only the animation changed (no shape, no face,
no new triangles): the arms are aimed in the chest's frame (`ARMS`, per side: shoulder
lowered `drop`, upper arm `out` from the body and `forward`, `elbow` bend, the forearm a
little out, the wrist softly bent out and back, the hand turned), the fingers relaxed with
a different curl and fan per finger (`IDLE_FINGERS`, turns in each finger's own frame), and
left and right differ everywhere (arms, hands, legs; the head tilts 1 degree). The loop is
now 6 s with layered cycles: the float once a loop, breathing twice, the arm balance with
the wrists and fingers later, each side on its own timing, and every soft chain with its
own cycles (`CHAIN_CYCLES`) and a later phase per joint. Every bone is keyed on every frame
and the last frame copies the first, so pose and speed are continuous across the seam (the
script prints the seam's speed and acceleration change beside the largest elsewhere). In
the game the widest arm on screen went from 96-122 degrees from the body line to at most
61 (`docs/echo_pose_fix/`). The file from before the pass:
`backup/echo_model_before_idle_v2.blend`.

**Petal gap tweak (2026-12-23), then locked**: only numbers in `make_echo_idle.py`. The
upper arms open a little and the wrists bend outward, so the fingers never merge with the
outer petals; the left arm hangs relaxed, the right one reaches forward with its elbow more
bent; the wrists and fingers follow later and further. The Idle before it is in git
(b30ef7a). Pictures: `docs/echo_pose_fix/06_petal_gap/`.

## Face options (pictures for the pick, 2026-12-20)
```
blender --background art/echo/echo_model.blend --python tools/blender/make_echo_face_options.py
... -- [--out docs/echo_face] [--only A,C] [--save-blend art/echo/echo_face_options.blend]
```
Three versions of the eyes + a mouth, rendered to `docs/echo_face/` (one contact sheet,
`echo_face_options_sheet.jpg`, labelled A / B / C). It **never saves your model**: each
option is built from copies (your Eye copied, the mouth and lid new small meshes) and
thrown away when Blender quits; `--save-blend` writes a separate file with all three (the
"Face options (not exported)" collection; your Eye is hidden there) to look at in Blender.
- **A Minimal**: livelier eyes (painted: light cyan at the bottom to a deeper teal at the
  top, a soft inner glow, faint crystal facets, a soft deep core, a darker rim, one big and
  one small white highlight on the same side of both eyes) + a short soft line of a mouth.
- **B Soft**: the same eyes, bigger and rounder + a mouth with a gentle smile curve.
- **C Expressive**: the same eyes + a subtle upper lid (a band of skin over the top of the
  eye with a soft crease) + a mouth that opens into a round "o".
- Every mouth has shape keys `neutral` (the basis), `smile`, `open`, `sad`.
How your eye is made matters here: the Eye mesh is about twice as wide as what shows. It
goes on under the skin, and the visible eye (its outer flick and the notch) is where it
comes out of the face; a few specks of it also show at the sides of the head. So the paint
is laid out on the part that shows (worked out per texture pixel), and B grows the eye by
moving it a little forward out of the face (`eye_push`, fading out towards the hidden outer
end) rather than by scaling alone, which pushed a sliver out under each eye.
Triangles: A and B 15,744, C 15,852 (budget 16,000).
Seen from the game camera (45 degrees from above) the mouth is hidden by the round of the
head, and at the real game size an eye is 2-3 pixels: the mouth is for close-ups and
cutscenes; in play the eyes carry the face.

### Eye variants on B (pictures for the pick, 2026-12-20)
You picked **B Soft** (its mouth, all four shape keys, neutral = the gentle smile). Two eye
variants on it:
```
blender --background art/echo/echo_model.blend --python tools/blender/make_echo_eye_variants.py
... -- [--out docs/echo_face/eyes] [--only Bplus,Banime] [--save-blend art/echo/echo_eye_variants.blend]
       [--reference <picture>] [--measure <folder>]
```
- **B+**: your eye shape, no white: the whole eye is the painted iris (deep blue at the top
  to glowing cyan at the bottom, thin radial streaks out of a dark pupil, a soft inner glow,
  one big and one small highlight on the same side of both eyes) under a bold dark upper
  outline that runs out into the soft flick.
- **B-anime**: a white sclera round a taller iris (the same paint, a dark ring, cut by the
  upper lid), the bold upper outline with a small outer lash flick, a faint lower line.
Pictures: `docs/echo_face/eyes/` (face front and 3/4, the four expressions, body, a big
close-up, the eye paint, both temples) and `echo_eye_variants_sheet.jpg` (rows B+ /
B-anime). The close-ups beside the reference study are in `docs/ref/echo_eyes_vs_reference.jpg`
(docs/ref is the only place an AI picture may be kept; the reference was only read).

**Why the eyes are a decal now.** Your Eye mesh is a thin sheet under the skin; the eye you
see is where it comes out of the face. That made the jagged top edge and the small blue
triangles near the temples, and it changes with the pose (the skin and the eye move a little
apart: the outline at rest is not the outline on Idle frame 1). So the variants hide the Eye
and draw each eye on a **decal**: the skin's own faces round the eye (from the body cage, with
its bone weights, subdivided like the skin and trimmed to the eye), lifted 0.5 mm off the
skin and bound to the rig like the skin, so it follows the face in every pose and expression.
The outline is the texture's alpha: a smooth curve (`EYE_OUTLINE`, millimetres in the eye's
own frame) fitted to B's visible eye (`--measure` draws it over your eye), without the notch
and the second prong, with the flick kept. Nothing of the Eye mesh can show anywhere.
Triangles in the game: the decal 56 (your Eye had 64), the model 15,736 (budget 16,000).
Also fixed: the body is mirrored about the skin object's own x = 0, which is world x = 0.0055
(the rig's origin); the face options put the mouth at world x = 0, about 5 mm to her right.
The variants centre it.
(The decal and B's mouth are applied to the model now: see the next section.)

### The face, applied (2026-12-20)
You picked **B+**, softened. On the model those eyes read tall, narrow and close-set, so
with the pupils in the middle she looked cross-eyed, and you asked for the proportions of
your reference picture instead (proportions and style only; nothing of it is copied or
traced; the comparison is `docs/ref/echo_eyes_vs_reference.jpg`, the only place it may be):
- wide, soft almond eyes: 38.0 x 27.2 mm seen from the front (1.40 : 1), 28 mm apart (was
  21.6);
- the iris placed so that, seen from the front, it sits exactly in the middle of the eye
  (`gaze_iris_a` measures the head's curvature): both pupils centred and parallel;
- a small white at the inner and outer corners (7.1 mm each side), no outline round it:
  only a soft shade inside the lower edge and under the upper lid;
- a dark navy upper liner, boldest at the outer top, thinner inwards and fading before the
  inner corner, running into the outer corner, where a small soft flick leaves it;
- your iris painting kept (deep teal top, glowing cyan bottom, streaks, dark pupil, two
  highlights); no nose, brows or blush; B's mouth.
Every number is at the top of `tools/blender/apply_echo_face.py` (`OUTLINE`, `IRIS_*`,
`LINER_*`, `FLICK`, `SCLERA*`, `DECAL_EXTENT`, `EYE_CENTRE_SHIFT`).
```
blender --background art/echo/echo_model.blend --python tools/blender/apply_echo_face.py
... -- --measure                         (the design seen from the front; saves nothing)
... -- --pictures docs/echo_face/final [--before <jpg>] [--reference <png>]
```
The script can run again at any time: it opens `backup/echo_model_before_eyes.blend` (the
model before any face; never written again), builds the face and saves `echo_model.blend`.
Then export again (`export_to_godot.py`). It adds to the "Echo" collection:
- **Eyes**: both eyes as one object with one material (`Eyes`) and two packed textures:
  `EchoEyes` (1024 x 512, her right eye in the left half: the colour, the alpha is the
  outline) and `EchoEyesGlow` (512 x 256: the glow; only the iris glows, the highlights a
  little; pupil, liner and white do not). Its modifiers: Armature (like the skin), `Lift`
  (0.5 mm along the normals: the game and the viewport), and for renders only
  `RenderSubdivision` + `RenderOnSkin` (it lays the decal onto the finer render skin).
- **Mouth**: B's mouth, centred, shape keys `neutral` (the gentle smile) / `smile` / `open`
  / `sad`, material `Mouth`.
The old `Eye` moved to the excluded collection "Echo sources (not exported)". Triangles:
15,744 (budget 16,000). In Godot the eyes and the mouth use their own shader
(`shaders/character_face.gdshader`, through `CharacterModel.face_meshes`): blended, they
never write depth and cull their back (nothing of them shows through the head from behind),
no rim, no outline through rock, drawn after the body and pulled 1.5 mm towards the camera
so they never flicker against the skin. Both eye textures are VRAM-compressed (BPTC for the
colour, S3TC for the glow; no blocks show on the edges close up). Their glow is
`glow_meshes` "Eyes" in `echo_final.tscn`. Pictures: `docs/echo_face/final/` (front, 3/4,
both temples, the four expressions, the close-up, the paint and glow, `before_after_eye.jpg`)
and `docs/echo_face/final/godot/` (close front / 3/4 / back / back 3/4 and from the game
camera: still, from behind, swimming; four frames each: `tools/character_test.tscn --
pictures <folder> face`).

### Following the reference (pictures for the pick, 2026-12-20)
Beside your reference picture the wide eyes read like plain human eyes, so you asked for
the face to follow the reference closely and look premium in close-ups. The script now holds
that design (the model is **not** changed yet: these are copies for the pick):
- a big rounded eye, 32.8 x 37.8 mm seen from the front, the inner corners kept 29 mm apart;
- a tall oval iris: 80 % of the eye's width, 93 % of its height; the white is only a sliver
  at the corners; still centred and parallel from the front and from 3/4 (`gaze_iris_a`);
- a thick dark navy liner sitting on the top edge (one smooth width profile round the whole
  eye, `LINER_PROFILE`: the top, down the inner side, the thin lower line at the outer
  bottom), running into the flick with no bump (`flick_polygon`: the flick's edges leave
  the liner's edges along their direction);
- no hard line in the inner corner's white any more: the lids' shades are weighted by
  height, one smooth function, instead of switching between the upper and the lower edge;
- deep blue-teal at the top to glowing cyan at the bottom, radial streaks, a dark pupil,
  one big oval highlight at the top and two small ones lower, a soft cyan glow low in the
  iris (also in the glow texture: `LOW_GLOW_EMISSION`).
Two versions: **Eyes** (the eyes and B's mouth) and **Eyes+Brows** (plus soft thin
blue-grey brows and a light pink blush: the `Brows` and `Blush` decals). Still no nose.
```
... -- --versions docs/echo_face/reference_pass --before docs/echo_face/final/final_close.jpg --reference <png>
```
builds both from the backup in memory and saves nothing: `docs/echo_face/reference_pass/`
(per version front, 3/4, close-up, the four expressions, body, both temples;
`versions_sheet.jpg`), and the comparisons beside the reference in `docs/ref/` only
(`echo_eyes_vs_reference.jpg`, `echo_face_vs_reference.jpg`). Once you pick: apply
(`-- --brows` for Eyes+Brows), export, and the brows and blush go into `face_meshes`
(done: see the next section).

**Overwrite guard.** Applying saves over `echo_model.blend`, so it first compares that file
with the backup: its body (objects, meshes and weights, the rig, actions, materials,
collections; everything but the face parts) and, after the first apply with the guard, the
whole file with the fingerprint stored then (so hand edits to the eyes or the mouth count
too). If anything differs it prints what and refuses; `-- --force` overwrites anyway after
the warning; `-- --check` only reports; `-- --output <blend>` saves somewhere else.

### The lower-face sculpt and Eyes+Brows, applied (2026-12-21)
You picked **Eyes+Brows** and asked for a sculpt of the lower face first. Run order (all
headless, from the project folder):
```
blender --background --python tools/blender/sculpt_echo_face.py
blender --background --python tools/blender/apply_echo_face.py -- --brows --force
blender --background art/echo/echo_model.blend --python tools/blender/export_to_godot.py
```
- `sculpt_echo_face.py` always starts from `backup/echo_model_before_face_sculpt.blend` (your
  model before it; never written again) and saves `backup/echo_model_before_eyes.blend`, the
  file the face is built on. Every number is at the top of the script (`BRUSHES`, `RELAX`):
  a tiny soft nose tip, the mouth's area gently full, a small round chin, soft cheeks, the
  jaw's underside sloping into the neck, and the neck rising into the head in one soft
  fillet all the way round to the nape. Only the lower head's cage moves; above the jaw the
  skin stays within ~1.4 mm of yours, and the parts sitting on the head (antennae, crown,
  cheek tufts) stay seated. `-- --output <blend>` tries a change somewhere else.
- `apply_echo_face.py -- --brows` then builds the face on it (`--force` once after a sculpt:
  its guard sees the new skin). The blush is painted into the eye texture on the cheek under
  each eye's outer corner, measured over the skin so it stays round on the turned cheek.
- The skin renders at subdivision level 3 for close-ups. The game mesh stays level 1 (the
  triangle budget), and `export_to_godot.py` gives it the normals of the level-3 surface
  (`SMOOTH_NORMALS`), so the head shades smoothly in Godot. The outline is still level 1.
- Pictures: `docs/echo_face/final/` (+ both profiles and the chin / neck in the Idle and the
  Swim from the side and from below), `docs/echo_face/final/godot/` (+ soft-light
  close-ups), and beside your profile reference in `docs/ref/` only.

### Gameplay face polish (2026-12-21): the gameplay face is locked
Same run order as above (sculpt, then the face with `--brows`, then the export). What
changed, and why (each cause was checked before anything changed):
- **The mouth sat in a dent.** Real geometry: the first sculpt's "dip" under the nose spread
  about 13 mm to each side, so the mouth's area was 1.3 mm behind the face beside it. The
  dip is gone (`DIP_TRIED` keeps its numbers) and a soft fullness makes the area gently
  convex from the cheeks; the small round chin stays.
- **The nose read as a wide horizontal shadow.** Geometry and topology: the nose's cage
  point had its neighbours 6 mm below it but 13 mm beside it, so any bump became a ridge
  across the face. The column beside it now sits 6 mm from the centre (no triangles
  added), the tip is small and round, and the face's turn under the nose is softened.
- **The blush** is wider and softer (a gentler falloff, a lower peak, a slightly warmer
  centre): `BLUSH_*` in `apply_echo_face.py`.
- **The helmet-like line** on the side and back of the head is the ears' shadow from the
  review light: it disappears with the ears hidden or shadows off, and the skin itself is
  smooth (zebra stripes in `docs/echo_face/polish/seam/`). Nothing on the mesh was changed.
- **The dark band under the right jaw** is the review key light (it disappears under a soft
  fill from her right, same model).

Pictures: `blender --background art/echo/echo_model.blend --python
tools/blender/review_echo_face.py -- --pictures <folder>` renders every view with the
original review light and with a soft review light (pictures only; the game's light is not
touched); `-- --compare <before> <after> <out>` puts two sets side by side. Results:
`docs/echo_face/polish/before_after/` (same camera and light), `soft/`, `lighting_only/`,
`seam/`.

Later, for cutscenes only: a mouth cavity, better cinematic shape keys (lips, cheeks with
the smile, blinks, brows) and dialogue expressions.

## The refinement pass (2026-12-13)
A one-time pass on your model, asked for after seeing her in the game: it improves the
quality of the parts you listed and keeps the design (silhouette, colours, materials,
painted vertex colours, every part, every bone name).

**Going back**: `backup/echo_model_before_refine.blend` is the file exactly as it was
before. Copy it over `echo_model.blend` to undo everything (then run `make_echo_idle.py`
and `export_to_godot.py` again). `backup/echo_model_before_shoulders.blend` is the pass
without its shoulder step (the hands you approved).

What `tools/blender/refine_echo_model.py` changed (every number is at the top of the
script; it refuses to run on a file that already had the pass, so to try other numbers:
copy the backup back, change them, run it again, then `make_echo_idle.py`):
- **Hands**: the old hand (splayed claw fingers, two 7-sided faces) rebuilt as one clean
  quad mesh: a small narrow palm, four long slender fingers tapering to soft round tips
  (middle longest) and a real thumb set lower on the side of the palm, turned about 30-40
  degrees out with two visible segments; a slight natural curve, soft knuckles, an edge
  loop at every joint. The hand bones sit on the new joints (same names); the weights are
  made for the new loops (fist and open-hand test below). Second version (after your
  review of the first, whose fingers read as nubs from above): palm 3.35 cm (wrist joint
  to the middle knuckle), middle finger 4.2 cm, index 3.8, ring 3.9, little 3.2, thumb
  3.0 (0.71 of the middle finger); the whole hand 7.5 cm, 0.72 of the face height (chin
  to brow, 10.4 cm). The Idle curls the fingers less, fans them a little and keeps the
  wrist on the line of the arm, so they read long from above too.
- **Skirt leaves** (SkirtSide 7, SkirtFront, SkirtBack): each leaf rebuilt as a smooth,
  gently cupped petal with a pointed tip, same place, length, width and painted colours
  (sampled from the old leaf); its top row takes the body weights where it sits (so it
  moves with the waist), the back petal lies 5 mm over the side petals and the middle tail
  (the Idle sway pushed them through it). The three tails: smooth shading, cupped, 8 mm
  thick instead of 2 cm (they read as boxes).
- **Proportions** (about 5-15 %): legs 8 % shorter and 10 % thicker, neck 8 mm shorter and
  12 % thicker, head 10 % bigger (ears, antennae and lanterns keep their size).
- **Eyes**: 10 % bigger, laid on the face 1.2 mm above it (parts were inside the head).
- **Clean-up**: a duplicate Crown removed, coincident vertices merged (lanterns, chest
  crystal, ear, tails, antennae: the antennae had 96 open edges), the unapplied scale of
  Tail.001 / TailPath.001 applied, two 8-sided faces on the feet split into quads.
- **Shoulders** (step 6, added on 2026-12-14 after your review: too narrow and thin, the
  arm starting right under the neck, a notch at the armpit, a pinch with the arms down).
  Only the shoulder of the body cage changes: a flatter shoulder line from the neck, a
  soft rounded cap (deltoid) about 6 mm wider per side, rounder rings round the upper arm
  (it was a flat slab: 9 cm deep, 3 cm tall), the loops re-spaced and one new loop between
  the cap and the middle of the upper arm, a rounder armpit. The shoulder joint moved out
  under the cap and a little forward, and the shoulder rings have weights set by hand;
  both were tuned with poses (arms down, up, forward, back: no part of the surface pushes
  through another, and nothing squashes as much as before). Everything else is exactly as
  before (checked vertex by vertex). The approved model before this step:
  `backup/echo_model_before_shoulders.blend`. Pictures: `docs/echo_refine/shoulders/`
  (`sheet_shoulders_<front|three_quarter|back>.jpg`: top row before; rest, arms down, up,
  forward, Idle frame 1), `rig_poses/` = the pose test after it; made with
  `render_echo_views.py -- --shoulders <folder>` and `-- --sheet`.

Review pictures (same cameras before and after):
```
blender --background art/echo/echo_model.blend --python tools/blender/render_echo_views.py -- docs/echo_refine/after
blender --background --python tools/blender/render_echo_views.py -- --sheet docs/echo_refine/before docs/echo_refine/after docs/echo_refine
```
The first renders front, side, three-quarter and the game view, in the rest pose and on
Idle frame 1, plus close views of the face and the hand; the second puts the two folders
side by side (`docs/echo_refine/sheet_*.jpg`, top row = before). `-- --hands <folder>`
renders only the hand from above, the side and below (the hands review:
`docs/echo_refine/hands_v2/`, `sheet_hands.jpg`, before = the first rebuilt hand). The in-game pictures
(real game camera, game darkness, still and moving) come from
`godot --path . res://tools/character_test.tscn -- pictures <folder>/game refine`.

## Fix weights by hand
**Pose Mode** (to bend the skeleton and see the problem):
1. Click **EchoRig** in the Outliner. In the 3D view press **Ctrl + Tab** (or the mode menu
   at the top left: **Pose Mode**). The bones turn blue.
2. Click a bone, press **R** and move the mouse to turn it (**R X**, **R Y**, **R Z** turns
   about one axis; type a number such as `R Z 45` + **Enter**). **Esc** cancels.
3. To go back to the rest pose: **A** (select all bones), then **Alt + R** (and **Alt + G**).
   Never save the file with a pose left on (or reset it first). The "Idle" action is not
   a pose left on: it is the animation, and the file is meant to carry it.

**Weight Paint** (to change which bone moves which part):
1. In Pose Mode with a bone posed, go back to **Object Mode** (Ctrl + Tab), click the part
   (e.g. `Cube`), then **Ctrl + click** EchoRig too (both selected, the part first).
2. Switch to **Weight Paint** (mode menu). Now **Ctrl + click** a bone to pick it: red =
   that bone moves this spot fully, blue = not at all.
3. Paint with the left mouse button. At the top: **Weight** (1 = add, 0 = remove) and
   **Strength**. The brush **Blur** (Shift + click the brush list, or the tool bar on the
   left) softens a hard edge between two bones; this is the usual fix for creases.
4. Paint only on the **right half of the body (+X, her left)**: the Mirror modifier copies
   it to the other side. Parts without Mirror (SkirtFront, the tails, ChestCrystal, Crown)
   are painted as they are.
5. Check by posing the bone again (in Weight Paint, **Ctrl + click** a bone, then **R** works
   too), then reset the pose and save.

Good to know: the body weights came from Blender's automatic weights on a cleaned copy (the
thumb bases have duplicate points that stop the automatic weights; merging them with **M >
By Distance** in Edit Mode fixes that for next time).

## Start again (careful)
The file was made by:
```
blender --background --python tools/blender/setup_reference.py
```
It refuses to touch an existing `echo_model.blend`. `... -- --force` replaces it: that
**deletes your model**. The pictures come from cutting `docs/ref/echo_final_ref.png`:
```
blender --background --python tools/blender/crop_reference.py -- docs/ref/echo_final_ref.png docs/ref/echo
```

## Git
The .blend is in git while it is small. If it grows past 50 MB (`check_model.py` warns),
add the line `art/echo/*.blend` to `.gitignore`, run `git rm --cached art/echo/echo_model.blend`,
and keep a copy somewhere safe (or use Git LFS).
