# Guardian v5 study: final summary

**Educational study. It must never ship.** Nothing generated for it (meshes, .blend, .glb, shaders, scripts, its copy of the game) may be
imported, copied, traced or re-topologised into the game. It stays in `C:\Users\NEIJ0\echo-studies\guardian_v5\`. Your own Guardian is modelled by hand.

**Status: closed on 2026-12-26.** Milestones 1 to 6 are approved and locked. The final look is **option E: B darker + low edge**
([milestone6_polish.md](milestone6_polish.md)). Milestone 7, rig and animation, is **deferred**.

![final look](m6_polish/04_studio.jpg)

## Approved decisions

| Milestone | Approved |
|---|---|
| 1, [proportions](refinement.md) | 2.02 m = 1.70 x Echo, 2.33 m with antlers. Antlers +10 %, helmet +12 %, arms 8-10 % slimmer than v5. A longsword carried in one hand, swung with two |
| 2, [armour](milestone2_refinement.md) | The refined version. Plates lie on the body in layers 1.25 cm apart. Upper chest and lower ribs (30.3 cm) never get narrower |
| 3, [head](milestone3.md) | Eyes C, alert and calm, are his permanent resting expression. Antler tips 1.5 cm. Head turns: 40 % neck, 60 % head |
| 4, [hands and sword](milestone4_polish.md) | Blade 19-20 cm wide, 3.7 to 2.5 cm thick, gold edge 7.5 % a side. Star guard with the V. The left hand turns early, slides on open, closes last |
| 5, [cape, scarf, boots](milestone5_polish.md) | Hem 121 cm, one main diagonal fold, torn hem as real geometry, asymmetric scarf. Boots A, 9 % narrower |
| 6, [materials](milestone6_polish.md) | Royal Gold as the base, then E: dark plates; gold lines, lit bevels and a rim from one side do the reading; a faint cool edge on legs and cape |

## Triangles

| Part | Used | Budget |
|---|---|---|
| Body and armour: chest + back 1,300, shoulders 1,264, arms 1,460, hips 1,256, neck 28 | 5,308 | 5,250 |
| Legs and feet | 1,976 | 2,000 |
| Head: helmet and eyes 1,330, antlers 1,092 | 2,422 | 2,600 |
| Hands | 1,792 | 1,800 |
| Sword | 934 | 950 |
| Cape 608, scarf 806 | 1,414 | 1,600 |
| **Whole figure** | **13,846** | **14,200** |

The 1,800 in reserve (16,000 in all) is untouched. Body and armour are 58 over their own share; the other parts pay for it.

## The materials of E

| Part | Colour | Roughness | Metal | Own light |
|---|---|---|---|---|
| Armour | `#262732` | 0.52 | 0.80 | 0.05 |
| Shoulder and chest plates | `#262733` | 0.50 | 0.80 | 0.075 |
| Mask | `#252837` | 0.40 | 0.80 | 0.205, cool |
| Gold V / antlers | `#C7964C` | 0.36 / 0.38 | 0.85 / 0.75 | 0.30 / 0.27 |
| Guard and pommel | `#A88042` | 0.46 | 0.85 | 0.12 |
| Scarf | `#1B1D34` | 0.96 | 0 | 0.12 |
| Cape | `#1C1F30` | 1.00 | 0 | 0.10 |
| Glove and soft body | `#1B1C22` | 0.78 | 0 | 0.05 |
| Grip | `#382B21` | 0.88 | 0 | 0.03 |
| Blade | `#2B2C37` | 0.52 | 0.80 | 0.024 |
| Sword edge | `#9E753D` | 0.40 | 0.80 | glow 0.46, 16 % of it at the guard |
| Eyes | `#FFC766` | | | glow 1.55, halo 0.19 (10 % of the halo is left up close) |

- **Rim**: `#FFE6C2`, 0.46, from one side only. Scarf and cape 0.16. Mask `#E0E6FF`. None on gold and blade.
- **Gold lines**: glow 0.62, at least 1.35 pixels wide.
- **Depth**: darkens sheltered places by up to 0.85, and always keeps 18 %.
- **Low edge** (this is what makes it E): `#E6E6FF`, 0.50. On the cape `#BDC7FF`, 0.46, plus 0.085 along the main fold.
- **Own light per world**: Ocean 1, a dark world without its fog 0.35, a bright one 0.10. The last two come from test backdrops, not from real worlds.

