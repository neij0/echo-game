# Milestone 2: hard-surface armour

**Educational study, never ships.** Everything generated stays in
`C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: proportions and identity approved; the armour's shapes were reworked in one refinement pass, which waits for your
approval: [milestone2_refinement.md](milestone2_refinement.md). This is the report of the first version, kept as it was.**

## Verdict

He is now a knight in layered plates, and the plates move. The clashes you listed are gone or much
smaller, and the armour uses 6,258 of its 7,250 triangles. Two results are not what you hoped for:

- **In the game's darkness the new plates do not read better than milestone 1.** They read slightly
  less. Under a real light they read much better. Form alone cannot solve the dark; milestone 6 has to.
- **The revive kneel still has plate cuts of up to 1.8 cm** at the raised hip.

![views](m2/02_views.jpg)
![three quarter and top](m2/03_three_quarter_and_top.jpg)

Beside v5: [comparison](../ref/guardian_study_m2_v5_compare.jpg), [outline overlay](../ref/guardian_study_m2_overlay.jpg).
v5 exists only from the front, side and back, so the other views compare milestone 1 with milestone 2.

## Step 0: the scarf

![scarf](m2/01_scarf_three_versions.jpg)

Four uneven folds instead of three nested Vs. One fold crosses the front diagonally, the lowest point of
each fold sits somewhere else, and the cloth hangs lower on his left. The front is as low as in the
refined version, so the chin and mask stay clear. It now lies on the pauldrons, with no gap there.
A small gap to the back plate remains behind. [plan.md](plan.md) records the character for milestone 5.

## What was built

| Part | Pieces | Triangles | Budget |
|---|---|---|---|
| Chest + back | breastplate, 2 flank plates, 2 waist plates, back plate, 2 emblems, flexible torso | 1,224 | 2,000 |
| Shoulders | 2 plates a side | 1,152 | 1,200 |
| Arms | vambrace with cuff, elbow plate, flexible arm | 1,128 | 1,200 |
| Hips + belt | belt, 3 tassets a side, 2 front plates | 814 | 850 |
| Legs + feet | greave, knee plate, boot, sole, 2 instep plates, flexible leg | 1,940 | 2,000 |
| **Total** | 42 objects | **6,258** | **7,250** |

992 are left over, and the 1,800 reserve is untouched. [Every piece and its count](#triangles-per-piece) is below.

- **Plates are rigid.** Each has a raised lip along its visible edge, and bevels only on edges that show.
- **The bending belongs to a flexible body underneath**, with three loops at each joint.
- **Thirteen kinds of plate have a hinge of their own** and follow only a share of the joint below them.
- **The emblems** are now thin Vs with pointed ends and a raised ridge.

![edge loops](m2/16_edge_loops_and_wireframe.jpg)
![close](m2/17_wireframe_close.jpg)

## Unintended clashes

Largest depth in cm. "Metal" is a rigid plate through another rigid plate.

| Pose | Metal through metal | Body pressed by plates | Cloth (milestone 5) |
|---|---|---|---|
| Ready | 0.2 breastplate / pauldron | none | 0.2 |
| Relaxed | 0.4 breastplate / pauldron | none | 1.6 cape / sword grip, 1.1 cape / hand |
| Two-handed guard | 0.6 breastplate / vambrace | 2.1 arm / flank plate | 0.5 |
| Overhead | none | none | 2.6 cape / pauldron, 0.9 scarf |
| Swing end | 0.1 | 1.2 arm / flank plate | 1.3 scarf / pauldron, 0.9 cape / greave |
| Torso turn | none | none | 1.0 scarf / pauldron |
| Bend to Echo | 0.1 | 1.8 arm / breastplate | none |
| **Revive kneel** | **1.8** tasset / waist, **1.7** pauldron / vambrace, 1.5 tasset / belt | 5.9 thigh / tassets, 2.8 arm / vambrace | 2.2 cape / sole |
| **Downed** | **1.4** boot / greave | 5.6 calf / greave | 1.8 cape / pauldron |

- **The body column is mostly soft flesh or cloth being squeezed.** The skin weights of milestone 7 have to
  solve it. The 5.9 at the kneeling thigh is large and may need a corrective shape.
- A wide version of the overhead pose was tested too: no metal clash, cape 1.6, scarf 1.2.

**The clashes you listed:**

| Was | Now |
|---|---|
| Chest into belt when bending, 1.6-3.3 | **gone**: two waist plates share the bend |
| Hands into hip plates in the guard, 1.8 | **gone** |
| Pauldron into gauntlet when downed, 2.0 | **gone** there, but 1.7 appears in the kneel |
| Pauldrons in the chest, up to 2.8 | at most 0.4 |
| Pauldrons in the scarf, up to 2.5 | at most 1.3 |

![sword poses](m2/12_poses_sword.jpg)
![body poses](m2/13_poses_body.jpg)

## Intentional overlaps

These slide over each other by design and are not counted above, unless the lower one breaks out through the
upper one:

- Flank plates and upper waist plate under the breastplate; lower waist plate under the upper one and the belt
- Tassets under each other and under the belt; lower front plate under the upper one
- Lower pauldron plate under the upper one
- Vambrace under the elbow plate; greave under the knee plate
- Boot and instep plates under the greave; lower instep under the upper one
- The flexible body under every plate; the cape under the back plate and pauldrons

Fixed joins, such as the emblems on their plates and the sole on the boot, are not clashes either.

## Light

**In the game's darkness**, alone, eight directions:

![alone](m2/08_game_darkness_alone.jpg)

Share of his body with a visible brightness step, mean of the eight directions:

| | Milestone 1 refined | Milestone 2 |
|---|---|---|
| Beside Echo, today's material | 35 % | 32 % |
| Alone, today's material | 30 % | 25 % |
| Beside Echo, dark-metal test | 13 % | 12 % |
| Alone, dark-metal test | 5 % | 4 % |

- **Why it is not better:** the blockout's rough facets broke up the light by accident; real plates are smooth.
- **Bevels cannot show at game distance.** They are 3.5 mm wide and one pixel is about 1.3 cm. The lips
  made no measurable difference in the dark either.
- **Pure dark metal is worse than today's material** in the dark. Milestone 6 needs his own faint rim and gold.
- The sword edge is still the brightest thing on him.

**Under real light** the plates work:

![light](m2/10_light_neutral_warm_cool.jpg)
![lips](m2/11_lips_and_facets.jpg)

The lips draw clear lines round the shoulders, tassets and cuffs in neutral, warm and cool light. The
speckles in some shadows are noise of the test render, not of the mesh.

More: [beside Echo in the dark](m2/07_game_darkness_beside_echo.jpg), [dark-metal test](m2/09_game_darkness_test_metal.jpg),
[poses in the game](m2/15_game_poses.jpg).

## Silhouette and size

![silhouettes](m2/04_silhouettes.jpg)
![game camera](m2/05_silhouettes_game_camera.jpg)
![beside Echo](m2/06_beside_echo.jpg)

Outline overlap with v5: front 86.5 % (was 86.3), side 85.1 % (84.8), back 83.5 % (84.0).

| Locked | Milestone 1 refined | Milestone 2 |
|---|---|---|
| Height, helmet, antlers, hands, sword | | identical |
| Relaxed stance and kneel | | identical body poses |
| Shoulder width | 103.7 cm | 104.7 cm |
| Upper arm | 20.1 cm | 20.2 cm |
| **Chest width, at the waist / middle / top** | 36.4 / 44.3 / 49.4 cm | 36.4 / 43.7 / 47.3 cm |

**The chest is up to 3.5 cm narrower high up** (43.9 cm against 47.4 at the armpits), to make room for the arms. Most of it is under the
pauldrons, but it is a change to something you locked. The boots are 25 cm wide (were 27.7); v5 lies between.

![kneel](m2/14_kneel_to_echo.jpg)

In the kneel his hand is 10 cm from Echo's crystal and the sword 1.42 m from her head, as before.

## Cleanliness

All 42 objects pass: no doubled or loose vertices, no interior or double faces, consistent normals, applied
scale. Most plates have one or two faces with more than four sides where a bevel ends; harmless on a rigid
plate. The plates that never show their inside are open at the back on purpose. From the game's eight directions
that shows on at most 56 of about 7,000 pixels, in the overhead pose.

## What failed

- **One waist plate** cut the belt by 4 cm. Two plates share the bend.
- **All tassets on one hinge**, or hinges behind or below the plate: they cut the belt or the thigh. The
  hinge belongs at the hidden top edge, in front.
- **One fixed share for the tassets**: right when standing, wrong when kneeling. The share now grows with the thigh.
- **Bevels by angle** cost 208-278 triangles a plate instead of 52-116.
- **Every face hard-edged**, to catch more light: looked like a mirror ball and did not help in the dark.
- **Open backs on every plate**: holes showed in the pauldrons, knees and vambraces. Those three are solid.
- **My first two clash measurements were wrong** (8 cm and 7 cm that were not there). I replaced the method before
  using its numbers.
- **The first scarf** had single spikes, the first tassets were thin slats, and the first elbow plates floated.

## Still weak

- Up close the pauldron outline is still slightly angular.
- With the sword overhead, the pauldrons turn far back and cover much of the cape's top.
- The cape touches the pauldrons, hand and grip. It is still the blockout cape.
- The plates are correct but plain. Their rhythm and character need your eye.

## Triangles per piece

| Piece | Each | Piece | Each |
|---|---|---|---|
| Breastplate | 180 | Belt | 204 |
| Flank plate (x2) | 100 | Tasset (x6) | 86 |
| Upper / lower waist plate | 156 / 64 | Front plate, upper / lower | 54 / 40 |
| Back plate | 148 | Greave (x2) | 198 |
| Emblem (x2) | 72 | Knee plate (x2) | 220 |
| Pauldron, upper / lower (x2) | 340 / 236 | Boot / sole (x2) | 126 / 78 |
| Vambrace (x2) | 320 | Instep plate (x4) | 100 |
| Elbow plate (x2) | 126 | Flexible torso / arm / leg | 332 / 118 / 148 |

## Files

- Arabic guide: [guide_ar_m2.md](guide_ar_m2.md), with every coordinate in [guide_ar_m2_numbers.md](guide_ar_m2_numbers.md).
  Its pictures are step renders, not screenshots: Blender runs here without a window.
- Checkpoint: `blender\guardian_v5_m2_armor.blend` in the study folder. Both earlier checkpoints are unchanged
  (checked by fingerprint).
