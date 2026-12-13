# Echo — 2D to 3D conversion plan

Status: **approved; Phase A has started.** Section 1 records the decisions as approved.

The 3D isometric prototype (`proto3d/`) was judged a success: lighting, darkness, the
character lights and creature movement feel much better than in 2D. The game is being
converted to 3D on Godot 4.7, Forward+. This plan says how, in what order, and what we
check first.

## 1. Decisions (all approved)

These choices shape everything below.

| # | Decision | Approved | Why |
|---|---|---|---|
| 1 | Camera | **Chosen by playing: yaw 45°, pitch 45°, speed compensation 100 %, keys follow the walls.** These are the defaults of `SharedCamera` (all still `@export`) | Tested against yaw 0°, pitch 55°, less compensation and exact-direction keys on real rooms; see section 5.1 |
| 2 | Rooms: redesign in 3D, or build the 3D rooms in code from the 11 existing floor plans | **From the existing floor plans** | All 9 Ocean levels, the validator and `check_levels` stay valid; no level design is redone |
| 3 | Units | **50 px = 1 world unit**, as in the prototype | Lights, fog, physics and imported models all expect metre-sized numbers |
| 4 | Art rule | **Changed** (see `CLAUDE.md`): CC0 models (Quaternius, KayKit, Kenney) and Mixamo animations are allowed, each with its licence file in the repo; still no AI-generated art or audio | The old rule ("vector shapes built in Godot only") cannot produce 3D characters |
| 5 | Convert in place or build beside the 2D code | **In place on branch `3d`**, same class and file names | One code base at the end; `main` is the working 2D game the whole time |
| 6 | Performance target | **60 FPS at 1080p on a mid-range GPU from about 2018** | Sets the budget for shadowed lights, fog quality and the edge pass |

## 2. Branch strategy

- `main` keeps the 2D game and stays shippable until the 3D version has caught up.
- `3d` was created from `main` and already contains the prototype commit (`proto3d/`).
  All conversion work is committed there.
- **2D gameplay code on `main` is frozen.** Only text and data changes go to `main`
  (for example roadmap step 6, the story text). After each one, `main` is merged into
  `3d`. Text and data merge cleanly; script changes would conflict with converted files.
- `proto3d/` stays as a reference during Phase A and is deleted at the end of it, once
  the real classes replace it.
- Switch-over: when `3d` passes every test in section 6 and a full Ocean play-through,
  tag `main` as `last-2d`, then merge `3d` into `main`.
- `CLAUDE.md` and `docs/roadmap.md` are updated at the end of every phase, on `3d`, so
  they always describe what the branch really contains.

## 3. The basic approach

The game is played on a flat plane in both versions. That is what makes the conversion
tractable:

- **Rules stay, nodes change.** State machines, timers, damage, offers, saves and stage
  flow are kept. What changes is the node type (`Node2D` -> `Node3D`,
  `CharacterBody2D` -> `CharacterBody3D`), positions (`Vector2` -> `Vector3` on the XZ
  plane, y up) and everything that draws.
- **Lengths are converted once per system**, when that system is ported: its exported
  defaults and the `.tres` / `.tscn` values that override them are divided by 50
  (speeds and accelerations too; times and ratios are untouched). A small helper tool
  does the division for a list of properties and files, so nothing is retyped by hand.
- **Room floor plans stay in pixels.** The 11 room scenes remain 2D polygon data and are
  scaled by the builder (`WorldConfig`, one `units_per_pixel` value).
- **All the 2D-only rendering work is deleted, not ported**: rock faces, ground shadows,
  the raised "top" lights, the top falloff material, occluded outlines, drop shadows,
  the sonar line builder. Real 3D lighting and depth replace them. This is about
  1,800 lines that simply go away.

Size of the job, for scale: 318 scripts, about 27,600 lines. About 133 scripts touch 2D
nodes or positions, 29 are UI and about 11 are pure data resources.

## 4. System by system

**Keep** = works unchanged or with a signature change only. **Adapt** = same logic, new
node types and units. **Rebuild** = written again for 3D.

