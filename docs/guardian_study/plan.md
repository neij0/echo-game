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
| Hands | 1,800 | ~1,800 | **tight**: 6-sided fingers, 3 loops a joint (built: 1,792) |
| Hips / belt | 800 | ~850 | **50 over**: take it from the sword (built: see milestone 2) |
| Legs + feet | 2,000 | ~1,990 | fits, no slack (built: 1,976 with the new boots) |
| Cape + scarf | 1,600 | ~1,530 | fits with a cape of 16 x 14 faces; the blockout's 40 x 13 does not (built: 1,522 in two torn layers) |
| Sword | 1,000 | ~660 | ~340 spare if the cracks are painted, not modelled (now 950; built: 934 after the polish round) |
| **Total** | **14,200** | **~13,600** | **fits; the 1,800 reserve stays for joints that bend badly** (whole figure built: 13,954) |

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

**Approved, with eyes C and 1.5 cm antler tips ([milestone3.md](milestone3.md)).** The final head is built with both and locked. What it settled:

- **Topology**: helmet as half a cage on a smooth head form, with Mirror, Bevel by edge weight (3 mm, 2 segments) and Weighted
  Normal. The loops are the design lines: ridge, brow, back edge of the mask, jaw. Crown over mask over neck guard, 4-5.5 mm apart.
- **Eyes**: slits cut 8.5 mm into the mask; the glowing eye is a separate mesh 1.2 mm behind the surface. Three shapes were compared on the same helmet: A stern
  (v5), B calm, C between.
- **Your choice: C, alert, calm and balanced. It is his permanent resting expression.** Tenderness comes from the motion of his head and
  from the eye-light expression below, never from another slit shape.
- **Antlers**: 6-sided, every tine grown out of two neighbouring faces of the beam, one closed mesh a side. Approved size, branching and
  silhouette. **Tips: 1.5 cm, your choice** (1.1 and 1.8 were compared), running into a point.
- **Attachment**: a collar on the crown for each antler. The antlers stay rigid separate parts that follow the Head bone.
- **Head turns**: 40 % neck, 60 % head.
- **Budget**: helmet + eyes 1,330 of 1,400, antlers 1,092 of 1,200 = **2,422 of 2,600**. The 1,800 reserve is untouched.
- **Eye expression later** (documented only): the helmet stays rigid. Lids as shape keys or a shader line on the `Eyes` mesh, brightness as one
  material value. The slit is 30 % taller than the eye to leave room. At game distance only the brightness reads.

## Milestone 4: hands and sword, designed together

**Approved, with its polish round, and locked ([milestone4_polish.md](milestone4_polish.md); the version before it is in [milestone4.md](milestone4.md)).** What it settled:

- **Hands**: a closed flexible glove, 6-sided fingers, 3 loops a joint, plus rigid plates: two and a knuckle cap a finger, one on the back.
  **The middle loop of the big finger joints and of the thumb rides on a helper bone at half the bend.** So does the knuckle cap.
- **Clearance**: finger pads 0-1.8 mm from the grip, nothing inside the sword in 37 poses and samples. Wrists at most 30°, limit 35°.
- **Blade, approved**: 19-20 cm wide, 3.7 cm thick at the guard and 2.5 at the shoulders, gold edge 7.5 % of the width on each side. A ridge
  with a hollow on each side; the tip curves over the last 27 cm. Length, grip and the places of the hands are unchanged.
- **Guard and pommel, approved**: a four-pointed star after v5, with the V as its lower point; the pommel repeats that V.
- **Hands and grip change, approved**: the left hand turns early, slides on open and closes after landing. Nothing cut in 42 samples.
- **Cracks**: only the UVs are ready, 950 pixels a metre on a 1024 texture. Nothing is modelled.
- **Budget**: hands **1,792 of 1,800**, sword **934 of 950**. The 1,800 reserve is untouched.
- **Whole figure at that point: 16,412**, because the stand-in cape and scarf cost 4,000. Milestone 5 brought it to 13,954, its polish round to 13,846.
- **Not solved here, on purpose**: the sword's share of his light (16.3 %, 12 % even without its glow) is a **milestone 6** material problem. Echo on his right side
  (the blade passes 7 cm from her when raised) and the forearm twist stay in **milestone 7**.

The plan it was built from:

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

## Milestone 5: cape, final scarf, boots correction

**Approved and locked, with boots A and the 121 cm hem ([milestone5_polish.md](milestone5_polish.md); the version before it is in [milestone5.md](milestone5.md)). All shapes of the figure are locked now.**
What it settled:

