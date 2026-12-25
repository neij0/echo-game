# Milestone 4: hands and sword

**Educational study, never ships.** Everything generated stays in
`C:\Users\NEIJ0\echo-studies\guardian_v5\`; only text and pictures are here.

**Status: reviewed. The polish round you asked for is in [milestone4_polish.md](milestone4_polish.md) and waits for your approval.** This report is kept as it
was; the sword, the hands' details and the grip change below are the version before that round. The head is finished with your picks: eyes C and 1.5 cm antler tips.

## Verdict

He has real hands now. They close round the grip, make a fist, rest on the pommel and reach out open to Echo. Hands and sword are
inside their budgets. Five things to know first:

- **The grip holds up everywhere I tested**: no finger enters the sword, and no wrist bends more than 30°.
- **The whole overhead swing works** without hard armour cutting hard armour. The soft sleeve and the stand-in cape still cut in places.
- **Echo's antennae never touch his reaching hand.** They only overlap in the picture; the real distance is 21 cm. Her **ear** did
  cut the hand, so I moved the hand. It is 3.1 cm clear now.
- **The sword is still too eye-catching in three of the eight game directions.** Its glowing edge does that, not its size.
  Only the material can fix it (milestone 6).
- **The whole figure is at 16,246 triangles**, 246 over the game limit, because the stand-in cape and scarf cost 4,000 instead of their
  1,600. With those on budget in milestone 5 it comes to 13,846.

## The hand

![open hand](m4/07_open_hand.jpg)
![hanging, reaching, fist, on the pommel](m4/08_hand_shapes.jpg)

- **Two layers**: one closed, flexible glove, and rigid plates over it. Each finger has a plate, a knuckle cap and a second plate. One larger
  plate covers the back of the hand.
- **No two fingers are the same.** Bones from knuckle to tip: index 13.0 cm, middle 14.1, ring 13.2, little 10.8. Width 3.6 to
  3.0 cm. The index leans in 3°, the little finger out 5°.
- **Each finger curls more than the one before it**, from index to little finger. That keeps a resting hand from looking like a comb.
- **The thumb** grows out of the side of the palm, not the front. It crosses to the palm side and closes against the fingers.
- **Size**: the hanging hand is 25.4 x 17.7 cm, inside the approved stand-in's 27.4 x 18.2.

**Bending.** Three loops at every joint. The middle loop of the big finger joints and of the thumb follows a helper bone that turns half
as far, so the joint does not pinch. The fist has no face cutting another. One tiny face crosses in the web of the thumb when the hand hangs or reaches.

**The plates do not lock.** From straight to fully closed, the knuckle cap slides away from the plate behind it. Up to 60 % of the bend
the cap touches that plate's hidden inner lip by at most 0.8 mm.

![edge loops, plates on](m4/22_edge_loops_hand.jpg)
![edge loops, glove alone](m4/23_edge_loops_glove_only.jpg)

## The grip

![one hand](m4/09_grip_one_hand.jpg)
![two hands](m4/10_grip_two_hands.jpg)
![overhead and on the pommel](m4/11_grip_overhead_and_pommel.jpg)

| Pose | Right wrist: bend / forearm roll | Left wrist: bend / forearm roll | Hand to sword |
|---|---|---|---|
| Ready, one hand | 17° / 13° | not on the sword | 1.2 mm |
| Relaxed | **28°** / 21° | not on the sword | 1.2 mm |
| Resting on the pommel | 12° / 50° | not on the sword | open hand, no grip |
| Two-handed guard | 0° / 73° | 22° / 73° | 1.1-1.2 mm |
| Wind-up | up to 4° / 75° | up to 6° / 76° | 0.9-1.3 mm |
| Overhead | 0° / 73° | 9° / 72° | 0.9-1.4 mm |
| Swing, the worst sample | **30° / 92°** | **28° / 85°** | 0.8-1.4 mm |
| Swing end | 30° / 86° | 27° / 83° | 0.9 mm |
| Revive kneel, sword planted | 1° / 59° | 23° (reaching) | 1.3 mm |
| Downed | 0° / 62° | not on the sword | 1.1 mm |

- **Limit 35°: passed in every pose.** "Hand to sword" is the closest point of the finished meshes. **Nothing enters the sword** in any of the 37
  poses and samples.
- **Finger pads, the intended contacts: 0 to 1.8 mm** in every grip. The palm itself stays 3-6 mm off the leather; it is not a contact point.
- **Watch the forearm roll.** 92° is the edge of what an arm can do. The rig must spread it along the forearm (milestone 7).
- **Ready for the rig**: the sword's origin is the centre of the right-hand grip, blade along +Z, scale 1. The left hand sits
  at a fixed place on the grip, so it can become an IK target.

## The sword

![front, side, three quarter, close](m4/13_sword.jpg)

- **One separate object.** 1.392 m long, tip at 1.085 m and pommel at -0.307 m from the grip's centre. Grip and outline are the
  approved ones, the extra 4 cm included.
- **Related to his armour**: the guard rises in the same shallow curve as his pauldrons, with one V over the blade like the one on his
  chest. The ridge down its middle echoes the helmet. Nothing else is decorated.
- **Four material areas**: dark blade, glowing edge, gold, leather. The fuller is a shallow groove that ends in a point.
- **One change to the blockout: the blade is 2.5 cm thick, not 4.4.** The old thickness looked like a plank from the side. The front
  outline is the same.
- **Cracks: only the space for them is prepared.** The blade has straight UVs with one density on both sides, about 950 pixels a metre on a 1024
  texture. The picture below is a **test pattern** that proves the slot works. It is not a design.

![test pattern through the emission slot](m4/14_sword_crack_slot_test.jpg)
![edge loops](m4/24_edge_loops_sword.jpg)

### Its visual weight from the game camera

Measured in the game's darkness, eight directions, his own pixels only.

| | Share of his pixels | Share of his light (linear) | Brightness, sword : body |
|---|---|---|---|
| Milestone 3, ready | 6.9 % | 18.2 % | 1.8 : 1 |
| **Milestone 4, ready** | **6.6 %** | **15.1 %** | **1.6 : 1** |
| Milestone 4, relaxed | 6.0 % | 12.7 % | 1.6 : 1 |
| Milestone 4, two-handed guard | 6.0 % | 16.4 % | 1.7 : 1 |

- **By size the sword is quiet.** It got a little quieter in this milestone, because the glowing edge is thinner from the side.
- **By light it is not, in directions 5, 6 and 7.** There it is 8-15 % of his pixels but 20-30 % of his light, and the gold line is the
  first thing you see. Those are the directions where the flat of the blade faces the camera.
- **So "never stronger than his body" is not met yet.** A smaller sword would break the approved proportions, so I left the size alone and
  recorded it for milestone 6: a dimmer edge, and more light of his own on shoulders and head.

![beside Echo](m4/25_game_beside_echo.jpg)

## The swing

Thirteen static samples from overhead to the end. The tip travels 3.95 m, and it is fastest between samples 4 and 7.

![from the side](m4/15_swing_side.jpg)
![from the front](m4/16_swing_front.jpg)
![from the game camera angle](m4/17_swing_game.jpg)

| Checked | Result |
|---|---|
| Blade, guard, pommel against helmet, antlers, shoulders, cape | no contact in any sample |
| Forearms against chest and helmet | no contact. The shoulders must come 13° forward for that |
| Wrists | at most 30° |
| Sleeve against breastplate and side plate | **1 to 2.6 cm** at the left armpit. Soft cloth |
| Stand-in cape against pauldrons | **up to 5.2 cm** in the first third (milestone 5) |
| Stand-in cape against the back leg | up to 3.1 cm late in the swing (milestone 5) |
| Blade to Echo | beside him on his left 0.64 m or more, on his right 0.69, 0.9 m behind him 0.97 |
| Blade to Echo standing **ahead** on his left | **0.45 m**, the closest of the swing |

## Changing the grip, one hand to two and back

Read the sheet left to right: carry to two hands, then the wind-up, then the way back.

![from the front](m4/19_grip_change_front.jpg)
![from the game camera angle](m4/20_grip_change_game.jpg)

- **The sword moves in one arc**, without a jump: it turns at most 12° per tenth.
- **The second hand travels 66 cm and lands at about 85 % of the way**, on the free part of the grip. It comes in open, palm first,
  and closes at the very end.
- **Weak spot:** in the last moments before landing, and the first after leaving, the open fingers graze the grip or the right hand by up to
  1.2 cm. The animation should open the hand wider or bring it in from below. *(Corrected in the polish round: the hand did not only graze, it passed through
  the right hand at some samples. Solved there.)*
- **The left sleeve presses up to 4.2 cm into the side plate** just before the hand lands. It is cloth, so the rig can solve it.
- **The carrying side is not safe for Echo.** With her 0.95 m to his right, the blade passes 8 cm from her as he starts to raise it. In
  the ready stance it is 16 cm, and 31 cm if she stands 0.9 m behind him. She belongs on his left, or the blade has to come up closer to his body.

From the side: [grip change](m4/18_grip_change_side.jpg). In the game's darkness: [every sample](m4/28_game_swing_and_grip.jpg).

## The revive kneel

![reaching for Echo](m4/12_reaching_hand.jpg)

Right hand: a full fist on the planted sword. Left hand: open, palm down, fingers barely bent.

| His reaching hand to | Distance |
|---|---|
| Her antennae | **21.1 cm**, no contact |
| Her lanterns | 14.0 cm |
| Her chest crystal | 11.0 cm |
| Her body and her ear | 3.1 cm |

**The earlier note was wrong**: the antennae do not pass through his hand. The planted sword stays 0.63 m away from her.

[All poses](m4/21_poses.jpg), [poses in the game](m4/27_game_poses.jpg).

## For the animations (milestone 7)

Heavy but responsive, in three phases. Nothing is animated yet; these are the limits that the poses showed.

| Phase | Hands | Limits |
|---|---|---|
| **Anticipation**: carry, second hand, wind-up | the left hand must be closed before the sword rises above the chest | forearm roll up to 97° on the left during the reach; head turned 30° at most overhead |
| **Active**: samples 2 to 9 | both hands closed, never sliding | wrists reach 30°, so 5° are left: get extra reach from the shoulders and the torso, not from the wrists |
| **Recovery**: samples 9 to 12, then back | the left hand may leave as soon as the blade stops | open the fingers first, then move the hand away |

- **To speed an attack up later**, shorten anticipation and recovery and keep the active phase. The grip change is its own piece, so a second
  strike can skip it by keeping both hands on.
- **The weight comes from the body**: shoulders and hips lead, the blade follows, and the stop at the end is hard.

## Against milestone 3 and v5

![views](m4/01_views.jpg)
![three quarter and top](m4/02_three_quarter_and_top.jpg)
![silhouettes](m4/03_silhouettes.jpg)
![silhouettes, game camera](m4/04_silhouettes_game_camera.jpg)
![beside Echo](m4/05_beside_echo.jpg)

[Ready and relaxed](m4/06_ready_and_relaxed.jpg), [alone in the dark](m4/26_game_alone.jpg),
[with v5 beside them](../ref/guardian_study_m4_vs_v5.jpg).

- Outline overlap with v5: front 86.6 % (was 86.4), side 86.0 % (86.0), back 83.8 % (83.9).
- **At game distance one pixel is about 1.3 cm**, so a finger is 2-3 pixels wide. Players see a fist or an open hand, not fingers.
- Locked parts compared point by point with the finished head pass: **all 46 identical**, and no joint moved.

## Triangles

| Part | Used | Budget |
|---|---|---|
| Glove, each | 624 | |
| Plate on the back of the hand, each | 56 | |
| Finger plates, each | 216 | |
| **Both hands** | **1,792** | **1,800** |
| Blade / glowing edge | 204 / 120 | |
| Guard and pommel | 328 | |
| Grip | 116 | |
| **Sword** | **768** | **950** |

- **The 1,800 reserve is untouched**, and the sword leaves 182 spare.
- The whole figure is at 16,246 until the stand-in cape (2,292) and scarf (1,708) are replaced.
- **Clean:** no doubled vertices, no interior faces, no loose or flipped geometry, scale 1. The glove and the four pieces of the sword are closed
  meshes; the plates are open sheets that end inside the glove. The sword has 11 small n-gons where bevels end, on rigid metal.
- No holes from the game camera: at most about 4 stray pixels on a hand or the sword, in nine poses and eight directions.

## What failed

- **Plain blending at the big finger joint.** It pinches at 90°, even with three loops. The half-turning helper bone fixed it.
- **A wider thumb while the left hand comes in.** Meant to clear the grip, it grazed it more. I took it back.
- **Turning the elbow to straighten the wrist.** My first correction overshot and bent it to 68°. Now I search for the elbow position.
- **The first swing path.** The left vambrace cut 4.7 cm into the breastplate. The arms reach further forward and the shoulders help.
- **The first pose on the pommel** needed 63° at the wrist. The sword now stands further ahead of him and leans towards him: 12°.
- **A kink on one side of the guard's V.** Blender had split the bent faces differently left and right. I cut them by hand.
- **My first triangle total said 15,956.** The sword was hidden during the count, so its bevels were missing. The right number is 16,246.

## Still weak

- The palm is a plain surface. Close up it has no folds and no padding at the base of the thumb.
- The finger plates look boxy in close-ups. More curve costs triangles the budget does not have.
- A gap shows between glove and vambrace when he lifts the hand. The vambrace is locked, so a cuff would have to belong to the glove.
- The guard and pommel are correct, but plain. Their curve needs your eye.

## Files

- Arabic guide: [guide_ar_m4.md](guide_ar_m4.md), with every number in [guide_ar_m4_numbers.md](guide_ar_m4_numbers.md).
- Checkpoints in the study folder: `blender\guardian_v5_m4_hands_sword.blend`, and `blender\guardian_v5_m3_final.blend` for the finished
  head. The five older ones are unchanged (checked by fingerprint).
