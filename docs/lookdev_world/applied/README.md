# The Ocean's active atmosphere: A, B and C by room

A **Deep Calm** in open and calm rooms and at the start, B **Cinematic Abyss** in tunnels,
dangerous rooms and boss arenas, C **Bioluminescent** (fixed) in one or two special rooms a stage.

**See it**: play the game, or F6 on `tools/lookdev_room.tscn` (Z = by room / one look everywhere,
V = next look). **Back to the old look**: `enabled` off in
`worlds/ocean/atmosphere/ocean_atmosphere.tres` (whole world), or the mood `baseline` for a level
or a room.

## Pictures

| File | Shows |
|---|---|
| `c1` ... `c4` | the baseline, C before, C after (left to right), one paused moment |
| `c5_sparkle_consecutive_frames.jpg` | six frames in a row while the camera moves through a pulse, x2 (rows: baseline, C before, C after) |
| `room_*` | each kind of room in level 1-1 and the boss level: dark, pulse, afterglow |
| `transition_*` | swimming from calm to danger and from calm to special |
| `readable.jpg` | coral, Echo, Guardian, Exposed creature and HUD in every look and halfway |
| `dark_special_*` | baseline and active look in the special room, before / during / after a pulse |
| `log.txt` | every number |

## C, before and after

| | Baseline | C before | C after |
|---|---|---|---|
| Bright dots per 100 x 100 pixels | 20.7 | 41.1 | 5.1 |
| Pixels blinking per frame, camera moving | 0.37 % | 1.71 % | 0.13 % |
| Brightest rise on a rock face beside a shadow (0-255) | | +8.1 | +3.8 |
| Brightest rise on hidden floor | | +0.3 | -0.1 |

The first report called the +8.3 "shadow edges". That was wrong: the spot is moss on a rock face
the pulse really lights; only the floor behind it is hidden. It is still a little brighter than
the baseline (30.6, was 34.9, baseline 26.8).

## Which room has which look

- World rule by kind of room (`ocean_atmosphere.tres`): caverns, crossroads, pillars, kelp maze,
  alcoves, grottos and ledge caves are calm; tunnels and arenas are danger.
- Special rooms: level 1-1 (2, 0) anemones, 1-3 (0, 1) giant clam, 2-2 (0, 3) coral tree,
  3-1 (1, 0) anemones, 3-3 (0, 0) coral tree, the start room.
- Levels 2-3, 3-1, 3-2 and 3-3 have more danger rooms; 3-2 is danger almost everywhere. Levels
  1-2 and 2-1 use the world's rules only.
- **Special rooms count as secret**: nothing changes until a player is 4 units inside. The game
  has no real secret rooms yet; `LevelAtmosphere.secret_cells` is ready for them.

## Darkness (level 1-1, baseline -> active)

| | Calm (A) | Danger (B) | Special (C) |
|---|---|---|---|
| Creature in the open dark | 0.0 -> 0.0 | 0.0 -> 0.0 | 1.0 -> 0.8 |
| Creature behind rock during a pulse | 0.4 -> 0.9 | 0.1 -> 0.1 | 0.0 -> 0.0 |
| Creature sensed by the Guardian | 17.9 -> 17.6 | 17.6 -> 14.2 | 17.6 -> 17.4 |

A's mist lies a little over what is behind rock during a pulse. The 1.0 in the special room is
already there in the baseline. B darkens creature bodies by about a fifth; eyes and outlines stay.

## Transitions

Tested: walking across, there and back quickly, stopping on the border, players in two rooms.
Without the pulse's own flash the change adds at most 0.35 of 255 to the picture's brightness a
frame, less than swimming does (up to 0.53). The look never flips on a border.

## Performance

AMD Radeon RX 7800 XT, Ryzen 7 5800X3D, 1080p, vsync off, level 3-1 (16 rooms, the largest), two
runs each. A change normally runs for 2.2 s after entering another zone; here it never stops.

| | Frame | GPU | 1 % low | Frames over 16.67 ms |
|---|---|---|---|---|
| Exploring: baseline | 2.11 ms | 0.64 ms | 319 FPS | 0 |
| Exploring: by room | 2.14 ms | 0.65 ms | 317 FPS | 0 |
| Exploring: always changing | 2.64 ms | 0.66 ms | 268 FPS | 0 |
| Pulses: baseline | 2.17 ms | 0.77 ms | 270 FPS | 0 |
| Pulses: by room | 2.19 ms | 0.79 ms | 275 FPS | 0 |
| Pulses: always changing | 2.70 ms | 0.80 ms | 240 FPS | 0 |

The cost of a change is CPU time (0.48 ms, editor build): the grade's curve is made again every
frame. **Not tested on 2018-class hardware.**

## Limits

- The anemones, the clam and the coral tree are still plain rock in 3D, so a special room is
  special only by its light for now.
- The boss is not in the 3D version yet; its telegraphs in B are not tested.