- **The inside of the cape**: one layer drawn from both sides, tears cut as real geometry. No Solidify (more than twice the triangles), no alpha scissor (it puts the cape
  into the depth picture, and his gold outline shines through it). **The real game will need a small extra cloth shader for this**, the character surface with
  `cull_disabled`. It exists only in the study. **To be decided later; the game's shaders stay untouched until then.**
- **Cape**: two torn layers, the second 1.8 cm further in. It follows back and waist (52 cm at 1.2 m) and opens below to **1.21 m at the hem** (137 before, v5 about 111). One
  main fold from his left shoulder to his lower right, three branches, small folds at the sides. One drawn torn line: curled strips, worn edges, a few sharp remnants, four
  holes, no neck under 2.8 cm. Longest strip 12 cm above the floor. No modifiers.
- **Scarf**: one surface folded three times plus one fold laid across the front, lower on his left, on the pauldrons without a gap. The cut into the helmet went from 1.3 to
  0.6 cm, and only at 60° with 25° down. The dark crescent behind his head is gone from the game camera. The three folds at the back are unequal.
- **Boots**: they looked like rocks because of the thick sole edge, no waist, a round toe and a flat underside, more than because of the width. Three corrected versions of the
  same length were built: **A, 9 % narrower, approved** (sole 21.7 cm). Alternatives, documented and kept in the milestone 5 checkpoint: B 14 % narrower, C reshaped only.
- **Clearance**: 17 poses and 39 samples, nothing visible above 0.6 cm (list in milestone 7).
- **Hiding**: 0 to 3 points more of Echo or of a creature behind him than before.
- **Budget**: cape 608 + scarf 806 = **1,414 of 1,600**; legs + feet **1,976 of 2,000**; whole figure **13,846 of 14,200**. The 1,800 reserve is untouched.

The plan it was built from:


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
  between his skull and the back of the scarf from above. **Close the gap and solve the cut here.** The antlers come within 4.9 cm of it when he
  looks up 40°.
- **From milestone 4**, contacts of the stand-in cape (cm): pauldrons 3.9 overhead and up to 5.2 in the first third of the swing, back leg 3.1 late
  in the swing, sword 1.6 and fingers of the right hand 0.7 relaxed. Scarf and pauldrons up to 1.6 while the grip changes.
- **Materials**: matte cloth, no shine, darker towards the hem.
- **Budget**: **1,600**.

## Milestone 6: materials

**Approved with B, Royal Gold, as the base ([milestone6.md](milestone6.md)). Its polish round is approved with option E, B darker + low edge ([milestone6_polish.md](milestone6_polish.md)).** What the polish round settled:

- **Why B looked grey**: the Ocean's fog lays 33-44 steps of 255 over even a black body beside Echo; his own light, and after it the rim, then filled the dark parts to the water's brightness. The colour grade does not matter.
- **Darker plates**, close to v5; the reading comes from gold lines, lit bevels and a rim from one side. A faint cool edge on the lower body and cape, without gold.
- **One baked 2048 image for the plates**: distance to the border (a clean gold line) and openness (depth). It replaces the values per point there.
- **Up close only**: calmer eye halo, visible cracks, a stronger sword tip. All of it is gone at game distance.
- **Still weak**: head, arms and cape beside Echo, dark sand, the sword on bright ground.

What milestone 6 settled:

- **Four layers**: the material; his own faint light, drawn on him only; the rim; the gold that glows by itself. No lamp on him, so he lights and reveals nothing (measured).
- **Three looks**: A Midnight Steel, **B Royal Gold (chosen)**, C Ancient Radiance.
- **Head, shoulders and chest read before the sword** in all eight Ocean directions, alone and beside Echo. The sword went from 16 % of his light to 6-7 %. Antlers in one piece, eyes never out.
- **Still weak**: cape and lower body beside Echo (2-7 steps); the sword on bright ground comes first in two or three directions.
- **Masks** are calculated from the shape and stored as one colour per point: worn edge, shelter, share of own light, distance to the plate's border. One image, 512 x 1024, for the blade's cracks.
- **One "own light" number per world** (1 for the Ocean, about 0.35 for a dark world without its fog, 0.10 for a bright one).
- **Budget**: no triangles, 13 materials, +0.01 ms, one texture sample on the blade.
- **For the real game, to be decided later**: one extra shader for his body (it covers the cloth shader from milestone 5), and the own-light number in each world's settings. The game's shaders are untouched.

