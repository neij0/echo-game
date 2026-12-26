# Echo — Project Rules

2D top-down co-op roguelite set in the deep ocean, for exactly 2 players (local co-op).
Target: PC (Steam).

## 3D conversion (branch `3d`, in progress)
The game is being converted to 3D (Godot 4.7, Forward+, orthographic tilted camera). `main`
keeps the 2D game, with its gameplay code frozen, until the 3D version has caught up. The plan,
the phases, the keep / adapt / rebuild verdict per system and **what is ported so far** (its
section 9) are in `docs/3d_conversion_plan.md`. Everything below this section still describes
the 2D game until a phase replaces it (this file is updated at the end of every phase).
- **Approved decisions**: rooms are built in code from the 11 existing 2D floor plans (the room
  scenes stay as data); 50 px = 1 world unit (lengths and speeds are divided by 50 when a
  system is ported, times and ratios stay); scripts are converted in place (same class and
  file names). The floor is the XZ plane, y is up; 2D (x, y) becomes (x, 0, y).
- **Camera** (`SharedCamera`, chosen by playing; all `@export`): yaw 45, pitch 45, speed
  compensation 100 % (every direction looks equally fast on screen: `ViewMotion`, used by
  players and creatures), keys follow the walls (two keys held run along a wall), the stick
  maps to the exact screen direction.
