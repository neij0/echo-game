# VFX style guide

Every effect in the game follows this guide: the pulse, the sword, the skills, the boss
attacks, impacts and auras. It exists so a player can tell at a glance **whose** effect is on
screen and **what is about to happen**, in a world that is almost black.

Art sources are set by the "Art source rule" section of `CLAUDE.md`: effects are built in
code (shaders, particles, procedural motion) over CC0 or hand-drawn particle textures. No
AI-generated texture, image or sound ever goes into an effect.

## 1. Palette — who owns the colour

Colour is ownership, never decoration. A player must never have to ask whose light that was.

| Owner | Colour | Used by |
|---|---|---|
| **The Echo** | cyan → white light (cold, bright core, white at full energy) | the sonar pulse, the distress pulse, her Lure decoy, her beam, her revive link, her own glow |
| **The Guardian** | warm amber / gold | the sword arcs and impacts, his Shield, his Dash trail, his lantern glow — the same gold as the **Exposed** ring, so "this can be hurt" and "he did that" read as one family |
| **The world** | deep blue (near-black ambient, blue-grey silt, pale blue corals and stations) | ambient, haze, rock, water, the ancient light's cool spill |
| **Danger / damage** | red, **only** when a player is hurt or about to be | the hurt vignette, the low-health heartbeat glow, a boss hit confirm on a player |
| **Each enemy / boss** | **its own accent colour**, set per creature or boss | its eyes, its sonar echo, its telegraphs, its projectiles, its area marks |

Rules:
- **No enemy ever uses cyan or gold.** Those two belong to the players. An enemy accent is
  picked away from both (violets, sickly greens, deep orange-reds, bone white, etc.) and set
  once per enemy; every effect that enemy owns uses it, including its telegraphs.
- An enemy accent is set per boss when that boss is designed (the Angler's is the only one
  that exists so far). Write it into the boss's tuning resource, not into shader code.
- The **world palette never glows brightly**. If something is bright, a player or an enemy
  made it.
- Gold on a *creature* means only one thing: the Exposed ring the Echo's pulse put there.
  Nothing else on an enemy is gold.

## 2. Readability — the non-negotiables

1. **Every boss attack has a telegraph** (a wind-up) before it can hurt anyone, drawn in that
   boss's accent colour, lasting at least its mode's telegraph time (`BossAttack`: Calm is
   longer than Challenge). No attack ever starts on the same frame it becomes dangerous.
2. **An enemy's attack area is readable in full darkness.** The telegraph is its own light
   source (additive / emissive), never a shape that needs a player's lamp or a pulse to be
   seen. If the shape has a reach, the telegraph shows that exact reach: the dashed charge
   line is the dash path, the slam ring is the slam radius.
3. **Effects never hide a player, a creature or a path.** An effect may *light* the floor and
   the walls; it may not cover them. Concretely:
   - additive / glow layers only, no near-opaque fills over the play area;
   - full-screen passes stay subtle (the pulse ripple, the hurt vignette on the edges only);
   - nothing may cover a doorway or the sand of a walkable route at game camera distance;
   - a particle cloud thins out towards the camera rather than in front of a character.
4. **One event, one read.** A hit does not spawn four competing flashes. Layer by purpose:
   impact light (where) → spark burst (how hard) → sound (confirm).
5. **Additive light is strong.** Alphas of 0.03-0.12 already read clearly over the dark
   floor; higher ones turn white and blow out the silhouette.

## 3. Effect families

Every effect belongs to one of these families, uses that family's build blocks, and runs
through the same four stages: **anticipation → release → impact → fade**. If a stage is
missing the effect reads as a glitch.

### a. Melee slash arcs — the Guardian's sword
- **One arc, never two.** A second layer over the first (a smear sprite, an inner band) reads
  as two swings and flattens both into a pale slab. If a layer cannot be told apart from the
  arc itself at game distance, it goes.