The plan it was built from:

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
- **Antlers**: only a thin strip of each tine catches light, so its edge looks dotted at every thickness. A material and lighting question, not a
  modelling one.
- **Mask in backlight**: its detail and the ridge nearly disappear. Also material and lighting: the rim should help there.
- **Sword, measured after the milestone 4 polish round**: 7.7 % of his pixels but 16.3 % of his light. In three of eight directions, where the flat of the blade
  faces the camera, it reaches 21-33 % and is seen first. **With the glow off it still has 12.0 %**, so the edge alone is not the cause: blade and gold catch too much light (blade
  0.27, body 0.20). Darken the blade, calm the gold, dim the edge, lift shoulders and head. Do not shrink the sword.
- **The edge glow strengthens toward the tip**, as in v5: one gradient along the blade's UV, which runs straight from guard to tip.
- **Glowing edge**: it is thinner than a pixel in some directions and looks dashed. Give it a minimum size on screen, like the eyes. Keep the band at 7.5 %: at 5 % the
  line breaks.
- **Cape and lower body, measured in milestone 5**: from behind, his lower body stands out from the dark by only 0-6 steps of 255. The polish round's calmer folds shade
  even less there (0.5 steps inside the cape, 0.7 before); beside Echo the diagonal fold does read. Shape cannot fix it. The cloth needs its own faint answer to light at the torn edges and on the folds, without a glow and without lighting anything else.
- **Test**: the eight game directions in the real darkness, alone and with Echo 3 units and more away,
  beside the refined blockout. Pass = shoulders, head and chest can be named without looking for the sword.


- Dark navy-charcoal metal, aged gold with calm reflections, matte cloth, dim gold eyes, glowing edge.
- Colour ownership: **gold is his, cyan is Echo's.** No cyan on him, not even in the rim light.
- Same model, same camera, three lights: neutral, warm, cool. Then the Ocean zones A / B / C in the real
  darkness. Nothing about the Ocean goes into the material itself (five worlds).
- UVs with one texel density; one 1024 texture for the body and one for the sword.
- **Budget**: no triangles.

## Milestone 7: rig and deformation tests

**Deferred. The study is closed with milestone 6 ([final_summary.md](final_summary.md)).**

- Humanoid names (`UpperArm.L` and so on) mapped with a BoneMap like Echo's; extra bones for pauldrons,
  tassets, cape, scarf tails and sword.
- Armour plates weighted 100 % to one bone. Only the cloth body and the cape blend.
- Plate bones follow their joint by the shares in milestone 2. Loop shares at a joint: 0.12 / 0.50 / 0.88.
- **Recorded from milestone 2, to solve here:**
  1. **The side plates slide 8 cm outward in the deep kneel** to clear the thigh, and two of them **cut the top one by 2.1 cm**. The rig
     needs slide bones or a corrective shape.
  2. His hand stops 11 cm short of Echo's crystal in the revive kneel (measured again in milestone 4).
  3. ~~Echo's antennae pass through his reaching hand.~~ **Wrong, corrected in milestone 4**: they only overlap in the picture, 21 cm apart. Her ear
     did cut the hand; it is 3.1 cm clear now. Keep it clear when both of them move.
  4. The calf presses into the greave: 5.4 cm when downed, 3.5 in the kneel.
  5. **The front hip plates curl up between the thighs in the deep kneel.**
- **Recorded from milestone 3:**
  1. With the sword overhead the head may turn about 30° at most: at 45° the helmet cuts the raised pauldron by 1.8 cm.
  2. In the revive kneel, facing the game camera, his eyes are hidden. The direction of his head decides whether that moment shows his face.
