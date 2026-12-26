# Milestone 6: materials and readability

**Educational study, never ships.** Everything generated stays in
`C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: approved with B, Royal Gold, as the base.** Next: [its polish round](milestone6_polish.md), approved as the final look, which makes him darker; the pictures and numbers below are from before it. Both review rounds were used.
"Before" is the approved [milestone 5 polish](milestone5_polish.md). Every comparison is one paused frame: same camera, exposure and light, only his materials change.

## Verdict

You can now read his head, shoulders, chest and facing in the dark without Echo, in all eight directions. The sword is no longer what you see first. The world was not made brighter,
and no shape changed.

- **I recommend B, Royal Gold.** The gold line round shoulders and chest shows where he faces, even from behind, and it stays calm when he turns.
- **Beside Echo his cape and lower body are still weak**: 2 to 7 steps of 255 over the water, depending on the option. Close to her light he nearly has the water's own brightness.
- **On bright ground the sword got slightly worse**: it comes first in two or three of eight directions, before in one. A dark blade stands out on sand or snow. That is contrast, not glow, and no
  light of his can fix it.
- **v5 is darker.** Its metal is almost black. Ours is lighter so that it can answer Echo's light at all.

![options](m6/01_options_studio.jpg)

## The three options

| | A, Midnight Steel | **B, Royal Gold (recommended)** | C, Ancient Radiance |
|---|---|---|---|
| Idea | v5 as it is: cool steel, gold that only answers light | Warm: aged gold laid into the borders of shoulders and chest | An old light inside him: fine glowing seams, darker plates between |
| Rim | thin, cool grey | soft, ivory | the strongest, warm white |
| Strongest at | calm in motion, closest to v5 | shoulders and head in the dark, facing | lower body, cape and antlers |
| Weakest at | shoulders and chest are only grey shapes | lower body no better than A | the busiest: many lines, and the most restless when he turns |
| Choose it if | he should stay a plain dark knight | he should look noble and be found at once | he should look like a spirit |

In [game darkness, alone](m6/07_dark_alone_zone_A.jpg):

![alone](m6/07_dark_alone_zone_A.jpg)

And beside Echo:

![beside](m6/08_beside_echo_wide.jpg)

Beside v5: [whole figure](../ref/guardian_study_m6_vs_v5.jpg), [details](../ref/guardian_study_m6_details_vs_v5.jpg) (in `docs/ref/`, because they contain the reference; v5 is a painting
with its own light, and its side view shows his other side).
More: [pale light](m6/02_pale_light.jpg), [head and gold](m6/03_close_head_gold.jpg), [sword and hand](m6/04_close_sword_hand.jpg), [cloth](m6/05_close_cloth.jpg).

## How it works

Four layers. Each has one job:

1. **The material** answers the lights of the world: colour, roughness, metal, worn edges, dark corners.
2. **His own light**: a very faint light from above that exists only on his surface. It gives his forms light and shade in the dark.
3. **The rim**: a soft light on the edges that turn away, mostly from above.
4. **Gold that glows by itself**: eyes, sword edge, cracks, and the trims (B) or seams (C).

**One number per world** sets how much of layers 2 and 3 he needs. The Ocean's fog takes most dark tones away again, so it needs the full amount. A dark backdrop without that fog
needs about a third, a bright one a tenth. The material itself holds no Ocean colour.

## Materials

| Part | How it is set apart | Roughness | Metal |
|---|---|---|---|
| Armour, dark | moderately polished, lighter worn edges, each plate a slightly different tone | 0.54 | 0.55 |
| Shoulder and chest plates | the same metal, a little lighter | 0.50 | 0.55 |
| Mask | the smoothest, calm wide reflection, almost no patches | 0.36 | 0.65 |
| Aged gold | silky, uneven, darker where it turns away (this keeps it off sand and snow) | 0.42 (B 0.36) | 0.85 |
| Scarf | takes light in, soft light round the folds, a trace of sheen | 0.96 | 0 |
| Cape | rougher, long worn streaks, lighter torn hem, drawn from both sides | 1.00 | 0 |
| Glove | dark leather | 0.78 | 0 |
| Grip | wrapped leather, a dark seam at every turn of the strip | 0.88 | 0 |
| Blade | dark forged metal with streaks | 0.52 | 0.70 |
| Edge | gold, stronger towards the tip | 0.40 | 0.80 |

No picture was painted or generated. The masks are calculated from the locked shape. The only image is the blade's 512 x 1024 mask, drawn as straight lines in code.

## Readability, before and after

Steps of 255 over the water exactly behind him. Mean of the eight directions / worst direction. Ocean zone A; zones B and C are within 4 steps.

**Alone in the dark**

| | Before | A | B | C |
|---|---|---|---|---|
| Head | 4 / 2 | 29 / 25 | 31 / 26 | **35 / 32** |
| Shoulders | -1 / -2 | 27 / 26 | **33 / 31** | 26 / 24 |
| Chest | 3 / -2 | 18 / 14 | 22 / 19 | **31 / 24** |
| Lower body | 3 / 0 | 12 / 10 | 12 / 10 | **16 / 11** |
| Cape | 6 / -2 | 11 / 8 | 11 / 9 | **18 / 12** |
| Antlers | 6 / 3 | 35 / 34 | 40 / 40 | **51 / 51** |

**Beside Echo**

| | Before | A | B | C |
|---|---|---|---|---|
| Head | -2 / -5 | 14 / 10 | 16 / 12 | 16 / 13 |
| Shoulders | -7 / -8 | 11 / 10 | **16 / 14** | 13 / 10 |
| Chest | 8 / -9 | 10 / 1 | 15 / 5 | **21 / 5** |
| Lower body | 1 / -2 | 2 / 2 | 3 / 2 | **6 / 3** |
| Cape | 3 / -7 | 2 / -1 | 3 / 0 | **7 / 1** |

A minus means darker than the water. In colour B stands out more than these brightness numbers say: its warm shoulders differ from the blue water twice as much as before.
All zones: alone [B](m6/07_dark_alone_zone_B.jpg), [C](m6/07_dark_alone_zone_C.jpg); beside her [A](m6/07_dark_beside_zone_A.jpg), [B](m6/07_dark_beside_zone_B.jpg), [C](m6/07_dark_beside_zone_C.jpg).

## Sword

**Share and highlights** (zone A, mean / worst direction):

| | Before | A | B | C |
|---|---|---|---|---|
| Share of all his light, alone (your 16.3 %) | 16.0 / 30 % | 6.6 / 14 % | 6.5 / 13 % | **5.9 / 13 %** |
| The same, beside Echo | 10.6 / 23 % | 7.7 / 18 % | 7.6 / 18 % | 7.3 / 17 % |
| Share of the light he adds to the water, alone | 46 / 70 % | 6 / 12 % | 6 / 11 % | **4 / 9 %** |
| Brightest pixels, sword (0-255), alone | 120 | 46 | 50 | 54 |
| Brightest pixels, head / shoulders / chest | 60 / 34 / 35 | 70 / 48 / 44 | 72 / 76 / 58 | 80 / 104 / 102 |

It covers 7.8 % of his pixels, so it now gives slightly less light than its size.

**What the eye takes first.** I blurred the picture to what you catch at a glance and compared the sword with the strongest of head, shoulders and chest. Above 1.0 the sword wins:

| | Before | A | B | C |
|---|---|---|---|---|
| Alone, all directions | 1.5-2.0 | 0.3-0.9 | **0.2-0.8** | 0.3-0.9 |
| Beside Echo | 0.7-1.9 | 0.3-0.7 | **0.2-0.7** | 0.3-0.8 |

- **Worst direction: facing the camera**, 0.8 to 0.9 alone (1.0 for C in zone C). The blade hangs edge-on there and both gold bands meet, so the glow drops by up to two thirds when the flat turns away.
- **Beside Echo the few brightest pixels of the sword still beat those of his upper body by about 10 %** in some rear directions: one in B, two in A. At a glance the shoulders win.
- The edge rises from 16 % of its strength at the guard to full at the tip. The approved 7.5 % band is unchanged. On screen it is never thinner than about two pixels.
- **Cracks**: visible up close, best in C. At game distance you cannot see them. In v5 they are stronger.

## Antlers and mask

![mask](m6/12_mask_dim_light.jpg)

- **Antlers**: alone you could make out 42 % of them, broken into 9 pieces. Now it is 98-100 % in one piece. Their own light is nearly even over each tine, so no thin lit strip is left to break up.
- **Mask**: with light from the side, from behind, or none at all, the two halves have different tones and the ridge reads. Before, one half was black. In C the ridge is softest.

## Frames in motion

![frames](m6/14_frames_turn_alone.jpg)

60 frames each of turning, camera orbit and moving, alone and beside Echo ([orbit](m6/14_frames_orbit_beside.jpg), [moving](m6/14_frames_move_alone.jpg)).

| Turning alone | Before | A | B | C |
|---|---|---|---|---|
| Eyes, weakest frame (warmth over the mask) | 92 | 74 | 69 | 70 |
| Eyes, biggest jump between two frames | 28 | 31 | 23 | 27 |
| Antlers that can be made out | 42 % | 100 % | 100 % | 100 % |
| Restlessness of single pixels | 5.1 | **2.9** | 3.4 | 5.4 |

- **The eyes never go out**, though an eye is only 0 to 5 pixels. They do still vary: by a quarter to a third.
- **The sword's edge** was a dashed line of 10 pieces when he faces you. Now it is one line.
- **No crawling patterns**: they are fixed to his rest shape and fade out before they get smaller than two pixels.
- **C's thin seams flicker a little** at the pixel corners. The game has no anti-aliasing, so every thin line does.

## Five worlds

![backdrops](m6/13_test_backdrops_dir7.jpg)

Simple test backdrops, not worlds ([from behind](m6/13_test_backdrops_dir4.jpg)). Colour difference to the ground; about 10 is clear, 20 strong:

| | Before | A | B | C |
|---|---|---|---|---|
| Gold antlers on bright sand | 22 | **38** | 31 | 31 |
| Gold antlers on bright snow | 26 | **51** | 48 | 46 |
| Gold antlers on bright forest ground | 24 | **31** | 25 | 25 |
| Head on bright sand / bright snow | 66 / 51 | 74 / 67 | 70 / 65 | 71 / 65 |
| Head on dark snow | 13 | 27 | **37** | 35 |
| Head on dark sand | 26 | 17 | 19 | 22 |
| Lower body on dark sand | 24 | 12 | **9, the weakest** | 14 |

- **Gold no longer melts into sand or snow**, because it darkens towards its contour. The V emblem is the least safe: small and flat.
- **Sword on bright ground**: it wins in two directions with 1.0-1.3 and ties in a third. Before it won in one, with 1.3-1.4.
- **Sword on dark ground**: it wins almost only when he faces the camera, by 1.1-1.2 (A on snow, there also from one rear side; B in caves; C everywhere). Before it reached 1.8, on snow in six directions.
- **Dark sand is the one place where his lower body and head lost contrast.** The old blue rim stood out there, and blue is not his colour.
- [Neutral, warm and cool light](m6/06_neutral_warm_cool.jpg): under strong warm light gold and steel come closer together. B and C stay clear through their lines.

## Darkness rules

- **He lights nothing.** Compared with a body that gives no light, no pixel further than 20 away changes by more than 2 steps. The ring round him changes by 0.6 on average, which is the glow of the picture itself
  (before: up to 0.35). Echo's picture does not change either.
- **Sonar**: the pulse does not see him, exactly as before. Without him and with him the depth picture is identical in every option. [Pulse on and off](m6/09_sonar_pulse.jpg).
- **Close Sense**: a near creature shows, a far one does not, the same in all options. [Picture](m6/10_close_sense.jpg).
- **His outline through rock** is unchanged. [Picture](m6/11_through_rock.jpg).
- **No cyan on him.** The old blue rim is gone.

## States

![states](m6/15_states.jpg)

Hurt flash, downed, revive and back: the flash covers him completely and ends on exactly 0. All 13 materials return to their values. Downed, his own light falls to a quarter, so he almost
goes dark and the revive ring leads.

## Eye expressions, stills only

![eyes](m6/16_eye_expressions.jpg)

The eyes can soften, narrow and dim with three numbers and no new shape. **At game distance only soft and dim can be told from rest.** Narrow is for close-ups.

## Cost

| 1080p, RX 7800 XT, him alone | GPU a frame | Draw calls |
|---|---|---|
| Without him | 0.601 ms | 80 |
| Before | 0.694 | 194 |
| A / B / C | 0.701 / 0.704 / 0.700 | 192 |

- **+0.01 ms, within the noise of the measurement.** On a 2018 card it will be more, which I cannot measure here.
- The same passes as before: one for the surface, one for the outline through rock. One extra texture sample, only on the blade. 13 materials instead of 56.
- **Triangles: 13,846, unchanged.** Every corner and normal is identical to the approved export.

## What failed

- **My measurement flattered him.** A helper picture switched the Ocean's fog and colour grade off, and they did not come back (the missing fog made the difference; I first blamed the grade). Seven of eight directions were 1.6 times too bright. I found it late and measured everything again. A check
  now stops this.
- **His own light, tuned in the Ocean, was far too strong everywhere else.** That is where the number per world comes from.
- **Trims by "worn edge" flooded whole shoulder plates.** They follow the real distance to the plate's border now.
- **The eyes went out** for single frames when they slipped between two pixels. The mask beside them carries a small part of the light now. This fix came after round 2.
- **The first C looked like B.** It became dark plates with light only in the seams.
- **The blade filled with gold** when seen edge-on, and the first correction used the wrong axis.
- **The armour was silver**, the helmet's top burnt out in backlight, the eyes looked cream.

## Left as it is

- B's gold line gets ragged where the shoulder plate meets the neck, up close. The mask has one value per point, and there are few points there. A painted texture would be cleaner.
- Small dark slits at the boot toes in close-ups. They are in the locked shape, also before.
- Cracks at game distance, and cape and lower body beside Echo (above).

## For the real game, later

Nothing was changed there. If you want this look on your own Guardian, these are separate decisions:

1. an extra shader for his body (this replaces the cloth shader noted in milestone 5; it covers cloth too);
2. one "own light" number in each world's settings;
3. masks: painted by you, or calculated.

## Files

- Checkpoint: `blender\guardian_v5_m6_materials.blend` in the study folder: the locked figure untouched, and three copies wearing A, B and C with simple node materials. The measured materials are the Godot
  shaders `godot\shaders\study_guardian*`. The ten earlier checkpoints and the study's copy of the game files are unchanged (checked by fingerprint).
- Arabic guide: [guide_ar_m6.md](guide_ar_m6.md), all values in [guide_ar_m6_numbers.md](guide_ar_m6_numbers.md).

## Your decisions

1. Do you approve milestone 6?
2. Which look: A, **B (my recommendation)** or C?
