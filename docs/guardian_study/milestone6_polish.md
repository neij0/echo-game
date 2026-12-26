# Milestone 6, polish round: B Royal Gold, darker

**Educational study, never ships.** Everything generated stays in `C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: approved with option E, "B darker + low edge", the final look of the study.** Milestone 7 is deferred. Summary: [final_summary.md](final_summary.md). Both review rounds were used.
"Before" is the approved B of [milestone 6](milestone6.md). Every comparison is one paused frame: same camera, same light, only his materials change.

## Verdict

He is a dark knight again. The armour is almost as dark as v5, and gold lines, lit bevels and a rim from one side do the reading.

- **I recommend the third version, "B darker + low edge".** Without the low edge his legs and cape disappear in the dark.
- **Shoulders read first in all eight directions**, alone and beside Echo. Before, antlers or head won in two of them when he was alone.
- **The price:** his head stands out less than before, 24 instead of 31 steps alone and 10 instead of 16 beside Echo.
- **The cape beside Echo is still the weakest part.** From its worst direction its outline cannot be made out at all.
- **He is still a little foggy beside Echo, and his materials cannot change that.** It is the water between him and the camera (next section).

![side by side](m6_polish/01_side_by_side_x2.jpg)

At [real game size](m6_polish/02_real_game_size.jpg).

## 1. Why B looked grey

I took one thing away at a time, in the same paused frame beside Echo. Brightness of his plates, 0 to 255; the water behind him is 47:

| B without... | Middle | Dark parts | Light parts | What it means |
|---|---|---|---|---|
| (nothing, B itself) | 56 | 48 | 79 | his dark parts are exactly as bright as the water |
| **his own light** | **45** | **36** | 71 | **the biggest cause in his material**: it filled the dark parts |
| **the rim** | 53 | **45** | 76 | the second: it lit the dark sides as well |
| the plates' colour | 53 | 47 | 66 | small |
| metal reflections | 55 | 48 | 72 | they add contrast, they do not cost any |
| the glow of the gold lines | 56 | 48 | 71 | the same |
| everything: a completely black body | 38 | 33 | 44 | **this grey is not him, it is the fog** |

![diagnosis](m6_polish/00_diagnosis.jpg)

- **The main cause is the Ocean's fog.** It lays 33 to 44 steps of light over even a black body. With the fog off, B's range from dark to light is 96 steps; with it, 31.
- **It is not the colour grade.** Switching the grade off changes at most 1 step, with the fog on or off. **This corrects my milestone 6 report**, which blamed the grade.
- So the way out is not more light. It is **darker dark parts and brighter, narrower light parts**, so that some contrast is left after the fog.

## 2. What changed

| Your point | What I did |
|---|---|
| 2. Darker body | Navy-charcoal plates, more metal. His own light went from 0.165 to 0.05 on the armour and 0.075 on shoulders and chest, and now only touches what faces up |
| 3. Depth | A calculated "openness" darkens the places under the shoulders, between plates, at the waist and in the joints. It keeps at least 18 %, so nothing goes fully black. No triangles added |
| 4. Low edge | A faint cool edge on the outer legs, knees, boot tips, torn hem and the raised diagonal fold. No gold there |
| 5. Rim | Only from the upper left, and only where a plate is open. The other side stays dark |
| 6. Mask | Cool dark navy, also in side light and without light. Its gold tint is gone; the warmth is in the eyes |
| 7. Eyes | Up close 10 % of the halo is left, and the eye itself is a little calmer. From the game camera the halo stays |
| 8. Sword | Up close: stronger glow over the last quarter, and cracks you can see. Both fade out completely before the game's distance |
| 9. Gold line | Its distance to the border now comes from a calculated image instead of one value per point. Even in width, also under the scarf |

![head and gold](m6_polish/05_close_head_gold.jpg)

![sword and cape](m6_polish/06_close_sword_cape.jpg)

More: [the gold line at the neck, enlarged](m6_polish/05b_neck_line.jpg), [mask in dim light](m6_polish/07_mask_dim_light.jpg), [whole figure](m6_polish/04_studio.jpg).

**Beside v5:** [whole figure](../ref/guardian_study_m6p_vs_v5.jpg), [details](../ref/guardian_study_m6p_details_vs_v5.jpg) (in `docs/ref/`, because they contain the reference). Brightness on a pale ground:

| | v5 | Before | **After** |
|---|---|---|---|
| Shoulders | 39 | 93 | **54** |
| Chest | 37 | 57 | **35** |
| Waist and thighs | 43 | 74 | **45** |
| Legs | 49 | 69 | **44** |
| Mask | 42 | 56 | **36** |

Only the shoulders are still lighter than v5. I left them so, because they are what you find him by.

## 3. Measurements

Ocean zone A, mean of eight directions / worst direction. B and C are close to it.

**Difference to the water behind him, counted in both directions** (darker counts as much as brighter), in steps of 255:

| | Alone: before | darker | **+ low edge** | Beside Echo: before | darker | **+ low edge** |
|---|---|---|---|---|---|---|
| Head | 31 / 27 | 24 / 19 | **24 / 19** | 16 / 13 | 10 / 6 | **10 / 6** |
| Shoulders | 33 / 31 | 35 / 31 | **35 / 31** | 16 / 14 | 17 / 15 | **17 / 15** |
| Chest | 22 / 19 | 22 / 2 | **21 / 2** | 15 / 6 | 14 / 4 | **14 / 4** |
| Lower body | 12 / 10 | 7 / 2 | **15 / 11** | 3 / 2 | 4 / 3 | **5 / 2** |
| Cape | 11 / 9 | 3 / 1 | **11 / 3** | 3 / 1 | 3 / 2 | **4 / 2** |
| Antlers | 40 / 40 | 40 / 40 | **40 / 40** | 22 / 20 | 21 / 20 | **22 / 20** |

**How much of his outline you can make out** (share of its pixels that differ clearly from the water):

| | Alone: before | darker | **+ low edge** | Beside Echo: before | darker | **+ low edge** |
|---|---|---|---|---|---|---|
| Lower body | 100 / 100 % | 76 / 59 | **98 / 92** | 73 / 46 % | 67 / 41 | **87 / 63** |
| Cape | 99 / 94 % | 39 / 0 | **82 / 30** | 41 / 4 % | 14 / 0 | **67 / 0** |
| Arms | 100 / 100 % | 78 / 40 | **78 / 40** | 77 / 18 % | 85 / 36 | **80 / 0** |

**Contrast inside him, from dark to light parts:**

| | Alone: before | **After** | Beside Echo: before | **After** |
|---|---|---|---|---|
| Shoulders | 29 to 67 | **19 to 79** | 52 to 88 | **48 to 97** |
| Head | 25 to 54 | **13 to 55** | 50 to 72 | **43 to 70** |
| Lower body | 18 to 27 | **14 to 44** | 46 to 61 | **45 to 66** |

- **Being darker than the water did not become a strength.** Beside Echo the fog lifts even black to 38, against water of 47, so a dark silhouette can win about 9 steps there and no more. His reading still comes from the light parts.
- **The chest has one weak direction**, where he shows it from the side.
- All eight directions: alone in [A](m6_polish/03_eight_directions_alone_A.jpg), [B](m6_polish/03_eight_directions_alone_B.jpg), [C](m6_polish/03_eight_directions_alone_C.jpg); beside her in [A](m6_polish/03_eight_directions_beside_A.jpg), [B](m6_polish/03_eight_directions_beside_B.jpg), [C](m6_polish/03_eight_directions_beside_C.jpg).

## 4. The sword kept its balance

| | Before | After |
|---|---|---|
| Share of his light, alone | 6.5 % / worst 13 % | 6.2 / 13 |
| Share of his light, beside Echo | 7.6 % / worst 18 % | 7.5 / 17 |
| At a glance, against head and shoulders (above 1.0 the sword wins), alone | 0.2-0.8 | **0.1-0.5** |
| The same, beside Echo | 0.2-0.7 | **0.2-0.5** |

**Bright sand and snow barely improved.** On sand the sword still comes first in two of eight directions, by 1.3 and 1.1 (before 1.3 and 1.2). On snow it is now one, by 1.2 (before two, 1.2 and 1.1). Each has one
more direction where it ties. That is dark metal on bright ground, and a darker body does not change it. On the dark backdrops it no longer wins anywhere; before, it did in the caves.

## 5. In motion

60 frames each of turning, camera orbit and moving. Worst of all six tests:

| | Before | After |
|---|---|---|
| Eyes, weakest frame (warmth over the mask) | 68 | **91** |
| Eyes, biggest jump between two frames | 24 | **21** |
| Frames in which an eye goes out | 0 of 360 | 0 of 360 |
| Antlers and sword edge | in one piece | the same |
| Restlessness of single pixels, turning alone | 3.4 | **4.5** |

- **The eyes are steadier than before.**
- **His armour is a little more restless**, by 10 to 35 %. More contrast means each pixel changes more when he turns. It stays below option C (5.4), which was too busy, and below the state before milestone 6 (5.1).

![frames](m6_polish/11_frames_in_motion.jpg)

## 6. Other worlds

![backdrops](m6_polish/08_test_backdrops_dir7.jpg)

Test backdrops, not worlds ([from behind](m6_polish/08_test_backdrops_dir4.jpg)). Colour difference to the ground; about 10 is clear, 20 strong:

| Dark sand | Before | After |
|---|---|---|
| Head | 19 | **15** |
| Shoulders | 25 | 24 |
| Chest | 14 | 16 |
| Lower body (the weakest before) | 9 | **10** |
| Cape | 14 | 16 |

- **Dark sand is still the weakest ground**, and the head lost a little there. Everything stays at 10 or more on average; the chest falls to 6 in its worst direction.
- **On all bright grounds he stands out more than before**, as a dark figure.
- The same "own light" number per world as in milestone 6: 1 / 0.35 / 0.10.

## 7. Darkness rules, states, cost

- **He lights nothing and reveals nothing.** Far from him, one single pixel in five test pictures changed by 3 steps, 0.12 s into a pulse; all others by 2 or less. Right around him the water is 0.6 steps brighter at most on average: the glow of his gold.
- **Sonar:** the depth picture with him and without him is identical, so the pulse does not see him, as before. [Pulse](m6_polish/09_sonar_pulse.jpg).
- **Close Sense:** the near creature shows, the far one does not. [Picture, with his outline through rock](m6_polish/10_close_sense_rock.jpg).
- **Hurt, downed, revive:** all 13 materials return exactly to rest. [Picture](m6_polish/12_states.jpg).
- **Recorded for milestone 7:** at its peak the hurt flash covers him completely in light gold. Judge that in motion. It is in the [plan](plan.md).
- **Cost:** +0.005 ms a frame (0.667 to 0.672 at 1080p on an RX 7800 XT), the same draw calls. One more texture sample on the plates, from one 2048 image.
- **Shape:** 13,846 triangles; every corner and normal in all nine poses is identical to the approved export.

## 8. What went wrong on the way

- **The first darker version made the eyes jump twice as much** (43 instead of 23). The cooler mask took the warmth away that carries an eye when it slips between two pixels. I found it only in the 60 frames, after round 2, and fixed it there.
- **The gold line at the neck was ragged again in my own first fix**, for another reason: under the scarf my image counted the darkest places as empty. Fixed, then every check was run again.
- **"The colour grade flattens him" was wrong** (section 1). Milestone 6's pictures that came out 1.6 times too bright were missing the fog, not the grade.
- **Lit bevels cannot be calmed everywhere.** Doing so halved how well the shoulders read, so only the mask is calmed at game distance.

## Left as it is

- Cape and head beside Echo, the arms' outline beside her (from its worst direction 0 %, before 18 %), dark sand, and the sword on bright ground (above).
- Small dark slits at the boot toes in close-ups. They are in the locked shape.

## Files

- **New checkpoint:** `blender\guardian_v5_m6_polish.blend`: the locked figure untouched, and three copies: B, B darker, B darker + low edge. The node materials are a simple version; the measured ones are the Godot shaders `study_guardian_p*`.
- The eleven earlier checkpoints, all files of milestone 6 and the study's copy of the game are unchanged (checked by fingerprint). No file of the real game was touched.
- **Arabic guide:** only the changed parts, in [guide_ar_m6.md](guide_ar_m6.md), marked "تحديث التلميع"; the new values are section 8 of [guide_ar_m6_numbers.md](guide_ar_m6_numbers.md).

## Your decisions

1. Do you approve this round?
2. Which version: **B darker + low edge (my recommendation)**, or B darker without it?