- **Recorded from milestone 6:** the hurt flash covers him completely in light gold at its peak. Judge it in motion, not in a still picture.
- **Recorded from milestone 4:**
  1. **Sword bone** under the right hand, at the sword's origin; the left hand follows its place on the grip by IK.
  2. **Forearm roll** reaches 92° in the swing and 89° while the left hand comes in (97° before the polish round). **Check it with a real rig**, spread over twist bones.
  3. **Wrists** reach 30° in the active phase, 5° below the limit. More reach comes from shoulders and torso. The shoulders come 13° forward in the
     swing, or the left vambrace cuts the breastplate.
  4. **Grip change, final verification here.** Polish round: the left hand travels 65 cm, reaches the grip open at 90 % of the way and closes after that. In 42 samples nothing enters the grip or
     the right hand (before: up to 1.05 and 1.2 cm). Follow the same three steps: turn early, slide on open, close last.
  5. **The soft sleeve** cuts breastplate and side plate by 2.6 cm in the swing and 1.9 during the grip change. The left vambrace cuts its elbow plate by 0.5 cm in the
     middle of the grip change.
  6. **Echo and the blade: the raising path must be safe on both sides.** She can stand on either side of him. On his right the blade passes **7-8 cm** from her while he raises it
     from the one-handed carry (15 cm in the ready stance). On his left it stays 0.64 m away; ahead on his left the swing passes at 45 cm.
  7. **Phase borders** to start from: anticipation = carry, second hand, wind-up; active = samples 2 to 9 of the 12 steps of the swing; recovery = 9 to
     12 and the way back. Keep the grip change its own piece, so a second strike can skip it.
  8. **The mouth of the glove** (its last loop) follows the forearm by 75 %. Weight it 0.75 forearm / 0.25 hand, or the gap in the cuff opens again.
  9. **Small contacts of the hand**: the end of the thumb presses 3.4 mm into the fingertips in the closed grip, and the thumb's base plate grazes its cap by 2.7 mm.
- **Recorded from milestone 5, numbers after its polish round:**
  1. **Cape: 7 chains of 5 bones**, `Cape1_1` to `Cape7_5`, at columns 0, 4, 8, 12, 16, 20, 24 (this replaces the 5 chains planned at first). Joints at 1.50 / 1.22 / 0.95 / 0.68 / 0.42 m, tip
     0.14; above 1.50 m fixed to the chest. Stiff at the top, soft at the hem; limits to start from 25° and 40°. **Every vertex shares its weight between two neighbouring
     chains.** Both layers follow the same chains. **Tried on static poses**: the layers stay 2.1-2.5 cm apart and folds do not collapse; faces graze in the kneel (4 pairs) and
     when downed (7). Without colliders the boots show through a little in the kneel and the fall.
  2. **Scarf: 8 single collar bones**, every 45°, following head and pauldrons by shares, then a small stiff spring. It has to give way by 3 cm standing, 6-9 in a stride, 10 in
     guard, 15-19 in the swing and 21-24 overhead, bent, kneeling and downed. **Watch it in motion: it must look like cloth, not rubber.**
  3. **Colliders**: thighs, shins, upper arms, back, floor **and Echo**. The cape touches her in most directions at 0.6 m (at 0.8 m no longer, 2 cm at the closest). In the revive kneel it stays 28.7 cm away.
  4. **Limit**: the left arm 26° back together with the body turned 44° put the upper arm 9.4 cm into the wide cape. With the 121 cm one it is 0.6 cm at the hand.
     The arm should still push the cape.
  5. **Hidden under the right pauldron**: the cape cuts it by 2.9 cm when downed; overhead it is clear now. Overhead the scarf sits up to 7.4 cm inside the raised shoulder.
  6. **Strides**: the left one is clear outside, 1.4 cm in the left vambrace hidden. **New in the right one**: the cape grazes the right hand by 0.4 cm and the vambrace by 0.3 (hidden 2.2).
  7. **New, falling**: the edge of the right sole comes 0.2 cm through the cape and shows as a thin line.
  8. **Scarf, small**: 0.4-0.5 cm in the right pauldron overhead and at the start of the swing; 0.6 cm in the helmet at 60° right with 25° down.
- **How he moves (your decision): heavy but responsive, not slow.** The weight comes from body motion, acceleration, impact, the
  blade's rebound and the stop after the strike. Not from long wind-ups.
- **Every attack in three clear phases: anticipation, active, recovery.** Mark the borders in each animation, so the game can speed an
  attack up later without rebuilding it, mostly by shortening anticipation and recovery. The active phase keeps its timing.
  This leaves room for a possible speed buff. **The buff is a note only: no gameplay change, no ability.**
- The retargeting test above, on the real rig, before the rest pose is final.
- Every milestone 1 pose again, plus walk and turn, with clash numbers and pictures.
- Cleanliness: no doubles, no n-gons where it bends, applied scale, no inside faces, consistent normals.

## Future game integration (documentation only, no gameplay changes)

- **He hides 73-82 % of Echo when she is 60 cm behind him** from the game camera.
- **Plan: a faint outline for Echo while her partner blocks her.** Rules for it:
  - only Echo, and only while the Guardian is what covers her;
  - never an enemy: nothing hidden may show through him or through the outline;
  - it gives no light and shows nothing of floor or rock, so the darkness rules stay as they are;
  - her cyan, dim, no pulse-like ring.