- **Performance target**: 60 FPS at 1080p on a mid-range GPU from about 2018.
- **Ported to 3D so far** (Phase A): `Player` + `scenes/player.tscn` / `echo.tscn` /
  `guardian.tscn` (the Echo wears her final model, see "Echo in the game"; the Guardian is
  still the placeholder `CapsuleBody`), `PlayerHealth`,
  `PlayerPressure`, `ReviveHelper`, `PlayerSkills`, `ActiveSkill` (base only), `PlayerLight`,
  `PlayerAudio`, `PlayerOverlay` (downed + revive rings), `PulseAbility`, `DistressPulse`,
  `GoalEcho`, `ReadyCue`, `SwordAbility` (placeholder blade), `CloseSense`, `PartnerMending`,
  `Creature` + `scenes/creature.tscn` / `creature_unkillable.tscn` (placeholder
  `CreatureBody`: one shape per `look`), `CreatureEyes`, `CreatureVoice`,
  `CreatureHeartbeat`, `CreatureStuckWatch`, `ExposedMark`, `SharedCamera`, `ViewMotion`,
  `Sonar` (replaces `SonarOverlay` + `PulseRing`: up to 4 pulses, `add_pulse` through the
  "sonar" group, `on_sonar_hit` on "sonar_targets"), `SonarAudio`, `Darkness` (a
  `WorldEnvironment`: ambient, fog, glow), `MarineSnow`, `AudioDirector` (3D positional
  sounds, the listener at the camera's focus), `RockMesher` (floor-plan polygon -> rock),
  `NavigationBaker` (navigation mesh from the floor plans: floor + rock outlines as
  obstructions; the agent radius must be a whole number of cells: 0.5 = 4 x 0.125),
  `ViewCutaway` (rock between the camera and a character is cut away) and `GlowLines`
  (glowing rings / arcs / lines on the floor, drawn over rock: the 3D `draw_arc`).
  Shaders are in `shaders/`.
  Phase B so far: `LevelBuilder` (plans in pixels as in 2D, builds in 3D: rooms, seals,
  outer rock, rock rise and fall + doorway clear zones, one mesh + collider per room,
  landmark footprints as plain rock, navigation on both maps with synchronous map
  updates), `Coral`, `PressureStation`, `EchoShard`, `AncientLight`, `LightHunter`,
  `Sentinel`, `PlayerStatus` (HUD player block), `SandTrails` + `SandTrailMaker` (sand
  furrows + puffs; `shaders/floor_surface.gdshader`).
  Phase B step 2 (**`scenes/game.tscn` runs in 3D, from the main menu through the whole
  Ocean**): `StageManager` (level fades, retries, counts, the skill choice; F6 loads
  `test_world_path` at run time), the full `Hud` + `HurtVignette`, `PauseMenu`,
  `EscapeEvent` (falling rock + dust round the camera's focus), `LockdownRoom` +
  `LockdownBarrier`, `ShardDoor` (both a `RockGate`: a slab of rock that rises out of
  the floor / sinks into it, solid only while risen), `BubbleVent`, the three actives
  `LurePulseSkill` / `ShieldSkill` / `DashSkill` (marks drawn with `GlowLines`; skill
  values with lengths are world units now), `MusicDirector`, `AmbiencePlayer`,
  `ArenaPillar` (plan data only: pillars are plain rock until Phase D). The `Game`
  autoload has the skill catalog again and loads its worlds by path the first time one
  is asked for (`world_paths`).
  **Boss levels**: the arena is sealed by its door until every shard is in, has its
  pillars and vents, and **ends at an ancient light on the Boss marker** (the stage
  completes there) until the boss framework and the Angler are ported in Phase D.
  **Navigation rebakes** (a lockdown closing / opening, the arena door opening) run on
  a thread (`NavigationBaker.bake_async`, `LevelBuilder._rebake_navigation_soon`,
  `navigation_rebaked`, `is_rebaking`): no hitch, the new mesh is used a moment later.
  **Additive marks** (`GlowLines`) are linear light: an alpha of 0.03-0.12 already
  reads clearly; higher ones turn white.
- **3D rules so far**: everything moves on the floor plane (y = 0) and distances are measured
  there (`Creature._flat_distance`). Physics interpolation is on: a node moved in `_process`
  (camera, markers, the sword) sets `physics_interpolation_mode` OFF and follows
  `get_global_transform_interpolated()`; a teleport calls `reset_physics_interpolation()`.
  Lit corals are read by duck typing ("corals" group: `is_lit`, `safe_radius`,
  `is_in_safe_zone`) until `Coral` is ported; a boss is recognised by `allows_mending`.
  Bodies move with `FloorMotion.move` (y stays 0). **Rock colliders are never the drawn
  mesh**: `RockMesher.add_colliders` puts upright walls (both sides solid) along each
  rock's base outline, from `collider_depth` below the floor to `collider_height` (3)
  above it, so a rounded body never slides up onto a low rock (doorway rock is only
  0.2 high). Convex prisms were tried and fail (a concave outline splits into slivers
  that push a body deeper in). `tools/test_walls.tscn` checks it.
- **Darkness** (3D): the ambient on everything (`Environment`, the stage's colour x
  0.042) stays near zero. The **world ambient** (`Darkness`,
  `shaders/world_ambient.gdshaderinc`) is the world's own faint deep-blue light from the
  far surface: uniform on the level surfaces (floor, rock, outer rock: materials
  registered with `Darkness.register_material`), sinking into darkness like fog with
  distance from the camera's focus (`world_ambient_fog_begin` / `_end`), so rock
  silhouettes on screen read faintly and the far layout still needs the pulse. No light
  follows a player (a follow light read as a lamp). Colour, energy and fog in
  `WorldConfig` (`world_ambient_*`), a share per stage
  (`StageDefinition.world_ambient_scale`: Ocean 1 / 0.85 / 0.7), times the Brightness
  option. **Brightness**: 1 (100 %) is the look the 3D play-tests chose (twice the old
  70 %: the player lights and both ambients were scaled to match); older settings
  files are converted (`GameState.SETTINGS_VERSION` 3, `OLD_BRIGHTNESS_BASES`).
- **Sonar = a wave of light** (chosen after three styles were play-tested; the outlines
  of the 2D game read as lines drawn over the 3D game): `shaders/sonar.gdshaderinc`
  `sonar_light` lights the level surfaces (floor, rock; the outer rock has
  `pulse_share` 0) as the front passes: a soft bright band (`wave_peak`, `wave_lead`,
  `wave_tail`, wrapping round surfaces by `wave_wrap`), shaded towards a point
  `wave_height` above the origin, then `wave_rest` fading over `wave_fade`. Shadows
  behind rock are soft (`sonar_pulse`: 7 taps of the occlusion rays, a penumbra that
  widens with distance behind the rock) and never black (`shadow_light_near` /
  `_far`). No outlines on rock; creatures show their own echo (`CreatureBody`). The
  impact, layered: **`PulseImpact`** (one per pulse, `Sonar.impact_style` =
  `vfx/echo_pulse_impact.tres`, `PulseImpactStyle`): the energy closes on the source's core
  for `gather_time` (0.07 s; the Echo's chest crystal, `get_pulse_core()`), then leaves as a
  thin translucent cyan shell riding the real front (`pulse_shell.gdshader`, gone at
  `shell_reach`), with a small glint and a short shadowed light that leaves the source's own
  model out (`get_pulse_light_mask()`). The shell is drawn **before** every character
  (render priority -5), so nothing is ever hidden by it (the old white ball burnt half of
  the picture round her for 10 frames; now 0 %); then a refraction ripple with the front
  (`pulse_ripple.gdshader`, a full-screen pass drawn only while a front expands,
  before the characters), the marine snow pushed outward (`sonar_push`), a deep
  thump (`SonarAudio.thump_stream`, `pulse_thump`) and a light camera shake
  (`SharedCamera.shake_strength`). Gameplay (reach, rays, `on_sonar_hit`, timing via
  `hold_time` + `fade_time`) is unchanged. The floor never tilts its normal (sand
  trails are albedo only).
- **Not ported yet**: every script and tool in **`legacy2d/`** (it has a `.gdignore`, so the
  editor never parses it; paths mirror the project; `git mv` a file back when its phase
  comes, see `legacy2d/README.md`): the boss framework and the bosses (Phase D), harmless
  life, light shafts, the debug draws (F2 / F3), the drop shadows, the level generator and
  the old scene tests / tools (`check_levels`, `test_creatures`, `test_skills`,
  `test_stuck`, `test_audio`, `test_boss`, `sim_boss_fight`, `ui_capture`, `sound_test`).
  Loading a world prints load errors for the scenes whose scripts are still there (life,
  bosses): harmless. **`tools/check_scripts.tscn`** lists every script outside `legacy2d/`
  that does not parse; it must stay at zero.
- **Sand trails** (`SandTrails`, one per level scene): a `SandTrailMaker` child (players,
  creatures; fish later) stamps a furrow into one texture that wraps over the world
  (`trail_window`, no scrolling); only makers within `active_radius` of the camera stamp;
  `fade_time` / `stir_fade_time` (exports); puffs (lit particles) above `puff_speed`. The
  floor shader only darkens the sand (albedo only, never the normal: no outline, no
  glow; the pulse's afterglow lights the groove like any other sand, a little darker),
  so a trail shows only where lit or in a pulse's afterglow. Teleports (> `max_step`) leave no furrow.
  The Echo floats (`SandTrailMaker` "Floating": depth 0, `stir_speed`,
  `near_floor_height`, `hover_height` or a parent's `get_hover_height()`): no furrow;
  only a light stir and faint, small puffs (`puff_strength`) when she swims fast or
  comes low over the floor.
- **Tests on this branch**: `tools/test_menus.tscn` (headless: every screen walked with
  simulated keyboard, gamepad and mouse input (splash, title, main menu + Options + question,
  Journey, story, and in `game.tscn` pause + its pages, skill choice, defeat, summary): a
  visible control always focused, D-pad / stick / keys move it (one stick step per push,
  repeats while held, no drift steps), A confirms, B goes back, the prompts follow the device
  used last, Xbox / PlayStation glyphs by the pad's name, each player's own side; scene changes
  only recorded, `Game.block_scene_changes`):
  `godot --headless --path . --fixed-fps 60 res://tools/test_menus.tscn`;
  `tools/test_game.tscn` (headless, the real `game.tscn` through
  `GameSceneLoader`: start + full HUD, level flow with the fade and the skill choice,
  defeat and retries per mode, lockdown (doorways, wave, oxygen, navigation), collapse
  escape, a boss level (door, vents, the stand-in light ends the stage), the three
  active skills, pause, started from the menus; and the QA regressions in
  `docs/playtest/gpt/verification.md`: the summary says "Progress saved" only when the
  save was written, both downed while a level fades in still ends in the defeat, the room
  plans are freed, a restart clears the pulses and cooldowns, a failed build keeps the
  level):
  `godot --headless --path . --fixed-fps 60 res://tools/test_game.tscn`;
  `tools/game_shots.tscn` (needs a window: pictures of those parts,
  `godot --path . res://tools/game_shots.tscn -- <folder>`);
  `tools/test_levels.tscn` (headless: every Ocean level builds in
  3D with every shard and the exit reachable, the level flow, stations, corals, Sentinel
  leash, light hunter, sand trails; prints the quiet-spaces report):
  `godot --headless --path . --fixed-fps 60 res://tools/test_levels.tscn`;
  `tools/test_walls.tscn` (headless, ~7 min: on every Ocean level, the Echo's, the
  Guardian's and a creature's collision shapes are pushed into every wall spot, sliding
  along it, at swim and lunge speed, plus the real players along every wall near a
  doorway; fails if anyone ends above the floor, inside a rock outline or outside the
  rooms; `-- N` = only world level N):
  `godot --headless --path . --fixed-fps 60 res://tools/test_walls.tscn`;
  `tools/test_core.tscn` (headless: creature senses, chase speeds,
  leash-aware chase speed, lunge, alerting, search, the unkillable creature giving up,
  navigation round a wall, sword reveal rules + Exposed kill, the hit feel (the hit stop
  is short, capped and never stacks; flash, stagger, knockback), close
  sense, distress pulse, sonar blocked by rock, the Echo's near light blocked by rock,
  revive decay, mending, goal arrow):
  `godot --headless --path . --fixed-fps 60 res://tools/test_core.tscn`; `tools/test_save.gd`;
  `tools/check_scripts.tscn`; `tools/test_echo_model.tscn` (headless: the Echo's final model in
  the game, see "Echo in the game"):
  `godot --headless --path . --fixed-fps 60 res://tools/test_echo_model.tscn`.
- **Natural look** (Phase C look-dev, reviewed and **on by default in the real game**:
  `LevelBuilder.natural_look` defaults true; a world with no `WorldConfig.look` still
  falls back to the classic look regardless, so a future world renders as before until
  it gets its own look). `LevelBuilder.natural_look` / `set_natural_look(on)` uses `WorldConfig.look`
  (`WorldLook`, `worlds/ocean_look.tres`: floor + rock `ShaderMaterial`s with CC0 Poly
  Haven textures, `shaders/ocean_floor.gdshader` / `ocean_rock.gdshader` /
  `surface_detail.gdshaderinc` (depth tint) / `silt_haze.gdshader` (a drifting fog
  volume: barely shows on its own, no ambient is injected into it, but scatters
  visibly in the Echo's pulse and both players' lights, and its own accumulated depth
  along the view ray fades distant parts of a room into the dark on its own, reading
  as depth without hiding anything close; `haze_base_share` keeps a floor under its
  cloud pattern so it never drops to nothing between clouds), and the rock kit
  `assets/models/rocks/ocean/ocean_rock_kit.glb`). **The kit is 18 real scanned rocks
  from Poly Haven** (CC0; boulders, coastal and mossy rocks, rubble, single stones):
  `tools/fetch_rock_sources.py` downloads the scans listed in
  `tools/blender/ocean_rock_sources.json` (geometry only, into the git-ignored
  `.cache/rock_sources/`) and `tools/blender/make_ocean_rock_kit.py` reduces them
  (loose parts separated, welded, decimated to 120-480 triangles each, 5,881 in the
  kit, no UVs or materials, scaled uniformly and stood on the middle of their base):
  technical steps only, no shape is modelled. `tools/blender/make_rock_kit.py` and its
  `ocean_rock_kit_blockout.glb` are **blockout only, not used by the game** (AI-designed
  shapes may not ship). Kinds: boulder, chunk, slab, overhang, rubble, pebbles.
  `RockDresser` puts kit pieces along each rock outline (only looks; the colliders stay
  `RockMesher.add_colliders` on the outline); stones lie on the sand only beside rock at
  least `pebble_min_rock_height` high, so doorways and the ways through a room stay
  clear. Licences: `assets/models/LICENSES.md` and the folder's `LICENSE.md`.
  **Look-dev room**: `tools/lookdev_room.tscn` (F6; the level test with creatures frozen
  and no oxygen drain): K = classic / natural look, H = silt haze, plus the level-test
  keys. `-- look <folder> [level] [pictures]`: old / new pictures (dark, pulse front,
  afterglow, close, lit) + FPS of both looks.
- **Atmosphere** (chosen 2026-12-24, **active in the Ocean**: A Deep Calm in open / calm rooms,
  B Cinematic Abyss in tunnels / dangerous rooms / boss arenas, C Bioluminescent in one or two
  special rooms a stage; pictures + numbers in `docs/lookdev_world/applied/README.md`, the
  comparison it was chosen from in `docs/lookdev_world/README.md`). Four levels:
  - **Game-wide**: `Atmosphere` (a node in `game.tscn` and the level test; knows no world) hands
    one `AtmosphereLook` to the "atmosphere_listeners" group (`apply_atmosphere(look)`:
    `Darkness`, `Sonar`, `LevelBuilder`). **null = the baseline: every system uses its own
    values.** A look changes only colour and mood: tints are hue only (`match_luminance`), the
    grade (`grade_curve`, 1024 float steps stored linear) never lifts the dark, the pulse's extras
    (`mist_glow` in the silt haze, `life_glow` on moss + sand, `grain_share` for the sand's glint)
    are multiplied by the pulse's light and its rock shadows; no extra pass, no auto-exposure;
    the base fog density is not exposed. `vignette` / `grain` are 0.
  - **World**: `WorldConfig.atmosphere` (`WorldAtmosphere`; Ocean:
    `worlds/ocean/atmosphere/ocean_atmosphere.tres`): `looks` per mood (free names), `room_moods`
    per room scene, `base_mood`, `secret_moods`. `enabled` off = the whole world in its baseline
    (the fallback). **A world without one keeps its own baseline and inherits nothing.**
  - **Level**: `LevelDefinition.atmosphere` (`LevelAtmosphere`,
    `worlds/<world>/atmosphere/level_<stage>_<level>.tres`): `base_mood`, `cell_moods`,
    `secret_cells`, its own `looks`. Order: cell > level > kind of room > world. The mood
    `baseline` shows the baseline.
  - **Local**: `LevelAtmosphere.zones` (`AtmosphereZone`: a rectangle in rooms + a look; wins over
    the rooms).
  The shared camera's focus picks the zone (never one player alone; while the camera still slides
  in after a level start the players' middle does): `transition_time` 2.2 s, `hysteresis` 1.5
  units; a zone is kept until another is entered; a blend starts from what is on screen; a new
  level / restart snaps and forgets the found secrets. **Secret zones** do not exist for the
  atmosphere until a player is `discovery_depth` (4) inside, so the look never gives a room away
  (Ocean: every "special" room; the game has no real secret rooms yet).
  **Readability** (tool `tools/readability.tscn`, window, `--fixed-fps 60`, `-- <folder> [pulse
  combat hurt dark sense downed stress]`, or `bench` alone without `--fixed-fps`; results and
  before / after in `docs/readability/README.md`): `AtmosphereLook.sensed_gain` gives a creature
  felt by the close sense back what the look's grade takes off it. Nearly all there is to see
  of it is the glow of its eyes, so `CreatureEyes` applies it, to sensed creatures only, never
  to the lunge flare (A 1.005, B 1.04; small steps, they sit at the bloom's threshold: measure
  again when a grade changes). The pulse's glow in the silt haze keeps `mist_margin` away from
  rock shadows, so it never lights the water in front of a hidden creature.
  **C's sand grains** (`ocean_floor.gdshader` "life" group) are world-fixed, sparse, soft and
  never smaller than `life_min_pixels`, so they do not twinkle while the camera moves; C stays
  blue-teal: green means a safe coral.
  Tools: `atmosphere.show_only(look)` shows one look everywhere; `tools/lookdev_room.tscn` keys
  Z (by room / one look), V (next look), X (vignette + grain), G (the Echo's skin), `-- atmosphere [rounds]` = the
  benchmark (baseline, by room, always changing; alone, with a window);
  `tools/atmosphere_applied.tscn` (window, `--fixed-fps 60`, `-- <folder> [c_fix rooms darkness
  readable transitions]`: pictures + `visibility_log.txt`; `py tools/atmosphere_twinkle.py
  <folder>/raw` = the sparkle over consecutive frames); `tools/lookdev_world.tscn` (window,
  `--fixed-fps 60`, `-- <folder> [quick] [pulse players creatures passages combat boss]`: every
  look of one paused frame; `-- <folder> preview <0-3>` with `--fixed-fps 30 --write-movie`);
  `tools/test_atmosphere.tscn` (headless):
  `godot --headless --path . --fixed-fps 60 res://tools/test_atmosphere.tscn`.
- **Combat feel — Guardian melee** (first pass, review pending; `docs/vfx_style_guide.md`:
  one tuning Resource per effect, its values in a `.tres` under `vfx/`).
  **Every landed hit** goes through `CombatFeel` (built by `SwordAbility`) with the values
  of `HitFeel` (`vfx/guardian_hit_feel.tres`): a short **hit stop** scaled by the hit's
  strength (quick 0.4 / finisher 0.75 / Exposed kill 1.0 -> 0.03-0.085 s; hard cap
  `CombatFeel.MAX_HIT_STOP` 0.09 s; **never stacks**, a second hit can only lengthen the
  running one; counted without the time scale, so it lasts the same at any frame rate and
  always ends, even on a scene change), a **camera shake** (0.035-0.18), the creature's
  **white flash** (`Creature.flash_hit`, 0.07-0.16 s), the stagger and knockback scales,
  and a light **gamepad rumble** on the attacker's own pad (`Player.joypad_device`;
  nothing on the keyboard). Each part can be switched off on its own (the test below).
  **The slash** is `SlashVfx` + `SlashStyle` (`vfx/guardian_slash.tres`) +
  `shaders/slash_arc.gdshader`, **gold** (the Guardian's colour, the same gold as the
  Exposed ring), and it is the **only** slash visual: **one arc, never two** (the first
  pass drew a band and a textured smear over it, which read as two swings in a pale
  cream slab; the smear and its sprite are gone, and the blade mesh casts no shadow any
  more, which had put a dark streak across the floor behind the arc).
  The arc is a **crescent lying in the swing's plane**: the ground plane tipped
  `tilt_degrees` (20) towards the camera, so in the tilted view it reads as an ellipse
  round the Guardian; its outer rim is exactly the blade's reach, it comes to a point at
  the tail and is widest near the leading edge (`width_ratio` 0.11 of the reach,
  `widest_at`, `lead_width_share`), near-white at the rim (`edge_color`), gold just inside
  it and transparent further in. The guide's four stages: anticipation (a faint thin arc
  over the stretch about to be swept, during the finisher's wind-up), release (the leading
  edge sweeps with the real blade, a glint at its tip, a few sparks shed from it), impact
  (sparks out of the contact point + a flash on the floor there), fade (a **scrolling
  noise** in the shader eats the trail away from behind). The arc has **its own clock**
  (`life_quick` 0.15 s / `life_finisher` 0.22 s, started by `SwordAbility` at the release):
  it is gone after that whether or not the hit is still playing, and `show_swing` cannot
  bring it back. Sprites: **Kenney Particle Pack** (CC0) in `assets/textures/particles/`
  (licence file + a row in `assets/models/LICENSES.md`); greyscale, so every colour comes
  from the `.tres`.
  **No new sounds**: the sword's own impact sounds are kept (new ones wait for a recording).
  **An Exposed kill** = `KillBurst` + `KillBurstStyle` (`vfx/guardian_kill_burst.tres`): a thin
  gold ring on the floor (radius 0.95, 0.28 s, behind the characters) + rising embers, from 6
  fixed slots (nothing piles up). It replaced a big over-bright ring with rays.
  **Hurt flash** (`HurtFlash` + `HurtFlashStyle`, `vfx/hurt_flash_echo.tres` cyan-white /
  `hurt_flash_guardian.tres` gold-white): the body of whoever was hit lights up flat for
  ~0.17 s (`PlayerHealth.hit_taken`, so the downing hit too); no wave, no light. It writes
  only its own two shader values (`flash_color`, `flash_amount`), ends on exactly 0, and a new
  hit restarts it (never adds up). The red screen edge stays.
  The **Exposed ring** (`ExposedMark`) was toned down (energy 3.0 -> 1.8, width 0.06 ->
  0.042, opacity 0.4-0.7, shorter ticks): it is the timer the Guardian reads, so it must
  stay legible at game distance without dominating the screen.
  **Test stage**: `tools/combat_feel_test.tscn` (F6): a flat arena, both players, three
  dummy creatures and a boss-sized one (they stand still, never chase, never hurt anyone
  and never die). Keys: 1 hit stop, 2 shake, 3 flash, 4 slash arc, 5 sparks, 6 rumble,
  0 all on / off, 7 the Exposed ring before / after the pass, E Expose the dummies,
  R restart. `-- shots <folder>` (run it with `--fixed-fps 60`) saves the slash frame by
  frame, the frames round a hit and the ring before / after: `docs/combat_feel/` (where
  `slash_before_after.jpg`, made by hand, shows the first pass beside it). `docs/` has a
  `.gdignore`, so Godot never imports the pictures in it.
- **Character blockouts** (Phase C silhouette pass, second review pending; the game uses
  the hand-made final Echo and the Guardian's capsule, never a blockout; **placeholders,
  not final art**; the pictures in `docs/ref/` are mood
  references only). Made by `tools/blender/make_character_blockouts.py` ->
  `assets/models/characters/blockout/`. **Final blockouts**: `echo_blockout.glb` (a
  slim skirt and lantern antennae, soft leaf ears swept back, the Comet streamer tail,
  glowing eyes; pale blue-silver so her warm light does not turn her cream;
  the body glow dim, brightest on core, lanterns and tips) and `guardian_blockout.glb`
  (tall, V shape, small helmed head, long legs, Stag antlers, gauntlets and greaves, a
  long scarf round the neck with two ragged gold-edged tails trailing behind (`Scarf*`
  chains), a short half-cape on the left shoulder only (`Cloak*`), gold on helm /
  shoulders / belt / wrists / knees, a glowing eye slit, a broad greatsword on its own
  `Sword` bone; faint cool rim; body, shoulders and legs stay in view). The first variants stay for
  comparison (`<character>_blockout_<a|b|c>.glb`: Echo Leaf / Comet / Bell, Guardian
  Stag / Spire / Bulwark). The Guardian keeps this own body (a Mixamo knight as the body was dropped: its
  realistic style clashes); `assets/models/characters/mixamo/README.md` says what to
  upload / download for his Mixamo rig and animations (raw Mixamo files stay out of git). **Basic animations in code** (`CharacterMoves` resources:
  `EchoMoves` idle / swim / pulse pose, `GuardianMoves` guard stance / walk / sword
  swing: every frame the bones are aimed again; the swing follows
  `SwordAbility.get_blade_direction()`), until Mixamo clips replace the Guardian's. Rig: Godot humanoid bone names (T-pose) plus
  bone chains `<Name>_1 ... <Name>_end`. **`CharacterModel`**
  (`scenes/characters/echo_blockout.tscn` / `guardian_blockout.tscn`) shows a model in
  place of the `CapsuleBody`: the shared `character.gdshader` on every surface (the
  model material gives the colour and the glow: `glow_color` / `glow_energy`), the
  outline through rock, a pose (`pose`: bone -> the direction it points along), facing,
  hover + bob, lean, pulse flare, downed; every chain gets a **`BoneSway`** (a
  `SpringBoneSimulator3D` + a slow drift; `BoneChainSettings` per chain name: stiff
  enough that it trails without streaming out flat: trail per joint is about
  drag x speed / stiffness). **Silhouette test**: `tools/character_test.tscn` (F6; the
  core test stage with the players wearing the models): 7 / 8 the final Echo / Guardian,
  1-3 / 4-6 the first variants, 0 capsules,
  L studio light, Z close view; `-- pictures <folder> [variants]` saves the front / side
  / back sheets, the sheet of the moves and the game-distance pictures (dark, pulse,
  afterglow, swing, moving) (`docs/character_blockouts/final/`; the first review's
  pictures are in `docs/character_blockouts/`). `tools/test_characters.tscn` (headless:
  rig, shader, colours, feet, pose, chains drift / trail / settle, the moves; and the
  hand-made Echo's Idle: it plays by itself, lasts `idle_min_length`-`idle_max_length`
  (6 s), loops without a seam in pose or speed (`idle_seam_accel_ratio`), floats her and lets
  the soft parts follow through; her swim run: blends, Stop, reversal, bank, no pops; her
  face: one painted eye mesh, eyes, brows + mouth in the face shader (no depth writes, no rim), the glow
  mask, the compressed 1024 x 512 texture with white corners, drawn after the body, the mouth's keys):
  `godot --headless --path . --fixed-fps 60 res://tools/test_characters.tscn [-- log]`.
- **Guardian v5 study (educational, must NEVER ship)**: an AI-built prototype that tests
  proportions and problems early and teaches the user to model the final Guardian by hand. All its
  meshes, .blend / .glb files, scripts and its own test copy of the game stay outside the repo in
  `C:\Users\NEIJ0\echo-studies\guardian_v5\`; nothing from it may be imported, copied, traced
  or re-topologised into the game. The repo only holds its documents and review pictures:
  `docs/guardian_study/` (`README.md` = the milestone 1 report, `plan.md` = the 7 milestones,
  `guide_ar_m1.md` = the Arabic guide; `milestone2.md` + `guide_ar_m2.md` = the armour, first version;
  `milestone2_refinement.md` + `guide_ar_m2_refined.md` = its artistic refinement, approved and locked;
  `milestone3.md` + `guide_ar_m3.md` = head and antlers, approved with eyes C and 1.5 cm tips, locked;
  `milestone4.md` + `guide_ar_m4.md` = hands and sword, `milestone4_polish.md` = its polish round (broad sword,
  star guard, new grip change), approved and locked; `milestone5.md` + `guide_ar_m5.md` = cape, scarf and
  boots correction, `milestone5_polish.md` = its polish round, approved with boots A and the 121 cm hem: all shapes
  locked; `milestone6.md` + `guide_ar_m6.md` = materials and readability, approved with look B (Royal
  Gold); `milestone6_polish.md` = its polish round, approved with option E (B darker + low edge), the
  final look; `final_summary.md` = decisions, numbers and every open item); pictures that contain the reference are
  `docs/ref/guardian_study_*.jpg`. **Closed 2026-12-26: milestones 1-6 approved and locked, milestone 7 (rig and animation) deferred.**
- **Hand-made final Echo** (modelled by the user in Blender; tools never make or change
  character shapes, except the one **refinement pass** the user asked for on 2026-12-13,
  see below): `art/echo/echo_model.blend` (front / side / back pictures from
  `docs/ref/echo_*.png` on orthographic image empties, scaled so the head top = the
  blockout's 1.007 m; metres = Godot units; faces -Y; collection "Echo" = the model).
  Scripts (Blender headless, guide in `art/echo/README.md`): `crop_reference.py` (cuts
  the reference sheet), `setup_reference.py` (makes the .blend; refuses to overwrite it
  without `-- --force`), `tools/blender/check_model.py` (`-- --collection Echo --budget
  16000`; report only: triangles, flipped / inside-out
  normals, non-manifold, loose, unapplied transforms, height, file size; exit 1 on
  problems), `export_to_godot.py` (the "Echo" collection ->
  `assets/models/characters/final/echo.glb`, the Echo of the game). The exported Echo
  (materials Body / Glow / Petal, painted gradients in the colour attribute "Attribute"
  on the Petal parts) is shown by `scenes/characters/echo_final.tscn`
  in `tools/character_test.tscn` (key E; `-- pictures <folder> final`): `CharacterModel`
  `use_vertex_colors` (the shared shader multiplies the vertex colours) and
  `glow_materials` (material name -> glow energy, for a glowing part whose material has
  no emission: the Blender Glow material has none; its colour is the glow); the chosen
  size is 1.30 (`echo_final.tscn` `CharacterModel.model_scale`, the look only, the
  collision stays); key 9 cycles `final_scales` 1 / 1.15 / 1.3, starting at the chosen
  1.30. The scene bob is 0 (the Idle floats her) and the lean while moving 11 degrees;
  `glow_meshes` (mesh name -> glow energy, wins over `glow_materials`) makes the painted
  eyes ("Eyes") glow 1.5 (the crystal and lanterns 2.5); `model_layers` puts every mesh of
  the model on render layer 11. **Rig** (`tools/blender/rig_echo.py`, refuses if `EchoRig` exists):
  `EchoRig`, joints measured on the mesh; humanoid bones (`.L` / `.R`) mapped onto
  `SkeletonProfileHumanoid` by `tools/setup_echo_bone_map.gd` (writes the BoneMap into
  `echo.glb.import`; Godot renames them, e.g. `LeftUpperArm`, skeleton `GeneralSkeleton`);
  extras keep their names (`Toe1-5_1/2`, `TailMid` / `TailLeft` / `TailRight_1-6` + `_end`,
  `Antenna_1-4` + `Lantern`, `Ear_1-3` + `_end`, `Skirt1-7_1/2` + `_end`, `SkirtFront`,
  `SkirtBack`, `Crown`, `CheekTuft`; `CharacterModel` sways no chain of it: the baked Idle below moves them). Body
  weights = Blender's automatic weights on a cleaned copy; thin parts = smooth chain
  weights; the Antenna curve became a mesh and the Eye's Shrinkwrap was applied (originals
  in the excluded collection "Echo sources (not exported)"). Test poses:
  `tools/blender/pose_test_echo.py` (fist and a relaxed open hand among them; compared
  with the rest pose itself; pictures in
  `docs/echo_refine/after/rig_poses/`, from before the refinement in
  `docs/character_blockouts/final_echo/rig_poses/`).
  **Refinement pass** (`tools/blender/refine_echo_model.py`, run once; refuses a file
  that already had it, scene property `echo_refine_pass`; the file before it:
  `art/echo/backup/echo_model_before_refine.blend`; re-run from that backup to change a
  step: everything else comes out identical): the hands rebuilt (one quad mesh: a small
  narrow palm 3.35 cm, long slender tapered fingers (middle 4.2 cm, index 3.8, ring 3.9,
  little 3.2), a real thumb 3.0 cm set low on the side and turned ~31 degrees out, loops
  at every joint; hand 7.5 cm = 0.72 of the face height; bones on the new joints, same
  names; second version after the review: `docs/echo_refine/hands_v2/`), the skirt leaves rebuilt as smooth cupped petals with pointed tips (same count,
  place, size and sampled colours; root rows take the body weights), the tails cupped,
  smooth and 8 mm thick, legs x0.92 long / x1.10 thick, neck 8 mm shorter / x1.12 thick,
  head x1.10, eyes x1.10 laid on the face, clean-up (duplicate Crown, coincident
  vertices, Tail.001 scale, foot n-gons). **Step 6, shoulders** (asked for on 2026-12-14;
  `SHOULDER_*` values; the approved model before it:
  `art/echo/backup/echo_model_before_shoulders.blend`): only the shoulder of the body
  cage changes: a flatter shoulder line, a soft rounded cap ~6 mm wider, rounder upper-arm
  rings (were a flat slab), re-spaced loops + a new ring R3b, a rounder armpit; the
  UpperArm head (= Shoulder tail) moved out under the cap to (0.073, -0.050, 0.727) and
  the shoulder rings weighted by hand, both tuned with poses (no surface crossing; less
  squash than before in every pose); every bone keeps its roll axis. Pictures:
  `docs/echo_refine/shoulders/` (`render_echo_views.py -- --shoulders <folder>`, `--sheet`).
  The pass is deterministic: re-run from the refine backup, every other step comes out
  identical. `refit_hand_bones.py` / `weight_hand_root.py`
  match the old hand and refuse the refined file. Pictures with the same cameras:
  `tools/blender/render_echo_views.py` (`docs/echo_refine/before|after/`, `--sheet` ->
  `docs/echo_refine/sheet_*.jpg`) and the game camera in the game darkness
  (`tools/character_test.tscn -- pictures <folder> refine`, in `<before|after>/game/`).
  **Idle animation** (`tools/blender/make_echo_idle.py`, re-runnable, every value tunable
  at the top of the file; technical work only, no shape is touched): the action **"Idle"**
  on `EchoRig`, frames 1-145 at 24 fps (6 s), **every bone keyed on every frame** so the
  curves can be edited by hand in the Graph Editor, frame 145 copying frame 1 (pose and
  speed continuous across the seam: `seam_speed` prints the step / acceleration change
  there beside the largest elsewhere). Its base pose is the
  user's own drawing `docs/ref/echo_idle_pose.png` (the top-left pair) measured onto the
  rig: floating upright (posture pass 2026-12-20: the body turned back 3.5 degrees at the
  Hips so the line hips -> neck is vertical, the low leg plumb; backup
  `art/echo/backup/echo_model_before_face.blend`), her left leg straighter and lower, her
  right knee bent with the foot drawn back, toes pointed, the head level with a 1 degree
  tilt. **Arm pass (2026-12-21**, backup `art/echo/backup/echo_model_before_idle_v2.blend`):
  the old arms (51 degrees from vertical, near-straight, swept back) read as a T from the
  game camera, which foreshortens the downward part. The arms are now aimed in the
  UpperChest's frame (`ARMS`, per side: shoulder `drop` / `shoulder_forward`, upper arm
  `out` 28 / 20 degrees from the body (left / right) and `forward` 9 / 24, `elbow` 12 / 24,
  `forearm_out`, the wrist bent out / back, `hand_twist`), the fingers relaxed with their own curl and fan
  each (`IDLE_FINGERS`, turns in each finger's rest frame, carried with the hand), and
  left / right differ everywhere. Over it, layered with whole cycles per loop: a float bob
  (42.8 mm travel, 1 cycle) with a small drift, breathing by rotation (2 cycles; **never
  bone scale**: Blender bones pass scale to their children, so an expanding chest would
  swell the head and arms), a hips balance, a curious head yaw, the arm balance
  (`ARM_MOTION`: the wrists and fingers later than the upper arm, the right side on its own
  timing), a lazy leg sway, and every soft chain (tails, skirt leaves, ears, antennae +
  lanterns, cheek tufts) on its own cycles (`CHAIN_CYCLES`) with a later phase and a softer
  swing per joint. `CHECK_FRAMES` (every 4th frame) and `PICTURE_FRAMES` (every 18th) cover
  the whole loop. The script also checks that the loop closes, that nothing new clips (0 over
  the loop), and renders the review pictures + strips to `docs/anim/idle/`
  (`-- pictures <folder>`; `-- no-save` tries a change without saving). After a change, run
  `make_echo_swim.py` again (its Stop is rebuilt to end on the new Idle frame 1; Swim and
  Dart come out identical). In the game:
  `export_to_godot.py` carries the action into `echo.glb`, the loop mode is set in
  `echo.glb.import`, and `CharacterModel.idle_animation` (`&"Idle"` in `echo_final.tscn`)
  plays it as soon as the model is shown. Validation in the real game:
  **`tools/echo_pose_fix.tscn`** (needs a window, `--fixed-fps 60`; extends
  `echo_in_game.gd`; `-- <folder> [before_after directions close strip regressions]`, or
  `video` with `--fixed-fps 30 --write-movie <file.avi>`): before / after (the old animation
  library is `tools/echo_pose_fix_before.res`, swapped onto the same model in the same
  scene), the Idle facing 8 ways at four loop phases and the moment each arm reads widest on
  screen (angle from her body line, every frame of a loop), close-ups with the real camera
  framing her alone, the Idle strip, and the transitions round the Idle tracked for pops;
  pictures + `motion_log.txt` in `docs/echo_pose_fix/` (widest arm: before 96-122 degrees,
  after at most 61, the back view). **Petal gap tweak (2026-12-23): the Idle is LOCKED**
  (numbers only, against b30ef7a; the extra word `v2` makes that Idle the "before":
  `tools/echo_pose_fix_before_v2.res`, pictures in `docs/echo_pose_fix/06_petal_gap/`): the
  hands keep a clear gap to the outer petals over the whole loop (front at least 17 mm, was
  0; game camera, facing it, at least 14), the left arm relaxed at her side and the right
  one reaching forward with the elbow more bent, more and later wrist / finger
  follow-through; widest arm 74 degrees. An arm pointing straight along the view reads any
  angle (the log's 176 at facing 225: 4-37 mm long on screen), not a wide silhouette.
  **The face** (applied 2026-12-20: face option **B**'s mouth + the **wide eyes** the user
  asked for after B+ read tall, narrow, close-set and cross-eyed: proportions of their
  reference picture, never copied: 38.0 x 27.2 mm seen from the front (1.40 : 1), 28 mm
  apart, the iris placed so it sits in the middle of the eye seen from the front
  (`gaze_iris_a` measures the head's curvature), a small white at both corners with no
  outline round it (soft shades only), a dark navy upper liner boldest at the outer top
  running into a small soft flick, the iris deep teal at the top to glowing cyan at the
  bottom; no nose / brows / blush). `tools/blender/apply_echo_face.py` (**re-runnable**: it
  always opens `art/echo/backup/echo_model_before_eyes.blend`, never writes it again, builds
  the face and saves `echo_model.blend`; every design number at its top; `-- --measure`
  prints the design seen from the front; `-- --pictures <folder> [--before <jpg>]
  [--reference <png>]` renders only, the reference comparison goes to `docs/ref/` only) uses
  the decal / iris / mouth helpers of `tools/blender/make_echo_eye_variants.py` (which still
  makes the old variant pictures and never saves the model): **`Eyes`** = both eyes as one
  decal object, one material `Eyes`, two packed textures: `EchoEyes` (1024 x 512, her right
  eye in the left half, the lit share baked in, alpha = the outline) and `EchoEyesGlow`
  (512 x 256 RGB glow mask: the iris glows, the highlights a little, pupil / liner / white
  not); the skin's own cage faces round each eye at the game's subdivision, with the
  skin's bone weights + Armature, `Lift` 0.5 mm along the normals (export / viewport), and
  render only `RenderSubdivision` + `RenderOnSkin` (laid on the finer render skin).
  **`Mouth`** = B's mouth strip centred on the mirror plane (world x = 0.0055), shape keys
  `neutral` (gentle smile) / `smile` / `open` / `sad` (Godot blend shapes). The old `Eye` is
  in the excluded "Echo sources (not exported)". Both eye textures are VRAM-compressed
  (`echo_EchoEyes.png.import`: BPTC, high quality; `echo_EchoEyesGlow.png.import`: S3TC).
  In Godot: `CharacterModel.face_meshes` ("Eyes", "Mouth" in `echo_final.tscn`) get
  **`shaders/character_face.gdshader`** (`CharacterModel.FACE_SHADER`: `blend_mix,
  depth_draw_opaque, cull_back`, writes ALPHA so it stays in the transparent pass the sonar
  skips, and writes no depth at all; `use_paint` / `paint_texture`, `use_glow_mask` /
  `glow_texture` from the material's emission texture, `depth_bias` = units towards the
  camera in depth only, through POSITION, orthographic and perspective; no rim uniforms at
  all, so the mouth has no rim either), no see-through pass, no shadow,
  `face_render_priority` 1 (drawn after the body), `face_depth_bias` 0.0015 (no flicker
  against the skin at the game camera or close; nothing shows through from behind). The body
  shader (`character.gdshader`) has no face code. Pictures: `docs/echo_face/final/` (front,
  3/4, both temples, the four expressions, close-up, paint + glow, `before_after_eye.jpg`),
  `docs/echo_face/final/godot/` (`tools/character_test.tscn -- pictures <folder> face`: close
  front / 3/4 / back / back 3/4 and the game camera, still, from behind and swimming, four
  frames each, the game-camera head enlarged x8); the variants in `docs/echo_face/eyes/`;
  guide in `art/echo/README.md`. From the game camera an eye is a few pixels and the mouth
  is hidden: the face is for close-ups / cutscenes.
  **Reference pass** (2026-12-20; its **Eyes+Brows** version is applied since 2026-12-21,
  replacing the wide eyes above, see the sculpt pass below): the user asked for the face to **follow their
  reference closely and look premium in close-ups** (the wide eye read like a plain human
  eye). `apply_echo_face.py` now holds that design: a big rounded eye (32.8 x 37.8 mm seen
  from the front, inner corners 29 mm apart), a tall oval iris (80 % of the eye's width,
  93 % of its height; white only as slivers at the corners), centred by `gaze_iris_a`, a
  thick navy liner on the edge with one smooth width profile round the whole outline
  (`LINER_PROFILE`: the top, the inner side, the thin lower line at the outer bottom) and a
  flick whose edges leave the liner's edges along their tangent (`flick_polygon`: no bump),
  the lids' shades weighted by height (no line in the inner corner's white), deep blue-teal
  to glowing cyan, a big top highlight + two small, `LOW_GLOW_EMISSION` in the lower iris.
  Two versions: **Eyes** and **Eyes+Brows** (+ `Brows` and `Blush` decals, `--brows`).
  `-- --versions <folder>` builds both from the backup in memory (saves nothing):
  `docs/echo_face/reference_pass/` (+ `versions_sheet.jpg`), the comparisons in `docs/ref/`
  (`echo_eyes_vs_reference.jpg`, `echo_face_vs_reference.jpg`). **Overwrite guard**: applying
  refuses when `echo_model.blend` has changes that are not in the backup (its body compared
  with the backup's, the whole file with the fingerprint stored at the last apply,
  `echo_face_fingerprint`), printing what differs; `--force` overwrites after the warning,
  `--check` only reports, `--output <blend>` saves elsewhere.
  **Sculpt pass + Eyes+Brows applied** (asked for on 2026-12-20, second review 2026-12-21).
  `tools/blender/sculpt_echo_face.py` runs **before** `apply_echo_face.py` and is
  re-runnable: it always starts from `art/echo/backup/echo_model_before_face_sculpt.blend`
  (the model before it, never written again) and saves the base the face is built on
  (`echo_model_before_eyes.blend`; guard + `--force` / `--output <blend>` like the face's).
  Technical work on the user's cage: the neck column carried up the face and two short rows
  under the nose (+4 cage faces a half), then one least-squares fit of the lower head's cage
  to a target = the old skin pushed by soft `BRUSHES` (a tiny soft nose tip, the mouth's
  area gently full, a small round chin, soft cheeks, the jaw's underside sloping into the
  neck) and smoothed by `RELAX` (the neck rising into the head in one soft fillet, all round
  to the nape; the jaw's outer edge relaxed from below); the parts seated on the head
  (`SEATED`) weigh more in the fit and stay on the skin; Head / Neck weights blend over the
  throat. Everything above the jaw stays within ~1.4 mm of the old skin (a ring across the
  head was tried and left off: it narrowed the head, `HEAD_RING_TRIED`). The skin renders at
  subdivision level 3 (close-ups); the game mesh stays level 1. Order: sculpt ->
  `apply_echo_face.py -- --brows` (`--force` once: its guard sees the new skin) ->
  `export_to_godot.py`. Applied face (Eyes+Brows): eye 33.0 x 37.8 mm seen from the front,
  inner corners 28.2 mm apart; `Brows` decal (`echo_EchoBrows.png`, 512 x 256, in
  `face_meshes` with "Eyes" and "Mouth", the face shader); the **blush** is painted into the
  eye texture on the cheek under each eye's outer corner (`BLUSH_OFFSET` (13.5, -19.5) mm), its
  oval measured over the skin (`BLUSH_SURFACE`, rays: round on the turned cheek, not
  stretched) and the decal keeps the cheek faces that turn away (`DECAL_MIN_FACING` 0), so it
  sits on the cheek in front, 3/4 and profile; the glow mask is normalised per pixel (the
  lower iris glows cyan, never clipped to white); every mouth key but `neutral` is 0.
  **Smooth normals** (`export_to_godot.py` `SMOOTH_NORMALS`): the level-1 game mesh of the
  skin and the decals on it get the normals of the level-3 surface (a temporary copy + a
  Data Transfer modifier at export), so the coarse head shows no facets in Godot at no
  triangle cost (the silhouette stays level 1). 15,936 / 16,000 triangles. Pictures:
  `docs/echo_face/final/` (+ `final_profile_left|right.jpg`, `final_neck_<pose>_<side|below>`
  in Idle 1 / 40 and Swim 10 / 30), `docs/echo_face/final/godot/` (+ `face_close_soft_*`:
  the studio light at `face_soft_light` with the FaceLight off), and in `docs/ref/` only
  `echo_profile_vs_reference.jpg` beside the user's `echo_profile_ref.png`. In the right
  profile the review studio's high key light leaves the underside of the head (a downward
  slope, no groove) dark; the left profile is lit by the fill.
  **Gameplay face polish (2026-12-21): the gameplay face is LOCKED** (eyes, brows, head
  proportions, body, parts and animations untouched; eye 33.0 x 37.8 mm, was 37.6: the
  cheek skin under the lower lid moved a fraction of a mm). Diagnosed before changing
  anything (`docs/echo_face/polish/`): (1) the mouth sat in a real dent (geometry: the first
  pass's dip brushes, spread by the cage ~13 mm a side, put the mouth's area 1.3 mm behind
  the face beside it): the dip is gone (`DIP_TRIED`), a soft fullness makes it convex across
  (now 0.7 mm in front), the chin kept; (2) the nose read as a horizontal band (geometry +
  topology: its cage vertex had neighbours 6 mm below but 13 mm beside it, so a bump became
  a ridge across the face, and the face's turn from the upright upper face into the sloping
  lower face had been tightened into one line): the column beside it moved in to 6 mm
  (`LOOP_EDGES` loop_mouth 0.12, no triangles added), a small round tip, that turn relaxed
  beside the nose; (3) the blush: wider, softer falloff, lower peak, warmer centre
  (`BLUSH_*`), round on the cheek in profile; (4) the "helmet line" on the side / back of
  the head is the **ears' cast shadow** in the review studio (gone with the ears hidden or
  shadows off; bare skin and zebra stripes smooth, and the exported glb's normals
  continuous): no mesh defect, nothing changed; in Godot from behind the line is the
  FaceLight's terminator (a shadowless point light above and in front of her); (5) the dark
  band under the right jaw is the key light's terminator (gone under the soft right-side
  fill with the same model): lighting, no geometry change. Review pictures:
  `tools/blender/review_echo_face.py` (`-- --pictures <folder>`: front, both 3/4, both
  profiles, both rear 3/4, back, four expressions x four views, nose / mouth / chin
  close-ups, the neck in Idle / Swim; the ORIGINAL studio and a SOFT review studio (softer
  key, a fill on her right side, AgX base contrast; review renders only, never the game's
  light); `-- --compare <before> <after> <out>`): `docs/echo_face/polish/before_after/`
  (original studio, before | after), `soft/`, `lighting_only/` (the final model, original
  vs soft light), `seam/` (the helmet-line diagnosis, Blender + exported glb). Godot
  close-ups now also from the side and, in soft light, from the side and behind.
  **Future cutscene work** (not in the gameplay face): a mouth cavity (inside, teeth /
  tongue if wanted), better cinematic shape keys (lips shaping, cheeks raising with the
  smile, eyelids / blinks, brows moving), advanced dialogue expressions (visemes for
  speech), and, if the budget allows, a finer head for the close-up silhouette (the game
  mesh is level 1: a few corners show at the top of the head in close-ups).
  From the skin rounds (2026-12-24): a **separate close-up lighting profile** (the game's
  light, her `FaceLight` above all, burns out her face up close and hides the fuzz); **fur
  strands breaking the outline** (the gameplay fuzz only bends the light inside the mesh); a
  **higher-detail cinematic mesh** for the head outline; and the **fur direction crossing**
  where the jaw meets the neck (two flows meet over about a centimetre).
  **Face options** (pictures only; the user picked B):
  `tools/blender/make_echo_face_options.py` never saves the model; it builds each option
  from copies (the Eye copied with new UVs and a painted texture laid out on the part of
  the eye that shows: the Eye mesh goes on under the skin; a small mouth strip with shape
  keys `neutral` / `smile` / `open` / `sad`; C also a lid band) and renders
  `docs/echo_face/` (contact sheet `echo_face_options_sheet.jpg`; guide in
  `art/echo/README.md`). From the game camera the mouth is hidden by the head and an eye is
  2-3 pixels: the mouth is for close-ups / cutscenes.
  **Swim pose options** (pictures only; the user picked **A Glide** for swimming and
  **C Dart** for top speed / the dash; she never walks, she swims / glides):
  `tools/blender/make_echo_swim_options.py` poses the rig in memory and never saves (body
  lean on the Hips, per-bone turns as in the Idle, "aims" that point a bone or a whole
  chain along a direction in the heading or body frame, chains easing in from their root),
  runs the Idle's clipping check against the rest pose and renders the options +
  `swim_options_sheet.jpg` to `docs/anim/swim_options/`. Both scripts are importable
  (guarded by `__main__`).
  **Swim animations** (`tools/blender/make_echo_swim.py`, re-runnable, values at the top,
  technical work only): rebuilds poses A / C from the options script's own numbers and
  bakes, on `EchoRig`, every bone on every frame at 24 fps: **"Swim"** (loop, A, 40
  frames: a soft body wave chest -> hips, both legs kicking together from the hips down to
  the feet, arms drifting along the body, every soft chain streaming with a wave root ->
  tip; the tail wave grows in over its first joints, `ramp`, so the roots stay inside the
  body), **"Dart"** (loop, C, 20 frames, the same tighter and smaller) and **"Stop"**
  (one shot, 18 frames = 0.75 s, from Swim frame 1): each bone springs from the swim into
  the Idle **while the Idle plays** (the Idle frames leading up to its frame 1), so its
  last frame is Idle frame 1 exactly and the speed there is the Idle's own; body first
  with a soft overshoot (`STOP_SPRINGS`), the soft parts later joint by joint with more
  overshoot plus a forward momentum swing (`STOP_SWING`); the side tails fan out
  (`STOP_SPREAD`) and backward-hanging skirt leaves swing less and fan out
  (`STOP_SKIRT_*`) so nothing swings into the legs or hips. The Idle is never touched.
  Checks: clipping against the rest pose on every Stop frame (0 in all three), loop seams
  and the Stop's ends (exact). `-- --pictures docs/anim/swim/blender` renders strips.
  `export_to_godot.py` exports every action slid to start at 0 s (no held frame at a loop
  seam); `echo.glb.import` imports at **`animation/fps=24`** (at 30 Godot resampled and
  thinned the keys: small kinks) with Swim / Dart looping.
  **In Godot** (`CharacterModel`, set in `echo_final.tscn`: `swim_animation` /
  `dart_animation` / `stop_animation`, `smooth_turning`): an `AnimationTree` built in
  code and **advanced by hand**: a Transition (`move` / `stop`, both restart when entered,
  smoothstep cross-fades) over a BlendSpace1D idle 0 -> swim 1 -> dart `dart_blend_at`
  (1.6). The blend follows a two-stage critically damped smoothing (no jump in speed or
  acceleration) of: the speed as a share of the cruise speed (`Player.get_top_speed`: the
  camera-compensated limit), at least `input_swim_share` of the input while it is held (she
  keeps swimming through a reversal), Dart above the cruise speed along her facing, during
  the Dash and `dart_hold_time` after it (`PlayerSkills.active` is a `DashSkill`).
  Letting go with the blend >= `stop_min_blend` plays the Stop (never during a dash);
  swimming again cross-fades back (`stop_interrupt_blend`); at its end the tree is
  advanced exactly to it, switched in a zero-length step (a restart swallows the time of
  its step) and the Idle restarts on frame 1. The code lean is `swim_lean_degrees` (0)
  while the tree plays. Turning (`smooth_turning`): critically damped and speed-limited
  (`turn_smooth_time`, `max_turn_speed_degrees`); a reversal (> `reverse_degrees`) keeps
  to one side (the one she already turns to, else the one that shows her front to the
  camera); a bank into turns (`bank_*`) about `bank_pivot_height`. Test:
  `test_characters` drives the swim run with the preview inputs (`preview_speed`,
  `preview_facing`, `preview_dash`) and fails on any pop (a frame whose acceleration
  spikes against the frames 2-4 away). Strips: `tools/character_test.tscn -- pictures
  <folder> swim` (open floor, lights up, her FaceLight off, the camera on her alone):
  start, cruise, dash, Stop, reversal, Stop again from the game camera and a side camera,
  every 3 frames (`docs/anim/swim/`).
  The Echo's own light is cool white-blue (`echo.tscn`
  `PlayerLight.light_color_tint`), so her white body does not turn cream. It leaves
  render layer 11 out (`light_cull_mask`): at the top of her head it blew the head out
  and left the face dark. Her model is lit instead by her **`FaceLight`** (layer 11
  only: 2.2 energy, 2.6 range, 0.55 in front of her along her facing and 1.75 high, no
  shadow, no fog; not in `player_lights`), so the world is lit exactly as before. `art/` has a
  `.gdignore`; `*.blend1` backups are ignored; the .blend leaves git above 50 MB.
- **Echo in the game** (2026-12-21): the Echo plays as her approved hand-made model.
  `scenes/echo.tscn`'s `Body` is an instance of `scenes/characters/echo_final.tscn` (a
  `CharacterModel`, `player` = her Player; same node name and index as before, so nothing
  that looks for "Body" changes). The capsule `Body` moved out of the shared
  `scenes/player.tscn` into `scenes/guardian.tscn` unchanged (Godot cannot remove an
  inherited node, and a hidden capsule would still process); the Guardian is still the
  `CapsuleBody`. Collision shapes, layers, movement, facing, aiming, sonar, health, the
  camera and the existing `FaceLight` / `PlayerLight` (one each, masks unchanged) are as
  before. The model is drawn exactly where the Player's interpolated transform is (top
  level, followed in `_process`), the scale (1.30) is applied once, on its `Model` holder.
  Animation is the existing tree driven by the real player (speed / cruise speed, input,
  Stop, smooth turning + bank; no code lean; no Dash on the Echo, so Dart only plays on a
  real burst along her facing). Two integration fixes in `CharacterModel`: **downed**
  (`downed_centered`, on for the Echo: the tilt turns the body about its feet, which laid
  her 1.3 m body in front of her position and outside the revive ring; it is now moved back
  by half its drawn height x the tilt's sine, so it lies over her position) and the downed
  change **eases** (smootherstep over the same `change_speed`; the linear ramp started and
  stopped the 70-degree tilt at full speed). Also: the sword is looked up once, and the
  glow / rim values are written to the materials only when they change. A hit
  flashes her body (`HurtFlash`, see "Combat feel") besides the screen-edge `HurtVignette`.
  **Edge light** (`CharacterModel` "Edge Light", in `character.gdshader`, off by default): a
  low, wide fresnel in her rim colour that grows towards the extremities (`edge_center`,
  `edge_near`, `edge_far`; `edge_energy` 0.85), so hands, legs and tails read in every zone;
  drawn only, it lights nothing. Keep it subtle: the soft skin goes on top.
  Measured in the real
  `game.tscn` (`tools/echo_in_game.tscn`): no bone pops, no turn snap (at most 7.6 deg a
  frame), feet 16-25 cm above the floor while swimming, materials back to their rest values
  after pulse + hit, hit while swimming, down + revive + pulse; restarts and deaths pile up
  nothing. **Downed clearance** (`downed_clearance` 0.02): the tilted body is held so high
  that its lowest bone stays just above the floor whatever the Idle does (every vertex, over a
  whole Idle: 0.9 cm above; before, up to 8.3 cm under the sand); only the drawn model moves, the
  collision and the revive ring stay, and `downed_height` is still the lowest height, so she
  never lands low and is pushed up. Known, not fixed (locked art): the line above the thighs in
  `final_body_front.jpg` is the body cage's own hip / leg fold (geometry, not a shadow,
  material or the skirt: `docs/echo_in_game/06_diagnostics/`); the raised foot and the
  tails in `idle_side_f40.jpg` never touch (closest 21 mm, frame 7; the side camera lines
  them up). Cost (largest Ocean level, 1080p, vsync off, alternating model / capsule in one
  session): about +0.1 ms a frame (median of 8 pairs), draw calls 203 -> 232, fewer
  primitives (the capsule was drawn into her light's shadow passes; layer 11 is not).
  Pictures, sequences, the motion log and the report: `docs/echo_in_game/` (README there).
  **Soft skin — Echo's gameplay skin is LOCKED (2026-12-24): "+ fine fuzz"**
  (`vfx/echo_skin_balanced_fuzz.tres`: Balanced + the rim fix + fine strands). Fallbacks, kept:
  Balanced (`echo_skin_balanced.tres`) and the look before (`skin_style` null). Change nothing of
  it unless the user asks. Boards + numbers: `docs/echo_skin/README.md`,
  `docs/echo_skin/fuzz/README.md`. `CharacterModel.skin_style` (a
  `CharacterSkinStyle`; null = the plain body shader) =
  `vfx/echo_skin_subtle|balanced|rich|balanced_rim|balanced_fuzz|balanced_fuzz_plus.tres`,
  `set_skin_style()` at run time (also while paused). `character.gdshader` and
  `character_skin.gdshader` include the same `character_surface.gdshaderinc`; only the second
  defines `SOFT_SKIN` (`soft_skin.gdshaderinc`: a pearl tint by view angle, a soft terminator, a
  Charlie fuzz sheen, a broad silk lobe, all in `light()`: it answers light, never emits). Change
  the shared include and every body changes: check with `tools/echo_skin.tscn -- <folder> old
  <old shader>` (0 different pixels). Only `skin_meshes` wear it ("Cube", the bare body);
  `skin_bone_shares` = its share per bone, `skin_quiet_places` = less of it round eyes, nose and
  lips, **in the mesh's rest space** (the skin's bind pose, x mirrored about 0.0055; the
  skeleton's rest is 5.5 mm off it). It grows as the camera nears (world units per pixel:
  `near_pixel`, `far_pixel`, `far_share`) and `rim_yield` lowers the cyan rim there; `outline`
  (the rim fix) gives a little of it back as pearl light. **Strands** (`strand_*`, close-ups only,
  exactly 0 from `far_pixel` on): the skin's UVs are mostly collapsed and Godot hands the shader
  bent positions, so each vertex reads its place at rest from a table by `VERTEX_ID`
  (`CharacterModel._rest_table`, built from the mesh at load); the stroke map
  (`assets/textures/skin/fuzz_strands.png`, `tools/make_fuzz_strands.py`) is laid round the
  `skin_flow_*` axes (0 body and neck down, 1 head away from the face, 2 / 3 arms), with closed
  slopes and mipmaps that average to nothing. It bends the light, never the albedo. No world's
  colours in the shader. Tool: `tools/echo_skin.tscn` (window, `--fixed-fps 60`, `-- <folder>
  [studio lights motion zones dark close sequence world]`; `bench` / `video` / `old` alone; first word `fuzz` = the last round,
  with `dim`, `attach` (the strands against the bent skin, in mm), `steady` (shimmer of single
  skin points), `far`, `same <old skin shader>`);
  key G in `tools/lookdev_room.tscn` cycles the skins; `test_echo_model` checks them.
  **Future polish (separate tasks, not started)**: a cinematic mouth cavity; advanced facial
  shape keys, brows and eyelids; knees, feet, toes and fingertips; back anatomy; the
  chosen soft skin's match on ears, tufts and crown (research: `docs/ref/gpt_fur_material_report.md`; technical
  notes only: never import the Wisp assets it describes, never replace the approved hand-made
  Echo model; where it disagrees with the current shader, the shader wins); wider tail spacing and more secondary motion; more varied
  petal curvature and tips; a finer close-up mesh for cinematics.
  **Tools**: `tools/echo_in_game.tscn` (needs a window, `--fixed-fps 60`: the real
  `game.tscn`, Ocean level 1, spawn seed 4242, creatures frozen except where a section brings
  one back; `-- <folder> [before_after movement abilities cooperation environment
  diagnostics lifetime]`; with the model, before_after shows a stand-in capsule (the old
  look) and the model in the same paused frame; sequences are sheets of crops x2, their
  numbers in `motion_log.txt`); `tools/blender/diagnose_echo_findings.py` (read only: the
  two review findings, `-- <folder>`); the level test's benchmark options below.
- **Level play-test**: `tools/level_test.tscn` (F6): the real Ocean levels (exports
  `stage_index`, `level_index`, `challenge_mode`, `forced_seed`) with the HUD's player
  blocks; a stand-in level flow (shards -> light -> next level; both down = again). Keys:
  N / P level, 1-9 jump, R again, M mode, F freeze creatures, T trails, C cut-away,
  I interpolation, O oxygen drain, L world ambient, B brightness 70 / 100 / 130 %. `-- shots <folder> [level] [pictures]`: pictures (with and without
  the world ambient; a pulse with a creature in reach: flash, front, peak, fade) + FPS
  benchmark (trails on / off) on the largest level: average FPS, 1 % low, frame time, render
  CPU / GPU, frames over 16.7 ms, draw calls, primitives, objects, memory. `bench` = the
  benchmark only (trails on, 2 s warm-up), `runs N` times; `seed N` = the same layout every
  run; `ab` = every run twice, the Echo's model and a stand-in capsule, alternating which
  goes first, with the averages of each (GPU clocks make single runs noisy: compare the
  pairs). It loads `worlds/ocean.tres` at run time, which
  prints load errors for the scenes whose scripts are still in `legacy2d/` (harmless).
- **Play-test stage**: `tools/core_test.tscn` (F6): three real Ocean rooms with the real
  classes above, four creatures (one unkillable) that come back after being killed, two test
  shards + a test exit for the goal arrow. Keys: C = cut-away, T = rock height normal / tall,
  M = Calm / Challenge, I = physics interpolation, F = freeze + hide every creature (to try
  mending and the partner features calmly), R = back to the start. `-- shots <folder>`
  saves pictures and runs the FPS benchmark (1080p + 720p: average, render CPU / GPU per
  frame, pulse ray time, frames over 16.7 ms).

## Core idea
The two playable characters are deep-sea creatures:
- **The Echo** (P1, female): small and glowing. Sees with sonar pulses that reveal the
  surroundings for a few seconds and wake up sparse bioluminescent corals (safe spots).
  Her pulse costs her oxygen. She cannot fight.
- **The Guardian** (P2, male): tall, dark and almost blind (only a very faint light).
  Fights with a sword (3-hit combo), but can only hurt creatures the Echo reveals.

Pillars:
1. **One sees, one fights.**
2. **Everything has a cost:** every pulse and every sword hit attracts danger (raises the
   "Depth Awareness" meter and alerts hostile creatures).
3. **Levels are hand-designed, but the darkness stays unknown:** creatures, corals and
   stations move to different spots on every attempt.

## Game structure
```
World (5, in this order: Ocean, Caves, Forest, Desert, Snow)
 └─ 3 Stages per world          (progress is saved after each completed stage)
     └─ 3 Levels per stage      (the last level of each stage ends in a boss arena)
After the 3rd stage of a world: a story text screen, then the Journey screen.
```
- **Level** = a small, hand-designed **grid of rooms** (`LevelDefinition`, 3x3 to 4x4 cells,
  not all filled) with branches, at least one loop and dead ends, in any direction: start and
  exit can be anywhere (the exit may be close to the start). Explore while each player's
  survival pressure drains (Oxygen in the Ocean; stations in rooms refill it), collect the
  Echo Shards (`EchoShard`, in different rooms, hidden until a player is close or a pulse
  passes over them) and activate the ancient light in the exit room. The exit stays locked
  (empty sockets) until every shard is collected. Shortly after each pulse, the Echo alone
  gets a faint arrow (`GoalEcho`) to the nearest shard (cyan), then to the exit (gold).
  The pressure meter carries over between the levels of a stage with a partial refill.
- **Boss level** (last level of a stage): its exit room is a boss arena, sealed by a
  `ShardDoor` (rock with one socket per shard) until every shard is collected; beating the
  boss completes the stage. Stage 1: **The Angler** (`scenes/bosses/angler.tscn`, see
  "Bosses"); stages 2-3 use "The Hollow Brute" (`PlaceholderBoss`,
  `scenes/boss_placeholder.tscn`: the plain round creature on the boss framework, with a
  telegraphed lunge (a dashed line shows the path) and a slam (a ring shows its reach); faster
  each phase; HP 54 / 50, Challenge x1.11 / x1.25 per level via `LevelDefinition.boss_challenge_health_scale`) until they get their own bosses. `test_stuck` uses `tools/large_creature.tscn`
  (a plain creature of boss size) instead.
  **Mending in a boss fight** (`Boss.allows_mending`): allowed while the boss is stunned or
  recovering, or farther than `mend_safe_distance` (400 px) from both players; never during a
  telegraph or an attack.
- **Bosses** (`Boss` extends `Creature`, reusable): DORMANT until a standing player is within
  `wake_radius` in sight (the arena's pillars do not hide, the closed door does) -> INTRO
  (cannot be hurt) -> the fight: name card (`BossTitle`: spaced title font, wave line,
  subtitle; below the bar) + health bar at the top (`BossHealthBar`, AR/EN, a thin glowing
  line, a diamond per phase threshold; never over the HUD: `Hud.get_occupied_rects`,
  centred at the top, else just below, else beside the HUD parts). Attacks are `BossAttack` resources (id, phase,
  weight, range, telegraph / recovery / damage per mode, active time, cooldown, knockback):
  TELEGRAPH -> ACTIVE -> RECOVERY (`recovery_damage_scale`, the opening). **No contact
  damage**: touching it only pushes the player aside (`soft_push_*`); `strike(player)` hits
  once per attack and player with a short knockback (`PlayerHealth.take_hit(from, source,
  damage, knockback)`) + the normal invulnerability, so hits never chain. Phases at
  `phase_thresholds` (66 % / 33 %) with a TRANSITION (cannot be hurt; one hit never skips a
  phase; a new phase clears Exposed). `stun(s)` counts as Exposed. **Armour** (every boss):
  the sword deals `armored_damage_scale` (0.1) unless it is Exposed (a pulse, +
  `exposed_time_add`, or a stun): then `exposed_damage_scale` (1) / `exposed_finisher_scale`
  (1.5); a finisher never kills it outright. Calm / Challenge: `challenge_health_scale`,
  `challenge_speed_scale`, per-attack values. Ignores pulses, noise, alerts, frenzy;
  `Creature.state` is CHASE while it fights (boss music). Hooks: `_damage_multipliers`,
  `_contact_distance`, `_attack_distance`, `_pick_attack`, `_on_telegraph*`, `_on_attack_*`,
  `_on_recovery*`, `_on_blocked` (Shield), `_on_stunned`, `_on_phase_start`, `_on_death`...
- **The Angler** (`AnglerBoss`, look = `AnglerVisual` + `AnglerVoice`): armoured
  (`armored_damage_scale` 0.1; Exposed by a pulse: quick hits x1, finisher x1.5; stunned
  against a pillar: x1.5 on top). HP: see the level (tuned with the human-like bots of
  `sim_boss_fight`). Aggressive: short `attack_gap` (Calm / Challenge), little circling. A new phase clears
  Exposed; transitions last 2.0 s. Damage log: `Boss.damage_log_enabled` / `log_damage`
  prints every hit (source, base, multipliers, HP before / after, phase, mode, distance) and
  `damage_taken` carries it; one damage per swing and target (same attacker + same physics
  frame = ignored). **Hurtbox** = the drawn shape (`AnglerBody.get_hurt_polygon`: back, head,
  jaw, 3/4 flank, tilted / flipped like the look; `get_hurtbox`, cached per frame): the sword
  (`Creature.is_in_swing`: the swing's slice overlaps it), the soft push, charge hits, returning
  orbs and mines measure to it (`_contact_distance`, `HitShapes.signed_distance`). Attack
  hitboxes match the drawing: bite = the mouth with the jaw fully open (`get_bite_zone`), sweep =
  the circle its arc draws (`get_sweep_zone`: `AnglerGlow.get_sweep_center`,
  `AnglerVisual.sweep_arc_radius`), charge = touching the hurtbox; a player counts by their
  circle (`player_hit_radius` 14). **Charge** (telegraph: lure
  flares, body coils; the aim locks `charge_aim_lock` before the dash): an `ArenaPillar` in the
  way stuns it `pillar_stun_time` (3 s, Exposed) and takes a blow (cracks after 2, breaks after
  3: rubble, dust, no collision, navigation rebaked); a wall ends the dash; the raised Shield
  blocks it (recoil + longer recovery); a Lure Pulse decoy within its hearing
  (`decoy_listeners` group, `hear_decoy`) baits the next charge at the decoy. **Bite** (player
  near the head): jaw opens, 2 snaps. **Tail sweep** (every phase, weight 0 = only as a
  punish): a player within `sweep_trigger_distance` of its body for `*_sweep_trigger_time`
  (Calm 3.5 s / Challenge 3 s) -> it coils with flared, glowing fins (telegraph ~0.8 s), then
  spins its tail round (a glowing arc, half a turn = a flip): everyone inside the arc's circle
  is hit once and knocked away. **Vents**: a player lingering at a `BubbleVent` may become its
  prey (`*_vent_punish_chance`): its next charge goes at them. Phase 2: charges x1.3, the
  lure now and then goes dark and glows at a fake spot (its light moves), and **homing orbs**
  (`AnglerOrb`, `orbs` attack: 2 / 3 slow electric orbs, ~8 s, slow turn; mostly at the Echo:
  `orb_echo_preference` 0.75). Each volley mixes two kinds (`orb_armored_share_phase2` /
  `_phase3`, a volley of 2+ always holds both): **cyan** = the pulse pops it, but only within
  `AnglerOrb.pulse_pop_radius` (140 px) of the pulse's origin; **amber armored** (a turning
  shell) = immune to the pulse. Either kind: the sword (`deflectables` group, `SwordAbility`
  calls `deflect`) or a Shield block (`PlayerHealth.last_hit_blocked`) sends it home: a
  returning orb stuns it `orb_stun_time` (Exposed)). Phase 3: summons (`calm_summon_count` 1,
  `challenge_summon_count` 2), a darker arena (`Darkness.set_extra_darkness`, lifted when it
  dies), orbs less often (`orb_phase3_cooldown_scale`) but one more per volley
  (`orb_phase3_extra`, more armored) and **lure mines** (`AnglerMine`,
  `mines` attack: 4 / 5 lobbed round the arena; dim, the pulse reveals them; a fuse with a
  speeding blink and the blast ring just before it; touching one or the fuse = a blast
  (`mine_blast_radius` 110, one hit each); charging over one blows it up on the Angler:
  `mine_damage_ratio` of its health + `mine_stun_time`, so a Lure bait can lead it there).
  Its orbs and mines fizzle when it dies. Every attack: per-mode values, one hit per player,
  the normal invulnerability (no chained knockback), procedural sounds (`boss_angler_*`; every
  moving orb carries the soft `boss_angler_orb_hum` loop, faded out when it bursts).
  The visual is always a side profile (flips left/right, tilts at most 30°). The boss arena
  room has 4 pillars (diamond round the Boss marker) and 2 `Vent*` markers.
- **Bubble vents** (`BubbleVent`, `WorldConfig.bubble_vent_scene`, spawned by the
  LevelBuilder on the boss arena's `Vent*` markers): a player standing within `radius`
  refills `refill_per_second` (22 %/s) of their oxygen; rising bubbles + a soft light; the
  `world_vent_breathe` sound while someone breathes there.
- **Every attempt** (retries included) reshuffles creature, coral, station and shard spawn
  points with a new seed, so a retry never plays exactly the same. Every build ends the
  pulses still sweeping (`Sonar.clear_pulses`); a retry / Restart level also makes the
  pulse, the distress pulse and the active skill ready ("restart_listeners" group,
  `reset_for_restart`; a Lure decoy stops pinging). A build that finds no valid layout
  changes nothing (`StageManager._start_level` returns false). Both players downed while
  a level fades in end in the defeat once the fade is done (`_end_if_everyone_down`).
- **Room grid rules** (`LevelBuilder`, `RoomGrid`): every room is a square of
  `WorldConfig.room_size`; a room declares its doorways (N/E/S/W, `LevelChunk.openings`) and
  can be turned in quarter turns. Two neighbouring rooms connect when both have a doorway on
  the shared side; every other doorway is sealed with rock. One room per level is the
  **lockdown room** (`lockdown_cell`, on or near the way to the exit).
- **Sentinels** (`Sentinel`, `scenes/sentinel.tscn`, `LevelDefinition.sentinels`, 1-2 per
  level): posted next to some shards (picked by the seed). Wander / investigate only inside
  `guard_radius` of the post, chase only while the player is inside `leash_radius`, then
  swim back; more health (Calm 12 / Challenge 16). Spine crest + pale eyes; a pulse shows a
  faint dashed ring of the area it guards. Answers: pulse + finisher together, sneak, lure.
- **Lockdown** (`LockdownRoom` + `LockdownBarrier`, built by the `LevelBuilder`): when every
  player is deep inside the lockdown room (`trigger_inset`), its connected doorways close
  with rock (rumble, slam, shake) and a wave wakes on its Creature markers
  (`lockdown_wave_calm` / `_challenge`). Once every wave creature is dead the doorways open
  (chord + warm light in each doorway). While locked the passive oxygen drain is scaled
  (`calm_drain_scale` 0 = paused, `challenge_drain_scale` 0.5; pulses cost as usual); clearing
  the wave gives both players `clear_pressure_ratio` (25 %) back (refill sound + ring).
  Once per attempt; downed / revive, distress pulse and
  close sense work inside; both downed = the normal restart rules.
- **Navigation rebake**: lockdown barriers and the arena door rebake the mesh one frame after
  the event, while its camera shake (`"shared_camera"` group, `shake_with`) hides the hitch.
- **Collapse escape** (`EscapeEvent`, `LevelDefinition.escape_event`, level 2 of every
  stage): the last shard starts it: falling rock + dust, rumble, shakes, every creature in
  frenzy (`Creature.set_frenzy`: hunts the nearest standing player, never loses track; the
  lockdown breaks open), the Echo's arrow points to the exit and stays on, and a HUD timer
  (`escape_time_calm` / `_challenge`). Timer at 0 = every player downed (`Cause.COLLAPSE`).
  `check_levels` requires each timer >= 1.6x the longest shard -> exit walk at 230 px/s.
- **Creatures** (`Creature`): WANDER / INVESTIGATE (pulses, sword noise, alerts) / CHASE /
  SEARCH. They path with a navigation mesh the `LevelBuilder` bakes from every rock (doorways,
  corners; the closed arena door is an obstacle until it opens). Chase speed = the chased
  player's `max_speed` x a ratio per mode (Calm 0.82-0.88, Challenge 0.95-1.0, the higher end
  at full Depth Awareness), so they are never clearly faster; the players are leashed, so
  while the partner stands the slower `max_speed` of the two counts (3D branch).
  **Pursuit limit** (3D branch, `calm_pursuit_limit` / `challenge_pursuit_limit`, 0 = never;
  the unkillable creature: 12 s / 18 s): after that much CHASE + SEARCH in a row it gives up
  (`gave_up`) and rests `give_up_rest_time` (6 s: ignores sight, pulses, noise and alerts,
  swims away), so a creature the players cannot kill can always be escaped. Danger comes from the lunge
  (within ~120 px: 0.3 s telegraphed wind-up with flaring eyes + sound, burst, recovery).
  Losing sight: go where the player was heading and SEARCH there a few seconds. Entering
  CHASE alerts creatures within `alert_radius` (they INVESTIGATE towards it).
  **Navigation per size**: the normal mesh is baked for 26 px; creatures with
  `body_radius + navigation_margin` above that (the boss) path on a second map baked for
  52 px (`LevelBuilder.navigation_map_for`). Godot 4.7 logs harmless "edge error(s)" warnings
  for that second map on some levels. Near a lit coral, creatures slide around its safe zone
  (never steer into it; a wall flips the side) and a target inside the zone counts as reached.
  **Stuck watch** (`CreatureStuckWatch` on every creature): < 10 px in 0.75 s while it should
  move = stuck (logged when `log_enabled`); 2 windows = repath, 3 = nudge off the wall / onto
  the mesh. **F3** (`NavDebugDraw`) draws every creature's path, next point, target, state
  and a red ring while stuck.
- **Health** (`PlayerHealth`, in segments; `segment_count` per character, default 4): a
  creature touch costs `calm_hit_damage` (1.0) / `challenge_hit_damage` (1.5) segments, with
  knockback and a short invulnerability. A partly damaged segment refills on its own after
  ~4 s without damage; fully lost segments only come back through **partner mending**
  (`PartnerMending`: both within 150 px, nobody downed, no creature chasing either; one
  segment per 6 s Calm / 10 s Challenge, with a glowing link between them), an **Echo Shard**
  (+1 segment to every player not downed) or a revive (1 segment). Health carries over
  between the levels of a stage. HUD: `HealthSegments` (glowing pips) per player; at 1 segment or less a
  heartbeat + red edge pulse (`HurtVignette`). At zero the player is downed.
- **Downed**: creatures ignore a downed player (no spotting, chase ends, no damage). A caught
  player can be revived by the partner; interrupted revive progress pauses
  (`decay_delay`, 1 s) then decays (20 %/s) instead of resetting (`ReviveHelper`). A downed
  Echo can send a **distress pulse** (`DistressPulse`: action button, 200 px, 4 s cooldown,
  no oxygen / awareness; reveals + Exposes creatures it reaches; its noise draws creatures within
  `noise_radius` to INVESTIGATE: Calm 0, Challenge 200 px). The Guardian's **close sense** (`CloseSense`, 90 px): creatures that close
  always show as a silhouette with clearly glowing eyes and are hittable with normal sword
  damage (only an Echo pulse makes them Exposed for the instant kill; the lunge flare is
  always visible). Per-mode values reach these via the `mode_listeners` group. If both are
  downed at the same time, it depends on the mode (main menu, changeable later):
  **Calm** = restart the current level (and the meter drains slower);
  **Challenge** = restart the current stage from level 1.
- **Save** (`user://save.json`, `SaveData`, version 2): current world, current stage, unlocked
  worlds, mode, the skills (`SkillLoadout` as owned at the end of the last completed stage).
  `SaveData.write` writes `<path>.tmp`, reads it back and only then moves it over the save
  (a failed or cut-off write keeps the last good one); `Game.write_save()` returns the result
  (`Game.last_save_written`): the stage summary says "Progress saved" only then, else
  "Progress could not be saved" (Continue tries once more). A negative stage reads as 0.
  Settings (`user://settings.json`): language (English/Arabic), mode, brightness, one volume
  per audio bus (Options sliders).
- **Screens** (see "UI style"): splash (studio logo, placeholder name) → title ("press any
  button": that device becomes Player 1's, `Game.assign_player_one` moves each player's gamepad
  events in the InputMap) → main menu (Continue if a save exists, New Game, Mode, Language,
  Options, Quit). New Game → the intro story (`story/intro_*.txt`) → stage 1; Continue → the
  Journey screen, whose Continue plays the saved stage (`Game.play_current`). Stage (`game.tscn`)
  → stage summary → the Journey (the island lights up one step: `Game.journey_step_from`, set by
  `complete_stage`) → next stage; after a world's last stage: its story → the Journey. Every
  change of screen fades through black (`Game._change_scene` + `ScreenFader`).
- **Skills** (see "Skills" below): after every completed level both players pick at the same
  time (`SkillChoiceScreen`), then the next level starts.
- **Stage summary counts** (`StageManager`: pulses, hits taken, kills): hits taken = real
  damage only (`PlayerHealth.hit_taken`: not blocked, not invulnerable, never a push); a retry
  rolls the counts back to the level start (Calm) / zero (Challenge), so failed attempts are
  not added up.
- **Hitbox view** (`HitboxDebugDraw`, F2, editor runs only): every node in the
  `HitShapes.DEBUG_GROUP` group answers `get_debug_shapes()` (`HitShapes.debug_shape`):
  hurtboxes blue, attack hitboxes red (bright while they can hit), plus each player's body
  circle: creatures (circle + contact hitbox), the Angler (hurtbox, bite, charge, sweep), the
  sword's last swing, orbs, mines (touch + blast ring).
- **HUD** (`Hud`, "silhouette + glow", readable and minimal): a `PlayerStatus` per player on
  its own screen edge (the Echo top left, the Guardian top right, mirrored towards the edge,
  not swapped in Arabic; texts follow the language): name in the character's colour (red +
  "Down" while downed) and depth, `HealthSegments`, the pressure meter (`HudMeter`: a thin
  glowing line, breathing red + "Low oxygen" when low), the pulse / active skill icons with the
  player's own drawn button (`InputPrompt`) and the passives; the distress hint while the Echo
  is down. Centred at the top: Depth Awareness (`HudMeter`, calm blue -> red, breathing near
  full), the Echo Shards (`ShardPips`: diamonds, gold when all are in; the "exit open" line
  fades after `done_text_time`), then the escape timer. Behind it an opaque dark gradient
  along the top edge (`top_shade_*`, sized to the lowest HUD block, then fading out): the
  sonar lines are over-bright, so nothing of the world may cross a HUD text.
- **Debug HUD lines** (`Hud`, F1 = `debug_toggle_key`, bottom left): stage / seed / creature
  states; hidden in normal play, shown when running from the editor (`OS.has_feature("editor")`);
  F1 works only in debug builds (`OS.is_debug_build()`), a release build ignores it.
- **Level changes fade** (`StageManager`, `level_fade_*`): next level (Level cleared card ->
  black -> the skill choice opens while the black lifts -> black -> the level is built behind
  it -> fade in), the defeat retry (`_retry_faded`) and the pause menu's Restart
  (`restart_level_faded`) all go through a short black (`Game.fader`, 0.3 s out / 0.45 s in),
  so the build time (~0.5-1.2 s) never shows; `transition_finished` / `is_transitioning()`.
  `restart_level` / `_retry` stay instant (tests).
- **In-game screens** (`EndScreen`): the Level cleared card, the defeat screen (each player's
  cause in their colour, a glowing countdown line to the automatic retry) and the stage summary
  (stats in two columns, the pressure left per player, "Progress saved"), each uncovered by a
  pulse wipe over a dark scrim (a veil + a near-opaque soft disc behind the text, so the
  level is only a dim background and no character shows through the words); the HUD is
  hidden while one is up. `GlowButton` + prompt. It stays up until the screen is black.
- **Pause menu** (`PauseMenu`, `pause` action: Esc / Start on any gamepad, only while a level is
  played: `StageManager.can_pause`): pauses the whole tree (players, creatures, oxygen, the
  escape timer, stage time). The frozen level stays dimly visible behind a veil darkest on the
  column's side; title + wave line + `GlowButton`s (pulse wipe), prompts at the bottom.
  Resume, Options (`OptionsPanel`, shared with the main menu),
  Restart level (`StageManager.restart_level`; Calm: the level again with the meters, health
  and skills of its start; Challenge: shown as "Restart stage", the whole stage from level 1
  like both downed, with its own confirmation text),
  Quit to the Journey, Quit to Main Menu (the last three with a confirmation, `ConfirmPanel`
  in the column's place, No focused first; quitting loses the
  stage's progress since the last save). Shows the mode and both players' skills (read-only).
  Navigated with the `ui_*` actions (keyboard + every gamepad).
- **Testing one stage**: run `game.tscn` on its own (F6). The `StageManager` then uses its
  `world`, `test_stage_index`, `test_mode` and `test_skills` (`"far_echo:2"`, `"shield"`...)
  exports and never writes the save. `test_level_index` starts the stage at that level (2 =
  the boss level; a Challenge retry goes back to it too) and `test_start_at` (boss level
  only): LEVEL_START, ARENA_DOOR (every shard counted, the door open, the players just
  outside it) or IN_ARENA (already inside: the boss wakes). A Calm retry returns to that spot.
  E.g. the Angler from inside its arena: `test_stage_index` 0, `test_level_index` 2,
  `test_start_at` IN_ARENA.

## Skills
Data-driven: every skill is a `SkillDefinition` (.tres in `skills/<echo|guardian|shared>/`,
listed in `skills/skill_catalog.tres`, set on the `Game` autoload). Fields: `id` (saved, never
rename), `owner` (Echo / Guardian / Shared: each character owns their own copy), `category`
(core / pressure / world), `kind` (passive / active), `max_rank` (1-2), `values` (key -> one
value per rank), name / description / co-op tip in EN + AR, `available_from_world` (index in
`Game.world_ids`), `offer_weight`, icon (`SkillIcon.Shape` + colour, drawn in code).
- **Passive = stats.** Every `values` key is a stat the systems read through `PlayerSkills`
  (the `Skills` node on every player): `*_mult` keys multiply (product over owned skills),
  others add (`get_bonus`); creatures use `PlayerSkills.team_bonus`. Stats so far:
  `pulse_radius_mult` (PulseAbility), `pulse_cost_mult` / `pressure_drain_mult`
  (PlayerPressure), `exposed_time_add` / `mark_time_add` (Creature: Exposed longer, Echo Mark
  outline `EchoMarkOutline`; Exposed always counts as revealed), `sword_arc_mult`
  (SwordAbility), `close_sense_add` (CloseSense), `revive_time_mult` (the reviver's
  ReviveHelper), `mend_rate_mult` (own rate) / `mend_distance_mult` (best of both,
  PartnerMending), `shard_heal_add` (StageManager).
- **Active = a node.** `active_scene` (an `ActiveSkill`: `scenes/skills/`) is added to the
  player's UnlitLayer while owned; its numbers are `value(key)` from the definition, its look
  and sounds are its own exports. One active slot per character. Ocean: `LurePulseSkill`
  (decoy echo, creatures within `noise_radius` investigate, costs oxygen), `ShieldSkill`
  (hold; `hit_blockers` group: `PlayerHealth.take_hit` asks `blocks_hit`; repels the creature,
  slows him, no sword; protects the Echo behind him), `DashSkill` (burst + short
  invulnerability). Skill button: `p1_skill` (Left Shift / gamepad 1 X), `p2_skill`
  (Right Ctrl / gamepad 2 X): `Player.try_skill_pressed` / `is_skill_held`.
- **Aiming (twin-stick)**: `p1_aim_*` / `p2_aim_*` = the right stick of the player's own gamepad
  (device 0 / 1 only). `Player.uses_gamepad` follows the player's own last input (their gamepad
  device, or their own keys; never the partner's), `get_stick_aim()` (deadzone `aim_deadzone`),
  `get_aim_direction()` (stick, else move direction, else facing), `get_attack_direction()`
  (stick, else facing). Lure: gamepad = the button throws along the stick (she keeps moving);
  keyboard = hold to aim (`Player.move_locked`: she stops, the move keys aim), release to throw;
  dotted line + target circle while aiming. Shield: `shield_direction` set from the aim when
  raised, then locked; the right stick turns it at once, keyboard keys turn it at
  `keyboard_turn_speed` (240°/s) while he strafes slowly. Sword: each hit along
  `get_attack_direction()`, a faint tick while the stick aims; keyboard = facing.
- **Cooldown readability**: `SkillIcon.set_state` (also the Echo's pulse in the HUD,
  `setup_custom`): recharging = dimmed + desaturated, a dark radial fill, a thin progress ring;
  ready = full colour, glowing edge; becoming ready = a short flash. In the world a `ReadyCue`
  (ring out of the character + the soft `skill_ready` chime) plays once when an active skill is
  ready again (`became_ready`); the pulse (`PulseAbility.ready_cue`) gets the ring only, no chime. A hold skill
  without a cooldown (Shield) only lights up while held.
- **Offers** (`SkillOffer`, no UI): own + shared pool, available in this world, below max rank
  (higher ranks come back), weighted, no repeats; once an active is owned no active is
  offered, and one offer never holds two new actives; empty places get a fallback
  (`SkillCatalog.fallbacks`, e.g. `deep_breath` = full oxygen, applied once, not kept).
  Cards / picks per stage in `StageDefinition` (`skill_offer_count`, `skill_pick_count`,
  `boss_skill_*`; Ocean: stage 1 = 1 of 2, stages 2-3 = 1 of 3, 2 of 3 after a boss); none
  after the world's final level.
- **Screen** (`SkillChoiceScreen`, "UI style"): Echo left / Guardian right (not mirrored in
  Arabic, the text inside is), each half uncovered by a pulse wipe, cards = `SkillCard` (focus:
  glowing edge in the side's colour, ripple, wavy underline; picked: gold + check), each player
  with their own move up / down + action and drawn prompts for their device; both ready -> the
  picks + tips for `summary_time` (2 s).
- **Lifetime**: `StageManager.loadout` (a `SkillLoadout`: character -> {id: rank}); a Calm retry
  restores the skills of the level start, a Challenge retry those of the stage start; saved
  with every completed stage (`Game.complete_stage(loadout)`); cleared when the next world
  starts. HUD (`PlayerStatus`): the Echo's pulse and the active skill with their cooldown and
  button, small icons for the passives (rank dots).

### Adding a new skill
1. Only existing stats (e.g. another drain or radius bonus): duplicate a `.tres` in `skills/`,
   give it a new `id`, owner, ranks, `values`, texts (EN + AR), icon, `available_from_world`,
   and add it to `skills/skill_catalog.tres`. No code.
2. A new stat: read it where it matters with `PlayerSkills.of(player).get_multiplier("x_mult")`
   (or `get_bonus("x_add")`), list it in the `PlayerSkills` header, then step 1.
3. A new active skill: a script extending `ActiveSkill` (override `_update`, maybe
   `is_in_use`, `blocks_actions`, `_draw`), a scene in `scenes/skills/`, then step 1 with
   `kind` = active and `active_scene` set.
4. A world skill (only in one world): `category` = world, `available_from_world` = that world's
   index. A pressure skill that should read differently in a world (cold instead of oxygen):
   add a `SkillTextOverride` (skill id + texts) to that `WorldConfig.skill_text_overrides`.
5. Add checks to `tools/test_skills.gd` and run it.

The game will have 5 worlds, each with its own chunks, colours, creatures, survival pressure
and pulse behaviour. Only the Ocean exists so far.

Controls: P1 Echo = WASD + Space (pulse) + Left Shift (skill) or gamepad 1 (left stick, A, X,
right stick aims). P2 Guardian = arrow keys + Enter (attack) + Right Ctrl (skill) or gamepad 2
(left stick, A, X, right stick aims skills and sword). Holding the action button next to a downed
partner revives them. Esc / Start = pause. Menus: arrows / D-pad / left stick move, Enter /
Space / A (Cross) confirm, Esc / B (Circle) back; any gamepad, the mouse too.

## Audio
Everything is procedural (`tools/generate_sounds.py`, the `preview` section; no AI tools).
Sounds are found **by file name**, so a better recording with the same name (or an extra
numbered variant) replaces one without code changes.
**New sounds wait for approval**: `python tools/generate_sounds.py preview <name>` writes them to
`assets/audio/preview/` (same names as the files they would replace; the game never reads
that folder); the Sound Test lists them first, each beside the current version. Once approved
they are copied over the files in `sfx/` (`music/` for music) and deleted from `preview/`
(nothing is pending now). The Journey themes `music_map_<world id>` are in `music/` (the
Ocean's own theme and placeholders for the other four worlds).
- **Buses** (`default_bus_layout.tres`): Master, Music (a "Duck" amplify), SFX and Ambience
  (a "Gate" amplify + the world's underwater low-pass + reverb), UI. Volumes: `Game.volumes`
  (Options sliders, saved).
- **`AudioDirector`** (game.tscn): catalog of every .wav in `assets/audio/sfx|music|ambience`
  (`name_2.wav` = a variant of `name`), `play(name, position)` with random pitch / volume
  (`sound_settings` per sound), positional with a position (the `SharedCamera` has the
  `AudioListener2D`), bus from the prefix (sting/music -> Music, amb -> Ambience, else SFX),
  `make_loop_player`, `duck()`, `play_after_silence()` (the finisher's hit-stop silence), and
  `apply_world` (WorldConfig `audio_lowpass_hz`, `audio_reverb_*`).
- **`MusicDirector`**: layers looping in sync at 120 bpm (`music_tension/chase/intense/boss`),
  2 s crossfades, states CALM (ambience bed only) < TENSION (a creature investigating /
  searching / a light hunter stalking within 800 px) < CHASE < INTENSE (lockdown, collapse) <
  BOSS (door open and the boss awake or near); calmer only after `release_time` (3.5 s).
  Stingers: spotted, shard, lockdown, doors open, level complete (`StageManager.level_won`),
  player downed.
- **`AmbiencePlayer`**: the WorldConfig's bed loop + small one-shots (bubbles, around the
  camera, every 2-6 s) + a rare distant one (whales, 45-100 s).
- **`CreatureVoice`** (on every creature): idle clicks near players, investigate voice (basic =
  chitter, light hunter = call while stalking, Sentinel = creak, boss = its three layered
  voices), screech on a chase (one per 0.25 s for all creatures), hiss on the lunge, death.
  **`PlayerAudio`**: swishes while swimming, hurt, downed, revive. Also: sword whoosh per combo
  hit + impact (heavier on the finisher), pulse ping with echoes, distress ping, shard hum loop
  + chime, mending hum, low oxygen beep, low-health heartbeat, barrier close / open, collapse
  rumble + falling rocks, `skill_ready` (soft two-note chime: an active skill is ready).
- Loops carry a WAV "smpl" loop chunk (Godot: "Detect From WAV").
- Tools: `tools/sound_test.tscn` (every sound, the music crossfades, ambience),
  `tools/test_audio.tscn` (headless checks).

## UI style ("silhouette + glow")
- **One Theme** (`assets/ui/echo_theme.tres`, `Game.ui_theme`): near-black / deep navy, cyan
  for the Echo, dim gold for the Guardian, red only for danger; Tajawal (bold / title weights are
  `FontVariation`s). No grey boxes: `Button` styles are empty, text glows (focus colours are
  over-bright, so they bloom where a `GlowEnvironment` covers the layer). Label variations:
  `TitleLabel` / `TitleArabicLabel`, `SubtitleLabel` / `SubtitleLatinLabel`, `HeaderLabel`,
  `EchoLabel`, `GuardianLabel`, `DimLabel`, `DangerLabel`, `PromptLabel`; panels: `Card` (styles
  `panel` / `focus` / `picked`, tinted in code); custom items for `GlowButton` and `GlyphPrompt`.
  Also `StatValueLabel` (bold values) and `WarningLabel` (amber: progress will be lost).
  Every screen uses it (each sets the theme on its root; the boss bar / title preload it, the
  `-s` tools load them without the autoload). Arabic checked on every screen (`ui_capture`).
- **`ConfirmPanel`**: a yes / no question (+ optional warning) shown in place of a menu's column
  (main menu New Game over a save, pause menu); No first, `ui_cancel` = No. No native dialogs.
- **`OptionsPanel`** (main menu + pause): a row per setting (name + value over a thin glowing
  slider; the focused row lights up with a dot and the ping), Back = `GlowButton`.
- **Story screen** (`StoryScreen`): the night sky, dimmer; lines fade in one by one, rising a
  little and glowing (they bloom) before settling; then a wave line, Continue and prompts.
- **`GlowButton`**: glowing text; keyboard, gamepad and mouse share one focus (hover focuses;
  the theme's hover colour is the normal one and losing the focus clears the underline at once,
  so only one button is ever lit). `help_text` is sent with `help_shown` on focus (the main
  menu's help line: the save for Continue, the mode's rule for Mode).
  Focus = a dot before the text + a sonar ripple out of it + a wavy glowing underline + the
  `ui_focus` ping (`focus_quietly()` skips the ping); press = a brighter flash + `ui_press`.
  Mirrors in Arabic. Drawing helpers: `GlowFx` (ripple, wave line, glow line, dot); `WaveRule`
  (a drifting wave line under titles).
- **`PulseReveal`** (wrap a panel): `reveal(origin_share)` uncovers it with a growing circle (a
  screen-space shader mask shared through `use_parent_material` while it runs) and a glowing
  ring. Not `clip_children`: that drew a black disc over the HDR / bloom background.
- **`ScreenFader`** + `UiAudio` live in the `Game` autoload: scenes fade through black (the old
  one stays paused under the black; a second request is ignored), the game opens with a fade
  in; `UiAudio.play_in(tree, name)` plays the menu sounds on the UI bus (silent if missing).
- **Button prompts** (`InputPrompt` + `InputGlyph`): drawn key caps, arrow keys, face buttons
  (Xbox A / B / X / Y letters, or PlayStation Cross / Circle / Square / Triangle symbols),
  D-pad, stick, named buttons (Menu / View / LB... or Options / Create / L1...), read from the
  InputMap (a rebinding shows by itself). They follow **`InputDevices`** (a child of the `Game`
  autoload that sees every event first through the root window's `window_input`): menu
  prompts (`setup(..., true)`) show the device used last (any key, a mouse click or the mouse
  moved `mouse_switch_distance` = keyboard; a gamepad button or a stick / trigger past
  `axis_deadzone` = that gamepad); player prompts (`setup_for_player`: the HUD's skill buttons,
  the distress hint, each side of the skill choice) show that player's own device only (their
  `pN_` keys or the pad their actions are bound to). The pad's kind comes from its name
  (`InputDevices.style_for`: Sony names or vendor id = PlayStation, else Xbox). Prompts poll
  `InputDevices.revision`, so they switch instantly, also on a screen already open.
- **Menu input**: `InputDevices.setup_menu_actions` adds A / Cross to `ui_accept` and B /
  Circle to `ui_cancel` (Godot's defaults have no gamepad there) and takes the left stick off
  `ui_*` (an analog stick fired a navigation on every tiny change): the stick steps the focus
  through `InputDevices` instead (past `stick_press`, back under `stick_release` before the
  next step, repeating while held: `repeat_delay`, `repeat_interval`; a held D-pad repeats too;
  only while a control has the focus, so gameplay never gets stray `ui_*` actions). B / Esc:
  closes Options and questions (No), goes back a screen (main menu -> title, Journey -> main
  menu), resumes from the pause menu; Start / Esc pauses. Left / right also switch the main
  menu's Mode and Language and move the Options sliders. **`FocusKeeper`** (also in the
  `Game` autoload): a screen in the `focus_screens` group answers `get_default_focus()` (its
  page's first control, No in a question; null while closed / nothing to choose), and whenever
  nothing usable has the focus (a click on empty space, a page hidden, a button disabled) that
  control is focused again, quietly. The skill choice has no GUI focus: each player's own
  cursor (their stick, D-pad or keys) is the focus there.
- **Backdrop** (`NightSky`): navy gradient, twinkling stars, drifting motes, vignette (parallax
  `scroll`). Each menu screen has its own `GlowEnvironment`.
- **Splash** (`SplashScreen`, the project's main scene): a sonar mark + `studio_name` fade in /
  out on black; any press skips. **Title** (`TitleScreen`): the big title, a slow sonar ring,
  "press any button" breathing.
- **Main menu** (`MainMenu`): dark; far behind it the Journey tower (small, dim, drifting, lit
  by the save) and the small Echo and Guardian seen from behind on a ledge, looking up
  (`MenuSilhouettes`, a soft backlight). The title "ECHO" / "صدى" (the other language small
  under it), the button column (revealed by a pulse wipe), the help line and prompts at the
  bottom. Arabic: the column moves right, the tower left. Music: `music_menu`, fading with the
  screen.
- **Journey** (`JourneyScreen`, replaces the World Map): `JourneyTower` = the five worlds as
  floating islands (`JourneyIsland` + one script per kind), Ocean at the bottom, joined by a
  path of soft light motes from one island's shoulder to the next (`get_path_anchor`; behind the
  islands, never across their tops; lit up to the current world, a wave of light climbing it).
  **Art direction**: no outlines or line art. Each island = one dark silhouette (its top edge,
  `_build_top`, closed by the jagged rock hanging under it) with a vertical gradient, a soft rim
  light (a strip that fades, never a line), a glow behind it, particles, and two lighter jagged
  rock layers behind it, all fading into the dark (`IslandArt`: `build_island_rock`,
  `draw_rock_layers`, `draw_rock_body`, `rim`, `soft_glow`, `shaded_disc`, `beam`...). Every
  world holds a **vessel of the Ancient Light** that wakes as its stages are cleared: Ocean a
  sphere of sea water gripped by stone fingers on a rocky cradle (reef, kelp, fish inside), Caves
  a broken geode bowl with a crystal cluster (stalactites and glow-worms below; never a face),
  Forest an ancient giant tree (short, thick, twisted trunk flaring into buttress roots, wide
  gnarled limbs spreading almost flat, a crown of flat foliage tiers with gaps, a darker tier
  layer behind) whose heart hollow holds the sap (stage 2: sap rises up the trunk and out
  along the limbs; stage 3: the tiers glow from inside), Desert a stone-framed hourglass in the
  dunes (a broken pillar, drifting sand), Snow an ice star on the summit of sharp peaks. `light`:
  0 locked = near-black silhouette, faint rim only; stage 1 = the vessel dark, a few small lights
  of life (`lit(step, order)`); stage 2 = the vessel glows softly (`soft_level`); stage 3 = its
  core awakens with rays (`core_level`). Finished worlds stay at 3. `play_step` animates the last
  step (or the path climbing to the next world), any press skips. Beside it `JourneyTimeline`
  (names, "Stage 2" / restored / locked + padlock, the line
  lit up to the current world). Up / down moves the camera to a world and its theme plays
  (`JourneyMusic`: `WorldConfig.map_theme` else `music_map_<id>.wav`, 1.5 s crossfades, a locked
  world muffled by a low-pass on its own bus); Continue plays the save or says "coming soon".
  **Framing**: the camera centres the selected island's whole drawn area
  (`JourneyIsland.get_visual_rect`: each kind sets its `crown_height`) in the free area below
  the title, above the bottom bar (prompts + buttons) and beside the timeline; one scale for all
  islands (`tower_scale`, smaller only if the biggest island does not fit). The tower fades out
  over `fade_height` before the title and the bottom bar (`FADE_SHADER` on its holder, shared
  through `use_parent_material`), so no island is ever drawn over them.

## Lighting (layers)
The pulse is the main way to read the layout from a distance; nothing else may make far
walls and corridors readable. Everything near is seen through **real lights**, never a mask.
1. **Ambient** (`Darkness`, a CanvasModulate): near-black deep blue, per stage in each
   `StageDefinition` (stage 1 brightest, stage 3 darkest; a little darker down a stage).
2. **Real lights** (with shadows: every rock has a LightOccluder2D):
   - The Echo's `PlayerLight` is the main light: warm, soft, ~280 px.
   - The Guardian's `PlayerLight` is tiny and faint (~70 px): he is almost blind and has to
     stay near the Echo to see.
   - Corals (when woken by the pulse) and the ancient light are local lights too.
   - Each `PlayerLight` has a raised copy (`top_light_raise`, `top_light_share`, no shadows)
     that only lights the rock tops (light layer `top_light_layer`): a top is drawn higher
     than its base, so without it the top gets less light than the floor in front of it and
     the rock reads as a pit.
   - Light textures are float (`use_hdr`) and debanding is on, so soft fades show no rings.
3. **Rock fill**: the floor colour lightened by `rock_fill_lift`; rock tops are clearly
   lighter (`RockWall.top_lift`) with grain, so floor and rock never look alike. The floor
   only gets subtle, low-contrast sand ripples and pebbles (`LevelBuilder` "Floor Detail",
   `SurfaceTextures.floor_detail`). Around the whole level the `LevelBuilder` draws solid
   "outer rock" (lighter by `outer_rock_lift`, like the tops; no collision/shadow/sonar), so
   the level edge fades into darkness instead of a hard black strip. The glowing sonar
   edges only come with a pulse.
   **Top falloff** (`TopLightFalloff`, created by the `LevelBuilder`): the rock tops, the
   outer rock and the landmark parts share one material that keeps their colour within
   `inner_share` of a light's radius and fades it to `far_brightness` at `outer_share`, so
   far rock never shows the layout. Lights count when in the `falloff_lights` group (player
   lights, lit corals, ancient light, stations, shards, landmark glows).
4. **Environment light**: marine snow (`MarineSnow`) everywhere; very faint light shafts
   (`LightShafts`, one smooth gradient each) where `StageDefinition.light_shaft_strength` > 0
   (first stage only).
5. **Area accents** (`AreaAccent`, over the floor at z -3, lit like the floor): one muted
   soft disc per room from `WorldConfig.area_accents` (teal / violet / blue, picked by cell
   and level), or the accent of a landmark in the room (amber at a vent, violet at the clam
   and anemones, teal at the coral tree).
6. **Brightness** (Options, 70-130 %): scales the ambient and the players' lights a little;
   the narrow range keeps far areas unreadable. The pulse and sonar are never affected.
7. **Creature visibility zones** (all outside them stay invisible, except the close-range
   eyes and pulse reveals):
   - within the Echo's `light_reveal_radius` (115 px) and not behind rock (3D: the same
     line-of-sight ray as the silhouette): full body, hittable, can be Exposed;
   - from there to the edge of her light (~280 px): only a dark moving silhouette with faint
     eyes, fading in as it gets closer; no outline, not hittable, not Exposed; hidden when a
     rock blocks her light (`Creature` "Silhouette" group, `CreatureEyes.silhouette_eye_share`).
## Characters (procedural, silhouette + glow)
- **Echo** (`EchoVisual` on her `Body`): small dark body, long ears, Line2D antennae with
  glowing tips (springs), verlet tail with a faint gold particle trail, glowing gold core.
  Floats (bob, lean). Pulse: core flare, antennae lift, squash-stretch. Downed: core dims and
  flickers, body sinks.
- **Guardian** (`GuardianVisual`): tall dark cloak (spring hem), large branching antlers,
  faint cold blue rim, two faint eyes. Downed: kneels, antlers lower, eyes dim.
  `SwordAbility` draws the dark blade (gold edge only inside the Echo's light), the trailing
  slash arc, and gives a visual lunge per hit (`get_lunge_offset`); the finisher pulls back
  first and has a wider, brighter arc.
  Rest pose: the Guardian faces right or left (flips only when the horizontal input changes
  sign; straight up/down keeps it) and the sword hangs `rest_angle_degrees` (45) below
  horizontal on that side, blending over `rest_transition_time` (0.12 s) after a flip or a
  combo. Attacks still aim along `player.facing`.
- **Creatures** (`Creature.draw_shape`): fully revealed = dark body with a glowing outline in
  the type colour (= its sonar echo colour) plus tendrils / fins / spikes with procedural
  motion; the same shape is used for the silhouette zone and the pulse echo.
- Shared helpers: `SpringPoint`, `VerletChain`. Springs run relative to the player so
  movement only bends them by their drag term.

- **Hit flash** (`HurtVignette`): thin red band on the screen edges only, low opacity, 0.4 s.
Note: 2D renders in HDR (linear). Screenshots taken with `get_viewport().get_texture()` are
linear float data and look much darker than the screen; convert each pixel with
`Color.linear_to_srgb()` before saving (8-bit linear PNGs lose the dark detail).

## Landmarks and harmless life
- **Landmarks** (`Landmark` + one script per kind, scenes in `scenes/landmarks/<world>/`,
  placed by hand in `LevelDefinition.landmarks` as `LandmarkPlacement`s: cell + offset in
  the room, same spot every attempt, 1-3 per level, each level its own mix). Ocean: wreck,
  statue (orb = Ancient Light hint), whale skeleton, coral tree, vent, anemone field, broken
  arch, giant clam. Solid parts are `RockWall` bases (`get_footprints()` works before the
  tree, so validation, navigation and the ground shadows include them); decor parts
  (`add_part`) are y-sorted on their own base point; extra sonar lines (`add_sonar_line`,
  group `sonar_shapes`, the line of sight may pass through the landmark's own walls).
  Glow stays small and dim (optional weak light, dots on the level's `GlowLayer`).
  Never rotated as a node. `check_levels` checks count, unique mix, no kind twice in a
  stage, no two placements of a kind in the same room type + turn within 400 px, and the
  distance to rock / markers / doorways.
- **Variation per placement** (`LandmarkPlacement`: `mirrored`, `size_scale`,
  `floor_turn_degrees`, `damage`, `variant`, `accent_color`; `Landmark.configure`): mirror and
  size apply to everything (`variation()`); the floor turn, damage and variant are read by
  each kind (`rand(key)` mixes in the variant). Wreck: bow half tilted out of the sand
  (`RockWall.height_slope`), gap with frames, stern piece (gone when wrecked), bowsprit,
  fallen mast, barrels, cabin fragment, planks. Whale: big skull, bending spine, rib pairs
  arching out and curving back in (3D curves projected with `Landmark.project`), some
  broken / fallen, loose vertebrae, jaw. Columns (`LandmarkColumn`, statue + arch): fluted,
  chipped, cracked, leaning, capital or jagged broken top, fallen drums (collision only:
  `RockWall.draw_flat` false).
- **Harmless life** (`AmbientLife`: `FishSchool`, `Jellyfish`, `Crab`, `SeaPlant` kelp /
  anemone, scenes in `scenes/life/<world>/`, `WorldConfig.ambient_life` = `AmbientLifeSpawn`
  per kind and room, on open floor from the validator flood, with the seed). Fish scatter
  from players and pulses, crabs scuttle sideways, plants / anemones shrink on a pulse
  (`sonar_targets`), jellyfish flare. Never creature-like: no eyes, cool soft colours, no
  sounds, no collision, not in `creatures`; creatures ignore it and the music stays calm.
- **Room variation between levels** (`LevelBuilder`, picked by level + cell, the same on
  every attempt of a level): floor texture seed / ripple period, rock heights (another pick
  per rock and a room scale, `room_height_jitter`), the accent, and a `FloorScatter`
  (pebbles, stone clusters, shell fragments, dead coral bits on open floor).
- **Cost**: far from the camera they skip updates (`GlowLayer.near_camera`); slow motion
  redraws at `redraw_rate` (30/s); every moving shape goes through `ShapeBatch` (one
  `canvas_item_add_triangle_array` per draw, no per-shape triangulation or anti-aliasing:
  `draw_circle` / AA `draw_polyline` per frame cost far too much).

## 3/4 view (every Ocean room)
The world is tilted to match the characters, still 2D:
- **Rock height** (classic 3/4): each room has a range (`LevelChunk.rock_height_min` /
  `_max`, e.g. 32-72 px; both 0 = flat). The `LevelBuilder` gives each rock a middle
  `RockWall.height` in it (picked by the rock's position, `rock_middle_low` / `_high`) and a
  `height_spread` (`rock_height_spread` of the range): `RockWall.height_at(p)` rises and falls
  along the rock (`height_wave`), so long walls are no flat extrusion. Seals get the middle of
  their room's range. The polygon is the rock's **base**: collision, navigation and the
  occluder stay there, so players stop at the foot of the rock like at a wall.
  `build_faces` (called by the `LevelBuilder`, in global space so turned rooms stand upright)
  splits the base into short edges (`face_piece_length`) and draws the rock standing on it as
  `RockFace` pieces: the top (each base point raised by its height and drawn in by
  `top_inset`, except where the rock touches other rock, so the base is a little wider;
  lighter: `top_lift`; cut into vertical strips and cells with light patches
  (`top_variation`), plus scattered cracks, moss patches and barnacle clusters (`detail_*`,
  `moss_*`, `barnacle_*`) and a front face over every base edge that faces down at all
  (`face_min_facing`; darker towards the base, colour patches, broken strata, a few cracks,
  an irregular bottom edge, a rim light on top and a contact shadow on the floor). Tops and
  faces get a procedural rock grain with faint strata streaks (`grain_*`,
  `SurfaceTextures.rock_grain`, continuous across pieces). The base polygon is not drawn.
- **Ground shadow**: a soft dark band on the floor around every base (`ground_shadow_*`,
  wider and darker below the front face: `front_shadow_*`, z `ground_shadow_z_index`), so
  rocks sit on the floor; not where the rock touches other rock.
- **Doorways stay clear**: within `doorway_clear_distance` of every connected doorway corridor
  (`LevelBuilder`, `RockWall.clear_zones`) the rock drops to `doorway_rock_height`, so no top
  hides the opening or a player walking through it.
- **Occluder of a tall rock**: culled (`tall_occluder_culled`) so only the far edges cast a
  shadow and a light in front of the rock lights its top and face; open lines that skip base
  edges touching another rock (`occluder_join_margin`), so a seal and a wall light as one.
- **Sonar** outlines what the eye sees (`get_sonar_lines`): the outer silhouette of the drawn
  rock (top and faces merged: top outline, face sides, front base edge) plus the rim where a
  face meets the top, unless a face in front hides it. Never lines inside the shape (a
  concave rock's hidden edges), never the details on the top, and never within
  `sonar_side_margin` of other rock (another rock's base, the room's edge). Points every
  `sonar_point_spacing`; line of sight is checked on the base straight below each point
  (`get_sonar_sights`); except on the front base edge the ray may pass through the rock
  itself (seen from above). Sparks are small round glints. Flat rocks keep the base outline.
- **Draw order**: `Game`, `LevelBuilder`, `Level` and the chunks are y-sorted. z: floors /
  outer rock -4, `DropShadow` and the rocks' ground shadows -2, flat rocks -1, players,
  creatures, shards, corals and the `RockFace` pieces 0 (y-sorted). Each piece sits on the base
  under it, so whatever stands north of (behind) the rock is covered. Glow layers are drawn
  above the world, so the Echo's / Guardian's glow and creature eyes fade there
  (`RockFace.is_covered(point, sort_y)`, `behind_rock_hide`; the lunge flare always shows).
  `RockFace` keeps a lookup grid (`GRID_CELL`), so these tests only look at nearby pieces.
- **Occluded players** (`OccludedOutline` under each player's visual, players only): the
  parts of the outline a rock covers are drawn through it, soft and semi-transparent (Echo
  cyan, Guardian gold), from the visual's `get_outline_lines()`.
- **Rock outlines**: natural, irregular shapes with soft bumps (no spikes, no perfect
  circles); points on the room edge stay where they are. The bumps only cut into the rock
  (walls 0 to -9 px), so no corridor or spawn point got less room than in the original
  design. Seals get soft bumps on their room side
  (`LevelBuilder.seal_bump`). Lockdown barriers and the arena door stay flat (they fade).
- **Depth layers** (`RoomDepthLayers` in the room): dark swaying kelp / coral tips at its
  `Kelp*` / `Coral*` markers on an unlit CanvasLayer, bigger and faster than the world
  (`foreground_scale`). No background layer: dim ridges on the floor read as fake rocks.
- **Drop shadows** (`DropShadow` on every player and creature, all rooms): a soft ellipse a
  little below the body; a creature's follows `get_body_visibility()`.

## Rules
- Echo is a five-world game; Ocean is only the first world. Distinguish game-wide systems,
  world-specific art direction, level-specific settings and local zones. Keep shared systems
  reusable across all five worlds. Never hardcode Ocean-specific visual assumptions into shared
  character materials, lighting or gameplay systems. Preserve each world's ability to have its
  own distinct visual identity and mechanics.
- **No windows while the user works: every Godot run that makes no pictures runs with
  `--headless`** (`check_scripts`, every `test_*` scene or script, `check_levels`, the
  simulations such as `sim_boss_fight`, exports, `--import`). Runs that make pictures
  (screenshots, captures, `-- pictures` / `-- shots` / `-- look` / `-- haze`, `game_shots`,
  `ui_capture`, `island_preview`) and the FPS benchmarks keep their window exactly as they
  are (same window, same picture quality): never add `--headless` to them. Blender always
  runs in background mode (`-b` / `--background`), its renders included.
- **Godot 4 + GDScript only.** No C#, no GDExtension, no third-party addons unless agreed first.
- **Typed GDScript everywhere**: typed variables, parameters and return types
  (`var speed: float = 100.0`, `func foo(x: int) -> void:`). The project warns on untyped declarations.
- **Small, focused scripts**: one responsibility per script. Prefer signals over tight coupling.
- **File names in snake_case** (`player.gd`, `pulse_ring.tscn`). Class names in PascalCase via `class_name`.
- **All tunable values are `@export` variables** (speeds, durations, radii, colors, amounts). No magic numbers in logic.
- **Art style: "silhouette + glow".** In the dark world players only see dark silhouettes and
  glowing parts. There is no artist and no budget. **No AI-generated art or audio in the
  game.** `assets/concepts/` is for mood reference only (never traced).
  - **2D** (`main`, and every menu / HUD / Journey screen): visuals are built from vector
    shapes in Godot (Polygon2D, Line2D, `_draw()`, particles, lights) with procedural
    animation (springs, verlet chains, sine motion). Dark silhouettes are drawn in the world
    (lit by lights); glowing parts on a CanvasLayer with `follow_viewport_enabled` using HDR
    colours (energy > 1 blooms).
  - **3D** (branch `3d`): models may come from CC0 packs (Quaternius, KayKit, Kenney) and
    animations from Mixamo. **Every such asset has its licence file in the repo**, beside the
    asset (source URL, author, licence, date, what was changed), and is listed in
    `assets/models/LICENSES.md`. Mixamo is free to use in a game but is not CC0: its files are
    never redistributed on their own. Everything else is still built in code or by scripts
    (Blender run headless with Python, in `tools/`). All models share one dark body + glowing
    rim material, so packs of different styles read as one world.
- **Terminology**: World > Stage > Level, everywhere (classes, files, signals, UI text).
  "Run" is not used any more.
- **All menu / screen text is bilingual** (English + Arabic): add new strings to
  `scripts/ui_text.gd` and read them with `Game.text(key)`. Arabic screens are laid out
  right-to-left (`Game.apply_direction`). The UI font is Tajawal (`assets/fonts/`, OFL),
  set as the project's custom font so Arabic renders everywhere.

## Art source rule
Where everything the player sees and hears is allowed to come from. This rule outranks
convenience: when in doubt, the asset does not ship.
- **Forbidden in the shipped game**: AI-generated images, textures, 3D models, sounds or
  music — in the build, in the store page, in trailers, screenshots and any other marketing.
  No AI-made asset is traced, re-topologised, repainted or "cleaned up" into a shipped one
  either: a derived asset is still AI art. AI **reference** images may be kept in `docs/ref/`
  only (mood, proportions, silhouette ideas to work from by hand); they are never imported by
  Godot, never shipped and never shown publicly. Anything AI-shaped that is already in the
  repo is a **blockout**: named `*_blockout`, marked as such in `assets/models/LICENSES.md`,
  and replaced before release (`assets/models/rocks/ocean/ocean_rock_kit_blockout.glb`, the
  character blockouts).
- **Allowed**:
  - **Human-made CC0 assets**, each with a `LICENSE.md` beside it (source URL, author,
    licence, date, what was changed) and a row in `assets/models/LICENSES.md`: Poly Haven
    (models, textures, HDRIs), ambientCG (textures), Kenney (models, textures, particle and
    UI art), Sonniss GDC bundles and Freesound **CC0 only** (never CC-BY or NC without a
    written decision first). Technical reduction of such an asset (decimate, weld, rescale,
    re-export, retexture with its own maps) is allowed and logged in its `LICENSE.md`.
    Mixamo is free to use in a game but is not CC0: its files are never redistributed on
    their own.
  - **The user's own work**: drawings (Krita), models (Blender, e.g. `art/echo/`), textures
    and recordings. These are the final art; `tools/` scripts never invent or alter a shape.
  - **Code-made effects**: shaders, particles, procedural motion and procedural audio
    (`tools/generate_sounds.py`), where **the user decides the look** (colours, feel, timing)
    and reviews the result before it is kept. Code is not art generation: the user owns the
    design decisions, Claude Code writes the maths.
- **Claude Code's part**: technical work *on* the user's art — export, rigging, weights,
  cleanup that keeps the shape, checks (`art/echo/check_model.py`), pipeline scripts — and
  code-made effects the user has specified and reviewed. **Never redesign the user's art**:
  no changing proportions, silhouettes, colours or shapes without being asked for that exact
  change.
- Effects follow `docs/vfx_style_guide.md` (palette per character, telegraphs, readability,
  the effect families and their tuning resources).

## Folders
- `scenes/` — `.tscn` scenes (`splash_screen`, `title_screen`, `main_menu`, `journey_screen`,
  `game`, `story_screen`, and
  `game_state.tscn` = the `Game` autoload)
- `scenes/chunks/<world>/` — the hand-made room chunks of each world (`room_*.tscn`)
- `scenes/landmarks/<world>/` — landmark set-pieces; `scenes/life/<world>/` — harmless life
- `scripts/` — `.gd` scripts
- `worlds/` — one `WorldConfig` resource (`.tres`) per world
- `worlds/<world>/` — the world's `LevelDefinition`s (`level_<stage>_<level>.tres`)
- `story/` — story text per language: `intro_en.txt` / `intro_ar.txt` (placeholder, before stage
  1) and per world (`<world>_end_en.txt`, `<world>_end_ar.txt`;
  one line per line, empty lines skipped). Not a Godot resource: when exporting, add `*.txt`
  to the export preset's "non-resource files" filter.
- `assets/audio/` — procedural sounds (generated by `tools/generate_sounds.py`): `sfx/`,
  `music/` (layers + stingers), `ambience/`; older files directly in `assets/audio/`
  (all still used: sonar tick, station refill, ancient light, lockdown rumble, creature heartbeat)
- `assets/fonts/` — UI font (Tajawal, with its OFL licence)
- `assets/textures/particles/` — effect sprites (Kenney Particle Pack, CC0, with its
  `LICENSE.md`); `vfx/` — one tuning `.tres` per effect (`guardian_hit_feel`,
  `guardian_slash`, `guardian_kill_burst`, `echo_pulse_impact`, `hurt_flash_*`), see `docs/vfx_style_guide.md`
- `assets/concepts/` — concept art references (not imported by Godot: has a `.gdignore`)
- `tools/` — helper scripts outside the game:
  - `generate_sounds.py` (Python)
  - `check_levels.gd`: checks every room alone (markers reachable, doorways open), every
    level's room graph (branches, loop, dead ends, lockdown position), validates every level
    (BFS) with many spawn seeds, reports the walking path start -> all shards -> exit, the
    balance (Sentinels, lockdown wave per mode, escape timer vs path), the landmarks and
    the harmless life, and checks the
    structure, lighting and the generator:
    `godot --headless --path . -s res://tools/check_levels.gd`
  - `test_save.gd`: save/load test (uses its own test files in `user://`), with the skills
    (round trip, old version 1 files, saved per stage, reset on a new world):
    `godot --headless --path . -s res://tools/test_save.gd`
  - `test_skills.tscn`: skills and pause, run as a scene: offer sizes per stage, offer rules
    (pools, ranks, active slot, worlds, fallback), a data-only skill, every Ocean skill's
    effect value, the choice flow, retries keeping the level / stage start skills, the pause
    menu freezing creatures / oxygen / escape timer and its Restart level (Calm / Challenge),
    aiming (device binding, Lure / Shield / sword with gamepad and keyboard) and the cooldown
    states (icon looks, ready flash, ReadyCue + chime, the pulse in the HUD):
    `godot --headless --path . --fixed-fps 60 res://tools/test_skills.tscn`
  - `test_creatures.tscn`: creature + shard test, run as a scene (needs the `Game` autoload):
    chase speeds per mode/awareness, lunge, alerting, search, downed Echo (ignored, distress
    pulse, close sense, revive decay), Sentinels, lockdown, collapse escape, pathing on every
    level (with and without navigation), shards, locked exit and arena door, landmarks
    (solid base, navigation around it) and harmless life (ignored, calm music, reactions):
    `godot --headless --path . --fixed-fps 60 res://tools/test_creatures.tscn`
  - `test_stuck.tscn`: creatures (normal + boss size: `tools/large_creature.tscn`) chase hopping players through every
    level, plus a normal-AI pass with pulses and lit corals; fails on any stuck >= 1.5 s
    (`-- log` prints every stuck window, `-- norecover` turns the safety net off):
    `godot --headless --path . --fixed-fps 60 res://tools/test_stuck.tscn`
  - `test_audio.tscn`: buses, volume settings, underwater filter, the sound catalog, hit-stop
    + ducking, music states and stingers, every creature type's voice, player / world /
    ambience sounds: `godot --headless --path . --fixed-fps 60 res://tools/test_audio.tscn`
  - `test_boss.tscn`: the boss framework and the Angler, run as a scene: waking + intro +
    health bar, no contact damage, armour / Exposed / Longer Exposure, pillar stun + cracks +
    break (navigation), Shield block, Lure baiting, no chained hits (bite), phases per mode
    (transition, fake lure, summons, darkness, death):
    `godot --headless --path . --fixed-fps 60 res://tools/test_boss.tscn`
  - `sim_boss_fight.tscn`: every stage's boss fight in the real game played by two
    human-like bots (reaction 0.4-0.6 s, sometimes frozen, imperfect dodges, 30 % of openings
    missed, orbs batted back 60 % of the time, Lure baits at pillars / known mines half the
    time and a little off, mines only known once revealed, oxygen from the vents only,
    revives by walking over); reports per run and averaged: fight time vs target, time /
    damage per phase, hits taken per phase and by what, defeats, revives, lowest oxygen;
    fails when the mean of a stage + mode is under 90 s (single runs are noisy; min / max reported). Targets: Angler Calm 2:30-3:45 / Challenge 3-4 min, placeholders
    1.5-2.5 / 2-3:
    `godot --headless --path . --fixed-fps 60 res://tools/sim_boss_fight.tscn [-- calm|challenge] [1|2|3] [runs N] [log]`
  - `angler_preview.tscn`: look preview of the Angler's states (F6; `-- capture <folder>`
    saves screenshots, needs a window)
  - `ui_capture.tscn`: screenshots of every screen (splash, title, main menu, the Journey
    with the Ocean at stages 1-3 and locked worlds (Caves, Snow), a step animation, skill choice,
    Options, the New Game confirmation, the story, the HUD calm and under alert, the pause menu
    (list, Options, confirmation), Level cleared, defeat, stage summary, the boss title + bar;
    EN / AR; the save only changed in memory), needs a window:
    `godot --path . res://tools/ui_capture.tscn -- <folder>`
  - `island_preview.tscn`: the five Journey islands side by side (F6; up / down = light 0-3);
    with a folder it saves one image, a row per light (locked, stage 1, 2, 3, or a list), and
    only the islands named after it if any, needs a window:
    `godot --path . res://tools/island_preview.tscn -- <folder> [0,1,2,3] [Forest,Snow]`
  - `sound_test.tscn`: listen to every sound and the music crossfades (run it with F6)
  - `propose_level.gd`: **editor tool** (open it in the Script editor, File > Run) that
    proposes a new random room-grid `LevelDefinition` from the world's room pool, validates it
    and saves it as `worlds/<world>/proposed_<seed>.tres` to edit by hand.
  - Note: `-s` tools run without autoloads, so they must not load scripts that use `Game`.
  - `game_scene_loader.gd` (`GameSceneLoader.instantiate(mode)`): every scene test and the sim
    load `game.tscn` through it; it resets the F6 playtest exports (`test_stage_index`,
    `test_level_index`, `test_start_at`, `test_skills`), so playtest settings saved in the
    scene never change a test.
- `skills/` — `SkillDefinition`s (`echo/`, `guardian/`, `shared/`, `fallback/`) and
  `skill_catalog.tres`; `scenes/skills/` — the active skill scenes
- `docs/` — design notes (e.g. `skills.md`: more skill ideas for later, `vfx_style_guide.md`:
  the rules every effect follows); `docs/ref/` — hand-work reference images only (never
  shipped); `docs/anim/` — review pictures of the characters' animations

## Adding a new world
All world-specific values live in its `WorldConfig` (`scripts/world_config.gd`); scripts get
them through the `world_listeners` group (`apply_world(world)`), never hard-coded.
1. Build its rooms in `scenes/chunks/<world>/` (root script `LevelChunk`, see the contract at
   the top of `scripts/level_chunk.gd`): square rooms of `room_size` with a rock band
   (`room_wall_band`) and a centred doorway (`room_door_width`) on every side listed in
   `openings`. Give rooms clearly different shapes (open caverns, pillar fields, twisting
   tunnels, mazes, arenas, alcoves behind narrow gaps, dead ends with hidden spots) and a mix
   of doorway patterns (1 / 2 opposite / 2 corner / 3 / 4) so every grid shape can be built
   with quarter turns. Markers ("Spawns"): Player1/Player2 and Goal in every room, Shard* in
   interesting spots (dead ends, alcoves, niches), Creature*, Coral*, Station*. Boss arena
   rooms: `is_boss_arena`, one doorway, a Boss marker.
2. Design its 9 levels as room grids (`LevelDefinition` in `worlds/<world>/`, or start from
   `tools/propose_level.gd`): `RoomPlacement`s (cell, room, quarter turns), start / exit /
   lockdown cells, shard count (default 3, boss levels 2), creature types and counts, corals,
   stations, sentinels, the lockdown wave per mode, on each stage's level 2 the collapse escape
   (`escape_event` + timers), and on each stage's last level the boss (exit = a boss arena)
   and its health, and 1-3 landmarks (a mix no other level has). The lockdown room needs
   Creature markers (the wave wakes there).
   Every level needs branches, at least one loop and dead ends; shards go to different rooms
   (never the start or exit room), spread over the branches.
3. Duplicate `worlds/ocean.tres` as `worlds/<world>.tres` and set: `world_id` (must match
   `Game.world_ids`), 3 `StageDefinition`s with their 3 levels each and their lighting, the
   room pool and sizes (for the builder and the generator), `sentinel_scene`,
   `lockdown_creature_scene`, `lockdown_room_scene`, the audio (low-pass, reverb, ambience
   bed and one-shots, the Journey theme `map_theme`), the palette and area accents, the ambient life, the pressure (name,
   drain, low warning, level refill, colour) and the pulse modifiers (radius, speed, cost).
4. New creature types: a scene inheriting `scenes/creature.tscn` (or a script extending
   `Creature`), then add it to the levels' `creatures` lists.
5. Add the `.tres` to the `worlds` list of `scenes/game_state.tscn` (the `Game` autoload),
   and write `story/<world>_end_en.txt` and `story/<world>_end_ar.txt`.
6. Optional: its atmosphere (`WorldConfig.atmosphere`, a `WorldAtmosphere` with its own
   `AtmosphereLook`s in `worlds/<world>/atmosphere/`; per level a `LevelAtmosphere`). Without one
   the world shows its own baseline. Never reuse another world's looks.
7. Run `tools/check_levels.gd` with the new world path to confirm every level is valid.
A pressure that works differently from a draining meter (e.g. heat that rises near fire)
gets its own logic next to `PlayerPressure`, but its numbers still go in the `WorldConfig`.

## Working rules
These never relax anything else in this file: every established decision, locked design,
gameplay rule and validation requirement stays as it is.
- **Testing**: run the targeted tests for the changed systems first, then the remaining
  required regression tests once at the end. Do not repeat a test that already passed unless
  code it covers changed since. Documentation-only changes need no runtime tests.
- **Self-review**: at most two rounds of look-and-fix on pictures, then report what is left.
- **Scope**: extra work noticed on the way is listed at the end of the report and left alone.
- **Reading**: read only the files and sections the task needs.

## Collision layers
1 = walls, 2 = player, 3 = creatures

## Git
- **Never run `git push`.** The GitHub sign-in window opens hidden and the push hangs.
  Commit as usual, then end the reply by telling the user to run `git push` themselves.
