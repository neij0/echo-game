# Milestone 5: cape, final scarf, boots

**Educational study, never ships.** Everything generated stays in
`C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: boots A, the cape's length and the two-sided cape are approved; B and C stay documented as alternatives.** Cape and scarf were reworked after this report:
[milestone5_polish.md](milestone5_polish.md). The text below is the original report. Both review rounds were used.
"Before" is the approved milestone 4 polish. Camera and light are the same in every pair.

## Verdict

He has a worn, heavy cape, a scarf that really lies on his shoulders, and feet that no longer look like rocks. All of it fits the budget: **13,954
triangles, 1,800 in reserve untouched**.

- **Boots: I recommend A.** It is the one on him now. The original, B and C wait in hidden collections of the checkpoint.
- **The cape is one layer drawn from both sides, with its tears cut as real geometry.** That needs a small second shader if the final
  Guardian ever does the same. Nothing in the game was changed.
- **From tip to tip the cape is about 25 cm wider at the hem than v5's.** That is the "wider and heavier" you asked for, but it is a departure. Tell me if you want it narrower.
- **From behind, in the dark, his lower body is still barely brighter than the water**, as before. Folds do not fix that. It is material work, milestone 6.
- **Standing very close, the cape touches Echo**: at 60 cm in most directions. For the rig, milestone 7.

![before and after](m5/01_views.jpg)

Beside v5: [the whole figure and silhouettes](../ref/guardian_study_m5_vs_v5.jpg), [cape, scarf and boots close](../ref/guardian_study_m5_details_vs_v5.jpg)
(in `docs/ref/`, because they contain the reference).

## The boots: your pick

![close](m5/11_boots.jpg)
![underneath](m5/12_boots_under.jpg)
![whole figure](m5/13_boots_full.jpg)

**Why they looked like rocks.** Mostly not the width:

- the sole stood out like a slab, 0.8 to 1.3 cm at the toe;
- the widest part ran along the whole middle of the foot, so there was no waist;
- the toe was a round lump, and the underside one flat plate without a heel.

All three new versions fix these: the sole stands out 3 mm, the toe has flat planes, there is a heel step and an arch of 1.7 cm, and the ankle is slimmer.
They differ only in width and height.

| cm | Original | **A** | B | C |
|---|---|---|---|---|
| Sole, widest | 23.9 | **21.7 (-9 %)** | 20.6 (-14 %) | 23.8 |
| Upper, widest | 22.5 | **21.1** | 20.1 | 23.3 |
| Sole at its waist | 22.5 | **19.6** | 19.2 | 20.5 |
| Height near the toe / middle / instep | 9.0 / 12.2 / 15.6 | **7.9 / 10.2 / 13.5** | 7.4 / 9.5 / 12.7 | 8.6 / 11.2 / 14.6 |
| Length | 41.4 | **41.4** | 41.4 | 41.4 |
| Triangles, both | 620 | **640** | 640 | 640 |

- **A, recommended**: the foot reads as an armoured boot, and still carries his shoulders and the new cape.
- **B**: more elegant close up, but from the front the legs start to stand on points under that upper body.
- **C**: proves that shape matters more than size. It is much better than the original, yet still the heaviest of the three.
- **At game distance** A, B and C are hard to tell apart. Choose by the close pictures.

Ankle, heel, stance and leg are where they were. In the kneel and when downed the boot no longer comes through its instep plate by more than 2 mm; boot against
greave when downed is 0.4 cm (0.8 before).
[Side and game camera](m5/14_boots_full_side_game.jpg), [the ankle from inside](m5/25_boots_transition.jpg), [in the dark, eight directions](m5/24_game_boots.jpg).

## The technical decision: the inside of the cape

The game's character shader draws front faces only, and keeps every character out of the depth picture that the sonar ripple and the "seen through rock" outline
read. So I tried five ways in the study copy of the real game, with the stand-in cape, before modelling anything.

![five ways](m5/26_two_sided_test.jpg)

Columns: from the front and from behind with the cape painted pink, from behind as it looks, the depth picture (must stay empty), during a pulse.

| Way | Inside visible | Sonar and outline rule | Triangles of that cape |
|---|---|---|---|
| 1. The game's shader, one layer | **No**: 67 of 634 pixels left from the front | kept | 1,040 |
| 2. Solidify | Yes | kept | **2,292** |
| **3. One layer, both sides drawn** | **Yes** | **kept** | **1,040** |
| 4. Tears by alpha scissor | Yes | **Broken**: the cape enters the depth picture, and his gold outline shines through his own cape | no extra |
| 5. Tears by `discard`, ALPHA still 1 | Yes | kept | no extra |

**Chosen: 3, with the tears as real geometry.** The shader is the game's own surface plus one word (`cull_disabled`), and it exists only in the study.
Way 5 also works, but it needs a texture, and I expect cut-outs a few pixels wide to shimmer in motion (not tested). Solidify alone would have eaten more than the whole cloth budget.

## The cape

![worn](m5/05_cape_worn.jpg)
![alone, outside and inside](m5/06_cape_alone.jpg)

- **Two layers.** The upper one falls from under the back plate and ends torn between knee and thigh, with one tear running up to the hip. The second starts at the hip,
  1.6 cm further in, and carries the long strips. Where the upper one is torn you see the second one, so it looks thick without being thick.
- **Folds**: five big ones, none alike, running slightly diagonally, plus small ones.
- **Tears**: 22 strips. Points, blunt torn ends and curved rags, each with its own width, depth and direction. Two faces are torn out of the second layer.
- **Longest strips end 12 cm above the floor**, at the ankle. Nothing drags when he stands.
- **Width at the hem 1.37 m**; the stand-in had about 1.05, v5 about 1.11 (measured from the drawing). The front edges turn outwards so their rags are seen flat from the front.

![silhouettes](m5/02_silhouettes.jpg)

**Where it still differs from v5**: v5's strips are thinner and curl like flames. Mine are larger and more angular; finer ones cost triangles and vanish at game
size. One strip on his right is still a needle from the front. Looking into the empty cape you see the straight upper edge of the second layer; his body hides it.

## The scarf

![worn](m5/07_scarf.jpg)
![from above](m5/08_scarf_top.jpg)

- **One surface folded three times, plus one fold laid across the front**, from high on his right to low on his left.
- The three folds have different heights and thicknesses all the way round, and two of them run into each other in places. No nested Vs.
- It lies on the breastplate and out on both pauldrons. **The gap between scarf, pauldrons and back plate is closed.**
- **The dark hole behind his head is now a narrow crescent of neck.** It opens a little when he turns 60° and looks down.
- The lowest point is only slightly on his left. Lower than that covers the gold V.

**Not as good as v5 yet**: v5 has more and thinner folds. From straight behind at eye level mine still looks calm; the depth shows from the game camera.
On both shoulders its edge ends in a corner that stands out a little against the sky.

![head turns](m5/10_head_turns.jpg)

| Test | Before | Now |
|---|---|---|
| Scarf through the helmet, worst head turn (60° with 25° down) | 1.3 cm | **0.6 cm** |
| The 11 other head turns, nods and 40° up | not listed | **0** |
| Overhead, head 45° left or right: scarf and plates | | 0.4 cm |

Mask, chin and gold V stay clear in all of them.

**It is not free of charge.** In these poses the scarf gives way like cloth: 3 cm when he stands, 6-9 in a stride, 10 in guard, 15-19 in the swing, 21-23 overhead,
bent, kneeling and downed. A stiff scarf would cut. The rig must do this with bones.

## Clearance

![poses](m5/15_poses_a.jpg)
![poses](m5/16_poses_b.jpg)

17 poses and 41 samples between them (head turns, the whole swing, raising the sword, grip change). Cuts you could see from outside:

| Where | cm |
|---|---|
| Legs, boots, sword against the cape | **0 in every pose** |
| Start of the swing: scarf and right pauldron | 0.8 |
| Left stride: cape and left hand | 0.8 |
| Downed: cape and helmet | 0.8 |
| Overhead: scarf with right pauldron / breastplate | 0.4 / 0.3 |
| **Turning with the left arm thrown far back** | **9.4: cape and upper arm** |

- The stand-in cape cut up to 5.2 cm. That is solved, except for the last row.
- **The last row is a limit, not a pose he needs**: arm 26° back plus the body twisted 44°. [Picture](m5/19_limit_arm_back.jpg). A normal turn is clear.
- **Cuts under the plates**, hidden from outside: cape inside the right pauldron 3.1 cm overhead and when downed (a few rag tips show from below in front),
  cape and left elbow plate 1.7 in the stride. By the strictest count the scarf also sits up to 7.8 cm inside the raised shoulder overhead.
- **The sleeve is unchanged**, because the armour is locked: up to 2.3 cm into the side plate and 1.8 into the breastplate at the poses, 2.6 between them. Recorded.

**Echo**

![revive](m5/17_revive_kneel.jpg)

- Revive kneel: the cape stays **28.8 cm** away from her.
- Beside or behind him at 1.1 m: 23-66 cm. At 0.8 m: 0-38 cm, touching diagonally behind his left in the ready stance and overhead.
- **At 0.6 m, the closest the two can stand, it touches her in most directions.** The rig needs a collider for her.

These are still poses. Real cloth in motion is milestone 7.

## In the game's darkness

![alone](m5/22_game_alone.jpg)
![beside Echo](m5/23_game_beside.jpg)

**How much he hides** (share of her or of a creature behind him, seen from the game camera; facing the camera / sideways / away):

| | Before | Now |
|---|---|---|
| Echo at 0.6 m | 82 / 74 / 73 % | 82 / 74 / 73 % |
| Echo at 0.9 m | 57 / 63 / 57 % | 59 / 64 / 58 % |
| Echo at 1.4 m | 13 / 19 / 13 % | 15 / 19 / 13 % |
| Creature at 0.9 m | 98 / 80 / 96 % | 99 / 83 / 96 % |
| Creature at 1.4 m | 72 / 62 / 69 % | 74 / 64 / 71 % |
| Creature at 2.0 m | 16 / 18 / 13 % | 18 / 18 / 14 % |

**The new cape adds 0 to 3 points.** His body was always the cause, not the cape.

**Readability**: from the front and the sides the legs stay two separate legs in front of the cape. From behind the torn edge breaks the old bell shape. But measured, the
lower body stands out from the dark by only 1 to 6 steps of 255, as before (1 to 7), and the folds inside it are no stronger. From behind it is a shape you sense
rather than see. [Black silhouettes from the game camera](m5/03_silhouettes_game.jpg), [poses in the dark](m5/27_game_poses.jpg).

## How the cloth should move later (plan only)

| | Cape | Scarf |
|---|---|---|
| Bones | **7 chains of 5**, `Cape1_1` to `Cape7_5`, at columns 0, 4, 8, 12, 16, 20, 24 | **8 single bones** round the neck, every 45° |
| Fixed part | above 1.50 m, on the chest | the inner edge, on the neck |
| Joints at | 1.50 / 1.22 / 0.95 / 0.68 / 0.42 m, tip 0.14 | outer fold |
| Moved by | `SpringBoneSimulator3D`: stiff at the top, soft at the hem | first by shares of head and pauldrons, then a small stiff spring |
| Colliders | capsules on thighs, shins, upper arms and back, plus one for Echo, plus the floor | helmet and the two pauldrons |
| Limits to start from | 25° a joint at the top, 40° at the hem; the two edge chains never forward past the arms | 23 cm upwards, 4 cm sideways |

- Both layers follow the same chains, so the second can never swing through the first.
- Spring chains know nothing of each other. Every vertex must share its weight between two neighbouring chains, or the cape opens like a fan.
- v5's scarf has no loose ends, so mine has none, and there is nothing to swing there. If you want ends later, two chains of 3 are enough.
- **43 bones.** Echo has more in her soft parts, so this is not unusual.
- Limits per joint have to be checked in Godot first. If the simulator does not offer them, colliders and stiffness must do it.

## Triangles

| Part | Before | Now | Budget |
|---|---|---|---|
| Cape | stand-in | **716** | |
| Scarf | stand-in | **806** | |
| **Cape + scarf** | 4,000 | **1,522** | **1,600** |
| **Legs + feet** | 1,956 (counted again: right) | **1,976** | **2,000** |
| Head and antlers | 2,422 | 2,422 | 2,600 |
| Chest, shoulders, arms, hips, neck | 5,308 | 5,308 | |
| Hands / sword | 1,792 / 934 | 1,792 / 934 | 1,800 / 950 |
| **Whole figure** | 16,412 | **13,954** | **14,200 + 1,800 reserve** |

The boots took 20 from their own 44 spare. Nothing was borrowed from the cloth.

[Edge loops of the cloth](m5/20_wire_cloth.jpg), [of the boot](m5/21_wire_boot.jpg).

**Clean**: no doubles, loose, flipped or double faces, nothing non-manifold, scale 1. 45 locked parts are identical and no joint moved.

## What failed

- **Pushing only the corner points of the cloth off the armour**: the points were clear, but the faces between them still cut. The check now looks at twelve places
  on every triangle.
- **The cape swung the wrong way** in the first turning pose, into the turn instead of behind it.
- **The first strides put his feet up to 5 cm under the floor.** They stand on it now.
- **A white crack** showed behind the front fold on his left shoulder. The fold's hidden edge now goes deeper.
- **Thin rags on the front edge** were seen edge-on and vanished. They are blunter now and turn outwards.
- **The first boots were 7 mm too short** and the instep plate too close; both showed only in the kneel and the side view.
- **The cape was inside out until the very end.** All its faces pointed at his back. Drawn from both sides it looks right, and my clean-up check only compares
  neighbouring faces, so it said "clean". A mask picture from the game gave it away. It is turned now, and the check looks for this too. I ran the tests again: same numbers, and the comparison pictures match pixel for pixel.
- **An old number was partly wrong**: the 3-7 cm of scarf in pauldrons in earlier reports counted cloth as a solid body. The table above counts what can be seen.

## Files

- Checkpoint: `blender\guardian_v5_m5_cape_scarf_boots.blend` in the study folder, with the hidden collections `Boots_original`, `Boots_B` and `Boots_C`.
  The eight older ones are unchanged (checked by fingerprint).
- Arabic guide: [guide_ar_m5.md](guide_ar_m5.md), numbers in [guide_ar_m5_numbers.md](guide_ar_m5_numbers.md).