| System | Verdict | How |
|---|---|---|
| **Sonar** (`SonarOverlay`, `PulseRing`, `get_sonar_lines`) | Rebuild | The prototype is the base: a ring of rays per pulse stored in a texture, a full-screen edge pass, a world-space surface shader. Added for the real game: 4 pulse slots with their own radius and speed (Echo pulse, distress pulse, Lure decoy), `pulse_radius_mult` and the world's pulse modifiers, the `sonar_targets` contract (corals wake, shards show, Sentinel ring, mines revealed, cyan orbs pop) |
| **Darkness and lights** (`Darkness`, `PlayerLight`, `TopLightFalloff`, `LightShafts`, `MarineSnow`, `AreaAccent`) | Rebuild | `WorldEnvironment` ambient per `StageDefinition` (same fields, new meaning), `OmniLight3D` per player, volumetric fog, GPU marine snow. Brightness option scales ambient and player lights as now. `set_extra_darkness` (Angler phase 3) stays as an API. Shadow budget: the Echo's light plus the N nearest lights cast shadows |
| **Players** (`Player`, visuals) | Adapt + rebuild visuals | Movement, leash, device binding and `uses_gamepad` are kept (`ProtoPlayer` already proves it). `EchoVisual` / `GuardianVisual` are rebuilt as models in Phase C; capsules until then |
| **Camera** (`SharedCamera`) | Rebuild | From `ProtoCamera`: orthographic, follows the midpoint, widens its view, `shake_with` through the same group. Adds the rock cut-away (section 5.2) |
| **Health** (`PlayerHealth`, `HealthSegments`, `HurtVignette`) | Keep | Logic and UI unchanged; `take_hit` takes a `Vector3` |
| **Oxygen** (`PlayerPressure`, stations, `BubbleVent`) | Keep / adapt | The meter is pure logic. Stations and vents become 3D nodes with the same radius checks |
| **Mending, revive, downed** (`PartnerMending`, `ReviveHelper`, `DistressPulse`, `CloseSense`) | Adapt | Same rules on flat distances. The mending link and revive ring are redrawn in 3D. The distress pulse becomes a sonar slot |
| **Skills** (`SkillDefinition`, `PlayerSkills`, `SkillOffer`, `SkillLoadout`, catalog, choice screen) | Keep | Data and UI unchanged. Length values in the skill `.tres` files are converted |
| **Active skills + aiming** (`LurePulseSkill`, `ShieldSkill`, `DashSkill`, twin-stick) | Adapt | `ActiveSkill` becomes a `Node3D`. Aim directions go through one camera mapping (section 5.1). Aim line, shield arc and dash trail are redrawn on the ground plane |
| **Sword** (`SwordAbility`) | Adapt | Timings and combo kept (`ProtoSword` already matches). Adds back deflecting, noise, hit-stop sound and the Exposed kill burst |
| **Creatures and AI** (`Creature`, `CreatureEyes`, `CreatureStuckWatch`, `CreatureVoice`) | Adapt + rebuild visuals | The state machine, chase ratios, lunge, alerting, search, frenzy and coral avoidance are kept. Visibility zones stay game rules (section 5.3). Bodies are primitives until Phase C |
| **Sentinels** (`Sentinel`) | Adapt | Small script on top of `Creature`; guard ring drawn on the floor |
| **Navigation** | Rebuild the bake, keep the use | `NavigationServer3D`, two meshes baked per agent size as now (26 px and 52 px become 0.52 and 1.04 units). Baked from the floor plan polygons, not from meshes, so it stays fast. Rebakes on lockdown, arena door and broken pillars stay |
| **Room grid** (`RoomGrid`, `LevelDefinition`, `RoomPlacement`, `LevelGenerator`) | Keep | Pure data and grid logic |
| **Validator** (`LayoutValidator`, `check_levels`) | Keep | It already works on the wall polygons before anything enters the world. The lighting checks are rewritten |
| **Rooms and builder** (`LevelChunk`, `LevelBuilder`, `RockWall`, `RockFace`) | Rebuild the meshing, adapt the builder | A new rock mesher pulls each floor-plan polygon up to its height (range per room as now, 32-72 px = 0.64-1.44 units), with the soft bumps and seals. `LevelBuilder` keeps placement, quarter turns, seals, seeded spawns and doorway clear zones. `RockWall` (889 lines) and `RockFace` shrink to a small mesher plus a shader |
| **Shards, exit, door** (`EchoShard`, `AncientLight`, `ShardDoor`, `GoalEcho`) | Adapt | Logic kept, nodes and looks in 3D. The Echo's arrow is drawn on the floor |
| **Lockdown** (`LockdownRoom`, `LockdownBarrier`) | Adapt | Trigger, waves, drain scale and reward kept. Barriers become rock that rises out of the floor |
| **Collapse escape** (`EscapeEvent`) | Adapt | Timer, frenzy and arrow kept. Falling rock and dust become 3D particles |
| **Boss framework** (`Boss`, `BossAttack`, `BossHealthBar`, `BossTitle`) | Adapt | Phases, armour, Exposed, attack states and hooks kept. Bar and title are UI and stay |
| **The Angler** (`AnglerBoss`, `AnglerBody`, `AnglerVisual`, `AnglerGlow`, orbs, mines, pillars) | Adapt logic, rebuild body | See Phase D. The side-profile drawing (about 1,650 lines) is replaced by a 3D model; hurtbox and attack zones become shapes on the ground plane |
| **Placeholder boss** | Adapt | Small; follows the framework |
| **Audio** (`AudioDirector`, `MusicDirector`, `AmbiencePlayer`, `UiAudio`, `generate_sounds.py`) | Keep, one change | Buses, music states, catalog and all sound files unchanged. Positional sounds move to `AudioStreamPlayer3D` (16 uses). The listener sits at the camera's focus point, not at the camera, which is 40 units away |
| **Menus, Journey, story, options, pause, end screens** | Keep | All 2D UI; it draws over a 3D world as it is. The Journey islands stay 2D |
| **HUD** (`Hud`, `PlayerStatus`, meters) | Keep, re-check glow | UI unchanged. The bloom on HUD text comes from a 2D glow environment today; over a 3D world that needs a test (risk 4) |
| **In-world prompts** (revive prompt, aim lines) | Adapt | Positioned with the camera's projection |
| **Landmarks** (8 kinds), **harmless life**, floor scatter, depth layers | Rebuild | Phase C and E, from models. Placement data (`LandmarkPlacement`, `AmbientLifeSpawn`) is kept |
| **Save** (`SaveData`, settings) | Keep | It stores world, stage, mode and skills only, no positions. No version change |
| **Debug views** (F1 lines, F2 hitboxes, F3 navigation) | F1 keep, F2 / F3 rebuild | Drawn as 3D lines on the floor |
| **Tests** | See section 6 | |

## 5. Fixes for what the prototype showed

### 5.1 Moving "up" looks about 30% slower

Cause: the camera looks down at 45°, so ground distance away from the camera is squashed
on screen by sin(45°) = 0.71.

Fix, in three parts:
1. **Uniform on-screen speed.** A mover's speed limit depends on its direction: it is
   divided by how much that direction is squashed on screen. Swimming looks equally fast
   every way. One shared helper does this for players, creatures, bosses and
   projectiles, so chase ratios stay fair in every direction.
2. **Direction mapping per device.** A stick maps to the exact screen direction it
   points at. Keyboard keys map to world directions, so that two keys held together
   follow a wall instead of drifting across the corridor.
3. **Ranges stay round in the world.** Sword arcs, pulse radius and light radii are not
   stretched; they look like ellipses on screen, which is what the prototype already
   shows and reads correctly.

A steeper camera (50-55°) shrinks the problem before any compensation and also helps
5.2; it is tried in the same test. If full compensation feels wrong (dodging in depth
becomes too easy), the fallback is half compensation.

### 5.2 Tall rocks hide the floor and the players

1. **Rock heights go back to the 2D values** (0.64-1.44 units). The prototype used 2.6
   and 3.2, about twice the game's tallest rock. A rock hides a strip of floor about as
   deep as it is tall, so this alone halves the problem. Taller rock is kept for the
   outer wall on the far side and for landmarks.
2. **Cut-away.** The rock shader dissolves rock inside a soft screen circle around each
   player wherever the rock is between the camera and that player, with a faint glowing
   rim on the cut. It works for any rock shape and needs no per-rock logic. The same
   cut-away applies to a short list of "must be seen" points: a downed partner, a shard
   being picked up, a creature in its lunge.
3. **See-through outlines stay** (already in the prototype) as the cheap fallback for
   everything else.
4. **Doorways stay clear**, using the existing `doorway_clear_distance` rule.

**Found while building it (Phase A):** at the 2D heights and pitch 45° a rock can only
hide a character's feet or lower body, and only right beside the rock: a 1.16-unit rock
never covers the middle of the Echo unless she is within about 0.6 units of it. So the
hole opens only when at least half of the body is covered (`ViewCutaway.min_covered_share`);
below that the see-through outline is enough. Full cover, and so the cut-away, will
mostly happen at taller rock: the boss arena (up to 1.44 units), landmarks, outer walls.

**Decided after the Phase A play-test:** the short 2D heights stay the default for all
rock. Tall walls are placed only where they mean something (the boss arena's entrance,
ancient gates and similar set pieces), on purpose and by hand, never as a general room
setting; the cut-away handles them. The `T` key of `tools/core_test.tscn` (every rock
x2.6) stays as the way to check the cut-away at its worst.

### 5.3 Unrevealed creatures fully hidden behind rocks

Rule: **the camera never hides what the 2D game would show.** Visibility stays a game
rule, decided by the existing zones (the Echo's reveal radius, the silhouette zone, the
Guardian's close sense, pulse reveals, whether rock blocks the Echo's light). The
renderer then honours it:

