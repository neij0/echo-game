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
| Hips / belt | 800 | ~850 | **50 over**: take it from the sword (built: see milestone 2) |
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

**Approved, with its refinement ([milestone2_refinement.md](milestone2_refinement.md); the first version is in
[milestone2.md](milestone2.md)).** All armour is locked. What it settled:

- **Topology**: every plate is one open sheet, then Mirror, Solidify inwards (9-13 mm), Bevel by edge weight (3.5 mm,
  2 segments, visible borders only) and Weighted Normal. A lip of 1.2-2.2 cm along the visible border catches the light.
  Pauldrons, elbow plates, knee plates and vambraces have a real inside.
- **Fit**: plates are laid on the body **in its standing pose**, each layer 1.25 cm above the one below. Judge it from the side
  with arm and cape hidden: no background may show between plate and body.
- **Flexible body**: a separate mesh with 3 loops at each joint. Plates carry no joint loops.
- **Intentional change, approved**: the upper chest is up to 3.5 cm narrower than in milestone 1, to make room for the
  arms. **Do not narrow it further.**
- **Lower ribs, approved and locked**: 30.3 cm from the front at 1.35 m, because it matches v5 (about 31 cm). **Never narrow
  it further.**
- **Hinges and shares** (the start for milestone 7):

| Plate | Follows | Share |
|---|---|---|
| Belt / lower waist plate | spine | 0.35 / 0.72 |
| Upper waist plate | chest | 0.42 |
| Pauldron, upper / lower | lift of the arm | 0.70 / 0.92 |
| Elbow plate / knee plate / instep plate | elbow / knee / ankle | 0.50 / 0.60 / 0.85 |
| Side plate, top | hips | 0: it never turns |
| Side plate, middle / low, one shared hinge | lift of the thigh | see below |
| Front plate, upper / lower | the higher thigh | see below |

| Thigh lift | Middle side plate, share | Low side plate, share |
|---|---|---|
| 0 / 20 / 55 degrees | 0 / 0.25 / 0.36 | 0 / 0.50 / 0.55 |
| 67 / 83 / 111 degrees | 0.45 / 0.72 / 0.63 | 0.62 / 0.84 / 0.72 |

| Thigh lift | Upper front plate, degrees | Lower front plate, degrees |
|---|---|---|
| up to 30 / 41 / 57 | 0 / 18 / 27 | 0 / 22 / 30 |
| 68 / 85 / 113 | 52 / 80 / 86 | 50 / 80 / 88 |

| Slide (zero when he stands) | Starts at | In the kneel |
|---|---|---|
| Middle side plate | 67 degrees | 7.5 cm out |
| Low side plate | 67 degrees | 8 out, 3 forward, 3 up |
| Upper front plate | 57 degrees | 5.5 forward, 6 down |
| Lower front plate | 85 degrees | 2 forward, 2 down |

- **Budget**: chest + back 1,300, shoulders 1,264, arms 1,460, hips 1,256, legs + feet 1,956 = **7,236 of 7,250**. Shoulders,
  arms and hips are over their first split; the chest's spare triangles pay for it. The 1,800 reserve is untouched.
- **The armour budget is spent.** No more armour detail in later milestones unless you approve a reallocation.
- **Left over**: metal cuts of up to 2.1 cm in the kneel (side plates through the top one) and 0.8 cm when downed.

## Milestone 3: head and antlers

**Built. Waiting for your approval and your eye pick ([milestone3.md](milestone3.md)).** What it settled:

- **Topology**: helmet as half a cage on a smooth head form, with Mirror, Bevel by edge weight (3 mm, 2 segments) and Weighted
  Normal. The loops are the design lines: ridge, brow, back edge of the mask, jaw. Crown over mask over neck guard, 4-5.5 mm apart.
- **Eyes**: slits cut 8.5 mm into the mask; the glowing eye is a separate mesh 1.2 mm behind the surface. Three shapes on the same helmet: A stern
  (v5), B calm, C between. **Recommended: B.** The final pass is built only after the pick.
- **Antlers**: 6-sided, every tine grown out of two neighbouring faces of the beam, one closed mesh a side. Approved size, branching and
  silhouette. **Recommended tips: 1.5 cm** (1.1 and 1.8 were compared), running into a point.
- **Attachment**: a collar on the crown for each antler. The antlers stay rigid separate parts that follow the Head bone.
- **Head turns**: 40 % neck, 60 % head.
- **Budget**: helmet + eyes 1,330 of 1,400, antlers 1,092 of 1,200 = **2,422 of 2,600**. The 1,800 reserve is untouched.
- **Eye expression later** (documented only): the helmet stays rigid. Lids as shape keys or a shader line on the `Eyes` mesh, brightness as one
  material value. The slit is 30 % taller than the eye to leave room. At game distance only the brightness reads.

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
- **Its front lies over the top of the breastplate** (milestone 2 refinement) and never stops in a straight line. Mask and gold V stay clear.
- **Contacts to solve** (cm, with the blockout cape): cape and pauldrons 2.5 overhead and 3.4 on the way there, cape and back sole
  2.1 and cape and elbow plate 2.1 in the kneel, cape and sword grip 1.6 relaxed, scarf and pauldrons 1.6 at the swing end. Close the small gap between scarf and back plate.
- **From milestone 3**: the stiff stand-in scarf cuts the helmet by up to 1.3 cm when he turns and nods, and a dark hole shows
  between his skull and the back of the scarf from above. The antlers come within 4.9 cm of it when he looks up 40°.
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
- **Eyes** (milestone 3): an eye is 3-5 pixels wide and 1 high in the game. It needs a soft golden halo with a minimum size on screen;
  more brightness alone still flickers. Never orange-red, that is the colour of danger.
- **Antlers**: only a thin strip of each tine catches light, so it looks dotted at every thickness. Solve it in the material.
- **Mask in full shadow**: the ridge nearly disappears. The rim should help there.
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
- **Recorded from milestone 2, to solve here:**
  1. **The side plates slide 8 cm outward in the deep kneel** to clear the thigh, and two of them **cut the top one by 2.1 cm**. The rig
     needs slide bones or a corrective shape.
  2. His hand stops 10 cm short of Echo's crystal in the revive kneel.
  3. Echo's antennae pass through his reaching hand.
  4. The calf presses into the greave: 5.4 cm when downed, 3.5 in the kneel.
  5. **The front hip plates curl up between the thighs in the deep kneel.**
- **Recorded from milestone 3:**
  1. With the sword overhead the head may turn about 30° at most: at 45° the helmet cuts the raised pauldron by 1.8 cm.
  2. In the revive kneel, facing the game camera, his eyes are hidden. The pose decides whether that moment shows his face.
- **How he moves (your decision): heavy but responsive, not slow.** The weight comes from body motion, acceleration, impact, the
  blade's rebound and the stop after the strike. Not from long wind-ups.
- **Every attack in three clear phases: anticipation, active, recovery.** Mark the borders in each animation, so the game can speed an
  attack up later without rebuilding it, mostly by shortening anticipation and recovery. The active phase keeps its timing.
  This leaves room for a possible speed buff. **The buff is a note only: no gameplay change, no ability.**
- The retargeting test above, on the real rig, before the rest pose is final.
- Every milestone 1 pose again, plus walk and turn, with clash numbers and pictures.
- Cleanliness: no doubles, no n-gons where it bends, applied scale, no inside faces, consistent normals.
