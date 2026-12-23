# Ocean world look-dev: Current, A, B, C

Goal: "Darkness creates curiosity; the sonar rewards it with beauty."
**Nothing here is active.** The game still shows the current look; the presets wait for a choice.

## Look at them

- **Live**: open `tools/lookdev_room.tscn` (F6). **V** = next look (Current, A, B, C),
  **Z** = the two-zone demo, **X** = vignette + grain. Then the usual level-test keys.
- **Sheets** (the four looks in one picture): `sheets/`. **Full size**: `full/<shot>_<look>.jpg`.
- **Motion**: `sheets/23_motion_strip.jpg` (two rows per look: Current, A, B, C). The four
  videos are in `motion/` on this machine only (about 19-22 MB each, not in git).
- **In the game**: the `Atmosphere` node in `scenes/game.tscn`: set `look`, or fill `zones`.
  Both empty = the current look.

Every matched shot is **one paused frame** shown in each look in turn, so seed, positions,
camera, animation, enemies and the moment of the pulse are identical (seed 4242, 1920 x 1080,
brightness 100 %).

## The presets

### A Deep Calm
- **Emotion**: peaceful, dreamlike, alone but not threatened.
- **Distinctive**: the water itself lights up. A soft teal veil hangs where the pulse passed and
  lingers.
- **Darkness / sonar**: hidden ground slightly darker than now. The longest and softest reward.
- **Readability**: closest to now. A creature sensed by the Guardian 21.8 (now 22.2); one
  revealed by a pulse 20.2 (now 18.3).
- **Weaknesses**: the mildest change in the dark. The veil lifts the ground during a pulse
  and softens contrast a little. It drifts slightly past rock edges (see Visibility).
- **Suits**: open water, first rooms, calm rooms after a fight.

### B Cinematic Abyss
- **Emotion**: depth, weight, threat.
- **Distinctive**: rich navy and a bright crest; the mist flashes with the front and is gone.
- **Darkness / sonar**: the darkest and the safest for hidden information. The pulse is an event.
- **Readability**: gold and red stand out well against navy. But creature bodies are darker:
  sensed 19.4 (now 22.2), revealed 14.7 (now 18.3). Eyes, outlines and the Exposed ring keep
  their brightness.
- **Weaknesses**: the least gentle; a whole stage of it could feel heavy. Its blue is the
  closest to what the game has now.
- **Suits**: rock tunnels, lockdown rooms, boss arenas, stage 3.

### C Bioluminescent
- **Emotion**: wonder; the sea floor is alive.
- **Distinctive**: the most different of the three. Moss on the rocks and grains in the sand
  answer the pulse, then go out. Nothing glows without a pulse.
- **Darkness / sonar**: dark as A. The richest reward, also in an empty room.
- **Readability**: bodies as now (sensed 21.9, revealed 18.3).
- **Weaknesses**: the sand grains **twinkle while the camera moves** (2.1 % of the pixels blink,
  now 1.1 %). The moss green is close to the lit corals' green, which means "safe". It has the
  largest brightening at the edges of rock shadows.
- **Suits**: special rooms: coral, shard and landmark rooms. Not everywhere.

## Recommendation

**A combination by area: A for open water, B for tunnels and boss arenas, C kept for one or two
special rooms per stage.** The change of mood between rooms is worth more than any single look,
and the zones for it already work. If only one look is wanted: **B**, because it hides the most
and makes the pulse the strongest event. Before C is used: calm the sand grains and move the
moss away from the corals' green.

## Visibility (0-255 on screen, `visibility_log.txt`)

| | Now | A | B | C |
|---|---|---|---|---|
| Hidden ground, before the pulse | 0.4 | 0.3 | 0.1 | 0.3 |
| Hidden ground, back in the dark | 0.4 | 0.3 | 0.1 | 0.3 |
| Hidden ground, boss darkness 60 % | 0.2 | 0.1 | 0.1 | 0.1 |
| Creature in the open, before / after a pulse | 0.0 | 0.0 | 0.0 | 0.0 |
| Creature behind rock, before / after | 0.0 | 0.0 | 0.0 | 0.0 |
| Creature behind rock, during a pulse (ground round it) | 0.0 (1.3) | 0.5 (1.9) | 0.0 (1.0) | 0.0 (1.3) |
| Creature sensed by the Guardian, before | 22.2 | 21.8 | 19.4 | 21.9 |
| Creature revealed by a pulse | 18.3 | 20.2 | 14.7 | 18.3 |