- close-range eyes and the lunge flare are always drawn through rock;
- a creature in the silhouette zone is drawn as a dim silhouette through rock;
- a fully revealed or Exposed creature gets its outline through rock, as in the prototype;
- a creature the rules say is hidden stays hidden. The darkness stays unknown.

## 6. Phases

Each phase ends with something playable and its tests passing. Estimates are working
days of the two of us (I write, you play and decide), and they are rough: expect
plus or minus half.

### Phase A — 3D core (6-9 days)
- Days 1-2, spikes on the open questions: camera yaw and pitch with keyboard movement
  (5.1), the cut-away shader (5.2) on two real floor plans (`room_kelp_maze`,
  `room_tunnel_bend`) pulled up into 3D, HUD glow over 3D.
- Then: `Player`, `SharedCamera`, darkness and lights, the full sonar, `SwordAbility`,
  `PlayerHealth`, `PlayerPressure`, downed / revive / mending / distress pulse / close
  sense, one `Creature` type on `NavigationRegion3D`, 3D physics interpolation.
- **Playable:** a test stage of two real rooms where both players explore, pulse,
  fight, get hurt, go down and revive each other.
- **Tested:** the core half of `test_creatures` (chase speeds, lunge, alert, search,
  downed, revive) ported and passing; `test_save` unchanged; FPS benchmark recorded.
- `proto3d/` is deleted at the end.

### Phase B — room grid and level flow (8-12 days)
- The rock mesher and the 3D `LevelBuilder`; all 11 room types; seals, outer rock,
  doorway rules; navigation bake for both agent sizes.
- Corals, stations, shards, the locked exit, the arena door, Sentinels, lockdown, the
  collapse escape, the Echo's arrow.
- `StageManager` and level fades, skills (stats, the three active skills, aiming), the
  HUD connected (it is UI, so this is wiring, not design).
- **Playable:** the whole Ocean, stages 1-3, start to finish from the main menu, with
  placeholder bodies and the placeholder boss in every boss arena.
- **Tested:** `check_levels`, `test_creatures`, `test_skills`, `test_stuck` all passing.
- Added after Phase A (decided by play-testing):
  1. **HUD early**: each player's health segments and oxygen on screen from the first
     Phase B play-test on, to judge healing and damage.
  2. **Quiet spaces**: once real levels run, make sure there are calmer rooms between
     danger zones, so the players get moments to mend; tune alert chains if creatures
     gang up too much (`tools/test_levels.tscn` prints a report per level).
  3. **Sand trails**: the floor is sand; players, the Echo, fish and creatures leave a
     furrow that fades after a set time (`@export`), plus light puffs of sand where
     something moves fast. Darkness rules hold: seen only where lit or in a pulse's
     afterglow. Cheap: a trail texture sampled by the floor shader; FPS cost measured.

### Look, assets and combat plan (decided after the Phase B sonar play-test)
The order of the next phases' art and feel work. Blender:
`C:\Program Files\Blender Foundation\Blender 5.2\blender.exe` (run headless with Python
scripts in `tools/blender/`).
1. **Look-dev room for the Ocean** (the start of Phase C): one room that settles the
   world's look before anything is mass-produced.
   - Real CC0 textures for sand and rock from Poly Haven / ambientCG (licence file
     beside each, listed in a `LICENSES.md`), used by the floor and rock shaders.
   - A natural rock kit of 10-20 pieces (boulders, slabs, columns, overhangs), made by
     Blender scripts or taken from Poly Haven; the room walls are assembled from it
     along the floor-plan outlines (collision stays the upright walls of
     `RockMesher.add_colliders`).
   - Shader detail on rock: cracks, strata, moss, barnacles.
   - Depth colour and fog (shallow -> deep per stage), checked against the world
     ambient and the pulse.
2. **The Echo and the Guardian**: CC0 bases edited in Blender, Mixamo for the
   Guardian's rig and animations; a silhouette test (both must read in the dark, by
   shape and glow alone).
3. **Creatures**: clearly different silhouettes per type; procedural animation
   (springs, chains, sine motion) plus key animations made by Blender scripts.
4. **Combat-feel pass**: anticipation, hit-stop, flash, knockback, particles, layered
   sound; creature hit reactions, armour cracks and deaths. Also: tone down the gold
   Exposed ring on creatures (very bright, it dominates the screen).
5. **Bosses**: full rigs, intro and death scenes, arenas that change with the phases.

### Phase C — asset pipeline and characters (8-12 days)
- `tools/blender/`: Blender 5.2 run headless with Python (it is installed) to import a
  source model, clean it, apply the shared dark material, and export `.glb`.
- Sources: CC0 packs (Quaternius, KayKit, Kenney); Mixamo for the Guardian's rig and
  animations. **Every asset gets a licence file** beside it (source URL, author,
  licence, date, what was changed) plus one index, `assets/models/LICENSES.md`.
- One shared look: every model uses the same dark body + glowing rim shader, so packs
  with different styles still read as one world of silhouettes.
- The Echo, the Guardian (cloak and antlers as separate spring-driven parts), the
  creature types, the Sentinel, the 8 landmarks, harmless life.
- **Playable:** the Ocean with real characters, creatures and landmarks.
- **Tested:** previous tests still pass; landmark and life checks in `check_levels` and
  `test_creatures` ported; a capture tool saves a picture of every model for review.
- Your part: Mixamo needs your Adobe sign-in and a manual download; it cannot be scripted.

### Phase D — the Angler in 3D (6-9 days)
- Boss framework ported first, checked with the placeholder boss.
- The Angler's body as a model that really turns, with the lure, jaw, fins and glow;
  hurtbox, bite, sweep and charge zones as shapes on the ground plane.
- Pillars (crack, break, rebake), vents, orbs, mines, summons, the darker phase 3.
- **Playable:** stage 1 including the full Angler fight, both modes.
- **Tested:** `test_boss` passing; `sim_boss_fight` back inside its time targets
  (Calm 2:30-3:45, Challenge 3-4 min). Expect a balance pass here.

### Phase E — screens, audio, polish (7-10 days)
- Every screen checked over the 3D game in English and Arabic (`ui_capture`), pause
  menu, end screens, boss bar and title.
- 3D positional audio with the listener at the camera focus; `test_audio` passing.
- **Real recordings replace the procedural sounds** (decided after the Phase A play-test:
  the generated bells and resonant pings sound generic). Sources: the Sonniss GDC free
  bundles, Freesound CC0, and your own phone recordings. Each one is processed into
  something of our own (pitch, filters, layering, the underwater reverb) by a script in
  `tools/` (Python, run from the command line like `generate_sounds.py`), so the processing
  can be repeated and changed. **Every sound has its licence file** beside it (source URL
  or "own recording", author, licence, date, the processing applied), listed in
  `assets/audio/LICENSES.md`. Still no AI-generated audio. Sounds are found by file name
  (unchanged), so a recording replaces a generated sound without code changes, and the
  approval step stays: new sounds go to `assets/audio/preview/` first and are heard in the
  Sound Test beside the current ones. Order: the sounds heard most first (pulse ping, sonar
  tick, sword, hurt, creature voices), then the rest.
