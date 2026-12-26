# Guardian v5 study: milestone 1 (proportions and blockout)

**Educational study. It must never ship.** No mesh, texture, rig, scene or script from it may enter the
game. The files are in `C:\Users\NEIJ0\echo-studies\guardian_v5\`, outside the repository. Your own
Guardian is modelled by hand, with these as notes.

- The whole plan, 7 milestones: [plan.md](plan.md)
- The Arabic guide for doing milestone 1 by hand: [guide_ar_m1.md](guide_ar_m1.md)
- Beside v5: [comparison](../ref/guardian_study_v5_compare.jpg), [outline overlay](../ref/guardian_study_overlay.jpg)
  (in `docs/ref/`, because they contain the reference picture)

**Status: milestone 1 is approved, with its refinement round ([refinement.md](refinement.md)). Milestone 2, the
armour, is approved in its refined version: [milestone2_refinement.md](milestone2_refinement.md), Arabic guide
[guide_ar_m2_refined.md](guide_ar_m2_refined.md) (the first version: [milestone2.md](milestone2.md),
[guide_ar_m2.md](guide_ar_m2.md)). Milestone 3, head and antlers, is approved with eyes C and 1.5 cm
tips: [milestone3.md](milestone3.md), Arabic guide [guide_ar_m3.md](guide_ar_m3.md). Milestone 4, hands and sword, is approved
with its polish round: [milestone4_polish.md](milestone4_polish.md) (the version before it: [milestone4.md](milestone4.md)), Arabic guide
[guide_ar_m4.md](guide_ar_m4.md). Milestone 5, cape, scarf and boots ([milestone5.md](milestone5.md)): boots A are
approved, and so is the polish round of cape and scarf with the 121 cm hem: [milestone5_polish.md](milestone5_polish.md), Arabic guide [guide_ar_m5.md](guide_ar_m5.md). All shapes are locked. Milestone 6,
materials and readability, is approved with B, Royal Gold: [milestone6.md](milestone6.md), Arabic guide [guide_ar_m6.md](guide_ar_m6.md). Its polish round is approved with option E (B darker + low edge), the final look:
[milestone6_polish.md](milestone6_polish.md). Milestone 7 is deferred. The study is closed: [final_summary.md](final_summary.md).**

Everything below is the original report, kept as it was. The Arabic guide now builds the refined version.

## Verdict

The proportions work. From the game camera the shoulders, cape and sword read at once, alone and next
to Echo, and he feels like a heavy protector beside her. Two things are weak at game size: **the head
sinks into the scarf**, and **the antler tips are too thin**.

![views](m1/02_views_ready.jpg)
![game camera, before and after](m1/16_game_capsule_vs_blockout.jpg)

## Your decisions

| # | Question | My recommendation | Picture |
|---|---|---|---|
| 1 | Size next to Echo: 1.5x, 1.7x or 1.9x? | **1.7x**. 1.5x loses the giant; 1.9x crowds Echo | [05](m1/05_scale_options.jpg) |
| 2 | Antlers: v5 size or +10 %? | **+10 %**. Reads better and hides only 1-2 % more | [14](m1/14_antlers.jpg) |
| 3 | Head: v5 size or +12 %? | **+12 %**. A change to v5, so it is not applied; only shown | [15](m1/15_head_option.jpg) |
| 4 | Arms about 17 % slimmer than v5? | **Yes**. This one is applied: "broad but noble" | [comparison](../ref/guardian_study_v5_compare.jpg) |
| 5 | A longsword: carried in one hand, swung with two? | **Yes**. The grip fits both hands | [09](m1/09_poses_sword.jpg) |

## Size

| Measured | Metres |
|---|---|
| Echo, sole to skull, no crown or antennae, at her 1.30 | 1.191 |
| Guardian, sole to helmet top | **2.02 = 1.70 x Echo** |
| Guardian with antlers | 2.33 |
| Across the pauldrons / hem of the cape / antlers | 1.05 / 1.06 / 0.64 |
| Helmet width | 0.20 (about 15 pixels at 1080p) |
| Sword, whole / blade | 1.35 / 0.97 |

On screen he looks about **1.4x** her height, not 1.7x: she floats 20 cm up with her toes pointed.

![scale](m1/04_beside_echo.jpg)

## Against v5

Outline overlap with v5: front 86 %, side 88 %, back 83 %.

Intentional differences:
- Arms about 17 % slimmer.
- Antlers 10 % larger (as you asked).

Simplifications, not design changes: the cape falls straighter with a plainer hem, the boots are blocky,
there is no gold emblem on chest and back, and the plates have no edges yet. The greaves also came out a
little slimmer than v5.

## Silhouette test

| Part | Reads? |
|---|---|
| Shoulders | Yes, in all 8 directions |
| Sword | Yes in 6 of 8; facing away he covers it or it shortens to a stub |
| Cape | Yes from behind and the side; facing the camera only its edges show |
| Antlers | Yes as a shape. In two diagonal directions one antler turns edge-on into a single spike |
| Head | **Weak**: from the front it merges with the scarf |
| Identity beside Echo | Yes. Heavy and wide against small and winged; no confusion possible |

![game camera silhouettes](m1/07_silhouettes_game_camera.jpg)
![with Echo](m1/08_silhouettes_with_echo.jpg)

In the real darkness ([directions](m1/17_game_directions.jpg), [zones A / B / C](m1/18_game_zones.jpg),
[actions](m1/19_game_actions.jpg)) the gold sword edge carries him. Away from Echo's light his body
nearly disappears, which suits "tall, dark and almost blind", but the antlers need thicker tips.

## Collision and gameplay (nothing changed)

![collision](m1/12_collision.jpg)

| Mismatch | Numbers |
|---|---|
| He is wider than his capsule | 1.05 m drawn, 0.64 m solid: about 20 cm of arm and pauldron a side can enter walls |
| He is taller than his capsule | the capsule ends at 1.60 m, the helmet at 2.02 m, the antlers at 2.33 m |
| Echo is taller than hers | the capsule ends at 1.0 m, her head at 1.45 m |
| **He hides more than the capsule does** | a creature 1.4 m behind him: **68 % hidden, today 30 %**. Echo there: 12 %, today 3 %. From 2.6 m on: nothing |
| The blade is shorter than the finisher | the finisher hits to 1.64 m, the drawn blade ends at 1.54 m |
| The blade is longer than the quick hit | the quick hit reaches 1.24 m, so quick poses must not stretch fully |

The antlers alone hide at most 12 % of Echo and 8 % of a creature. The body does the hiding, so smaller
antlers would not help. Doorways are 7.2 m wide, so he fits easily.

![reach](m1/13_blade_reach.jpg)

White ring = quick hit, yellow = finisher, red = his collision.

## Movement test

![sword poses](m1/09_poses_sword.jpg)
![body poses](m1/10_poses_body.jpg)

| Pose | Works? | What it needs |
|---|---|---|
| Two-handed guard | Nearly | gauntlets 1.7 cm inside the chest; a narrower chest or longer upper arms |
| Sword overhead | Yes | arms almost straight (97-100 %); blade clears the antlers by 14-27 cm |
| Swing end | Yes | right wrist bent 29° |
| Torso turn | Yes | belt touches the chest by 0.7 cm |
| Bend to Echo | Yes | arm 97 % stretched |
| Kneel to revive | Nearly | tassets 4.5 cm inside the thighs; his hand stops about 2 cm short of her; back boot pokes through the cape |
| Downed | Nearly | right wrist bent 47°; feet 2.4 cm into the cape |
| Ready | Nearly | right wrist bent 48°: hold the sword lower or turn the forearm |

In every pose the pauldrons are 6-8 cm inside the chest and 3-4 cm inside the scarf. Milestone 2 has to
make that room. The antlers never touch the pauldrons (at least 21 cm apart).

![kneeling](m1/11_kneel_to_echo.jpg)

## Mesh

- Blockout: **8,832 triangles in 40 parts**. No doubled vertices, loose vertices or bad edges.
- N-gons are only the flat end caps, hidden inside other parts. Fine for a blockout, not for the final.
- The final budget of 16,000 is untouched: the blockout is a measuring tool, not a start for the mesh.
  Two of its parts are too heavy to copy: antlers 1,424 (budget 1,200) and cape + scarf 3,252 (budget 1,600).

![wireframe](m1/03_wireframe.jpg)
![joint loops](m1/steps/joint_loops.jpg)

One loop at a joint (1) collapses, two (2) cut the corner, three (3) keep the thickness, five (4) make
it round. Use three in the game version, five only if a joint still pinches.

## What failed or stays weak

- **Tassets fixed to the hips** went 9 cm into the thighs when kneeling. Following 55 % of the thigh halves it.
- **Pauldrons following less than 70 % of the arm** were cut by the upper arm.
- **A cape with only gravity** collapsed into a column. It needs a weak pull back to its own flared shape.
- **The first version** had ball-like pauldrons, a tyre-like scarf and boots floating 2 cm.
- **I cannot design like a sculptor.** The masses are correct, but the character of the mask, the rhythm
  of the plates and the way the cape is torn need your eye.
- The poses are stiff single frames, not animation. Weight and timing are untested.
- The construction pictures are renders, not screenshots of Blender's interface, because Blender runs
  here without a window. The guide names every menu instead.

## For later (not part of this milestone)

- The collision, reach and hiding mismatches above are gameplay decisions for when the real model goes in.
