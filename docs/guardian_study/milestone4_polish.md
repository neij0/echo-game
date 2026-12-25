# Milestone 4: polish round (sword and hands)

**Educational study, never ships.** Everything generated stays in
`C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: waiting for your approval.** Milestone 5 has not been started. One of the two review rounds was used.
"Before" is the approved milestone 4 build. Camera and light are the same in every pair.

## Verdict

The sword finally looks like his: broad, heavy, with a gold star for a guard. The hands lost their paper edges, and the left hand
now takes the grip without passing through anything. Four things to know first:

- **My recommendation: the broad blade (19-20 cm), 3.7 cm thick at the guard and 2.5 at the shoulders, with a 7.5 % gold edge.** This is what
  the checkpoint holds.
- **The sword takes slightly more of his light than before: 16.3 % instead of 15.1.** A thinner edge does not fix that. With the glow switched off
  completely the sword still has 12.0 %. It has to be solved by the materials in milestone 6.
- **My milestone 4 report missed a fault.** During the grip change the left hand also passed through the **right hand**, not only through the
  grip. Both are gone.
- **Echo on his right is still not safe**: the blade passes 7 cm from her when he raises it (8 before). Recorded for milestone 7.

## The sword

![before and after](m4_polish/01_sword_whole.jpg)
![guard, pommel, tip, middle](m4_polish/02_sword_close.jpg)

Beside v5: [the whole sword](../ref/guardian_study_m4p_sword_vs_v5.jpg), [the guard](../ref/guardian_study_m4p_guard_vs_v5.jpg)
(in `docs/ref/`, because they contain the reference).

| | Before | Now |
|---|---|---|
| Blade width: low / middle / shoulders | 15.3 / 15.8 / 16.6 cm | **19.1 / 19.2 / 19.9 cm** |
| Blade thickness: low / middle / shoulders | 2.9 / 2.7 / 2.4 cm | **3.7 / 3.3 / 2.5 cm** |
| Volume of the sword | 3,420 cm³ | 4,040 cm³ (+18 %) |
| Guard, from end to end | 34.4 cm | 31 cm |
| Pommel | 6.5 cm | 8.6 x 7.7 cm |
| Length, grip, places of the hands | | unchanged |

### Width

![widths](m4_polish/03_blade_width.jpg)

| Width | What it does |
|---|---|
| 16.2 cm (the old one with the new shape) | still a normal longsword |
| 17.3 cm (+7 %) | better, but you only notice it side by side |
| **19.1 cm** | **chosen**: the only one that has v5's weight |

I compared blade width with guard width, because perspective does not change that ratio much. v5: about 0.64. Before: 0.45-0.50. With +7 %: 0.56.
Now: 0.62. That is also why the guard became a little shorter.

### Thickness

![thicknesses](m4_polish/04_blade_thickness.jpg)

- **2.5 cm even**: thin as a rapier from the side.
- **3.5 cm even**: heavy, but the same thickness up to the point, so it starts to look like a plank.
- **3.7 to 2.5 cm**: chosen. The weight sits near his hands, and the point looks sharp.
- **Exactly from the edge it is still a line.** You see it in the three-quarter view of the whole figure. No sword avoids that; the guard, about 9.5 cm deep now,
  carries the weight there.

### Shape

- **Fuller and ridge**: a raised ridge runs the whole length, with a hollow on each side. The blade now has four planes that take light differently.
  In flat light the difference is still soft. [In light from the side](m4_polish/06_blade_planes_raking_light.jpg) you see it.
- **Tip**: a curve over the last 27 cm instead of a point cut on.
- **Guard**: a four-pointed star like v5's. The V is its lower point over the blade, and the arms flow out of it. The same star-and-V language as his chest emblem.
- **Pommel**: eight sides, with a crest that rises to a small V in front and behind, like the guard.

**Where it still differs from v5**: v5's star has an upper point that climbs into the hand. Mine is short, because the knuckles need
that space. And v5's polished crest comes from its material, which is milestone 6.

### The gold edge

Same glow strength, exposure, light and camera. Only the width of the band changes.

![close](m4_polish/05_edge_band.jpg)
![eight directions](m4_polish/07_game_edge_band.jpg)

| Ready stance, mean of 8 directions | Share of his pixels | Share of his light (linear) | Worst direction | Pieces the line breaks into |
|---|---|---|---|---|
| Before, 10 % | 6.6 % | 15.1 % | 30 % | 1.3 |
| Before, glow off | 6.6 % | 10.2 % | 25 % | |
| New blade, 10 % | 7.7 % | 17.5 % | 36 % | 1.6 |
| **New blade, 7.5 %** | **7.7 %** | **16.3 %** | **33 %** | **1.4** |
| New blade, 5 % | 7.8 % | 15.2 % | 32 % | **2.8** |
| New blade, 7.5 %, glow off | 7.7 % | 12.0 % | 29 % | |

- **5 % breaks.** In direction 7 the line falls into 9 pieces, in direction 6 into 4. It saves only one point of light.
- **7.5 % stays whole** where 10 % does, and is a little calmer.
- **Direction 0 is dashed in every version**, the old one included: the blade is almost edge-on there and the line is thinner than a pixel. Only a
  minimum size on screen can fix that (milestone 6).
- **Geometry is not the cause of the brightness.** The glow gives about a third of the sword's light. The rest is the gold and the flat of the blade, which
  is already brighter than his body (0.27 against 0.20).
- Width and thickness hardly matter for the light: 14.8 % with the narrow blade, 15.2 with +7 %, 15.8 at 2.5 cm, 16.4 at 3.5.
  [Those rows in the game](m4_polish/08_game_blade_width_thickness.jpg).
- Other stances: relaxed 12.6 -> 13.1 %, two-handed guard 16.4 -> 17.0 %.

**Ready for a glow that grows toward the tip**: the blade's UV runs straight from guard to tip, so in milestone 6 one gradient along it is enough.

## The hands

Only existing vertices moved: still 1,792 triangles.

![open and hanging](m4_polish/09_open_and_relaxed_hand.jpg)
![fist and grip](m4_polish/10_fist_and_grip_hand.jpg)

- **Back plate**: it follows the vault of the hand, and its lower edge follows the knuckles in one line. The points of 11 mm are now swells of 3 mm.
- **Finger plates**: higher along the middle, with the sides pulled back, so the edge is an arc. They are still three flat faces a finger. Really round ones need
  triangles the budget does not have.
- **Thumb base**: fuller by up to 6 mm. The small face crossing in the web of the thumb is gone: 0 crossings in all five hand shapes without a sword.
- **Wrist**: the glove opens into a soft bell that fills the cuff, and its mouth follows 75 % of the forearm's turn. The wrist stays free: the
  poses keep their angles.
- **One thin gap is left**: looking straight at the palm of the reaching hand from the front, a narrow crescent shows inside the cuff.

![pommel rest](m4_polish/13_pommel_rest.jpg)
![one hand](m4_polish/11_grip_one_hand.jpg)
![two hands](m4_polish/12_grip_two_hands.jpg)
![reaching](m4_polish/14_reaching_hand.jpg)

**On the pommel** the index and thumb close round it and the other fingers fall over its side, each with its own curl. His wrist bends 12°, as before.

## Changing the grip

![front](m4_polish/15_grip_change_front.jpg)
![his right side](m4_polish/16_grip_change_side.jpg)

The hand now comes in three steps: it turns early, slides onto the grip open like a C, and closes only after it has arrived. The way back is the same in reverse.

| 42 samples, there and back | Before | Now |
|---|---|---|
| Fingers inside the grip | up to 1.05 cm | **0** |
| Left hand through the right hand | up to 1.2 cm | **0**, never closer than 3.5 cm |
| Left wrist | up to 22° | up to 28° (limit 35°) |
| Left forearm roll | up to 97° | up to 89° |
| Soft sleeve into the side plate, at the same samples | up to 3.9 cm | up to 1.9 cm |

These are samples, not an animation. The final check stays in milestone 7.

## Checked again

All 13 poses, the 13 samples of the swing, the wind-up and the grip change.

| Check | Result |
|---|---|
| Glove and plates inside the sword | **0 mm** in every pose with a grip |
| Nearest point of the closed hand to the grip | 0.8-1.4 mm (approved: 0-1.8) |
| Wrists | at most 30° right, 28° left (limit 35°) |
| Bigger guard, pommel and blade against armour, helmet, antlers | no contact. Only the stand-in cape still touches the blade when he stands relaxed: 1.6 cm (1.7 before) |
| Reaching hand to Echo | unchanged: 3.1 cm to her ear and body, 21 cm to the antennae |
| Blade to Echo on his left, in the swing | 0.64 m beside him, 0.45 m ahead of him |
| Finger plates while the hand closes | the light touch ends at 25 % of the bend, was 60 % |
| Holes from the game camera | hands at most 4 stray pixels, as before |
| Locked parts | 46 of 46 identical, no joint moved |
| Mesh | no doubles, no loose, flipped or open geometry, scale 1 |

**Not better, or slightly worse:**

- **Closed grip**: the end of the thumb presses into the fingertips by 0.5 mm on average, 3.4 mm at the deepest. The depth is as before, at 12 faces instead of 8.
- **Thumb plates**: the base plate grazes its cap by up to about 2.7 mm from 35 % of the bend. It was there before (2.4), and I had not reported it.
- **Stand-in cape** against the fingers of the right hand, relaxed: 0.7 cm (0.1 before). The cape is replaced in milestone 5.
- **Left vambrace through its elbow plate**: up to 0.5 cm in the middle of the grip change. New, because the arm bends more there. For the rig.

[Swing from the side](m4_polish/25_swing_side.jpg), [from the front](m4_polish/26_swing_front.jpg), [poses](m4_polish/29_poses.jpg).

## The whole figure

![beside Echo](m4_polish/17_beside_echo.jpg)
![in the dark, beside Echo](m4_polish/19_game_beside_echo.jpg)

[Alone in the dark](m4_polish/20_game_alone.jpg), [ready and relaxed](m4_polish/18_views.jpg),
[grip change and swing in the dark](m4_polish/21_game_grip_change.jpg).

At game distance you notice the sword and the pommel. The work on the hands only shows in close-ups.

## Triangles

| Part | Before | Now | Budget |
|---|---|---|---|
| Blade / glowing edge | 204 / 120 | 202 / 96 | |
| Guard | 220 | 324 | |
| Pommel | 108 | 196 | |
| Grip | 116 | 116 | |
| **Sword** | 768 | **934** | **950** |
| **Both hands** | 1,792 | **1,792** | **1,800** |
| Whole figure, with the stand-in cape and scarf | 16,246 | 16,412 | |
| Whole figure with cape and scarf on budget | 13,846 | 14,012 | 16,000 |

[Edge loops of the hand](m4_polish/27_edge_loops_hand.jpg), [of the sword](m4_polish/28_edge_loops_sword.jpg).

## What failed

- **A longer guard**, with the old width of the arms: beside it even the broad blade looked narrow.
- **The first new path of the left hand** stretched the arm past its length. The second drove the forearm 6-8 cm into the belt plates.
  It works now because the hand starts later.
- **Rounder finger plates**: the corner of the glove came through. This is as round as they go.
- **A guard edge that followed the grip exactly** looked ragged. It now stands a few millimetres off the leather, like a collar.

## Files

- Checkpoint: `blender\guardian_v5_m4_polish.blend` in the study folder. The seven older ones are unchanged (checked by fingerprint).
- Arabic guide, changed parts only: [guide_ar_m4.md](guide_ar_m4.md), numbers in [guide_ar_m4_numbers.md](guide_ar_m4_numbers.md).