- Floor detail, area accents, depth layers, light shafts in stage 1, hit and kill
  effects, F2 / F3 debug views.
- Options: a graphics setting (fog quality, shadow count) if the benchmark needs it.
- **Playable:** the complete game, ready to replace `main`.
- **Tested:** every tool in the Folders list of `CLAUDE.md` passing, then the switch-over
  in section 2.

**Total: about 35-52 working days, 7 to 10 weeks.**

### Tests through the conversion

| Tool | Lines | What happens |
|---|---|---|
| `check_levels.gd` | 428 | Kept; lighting checks rewritten in Phase B |
| `test_save.gd` | 126 | Kept unchanged |
| `test_creatures` | 983 | Ported in two halves (A and B) |
| `test_skills` | 1,015 | Ported in Phase B |
| `test_stuck` | 244 | Ported in Phase B |
| `test_boss` | 1,046 | Ported in Phase D |
| `sim_boss_fight` | 689 | Ported in Phase D |
| `test_audio` | 412 | Ported in Phase E |
| `ui_capture` | 281 | Adjusted in Phase E |
| New: FPS benchmark | | From Phase A, run at the end of every phase on the largest level |
| New: view capture | | Screenshots of fixed poses (behind rock, in a tunnel, mid-pulse) for review |

A system counts as converted only when its test file passes again. The existing
assertions are the specification of how the game behaves.

## 7. Risks, and what we test first

In the order they are checked. The first four are the Phase A spikes: if one fails, we
stop and decide before building further.

1. **Camera angle with keyboard movement.** At 45° yaw, corridors are diagonal and a
   keyboard has 8 directions. Test: walk a real tunnel room with keys at yaw 45° and
   yaw 0°, pitch 45° and 55°. If neither device mapping in 5.1 feels right at 45°,
   yaw 0° is the fallback.
2. **Readability in tight rooms.** The prototype room was open. Test the cut-away in
   the kelp maze and the tunnel bend, with a creature chasing.
3. **Performance at level scale.** The prototype's 1,760 FPS was one small room on an
   RX 7800 XT at 1280x720. A level is 9 to 16 rooms with many lights. Test: the largest
   level with every light, at 1080p and 4K. The target is 60 FPS at 1080p on a
   mid-range card from about 2018; the development machine is far faster, so the
   benchmark's numbers are scaled down, not taken as they are.
   Levers if it is slow: fewer shadowed lights, lower fog quality, a half-resolution
   edge pass.
4. **HUD glow.** HUD and menu text bloom through a 2D glow environment today. Over a
   3D world that may stop working. Fallbacks: draw the 3D world in a sub-viewport under
   the 2D screen, or accept a drawn glow on the HUD.
5. **Sonar at level scale.** Reveal leaking over the top of a blocking rock onto a
   taller rock behind it (seen in the prototype), thin rock between ray directions at
   long range, four pulses at once.
6. **Characters and the edge pass.** The prototype keeps characters out of the sonar
   edge pass by drawing them as transparent. With many creatures, particles and
   effects that can cause draw-order errors. Checked in Phase A with ten creatures.
7. **Navigation bake time.** Level builds and mid-level rebakes must stay hidden behind
   the existing fades and camera shakes. Measure on the largest level.
8. **Cost of porting the tests.** About 4,400 lines of scene tests are full of
   positions. This is inside the estimates but is the part most likely to run over.
9. **Assets.** Mixing three packs; a cloaked, antlered Guardian is awkward for Mixamo's
   auto-rigger (plan: rig the body only). Mixamo is free to use in games but is not
   CC0 and its files may not be redistributed on their own, so its licence note differs
   from the CC0 ones. There may be no suitable CC0 anglerfish; the fallback is building
   it with Blender Python.
10. **The Angler's design assumed a side profile.** Its hurtbox, bite zone and "flips
    left / right" are 2D ideas. The fight needs retuning, not just porting.
11. **Two versions drifting apart.** Handled by freezing 2D gameplay code on `main`.

## 8. What this plan leaves out

- The other four worlds, the unique bosses for stages 2-3 and roadmap step 7. They
  resume after the switch-over, on the 3D version.
- Roadmap step 6 (story text) can go ahead on `main` at any time; it is text only.

## 9. Progress

Updated with every step, so a new session knows where the conversion stands.

### Phase A — 3D core
- [x] Camera test on real rooms; camera chosen (decision 1).
- [x] Rock cut-away (`ViewCutaway`, `shaders/cutaway.gdshaderinc`).
- [x] `Player` and its scenes, `PlayerHealth`, `PlayerPressure`, `ReviveHelper`,
  `PlayerSkills`, `ActiveSkill` (base only), `PlayerLight`, `PlayerAudio`.
- [x] `SharedCamera`, `ViewMotion`.
- [x] `Sonar` (4 pulse slots, per-pulse reach and speed, `on_sonar_hit`), `PulseAbility`,
  `ReadyCue`, `SonarAudio`.
- [x] `Darkness`, `MarineSnow`, `AudioDirector` (3D positional; moved forward from Phase E
  because the ported classes call it).
- [x] `RockMesher`; play-test stage `tools/core_test.tscn`.
- [x] `SwordAbility` (placeholder blade, slash arc, kill burst, aim tick on the floor).
- [x] `Creature` on `NavigationServer3D` (`NavigationBaker`: baked from the floor plans in
  0.04 s for three rooms), `CreatureBody` (placeholder look), `CreatureEyes`,
  `CreatureStuckWatch`, `CreatureVoice`, `CreatureHeartbeat`, `ExposedMark`.
- [x] `PartnerMending`, `DistressPulse`, `CloseSense`, `PlayerOverlay` (downed and revive
  rings), `GoalEcho`; `GlowLines` draws all of them.
- [x] 3D physics interpolation (on; `I` in the core test switches it to compare).
- [x] `tools/test_core.tscn`: the core half of `test_creatures`, rebuilt for 3D (40 checks).
- [x] FPS benchmark (core test, RX 7800 XT, three rooms, four creatures, a pulse every
  1.6 s): 1920x1080 about 360 FPS, GPU 1.2 ms and render CPU 0.36 ms per frame; no frame
  over 16.7 ms (worst 13-17 ms); a pulse's 1024 rays take up to 3-4 ms. For the 2018 target
  (about a quarter of this GPU) that is roughly 5 ms of GPU per frame. Still to measure
  at level scale (Phase B), where most of the cost will be.
- [x] `proto3d/` deleted.
- [x] HUD glow over the 3D world (risk 4): the HUD is ported without its own glow (see
  Phase B step 2).
- [x] Play-test fix: the unkillable creature could not be escaped. The 3D sight rays were
  checked against the 2D floor plans (519 random pairs in the three rooms: none sees through
  rock, none is blocked in the open) and the chase / search / give-up rules are the 2D ones.
  What held it on the players: its SEARCH runs to where they were heading and finds them
  again, each pulse lures it back, and its chase speed was measured against the Echo while
  the leash holds her to the slower Guardian (Challenge, full awareness: faster than the
  pair). Fixes: the chase speed uses the slower of the pair while both stand, and a pursuit
  limit (unkillable: 12 s Calm / 18 s Challenge of CHASE + SEARCH, then 6 s of rest). A
  fleeing-bot measurement (both players on real input through the maze) went from 14-45 s
  or never to at most the limit plus the time the pulses lure it back. Core test: F freezes
  and hides every creature.

