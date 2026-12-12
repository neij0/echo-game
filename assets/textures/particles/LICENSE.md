# Particle textures — Kenney Particle Pack (CC0)

Four sprites out of Kenney's **Particle Pack (80+ sprites)**, used by the effects
(`docs/vfx_style_guide.md`, section 4: effect textures come from this pack or from
hand-drawn ones).

- **Author**: Kenney Vleugels — [kenney.nl](https://kenney.nl)
  (the pack credits Indigo Ray, Craig Nisbet, Zoltan Erdokovy, Heliagon, ThreeDee,
  Killst4r and Tim2501 for filter templates)
- **Source**: the author's own upload,
  <https://opengameart.org/content/particle-pack-80-sprites>
  (`kenney_particlePack.zip`, posted 2018-06-30; the same pack as
  <https://kenney.nl/assets/particle-pack>)
- **Licence**: Creative Commons Zero (CC0 1.0),
  <https://creativecommons.org/publicdomain/zero/1.0/> — free for personal and
  commercial use, credit appreciated but not required. The pack's own `License.txt`
  says the same.
- **Downloaded**: 2026-12-06

| File here | In the pack | Used by |
|---|---|---|
| `spark_streak.png` | `PNG/trace_01.png` | the sparks from the contact point and from the leading edge (`SlashVfx`) |
| `impact_star.png` | `PNG/star_04.png` | the flash on the floor at the contact point (`SlashVfx`) |
| `blade_flare.png` | `PNG/flare_01.png` | the glint at the blade's tip while it sweeps (`SlashVfx`) |
| `noise_cloud.png` | `PNG/smoke_09.png` | the noise that dissolves the slash trail (`shaders/slash_arc.gdshader`) |

**Changes**: the four files were copied out of the pack and renamed after what they
are used for (see the table). The images themselves are unchanged — same 512 x 512
PNGs, no resizing, recolouring or editing. They are greyscale on black, so every
colour comes from the effect's own tuning resource (`vfx/guardian_slash.tres`), as
the style guide requires.

The rest of the pack (the other ~76 sprites, the preview and the Unity sample) is not
in the repository: only what an effect actually uses is kept.
