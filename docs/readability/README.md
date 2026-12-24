# Readability pass (2026-12-24)

The real game, Ocean level 1-1, zones active, the game's own darkness, 1920 x 1080. `before/` is
commit `0e4edf9`, `after/` is this pass: the same tool, seed, positions and frames in both.
Sheets read left to right, top to bottom. All numbers: `measurements.txt`.
Tool: `tools/readability.tscn` (see its header).

| | before | after |
|---|---|---|
| Pulse: picture round the Echo burnt white, worst frame (A / B / C) | 50 / 52 / 50 % | 0 / 0 / 0 % |
| Pulse: frames with more than 5 % burnt | 10 | 0 |
| Three kills in one pulse: burnt round the Guardian, worst frame | 29 % | 0 % |
| Close sense, body / ground in A (baseline 17.6 / 4.7) | 17.2 / 4.9 | 17.6 / 5.0 |
| Close sense in B (baseline 17.7 / 4.6) | 14.3 / 3.4 | 17.8 / 3.6 |
| Close sense in C (baseline 17.9 / 4.7) | 17.7 / 4.6 | 17.7 / 4.7 |
| Creature behind rock during a pulse in A (baseline 0.0) | 0.5 | 0.0 |
| Echo in the dark: limbs against the water, from behind (A / B / C) | 31 / 34 / 30 | 53 / 60 / 55 |
| ... from the side | 53 / 57 / 53 | 65 / 68 / 63 |
| ... from the front | 68 / 78 / 73 | 75 / 84 / 78 |
| Downed: lowest point of the body over a whole Idle | -8.3 to -3.8 cm | +0.9 cm |

Brightness is 0-255 on screen.

## What changed
1. **Pulse** (`pulse_*.jpg`): a ring of light closes on the chest crystal (0.07 s), a small glint,
   then a thin translucent cyan shell on the real sonar front. Drawn behind every character.
   Reach, speed, timing and reveal are untouched. **Kill burst** (`combat_*`, `stress_3_*`): a thin
   gold ring on the floor and rising embers.
2. **Close sense** (`sense_*.jpg`, baseline left, active right). About 88 % of what is measured on a
   sensed creature is the glow of its eyes, not its body: light on the body did nothing (x3 gave
   +0.1), so the loss is made up on the eyes (B +4 %, A +0.5 %, C nothing). Nothing else gets
   brighter. An Exposed creature still differs by its ring and red outline. Creatures in the open
   dark and behind rock are at or below the baseline in every zone (0.0-0.1; the one in the open
   in C 0.7-1.0 in both, a lit spot of that room).
3. **Hurt flash** (`hurt_*.jpg`): 0.05 s full, 0.12 s fade, on the body that was hit only.
4. **Edge light** (`dark_echo_alone.jpg`, x3).
5. **Downed** (`down_*`, `up_*`, `lying_*_side`): the fall and the rise move as before (largest
   change of speed per frame 4.3-4.7 cm, before 4.7-5.1); her position moves 0.

## Stress cases (`after/stress_*.jpg`)
Hurt inside her own pulse; the Guardian attacking while hit (the knockback carries him out of
reach, so that combo kills nothing, before and after); three kills in one pulse; both hurt during a
zone change; downed in a flash, then revived; ten hits in a row on both during a pulse. After each:
every shader value of both bodies equal to before it, no pulse effect left.

## Cost (RX 7800 XT, vsync off, average of two alternating runs)
| | before | after |
|---|---|---|
| quiet | 1.47 ms | 1.48 ms |
| a pulse every 0.5 s | 1.59 ms (GPU 0.85) | 1.66 ms (GPU 0.87) |
| a pulse + 4 kills every 0.5 s | 1.93 ms (GPU 0.87) | 1.70 ms (GPU 0.89) |

The single worst frame with pulses: 6.1 ms before, 8.5 ms after.

## Limits
- From Swim she lies with her feet up to 10 cm above the floor for about 10 frames while her legs
  come down into the Idle (as before this pass); they then rest on it.
- Measured on one fast GPU; the 2018 mid-range target was not measured here.
- During a pulse, a sensed (Exposed) creature in B is still 7 % darker than the baseline (28.3
  against 30.5; before 25.9): that is the approved grade on its body.