### Left for Phase B, noted while porting
- **Scenes that inherit `scenes/creature.tscn`** (light hunter, sentinel, the placeholder
  boss, the Angler, `tools/large_creature.tscn`) still override 2D nodes (`EchoLayer/Echo`,
  `Shadow`...): redo them when their scripts come back. Their sonar echo colour is now
  `Creature.type_color` (was `CreatureEcho.color`).
- **Skill values in pixels**: `close_sense_add`, and any other length in the skill `.tres`
  files, must be divided by 50 when the skill catalog comes back.
- `Coral` (and every "corals" user) is read by duck typing; port it and type it again.
- The F2 hitbox view (`HitShapes`, `get_debug_shapes`) is not on the 3D creature or sword
  yet, and the F3 path view (`NavDebugDraw`) is in `legacy2d/`: Phase E.
- `DropShadow` is in `legacy2d/`: real lights and shadows do its job for now; a soft contact
  shadow under bodies may come back with the models (Phase C).
- The pulse's occlusion rays (1024 per pulse, up to ~4 ms on the pulse frame) are the
  biggest single cost: check them on a full level; fewer rays or rays spread over two
  physics frames if needed.
- `Darkness`: the darkening with depth through a stage needs the `LevelBuilder`
  (`stage_progress_at`); only the stage's ambient colour is applied for now.
- The `Game` autoload has no worlds and no skill catalog (they load every unported
  scene); put both back in `scenes/game_state.tscn` once the levels build in 3D.
- `WorldConfig`: only `pulse_radius` and the marine snow values are in world units so far;
  the room sizes and everything else are still pixels.
- ~~Rock tops are flat and every rock has one height~~: done in Phase B (the
  `LevelBuilder` gives each rock its rise and fall and drops it near doorways).

### Phase B — room grid and level flow
- [x] **Step 1 (play-tested next)**: `LevelBuilder` in 3D (ported in place; the plan
  stays in pixels: `WorldConfig.units_per_pixel`). Rooms, seals, outer rock, rock height
  rise and fall + doorway clear zones (`RockMesher.subdivide`, per-point heights), one
  mesh and one collider per room, the landmarks' footprints as plain rock, navigation
  on both maps (asynchronous map updates turned off: a new mesh is used from the next
  physics frame, before that paths came from the previous level for up to 5 frames).
  Ported: `Coral`, `PressureStation`, `EchoShard`, `AncientLight`, `LightHunter`,
  `Sentinel` (crest = `CreatureBody.crest_spines`, guard ring on the floor),
  `PlayerStatus` (the HUD's player block: health + oxygen + pulse). New: `SandTrails` +
  `SandTrailMaker` + `shaders/floor_surface.gdshader` (sand, ripples, furrows).
  Play-test stage `tools/level_test.tscn` (a stand-in level flow until the
  `StageManager`); `tools/test_levels.tscn` (67 checks).
- Measured (RX 7800 XT, 1920x1080, the largest level: 16 rooms, 13 creatures, pulsing,
  players walking): about 410 FPS, GPU 1.0 ms, render CPU 0.44 ms; no frame over
  16.7 ms (worst 10-13 ms); pulse rays up to 4-5 ms on the pulse frame. Sand trails:
  410 FPS on / 405 off, GPU 1.00 / 1.02 ms: no measurable cost. A level builds in
  0.4-1.0 s, of which the two navigation bakes are about half (hidden by the level fade).
- Quiet spaces at the start of each level (before anything wakes): 2-7 rooms of 7-16
  have no creature; the biggest group of creatures within each other's alert radius is
  1-3. Light hunters sense the Echo through rock from 22 units, so they are the ones
  that can make a level feel restless: watch them in the play-test.
- [x] **Step 1 play-test fixes**:
  - **Walking onto rock** (bug): the rock collider was the drawn mesh. Near doorways
    the rock drops to 10 px (0.2 units), below the middle of a body's rounded bottom
    (0.28-0.4), so sliding along the edge pushed the body up and nothing brought it
    down (floating motion, no gravity); creatures were put back to y = 0 but still slid
    in over low rock. Now every rock gets upright walls along its base outline, 3.5
    units tall and solid from both sides (`RockMesher.add_colliders`), and every body
    moves with `FloorMotion.move` (y back to 0 after each move). Convex prisms were
    tried first: a concave outline splits into thin slivers and a body pressing on one
    is pushed out the short way, into the rock. `tools/test_walls.tscn` pushes the
    Echo's, the Guardian's and a creature's shapes into every wall spot of every level
    (swim and lunge speed) plus the real players near every doorway: before the fix
    about 17 % of pushes ended on top of rock, now none.
  - **Sand trails**: no sonar-coloured glow of their own any more; a groove takes light
    and the pulse's afterglow like the rest of the sand, a little darker.
  - **Darkness**: first a faint light following each player; it read as a lamp.
    Replaced (second play-test) by a uniform deep-blue world ambient on the level
    surfaces that sinks into darkness like fog away from the camera's focus
    (`Darkness` + `shaders/world_ambient.gdshaderinc`, `WorldConfig.world_ambient_*`,
    a share per stage, times Brightness). Far rock is still only seen by the pulse.
  - **Trail outlines** (second play-test): the sonar's screen-space outline pass found
    the furrows' tilted normals as creases. The floor no longer tilts its normal and
    the pass ignores creases between two up-facing surfaces.
  - **Brightness**: the play-test liked 70 %, so that look is the new 100 % (player
    lights x 0.7; old settings files converted). Same 70-130 % range around it.
  - Measured after these: about 440 FPS on the largest level, GPU 0.9 ms. A single
    frame of ~30 ms sometimes shows on the benchmark's first pass (not the second);
    cause not found yet, render time per frame is unchanged.
- [x] **Sonar style**: the neon outlines read as lines drawn over the 3D game. Three
  looks were play-tested (A light wave, B point cloud, C soft outlines; same cost);
  **A was chosen**, B and C and the edge pass were removed. A then got a soft bright
  front band, soft shadows (penumbra, never black) and layered impact: flash, ripple,
  marine snow pushed out, deep thump (sound waiting for approval), camera shake.
  About 640 FPS on the largest level (GPU 0.78 ms, +0.13 ms for the new layers).
- [x] Brightness: the 70 % look is the new 100 % (a second time; settings version 3).
- [x] The Echo stirs the sand only lightly (no furrow) when she swims fast or low.
- [x] **Step 2 (play-tested next): `game.tscn` runs in 3D from the main menu through
  the whole Ocean.** `StageManager` (level fades, retries, counts, skill choice), the
  full `Hud` (shard count, awareness meter, skill icons, escape timer), `HurtVignette`,
  `PauseMenu`, lockdown rooms (the doorway rock rises out of the floor and sinks back:
  `RockGate`), the collapse escape, the three active skills, boss levels (arena door
  with a socket per shard, pillars as rock, bubble vents), `MusicDirector`,
  `AmbiencePlayer`, the `Game` autoload's worlds and skill catalog. Navigation rebakes
  (lockdown, door) run on a thread: no hitch. `tools/test_game.tscn` (73 checks),
  `tools/game_shots.tscn`. The pulse's thump is approved and in `sfx/`; the shadow
  fan's radial streaks are dithered away (same 7 taps).
- [ ] Boss levels end at an ancient light on the arena's Boss marker (the stage
  completes there) until the boss framework, the placeholder boss and the Angler are
  ported in Phase D.
