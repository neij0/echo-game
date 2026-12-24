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
- **Refinement round**: done, waiting for approval ([refinement.md](refinement.md)).

## Milestone 2: hard-surface armour (chest, back, shoulders, arms, belt, legs)

- **Topology**: every plate is its own shell with real thickness (12-16 mm), a clean outer border loop,
  and a bevel only on edges that catch light (2 segments, 3-6 mm). Flat faces stay flat: weighted
  normals. The cloth body under the plates is a separate mesh with 3 loops at each joint.
- **Gaps**: 8-15 mm between plates that move against each other. Left over from the refined blockout: the
  pauldrons still sit up to 2.8 cm inside the chest and 2.5 cm inside the scarf, and **the chest cuts
  1.6-3.3 cm into the belt when he bends**. The chest's lower edge needs a bevel or a sliding waist plate.
- **Emblems**: the gold V on chest and back gets its real, thinner shape here (rough blocks now).
- **Rig thinking**: a hinge for each tasset following about 55 % of the thigh and one for the front plates
  following about 45 % of the higher thigh; the pauldron follows at
  least 70 % of the arm; the lower pauldron plate gets its own small lag so the pauldron never looks hollow.
- **Clearance tests**: the milestone 1 poses again, with gaps in mm.
- **Materials**: smooth / flat shading only; marked sharp edges.
- **Budget**: chest + back 2,000, shoulders 1,200, arms 1,200, hips 850, legs + feet 2,000 = **7,250**.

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
- **Scarf**: thin in front so the mask stays clear, but draped onto the pauldrons at the sides (the blockout
  leaves a small gap there).
- **Materials**: matte cloth, no shine, darker towards the hem.
- **Budget**: **1,600**.

## Milestone 6: materials

**Requirement (yours, from the refinement round): his body must read clearly away from Echo's light.**

- It comes from **his own gold details and a faint rim of his own**, never from a brighter world.
- **The sword must never read stronger than the body.** Today it does: its glowing edge is the brightest
  thing on him, and the gold on chest and back barely shows.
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
- The retargeting test above, on the real rig, before the rest pose is final.
- Every milestone 1 pose again, plus walk and turn, with clash numbers and pictures.
- Cleanliness: no doubles, no n-gons where it bends, applied scale, no inside faces, consistent normals.
