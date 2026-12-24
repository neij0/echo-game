# Guardian v5 study: the plan (7 milestones)

**Study only, never ships.** Everything generated (meshes, .blend, .glb, scripts, a test copy of the
game) lives outside the repository in `C:\Users\NEIJ0\echo-studies\guardian_v5\`. This folder holds
only text and review pictures. The final Guardian is modelled by hand.

Each milestone ends with: its own Blender checkpoint, the review pictures (front / side / back / 3-4 /
top, wireframe, edge loops), triangles used and left, an Arabic guide, honest notes, and a **stop for
your approval**. At most two look-and-fix rounds per milestone.

## Three different poses (never mixed up)

| Pose | What it is for | Proposal |
|---|---|---|
| **Modelling pose** | shaping the mesh | A-pose, arms 40° out from the body: the shoulder is relaxed and the armpit is easy to reach |
| **Rig rest pose** | what the skeleton calls "zero" | the same A-pose, **with two import settings in Godot** (tested, below) |
| **Gameplay Idle** | what the player sees | an animation, made later on the rig; never the rest pose |

**The Godot test behind that.** Throwaway rigs with his joint positions, imported with a BoneMap on
`SkeletonProfileHumanoid` like Echo's, then playing animations made on a T-pose rig. Error = the
largest angle between where an arm or foot should point and where it does.

| Rig rest pose and import setting | Its own animations | Arms, T-pose animations | Feet, T-pose animations |
|---|---|---|---|
| T-pose, normal import | 0° | 0° | 0° |
| A-pose, normal import | 0° | **50°** | 0° |
| A-pose + `fix_silhouette` | 0° | 0° | **29°** |
| A-pose + `fix_silhouette`, feet and toes in its filter | 0° | **0°** | **0°** |

- The A-pose is safe **only** with `retarget/rest_fixer/fix_silhouette/enable` on **and**
  `fix_silhouette/filter` = LeftFoot, RightFoot, LeftToes, RightToes. The skin stayed on its bones in
  every case.
- Echo's own Idle played on the corrected rig stayed within 7° (her proportions differ).
- Limits: simple test rigs, no real Mixamo file, no fingers beyond the first joint. The final decision
  is taken in milestone 7, with this test repeated on the real rig.

## Triangle budget

Game version: 16,000. Your split adds up to 14,200 with 1,800 in reserve. I counted each part with
realistic loops to see whether it fits.

| Part | Budget | My count | Verdict |
|---|---|---|---|
| Helmet + eyes | 1,400 | ~1,400 | fits |
| Antlers | 1,200 | ~1,110 | fits with 6-sided tubes; the blockout's 1,424 does not |
| Chest + back | 2,000 | ~1,900 | fits |
| Shoulders | 1,200 | ~1,200 | fits with two plates a side, no third |
| Arms | 1,200 | ~1,170 | fits |
| Hands | 1,800 | ~1,800 | **tight**: 6-sided fingers, 3 loops a joint |
| Hips / belt | 800 | ~850 | **50 over**: take it from the sword |
| Legs + feet | 2,000 | ~1,990 | fits, no slack |
| Cape + scarf | 1,600 | ~1,530 | fits with a cape of 16 x 14 faces; the blockout's 40 x 13 does not |
| Sword | 1,000 | ~660 | ~340 spare if the cracks are painted, not modelled |
| **Total** | **14,200** | **~13,600** | **fits; the 1,800 reserve stays for joints that bend badly** |

**Cinematic version later.** Same cage, same UVs, same rig. Keep every edge loop where a Subdivision
Surface modifier (level 2) still gives a good shape, and keep bevels as real loops, not only as
normals. Then a 60-90,000 triangle version comes almost free. Extra detail (deep cracks, cloth
weave, a finer face mask) goes into that version only.

## Milestone 1: proportions and blockout (this one)

- **Goal**: the right size and silhouette from the game camera, before any detail.
- **Topology**: none required. Simple closed masses that overlap.
- **Rig**: Empties as temporary joints.
- **Clearance**: early poses to find trouble (sword overhead, two hands, turn, bend, kneel, downed).
- **Materials**: flat placeholder colours.
- **Budget**: not counted against the 16,000.
- **Done when**: you approve size, antlers, head and arms ([README.md](README.md), "Your decisions").
- **Approved**: 1.7x Echo (2.02 m without antlers), antlers at +10 % and no larger, helmet +12 % (a
  departure from v5), arms 8-10 % slimmer than v5, the present shoulder width, the sword carried in one
  hand and swung with two.
- **Refinement round**: approved ([refinement.md](refinement.md)).

## Milestone 2: hard-surface armour (chest, back, shoulders, arms, belt, legs)

**Built, waiting for approval ([milestone2.md](milestone2.md)).** What it settled:

- **Topology**: every plate is one open sheet, then Mirror, Solidify inwards (10 mm, pauldrons 11-12), Bevel by
  edge weight (3.5 mm, 2 segments, visible borders only) and Weighted Normal. A lip of 1.2-2.6 cm along the visible
  border catches the light. Only pauldrons, knee plates and vambraces have a real inside.
- **Flexible body**: a separate mesh with 3 loops at each joint. Plates carry no joint loops.
- **Hinges and shares** (the start for milestone 7):

| Plate | Follows | Share |
|---|---|---|
| Belt / lower waist plate | spine | 0.35 / 0.72 |
| Upper waist plate | chest | 0.42 |
| Pauldron, upper / lower | lift of the arm | 0.70 / 0.92 |
| Elbow plate / knee plate / upper instep plate | elbow / knee / ankle | 0.50 / 0.72 / 0.85 |
| Tasset, top / middle / low | lift of the thigh, share grows between 35 and 80 degrees | 0.12-0.25 / 0.30-0.50 / 0.52-0.66 |
| Front plate, upper / lower | the higher thigh | 0.22 / 0.45 |

- **Budget**: chest + back 1,224 of 2,000, shoulders 1,152 of 1,200, arms 1,128 of 1,200, hips 814 of 850,
  legs + feet 1,940 of 2,000 = **6,258 of 7,250**.
- **Left over**: metal cuts of up to 1.8 cm in the kneel and 1.4 cm when downed; the thigh presses 5.9 cm into the
  tassets in the kneel (milestone 7).

## Milestone 3: head and antlers

- **Topology**: helmet as half a head with a Mirror modifier, 12 columns a side, a clean ridge down the
  mask, eye slots cut in (not stuck on), no mouth. Antlers as curves converted to 6-sided tubes; tines
  joined to the beam with a clean ring, never just pushed in.
- **Rig**: antlers follow the Head bone, no bones of their own.
- **Clearance**: head turn ±60°, nod ±25° against scarf and pauldrons; antlers against the raised sword.
- **Game camera**: tine tips are now 1.1 cm thick (were 0.6), just under one pixel, and still break up at
  times. Test 1.8 cm (about 1.4 pixels), tapered at the very end, without enlarging the antlers.
- **Materials**: warm gold eyes, dim; antlers aged gold.
- **Budget**: 1,400 + 1,200 = **2,600**.

## Milestone 4: hands and sword, designed together

- **Decision from milestone 1**: a longsword carried in one hand, swung with two. The grip
  is 4 cm longer since the refinement round, for the larger hands.
- **Topology**: fingers 6-sided, 3 loops a joint, the thumb set on the side of the palm; armour plates
  on the back of the hand as separate shells. The sword is its own object with its origin at the right
  hand's grip centre.
- **Rig**: the sword on a `Sword` bone under the right hand; the left hand reaches the grip by IK.
- **Clearance**: fist closed round the grip with 0-2 mm of gap; ready, overhead, swing end, kneel.
  Wrists bent more than 35° must be fixed in the pose (refined blockout: ready 24°, downed 1°, swing
  end 30°, relaxed 32°).
- **Materials**: dark blade, glowing gold edge, faint gold cracks (painted, in the emission texture).
- **Budget**: 1,800 + 950 = **2,750**.

## Milestone 5: cape and scarf

- **Topology**: cape 16 columns x 14 rows, one layer drawn from both sides; columns run straight down,
  so each bone chain owns a strip. Rags cut along the edges, never through the middle of a face.
- **Rig**: 5 chains x 5 bones, moved by springs like Echo's soft parts, with capsules on thighs, shins
  and back. Top row fixed to the chest.
- **Clearance**: walk, turn, swing, kneel, fall. The cape must hang behind the heels when he kneels
  (fixed in the refined blockout; keep it).
- **Scarf, requirement (yours, from milestone 2)**: it must keep the irregular, asymmetric character of the corrected
  scarf. Uneven fold thickness, different heights on each side, one diagonal fold across the front, and more sag over
  his left shoulder. **Never identical nested Vs**: the cloth breaks up the symmetry of the armour. Low in front so the
  chin and mask stay clear, draped onto the pauldrons without a gap.
- **Contacts to solve** (cm, with the blockout cape): cape and pauldrons 2.6 overhead, cape and back sole 2.2 in the kneel,
  cape and sword grip 1.6 relaxed, scarf and pauldrons 1.3 at the swing end. Close the small gap between scarf and back plate.
- **Materials**: matte cloth, no shine, darker towards the hem.
- **Budget**: **1,600**.

## Milestone 6: materials

**Requirement (yours, from the refinement round): his body must read clearly away from Echo's light.**

- It comes from **his own gold details and a faint rim of his own**, never from a brighter world.
- **The sword must never read stronger than the body.** Today it does: its glowing edge is the brightest
  thing on him, and the gold on chest and back barely shows.
- **Measured in milestone 2**: form cannot do it. The armour reads slightly less than the blockout in the dark, pure dark
  metal is worse than today's material, and bevels and lips are too small to show at game distance.
- **Sonar rules**: the rim and the gold light only himself. They must not light floor, rock, creatures or
  Echo, and not reveal the layout; the pulse stays the way to see. No pulse-like ring or flash.
- **Five worlds**: no Ocean colour in the material. It has to work in Caves, Forest, Desert and Snow too,
  on dark and on bright ground.
- **Test**: the eight game directions in the real darkness, alone and with Echo 3 units and more away,
  beside the refined blockout. Pass = shoulders, head and chest can be named without looking for the sword.


- Dark navy-charcoal metal, aged gold with calm reflections, matte cloth, dim gold eyes, glowing edge.
- Colour ownership: **gold is his, cyan is Echo's.** No cyan on him, not even in the rim light.
- Same model, same camera, three lights: neutral, warm, cool. Then the Ocean zones A / B / C in the real
  darkness. Nothing about the Ocean goes into the material itself (five worlds).
- UVs with one texel density; one 1024 texture for the body and one for the sword.
- **Budget**: no triangles.

## Milestone 7: rig and deformation tests

- Humanoid names (`UpperArm.L` and so on) mapped with a BoneMap like Echo's; extra bones for pauldrons,
  tassets, cape, scarf tails and sword.
- Armour plates weighted 100 % to one bone. Only the cloth body and the cape blend.
- Plate bones follow their joint by the shares in milestone 2. Loop shares at a joint: 0.12 / 0.50 / 0.88.
- The kneeling thigh and the downed calf may need a corrective shape.
- The retargeting test above, on the real rig, before the rest pose is final.
- Every milestone 1 pose again, plus walk and turn, with clash numbers and pictures.
- Cleanliness: no doubles, no n-gons where it bends, applied scale, no inside faces, consistent normals.