- [ ] Still to port in Phase B's scope: the old big tests (`check_levels`,
  `test_creatures`, `test_skills`, `test_stuck`); their main rules are covered by
  `test_game`, `test_levels`, `test_core` and `test_walls` meanwhile.
- [ ] The HUD does not bloom over the 3D world (the glow is the 3D environment's); it
  reads well without it. Decide in Phase E whether it needs its own glow.
- [ ] **For the combat-feel pass** (noted in the pulse play-test): the gold Exposed
  ring on creatures is very bright and dominates the screen; tone it down then.
- [ ] Fish (harmless life) get a `SandTrailMaker` when they are rebuilt (Phase C/E).

### Phase C — look-dev room (step 1, waiting for review)
- [x] CC0 textures from Poly Haven (`assets/textures/ocean/`: Dense Sand, Rock Face, 1K
  albedo / normal / ARM, a `LICENSE.md` beside each, index `assets/models/LICENSES.md`).
- [x] Rock kit: **18 pieces from 13 real scanned rocks of Poly Haven** (CC0: Boulder 01,
  Coast Rocks 05, Rock 07 / 09, Rock Face 01 / 02, Rock Moss Set 01, Namaqualand
  Boulder 03-06, Boulders 01, Stones 01) -> `assets/models/rocks/ocean/ocean_rock_kit.glb`.
  `tools/fetch_rock_sources.py` downloads the geometry of the scans named in
  `tools/blender/ocean_rock_sources.json` into the git-ignored `.cache/rock_sources/`;
  `tools/blender/make_ocean_rock_kit.py` separates the loose rocks of a scan, welds,
  decimates to 120-480 triangles each (5,881 in the kit, 124 KB), drops UVs and
  materials and stands each piece on the middle of its base, scaled uniformly: technical
  steps only, the real shapes stay. Credits and changes in the folder's `LICENSE.md`.
  The first kit (`tools/blender/make_rock_kit.py` -> `ocean_rock_kit_blockout.glb`) was
  AI-designed, so by the no-AI-art rule it may not ship: it stays as a blockout for
  comparison and is not used by the look.
- [x] `WorldLook` (`worlds/ocean_look.tres`, `WorldConfig.look`): the floor / rock
  materials and the kit placement. `RockDresser` dresses each room's rock (pieces
  along every outline, more on wide tops, stones on the sand; MultiMesh per piece
  and room); the extruded rock stays as the core and the colliders are unchanged.
  Readability: stones lie only beside rock at least `pebble_min_rock_height` (0.5) high
  and reach `pebble_reach` (0.55) from it, so doorways and the ways through a room keep
  clear sand; the scanned stones are single pebbles (0.25 units), not clusters.
  **Irregular placement** (after a review found the walls reading like paved cobbles):
  walking a rock's outline, each spot rolls into a bare gap (`gap_chance`, a stretch
  `gap_scale_min`-`_max` x `piece_spacing` long), one big standout piece
  (`big_piece_chance`, scaled near `piece_scale_max`), a loose cluster of 2-3 smaller
  pieces (`cluster_chance`, jittered sideways, `cluster_spread` apart) or one ordinary
  piece at the random full `piece_scale_min`-`_max` range (now much wider: 0.6-2.0), each
  turned a random way round; `piece_spacing` is an average only, never a fixed cadence.
  Tops are thinned unevenly (`top_chance`) and their height varies more
  (`top_height_scale_min`-`_max`).
- [x] Shaders: `ocean_floor` (two texture layers, ripples in patches, sparkle that
  also flares in the pulse), `ocean_rock` (three-sided projection, strata, cracks,
  dark sandy base, silt on tops, moss in shelter, barnacles low), both with the depth
  tint (`surface_detail.gdshaderinc`), the world ambient, the sonar wave and the
  cut-away; `silt_haze` (a fog volume near the floor, see below).
- [x] **Silt haze, strengthened** (a review found it too faint to notice): `density`
  0.06 -> 0.16, `height` 1.6 -> 1.8, and a new `haze_base_share` (`WorldLook`, the
  value to tune: how much haze stays between the drifting clouds, 0 = only inside a
  cloud, 1 = an even layer) default 0.55, so it never drops to near zero between
  clouds the way it did before (the real bug behind "too faint"). It still barely
  shows on its own (no ambient is injected into it: `Darkness.volumetric_fog_
  ambient_inject` 0) but scatters visibly in the Echo's pulse and both players'
  lights, and its own accumulated depth along the view ray fades distant parts of a
  room into the dark on its own (built into Godot's volumetric fog: no extra distance
  logic needed), reading as depth without hiding anything close. Pictures (haze off /
  on, during a pulse, at game distance) in `docs/lookdev_ocean/` (`*_haze_off_*` /
  `*_haze_on_*`): `tools/haze_shots.gd`, `tools/lookdev_room.tscn -- haze <folder>
  [level]`.
- [x] `LevelBuilder.natural_look` **on by default after the review** (a world with no
  `WorldConfig.look` still falls back to the classic look regardless, so a future
  world renders as before until it gets its own look) / `set_natural_look`. The
  look-dev room keeps the K key to compare classic / natural:
  `tools/lookdev_room.tscn`.
- [x] Pictures in `docs/lookdev_ocean/` (old / new, at game distance from two spots and
  close, each dark / pulse front / afterglow, plus the lit overview), remade with the
  scanned kit and again after the irregular placement pass. Cost (RX 7800 XT, 1080p,
  vsync off): level 1 (9 rooms, 1,736 pieces) 945 -> 790 FPS (GPU 0.59 -> 0.75 ms),
  level 7 (16 rooms, 3,198 pieces) 942 -> 757 FPS (GPU 0.60 -> 0.75 ms); build
  +0.03-0.08 s; no frame over 16.7 ms in either look. Fewer, bigger, more varied pieces
  than the first pass (5,367 / 9,402) read as rock, not a paved surface, and cost about
  the same.
- [x] After the review: the natural look on in the game. Next: the characters.