Every other value is in [guide_ar_m6_numbers.md](guide_ar_m6_numbers.md): section 1, then 3, then 8, where the later section wins.
Cost: 13 materials, +0.005 ms a frame against B on an RX 7800 XT.

## Open items

### For milestone 7 (rig and animation)

**Rig**
1. Rest pose: the A-pose is safe only with `fix_silhouette` on and feet and toes in its filter. Repeat the test on the real rig.
2. Deep kneel: the side plates slide 8 cm outward and two cut the top one by 2.1 cm; the front plates curl up between the thighs. Slide bones or a corrective shape.
3. The calf presses into the greave: 5.4 cm downed, 3.5 kneeling.
4. Forearm roll reaches 92° in the swing, 89° in the grip change. Spread it over twist bones. Wrists reach 30° of 35°.
5. Sword on its own bone under the right hand; the left hand follows by IK. The glove's mouth is weighted 0.75 forearm / 0.25 hand.
6. Small cuts: the soft sleeve into the plates (2.6 cm in the swing, 1.9 in the grip change), left vambrace into its elbow plate (0.5), thumb into fingertips (3.4 mm) and into its cap (2.7 mm).

**Cape and scarf**
7. Cape: 7 chains of 5 bones, every vertex shared by two chains. Colliders on thighs, shins, upper arms, back, floor and Echo. It touches her at 0.6 m.
8. Cape contacts: right hand 0.4 cm and vambrace 0.3 in the right stride (2.2 hidden), left hand 0.6 with the arm thrown back, right sole 0.2 when falling, right pauldron 2.9 hidden when downed.
9. Scarf: 8 collar bones. It gives way by 3 cm standing and up to 24 overhead: it must look like cloth, not rubber. Contacts of 0.4-0.6 cm with helmet and pauldron.

**Poses and motion**
10. Sword overhead: the head may turn about 30° at most.
11. Revive kneel: his hand stops 11 cm short of her crystal with the arm fully stretched, so he needs a deeper lean. Facing the camera his eyes are hidden. Keep his hand clear of her ear (3.1 cm now).
12. **Echo on his right: the blade passes 7-8 cm from her when he raises it.** The raising path must be safe on both sides.
13. Hurt flash: it covers him completely in light gold at its peak. Judge it in motion.
14. Decided by you: heavy but responsive, never slow. Every attack has anticipation, active and recovery, with marked borders. A speed buff is only a note.
15. Every pose of milestone 1 again, plus walk and turn, with clash numbers.

### For a future cinematic version

- The same cage with Subdivision, for round antlers and smooth outlines. The bevels must become real edge loops first, or it melts the helmet.
- Eye expressions: a real lid behind each slit, or two shape keys. The slant of the eyes stays. Never a ring, a floor flash or red.
- Thicker metal at slit and jaw, antler grooves, scratches, deep cracks, cloth weave, rounder finger plates and rags.
- Close-up flaws in the locked shape: dark slits at the boot toes, slightly angular pauldrons and boots, a sliver of background between jaw and scarf from the exact side.

### For the final environment

**Test these only if playtests show a problem.**

- **The Ocean's fog flattens characters near the camera.** Beside Echo it lays 33 to 44 steps of 255 over even a black body. No material can fix that.
- Beside Echo his cape (outline gone in its worst direction), head and arms are the weakest parts.
- Dark sand is the weakest ground. On bright sand and snow the sword still comes first in one or two of eight directions.

### For the real game

Each one is a separate decision. Nothing was changed there.

- **An extra body and cloth shader.** One can cover both; cloth is drawn from both sides.
- **One own-light value per world**, in each world's settings.
- **Masks**, painted by you or calculated: one 2048 image for the plates, one 512 x 1024 for the blade.
- **A faint outline for Echo when the Guardian hides her** (73-82 % of her at 0.6 m). Only Echo, only while he covers her, dim cyan, no light, no ring, and never anything about enemies.
- **Hiding**: 1.4 m behind him, 70 % of a creature is covered. Today's capsule covers 30 %.
- **Collision**: he is drawn 1.05 m wide and is 0.64 m solid. His capsule ends at 1.60 m, his helmet at 2.02.
- **Reach**, measured in milestone 1: the blade ends at 1.54 m, the finisher hits to 1.64, the quick hit to 1.24.
- **Cost on a graphics card from 2018** was never measured.