- **Without a pulse** no measured hidden spot rose by more than 0.5 (A, Guardian separated);
  otherwise at most 0.2.
- **During a pulse this is not exactly equal.** Single spots at the edge of rock shadows get
  brighter: at most +3.6 (A), +1.3 (B), +8.3 (C, narrow passage). The average there is lower
  than now in all three. In A a little mist lies over the creature behind rock (0.5 of 255);
  its contrast to the ground stays the same (1.4, now 1.3).
- The rules behind it: tints change the hue, never the brightness; world light and haze shares
  never exceed 1, except A's haze (1.15), which is only visible in light; every glow is
  multiplied by the pulse's own light and its shadow behind rock.

## Performance

AMD Radeon RX 7800 XT, Ryzen 7 5800X3D, 1080p, vsync off, largest Ocean level, seed 4242,
warm-up, 3 runs of 4.8 s for each look.

| | FPS | 1 % low | CPU ms | GPU ms | vs current | over 16.67 ms | draw calls | video memory |
|---|---|---|---|---|---|---|---|---|
| **Exploring** Current | 474 | 324 | 0.56 | 0.64 | | 0 | 217 | 232 MB |
| A | 473 | 321 | 0.56 | 0.65 | +0.01 | 0 | 217 | 232 MB |
| B | 472 | 325 | 0.57 | 0.65 | +0.01 | 0 | 217 | 232 MB |
| C | 472 | 323 | 0.57 | 0.65 | +0.01 | 0 | 217 | 232 MB |
| **Pulse every 1.6 s** Current | 462 | 271 | 0.58 | 0.77 | | 0 | 232 | 234 MB |
| A | 462 | 282 | 0.59 | 0.79 | +0.02 | 0 | 232 | 234 MB |
| B | 460 | 277 | 0.59 | 0.79 | +0.02 | 0 | 232 | 234 MB |
| C | 460 | 278 | 0.59 | 0.79 | +0.02 | 0 | 232 | 234 MB |

- **No extra passes**: the grade is part of the existing tone mapping, the mist part of the
  existing silt haze. Only vignette / grain (off) add one screen-size rectangle.
- The current look against the commit before this work: GPU 0.78 and 0.77 ms (2 runs each).
- **Not tested on 2018-class hardware**, so no 60 FPS claim for it. If a weak GPU needs it:
  `mist_glow` and `life_glow` at 0 leave only the colour grade.

## Zones

`AtmosphereZone` = a rectangle in rooms + a look. The shared camera's focus decides, never a
single player. Blend 2.2 s (`transition_time`), and the focus must be 1.5 units inside the new
zone (`hysteresis`). Demo in Ocean level 1: open water (A) -> rock tunnels (B),
`sheets/22_two_zones.jpg`.

## Checks

- **The current look is unchanged**: three paused frames (dark, ring, afterglow) against the
  previous commit differ by at most 0.04 of 255.
- `tools/test_atmosphere.tscn`: 59 checks, 0 failed (switching on and off without a trace,
  never brighter, sonar strength and timing, boss darkness, both players entering, split,
  repeated crossing, reuniting, restart, defeat, next level).
- Also passed: core, levels, game, menus, characters, Echo model, save, script check.
  Not run: `test_walls` (no geometry or collision changed).
- Motion: no flicker of the whole picture in any look.

## Limits

- The videos show rings in the soft light, the current look included; the stills hardly do.
  Judge soft gradients live or in `full/`.
- "Combat" is a posed hit on a creature that stands still, not a full fight.
- The boss arena was only tested through the boss darkness: the boss itself is not in the 3D
  version yet, so its telegraphs could not be compared.
- Both refinement rounds are used; C's sand and moss are left as described.