### Phase C — character silhouette pass (step 2, waiting for review)
Blockout placeholders only (named `*_blockout`), to choose a silhouette before any final
model is made. The game still uses the capsules.
- [x] `tools/blender/make_character_blockouts.py` (Blender 5.2 headless, no source model):
  three variants each, rigged, about 2,000-2,300 triangles, in
  `assets/models/characters/blockout/` (`LICENSE.md` beside them, listed in
  `assets/models/LICENSES.md`).
  - Echo (pale silver, cyan / white glow, human legs and flat feet): A Leaf (broad leaf
    ears, arcing antennae, petal skirt, plume tail), B Comet (tall ears, crest, antennae
    and three tail streamers trailing back), C Bell (ear frill, two lantern antennae,
    bell skirt, veil tail).
  - Guardian (dark cloak, antlers, amber / gold trims and blade): A Stag (wide antlers,
    ragged mantle and long cloak, greatsword), B Spire (tall narrow: lyre antlers, glowing
    collar, slim cloak, scarf, long thin blade), C Bulwark (broad: pauldrons, wide
    swept-back antlers, knee-length cape, cleaver).
- [x] Rig: Godot humanoid bone names in T-pose (Mixamo animations retargeted to that
  profile play on it); the bare Guardian body for the Mixamo upload is in
  `mixamo_upload/`. Chains (antennae, ears, tails, cloak, scarf) sway with springs in
  Godot (`BoneSway`).
- [x] `CharacterModel` + `scenes/characters/*_blockout.tscn`; the shared character shader
  got a glow for the glowing parts.
- [x] `tools/character_test.tscn` (the real camera, darkness and pulse; keys 1-6 switch
  variants) and `tools/test_characters.tscn` (headless, 100 checks).
- [x] Pictures of every variant in `docs/character_blockouts/` (sheets with the lights
  up; at game distance: dark, pulse, afterglow, swimming).
- [ ] After the review: the chosen silhouettes become the final models (Mixamo rig and
  animations for the Guardian), `echo.tscn` / `guardian.tscn` switch from the capsule
  to `CharacterModel`, and the sword ability drives the model sword.

### Phase C — character blockouts, second pass (waiting for review)
After the first review: one final blockout each, the first variants kept for comparison.
- [x] Echo: the Bell body and lantern antennae + the Leaf ears + the Comet streamer tail;
  body glow dimmer (core, lanterns and tips lead); glowing eyes (a face).
- [x] Guardian rebuilt: tall, broad shoulders over a narrow waist, small helmed head, long
  legs, Stag antlers, ragged cape strips to the knee (bone chains), forward lean, long
  greatsword held out low at an angle, faint cool rim, gold on helm / shoulders / belt /
  wrists / knees, glowing eye slit.
- [x] Basic animations in code (`CharacterMoves`: `EchoMoves`, `GuardianMoves`): idle, swim
  / walk, the pulse pose, the sword swing following the slash of the `SwordAbility`.
- [x] Guardian option 2 prepared: `tools/blender/make_guardian_mixamo.py` puts the same gear
  on a Mixamo character (tried with a stand-in file only). **Needs a download**:
  `assets/models/characters/mixamo/README.md` (which character, how, and what to upload /
  download for the rig and animations of our own body).
- [x] `tools/test_characters.tscn`: 157 checks. Pictures: `docs/character_blockouts/final/`.
- [ ] After the review: Mixamo rig + clips for the Guardian, the models in `echo.tscn` /
  `guardian.tscn`, the sword ability hands its blade to the model.

### Phase C — character blockouts, third pass (waiting for review)
- [x] The Mixamo knight as the Guardian body: dropped (realistic style clashes);
  `make_guardian_mixamo.py` removed. Mixamo stays for his rig and animations only.
- [x] Guardian: the back cape replaced by a long scarf (two ragged, gold-edged tails on
  loose bone chains) and a short half-cape on the left shoulder; thicker arms and legs
  with gauntlets and greaves; a broad greatsword.
- [x] Echo: a slim skirt instead of the round bell, bluer pale silver (her warm light made
  her cream), softer leaf ears swept back.
- [x] Pictures retaken in `docs/character_blockouts/final/`; `test_characters`: 157 checks.

### Combat feel — Guardian melee (waiting for review)
First pass of the combat feel, following `docs/vfx_style_guide.md` (one tuning Resource
per effect, values in a `.tres` under `vfx/`).
- [x] **Hit feel** on every landed hit: `HitFeel` (`vfx/guardian_hit_feel.tres`) + the
  `CombatFeel` node the sword builds. A short hit stop scaled by the strength of the hit
  (quick 0.4, finisher 0.75, Exposed kill 1.0 -> 0.03-0.085 s, hard cap
  `CombatFeel.MAX_HIT_STOP` 0.09, never stacking, counted without the time scale so it
  lasts the same at any frame rate), a camera shake (0.035-0.18), the creature's white
  flash (`Creature.flash_hit`, 0.07-0.16 s), the stagger and knockback scales, and a light
  rumble on the attacker's own gamepad only.
- [x] **Slash VFX**: `SlashStyle` (`vfx/guardian_slash.tres`) + `SlashVfx` +
  `shaders/slash_arc.gdshader`. Gold now (the Guardian's colour, the Exposed ring's gold),
  in the guide's four stages: anticipation (a faint thin arc over the stretch about to be
  swept, during the finisher's wind-up), release (the leading edge sweeps with the real
  blade, a glint at its tip, a few sparks shed from it), impact (sparks out of the contact
  point and a flash on the floor there), fade (a scrolling noise eats the trail from
  behind).
- [x] **Second pass after the first review** (the first arc read as two swings standing up
  towards the camera in flat cream):
  - **one arc, never two** — the textured smear layer and its `slash_arc.png` are gone;
  - it **lies in the swing's plane** (the ground plane tipped `tilt_degrees` 20 towards
    the camera), so it reads as an ellipse round the Guardian;
  - it is a **crescent**: a point at the tail, widest near the leading edge, about a third
    of the old width (`width_ratio` 0.11 of the reach), outer rim exactly at the reach;
  - **near-white hot core on the outer rim** (`edge_color`, `core_share`), warm gold just
    inside it (`body_alpha_share`), transparent towards the inner side and the tail;
  - **its own clock** (`life_quick` 0.15 s, `life_finisher` 0.22 s): the arc is gone after
    that whether or not the hit is still playing, and `show_swing` cannot revive it (the
    first pass left a frozen arc on screen for the rest of the hit);
  - the **blade mesh casts no shadow** any more: the Echo's light threw a dark streak
    across the floor right behind the arc.
- [x] **Textures**: four sprites from the Kenney Particle Pack (CC0) in
  `assets/textures/particles/` with their `LICENSE.md` and a row in
  `assets/models/LICENSES.md` (`spark_streak`, `impact_star`, `blade_flare`, and
  `noise_cloud` for the dissolve).
- [x] `docs/.gdignore`: Godot no longer imports the reference and screenshot pictures in
  `docs/` (the per-folder `.gdignore`s and the generated `.import` files are gone).