- **Lie**: a sword swings level, so the arc lies in the ground plane, tipped only 15-25°
  towards the camera. In the tilted view it then reads as an ellipse sweeping round the
  body. An arc standing up towards the camera reads as a letter, not a swing.
- **Shape**: a crescent, not a band of even width — a sharp point at the tail, widest near
  the leading edge. Its outer rim is exactly the weapon's reach: never bigger than what the
  attack can hit.
- **Build blocks**: an arc mesh with the gradient in its vertex colours (a near-white hot
  core line on the outer rim, warm gold just inside it, transparent towards the inner side
  and the tail), additive and unshaded; a scrolling noise texture in the shader to dissolve
  the trail; 10-20 spark particles on contact and a few shed from the leading edge; a small
  glint at the blade tip.
- **Stages**: pull-back and a faint, thin arc over the stretch about to be swept
  (anticipation, longer on the finisher) → the leading edge sweeps with the real blade along
  the attack direction (release) → contact flash + sparks on the target (impact) → the trail
  is eaten away from behind by the noise and the whole arc is gone in 0.12-0.18 s (quick) or
  0.2-0.25 s (finisher), whether or not the swing is still playing (fade).
- Gold. The finisher is the same effect, a little wider and brighter and a little longer,
  with the hit-stop silence — not a bigger copy.

### b. Charged beams and blasts — an Echo energy beam
- **Build blocks**: a gathering point light that grows, inward-streaking particles, a beam
  shader (a core line + a soft outer falloff + scrolling noise along it), a muzzle flare, an
  end-point splash, screen shake scaled to the charge.
- **Stages**: the charge point brightens and pulls particles in while a rising tone plays, and
  a thin aim line shows where it will go (anticipation — the player and anyone in the way both
  get this) → the beam snaps out to full width in 2-3 frames, then holds at a steady core
  width (release) → the end point sprays and lights whatever it touches (impact) → the core
  collapses to a line, the outer falloff fades last, and the gathering light dies over
  ~0.3 s (fade).
- Cyan core, white at full charge. The beam never widens enough to cover the floor behind it.

### c. Pulses and waves — the sonar
- **Build blocks**: an expanding front (a band with lead and tail widths, wrapping over
  surfaces), an afterglow that fades in place, a gathering at the source's core and a thin
  translucent shell on the front (never a filled flash: nobody may be hidden at the origin,
  `PulseImpact`), a refraction ripple pass, pushed-outward motes, a deep thump.
- **Stages**: a short in-breath at the origin (anticipation) → the front leaves at its own
  speed and lights what it passes (release) → the moment it reaches a creature, that
  creature's own echo and its Exposed ring (impact) → the lit surfaces decay to rest over the
  fade time (fade).
- This family already exists as `shaders/sonar.gdshaderinc` and is the reference for every
  other wave: a wave is a *travelling* effect, so its speed must be readable — a wave that
  appears everywhere at once reads as a screen flash, not a wave.

### d. Impacts and hit sparks
- **Build blocks**: one short, bright point light (2-4 frames), a radial spark burst along the
  impact normal, a thin expanding ring on the hit surface, a dust or silt puff if it hit rock
  or sand.
- **Stages**: no anticipation (the attack was the anticipation) → the flash is the release →
  sparks and the ring are the impact → everything is gone within 0.25 s (fade). Impacts are
  **short**; a lingering impact reads as a new danger.
- Coloured by the *attacker*, not the victim: his sword hits are gold, an enemy hit on a
  player adds the red damage flash on the screen edges, and a flat, very short flash on the
  body that was hit in that character's own light colour (`HurtFlash`): it says who, the red
  edge says what. No ring, no wave: those belong to abilities.