- [x] **Exposed ring toned down** (`ExposedMark`): energy 3.0 -> 1.8, width 0.06 -> 0.042,
  opacity 0.5-1.0 -> 0.4-0.7, shorter ticks. It is a timer the Guardian reads, not an
  effect; at game distance it still reads, on screen it no longer dominates.
- [x] **No new sounds**: the sword's own impact sounds are kept; nothing is added until
  there is an approved recording.
- [x] `tools/combat_feel_test.tscn` (F6): flat arena, both players, three dummies and a
  boss-sized one; keys 1-6 switch hit stop / shake / flash / slash arc / sparks / rumble,
  7 the Exposed ring before / after, E Exposes the dummies.
  `-- shots <folder>` (with `--fixed-fps 60`) saves the pictures in `docs/combat_feel/`,
  and `slash_before_after.jpg` (made by hand from the two passes) sits beside them.
- [x] `tools/test_core.tscn`: 57 checks (8 new for the hit feel). `test_game` 73,
  `test_levels` 82, `check_scripts` 188 scripts, all green.
- [ ] After the review: the same `HitFeel` / effect-resource pattern for the Echo's skills
  and the boss attacks (Phase D).

### The hand-made Echo — idle animation (waiting for review)
Her first animation, on the hand-made model (`art/echo/echo_model.blend`, `EchoRig`).
Technical work only: no shape, colour, proportion or rest pose was touched.
- [x] **The pose** comes from the user's own drawing (`docs/ref/echo_idle_pose.png`, the
  top-left pair: front and side of the same pose) measured onto the rig: floating with a
  very slight forward lean, arms down and away from the body and swept back with soft
  elbows and open, slightly spread fingers, her left leg straighter and lower, her right
  knee bent with the foot drawn back, both feet pointed, head level with a small tilt.
- [x] **`tools/blender/make_echo_idle.py`** (re-runnable, every value tunable at the top
  of the file): it builds the pose, adds the idle motion over it, bakes frames 1-80 at
  24 fps into the action **"Idle"** (frame 80 repeats frame 1, so the loop is seamless and
  every frame is a keyframe to edit by hand in the Graph Editor), checks the posed mesh
  for clipping and renders the review pictures.
- [x] **The motion**: a float bob of the whole body (+/- 25 mm, 2.5 % of her height),
  breathing a fifth of a loop behind it (the chest lifts and settles; **no bone scale**:
  Blender bones pass their scale on, so an expanding chest would also swell the head and
  arms), the arms drifting after the bob joint by joint, a lazy leg sway with the toes
  kept pointed, and every soft chain (3 tails, 9 skirt chains per side, ears, antennae
  with their lanterns, cheek tufts) following through with a later phase and a softer
  swing at each joint.
- [x] **Checks in the script**: the pose is rebuilt to within 5e-6 of Blender's own
  evaluation, the loop closes exactly (0.0 between frame 80 and frame 1), the lowest point
  of the whole animation stays at z = -0.037 m, and no part is pushed into another one
  that it does not already touch in the rest pose (hands / toes against the body, hands
  and feet against the skirt and the tails).
- [x] **Pictures**: `docs/anim/idle/` — front, side and the game's 45 / 45 view of frames
  1, 20, 40, 60, and `idle_pose_against_drawing.jpg` (the drawing beside frame 1).
- [x] **In Godot**: `echo.glb` re-exported with the animation,
  `animation/import` loop mode set in `echo.glb.import`, and `CharacterModel` plays it
  through the new `idle_animation` export (`&"Idle"` in
  `scenes/characters/echo_final.tscn`). `tools/test_characters.tscn`: 165 checks (8 new
  for the idle); `check_scripts` 188, `test_core` 57, `test_game` 73, all green.
- [ ] After the review: her swim, pulse and downed animations the same way, then the model
  in `echo.tscn` in place of the capsule.

### The hand-made Echo — refinement pass (waiting for review)
Asked for by the user after seeing her in the game: improve the quality of the design,
not redesign it (silhouette, colours, materials, painted colours, every part and bone
name kept). The untouched file is `art/echo/backup/echo_model_before_refine.blend`.
- [x] **`tools/blender/refine_echo_model.py`** (one pass, refuses a file that had it):
  hands rebuilt (palm, 4 fingers + a lower thumb, middle longest, slight curve, soft
  knuckles, a loop at every joint; the span 9.3 -> 5.9 cm, the length still under the
  face height; bones on the new joints), skirt leaves rebuilt as smooth cupped petals
  with pointed tips (9 leaves, same place / size / colours), tails cupped, smooth, 8 mm
  thick (were 2 cm boxes), legs x0.92 long / x1.10 thick, neck 8 mm shorter / x1.12
  thick, head x1.10 (head = 15.9 % of her height, was 14.1 %), eyes x1.10 laid on the
  face, and the clean-up (a duplicate Crown, coincident vertices, the antennae open
  edges, Tail.001 scale, foot n-gons). `check_model`: 15,338 triangles (budget 16,000),
  0 problems (2 before).
- [x] **Idle**: an upright torso (no forward lean or back arch; `make_echo_idle.py`
  `POSE` / breathing), the fingers relaxed for the new hand; 0 clipping problems (the
  petal roots follow the body weights, the back petal lies 5 mm over the side petals and
  the middle tail). `echo_final.tscn`: lean 24 -> 11 degrees, scene bob 0.035 -> 0 (the
  Idle already floats her +/- 24 mm).
- [x] **Light**: her `PlayerLight` (unchanged for the world) no longer lights her own
  model (render layer 11, `CharacterModel.model_layers`); a new `FaceLight` lights only
  her model from in front of and above her face (no hot spot, no fog glow); the eyes
  glow 4.0 (`CharacterModel.glow_meshes`).
- [x] **Hands, second version** (the user approved everything else and asked for the
  hands again: from above the first fingers read as nubs, the thumb as a bump): the
  whole refine re-run from the backup with new hand values only (every other vertex,
  weight, colour, bone and Idle curve checked identical to 9c2955d): a narrower, shorter
  palm (3.35 cm), slender tapered fingers (middle 4.2 cm = 1.26 x palm, index 1.14,
  ring 1.17, little 0.96; about 6 -> 4.4 mm wide, were 9 mm), a thumb of 3.0 cm (0.71 x
  the middle finger) set low on the side, ~31 degrees out, two visible segments; hand
  7.5 cm = 0.72 x the face height. Idle: fingers curl less and fan a little, the wrist
  stays on the arm line. Fist (worst squash x0.52, was x0.37) and a new relaxed open hand
  pose in `pose_test_echo.py`; 0 Idle clipping; 15,658 triangles.
  Pictures: `docs/echo_refine/hands_v2/` (`sheet_hands.jpg`: top, side and palm, rest
  and Idle; the game camera sheets).
- [x] **Pictures**: `docs/echo_refine/` (before / after with the same cameras, the
  sheets, the game camera in the game darkness still and moving, the fist test in
  `after/rig_poses/`; `after/` shows the current model) and `docs/anim/idle/` again. `test_characters` 165,
  `check_scripts` 189, `test_core` 57, `test_game` 73, `test_levels` 82, all green.