### e. Auras and buffs
- **Build blocks**: a soft ground ring under the character (not a hard circle), a slow
  breathing glow on the body (the character shader's glow energy), a few slow orbiting motes,
  an optional faint link line to a partner.
- **Stages**: the ring draws itself once outward (anticipation / "it is on") → it holds at a
  low, breathing intensity for the whole duration (release) → nothing (no impact) → it closes
  inward and the glow settles, with a clear last ~0.4 s so the player sees it expire (fade).
- An aura is the **dimmest** family: it must survive being on screen for ten seconds without
  tiring the eye, and must never outshine the character it is on.

### f. Boss attacks
Projectiles, area slams and beams, all in the boss's own accent colour.
- **Projectiles** (the Angler's orbs, mines): a core + a soft halo + a short trail, a hum loop
  that follows them, a visible "I can be dealt with" tell (a cyan orb pops to a pulse, an
  amber one does not — the *shell* shows which). Stages: the volley wind-up on the boss
  (anticipation) → the launch flare (release) → the burst, one hit each (impact) → smoke or
  motes for ~0.3 s (fade).
- **Area slams**: the ring on the floor is the reach, drawn before the slam and filling up as
  the telegraph runs so the remaining time is readable (anticipation) → the slam light and a
  dust wall out from the centre (release) → the hit and knockback (impact) → the dust settles
  (fade).
- **Beams / sweeps**: an aim line or a coiling body first, the swept area shown faintly for
  the whole telegraph (anticipation) → the sweep itself, which must read as a *thing moving*
  rather than an area turning on (release) → hit (impact) → the arc trails off behind the
  motion (fade).
- A boss **phase change** is not an attack: it is a long, unmissable aura + flash event, and
  the boss cannot be hurt during it.

## 4. Textures

Effects need very few textures; everything else is maths.
- **Source**: the **Kenney Particle Pack** (CC0) — smoke, flares, stars, trails, dirt — or the
  user's own drawings in **Krita**. Nothing else without a decision first, and never an
  AI-generated texture.
- **Folder**: `assets/textures/particles/`, with a `LICENSE.md` beside it (source URL,
  author, licence, date, what was changed) and a row in `assets/models/LICENSES.md`, exactly
  like every other asset. The user's own drawings go in the same folder and are credited to
  the user in that `LICENSE.md`.
- **Form**: greyscale / white on transparent, so the colour always comes from the effect's
  tuning resource and one texture serves the Echo, the Guardian and every enemy. Power-of-two,
  small (128-512 px); mipmaps on, repeat off for sprites, on for scrolling beam noise.

## 5. Tuning

**Every effect exposes its colours, sizes and timings in a resource the user can edit in the
inspector** — the same pattern as `WorldLook`, `BossAttack`, `CharacterMoves` and
`SkillDefinition`:
- one `Resource` script per effect family or per effect (`class_name <Effect>Style`, extending
  `Resource`), with `@export` fields grouped (`@export_group("Colour")`, `"Sizes"`,
  `"Timing"`, `"Particles"`), and a `.tres` instance under `vfx/` (per world where it differs,
  as `worlds/ocean_look.tres` does);
- **no magic numbers in effect logic** (the project rule) and no colour literals in a shader
  that the user cannot reach: a shader parameter is set from the resource, never hard-coded;
- the four stage times (anticipation, release, impact, fade) are always separate exports, so
  timing can be tuned without touching the look;
- an enemy's accent colour lives in that enemy's resource, so changing it changes every effect
  that enemy owns at once;
- anything the user should be able to *see* while tuning gets a look-dev key, like the
  look-dev room's `K` / `H` (`tools/lookdev_room.tscn`).

**Worked example** — the Guardian's melee, the first effect built to this guide:
`HitFeel` (`vfx/guardian_hit_feel.tres`) played by the `CombatFeel` node (hit stop, shake,
the creature's white flash, stagger / knockback scales, rumble) and `SlashStyle`
(`vfx/guardian_slash.tres`) drawn by `SlashVfx` + `shaders/slash_arc.gdshader` (the four
stages of family 3a). Both are switched part by part in `tools/combat_feel_test.tscn`, and
the pictures of every stage are in `docs/combat_feel/` (`slash_before_after.jpg` shows the
first pass, which broke the rules above, beside the arc that replaced it).
