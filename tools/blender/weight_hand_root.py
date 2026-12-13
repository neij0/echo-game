"""Weights the rebuilt thumb root and the finger bases of the hand in
echo_model.blend (object Cube, the +X half: the Mirror modifier copies the
.L groups to .R). Run after refit_hand_bones.py. It changes weights only:
no vertex moves. Saves the .blend (only when the rest shape is unchanged).

  blender --background art/echo/echo_model.blend --python tools/blender/weight_hand_root.py

- Thumb loops (3 loops of 4 vertices): along the thumb s = 1, 2, 3 (loop
  centres). Hand's share falls from 1 at s <= -0.5 to 0 at s = 1.5; the rest
  is a smooth blend of Thumb_1..3 (a tent round each bone's middle).
- The palm wall where the thumb is bridged (every vertex there, also the
  stacked ones at the same spot): the wrist side keeps part of LowerArm, the
  other side mixes Hand, Thumb_1 and Index_1, so the bridge bends with the
  thumb root without tearing.
- Finger base loops: the finger's own _1 bone and Hand only (the heat
  weights leaked the neighbouring finger's bone into them).
All other weights stay. Weights are normalised.
"""

import sys

import bpy
import numpy as np

SUFFIX = ".L"
THUMB_X = 0.300
THUMB_Y = -0.0785
THUMB_AXIS = (0.83, -0.557)
THUMB_LOOP_GAP = 0.004
HAND_FULL_S = -0.5
HAND_ZERO_S = 1.5
PALM_Y = -0.0738
PALM_Y_TOLERANCE = 0.0012
PALM_WRIST_X = 0.3057  # the wall's edge on the wrist side
PALM_FINGER_X = 0.3210  # and on the finger side
PALM_X_TOLERANCE = 0.0008
WRIST_SIDE = {"LowerArm": 0.5, "Hand": 0.25, "Thumb_1": 0.25}
FINGER_SIDE = {"Hand": 0.6, "Thumb_1": 0.3, "Index_1": 0.1}
FINGERS = {
    "Index": (-0.0775, -0.0630),
    "Middle": (-0.0610, -0.0450),
    "Ring": (-0.0430, -0.0265),
    "Little": (-0.0260, -0.0135),
}
FINGER_MIN_X = 0.295
LOOP_GAP = 0.0025
BASE_OWN = 0.65  # a finger base loop: its _1 bone, the rest Hand


def clusters(values, gap):
    order = np.argsort(values)
    groups = [[int(order[0])]]
    for i in order[1:]:
        if values[i] - values[groups[-1][-1]] > gap:
            groups.append([int(i)])
        else:
            groups[-1].append(int(i))
    return groups


def set_weights(obj, index, shares):
    """Replaces a vertex's weights by `shares` (bone name -> share), normalised."""
    total = sum(shares.values())
    for group in obj.vertex_groups:
        try:
            group.remove([index])
        except RuntimeError:
            pass
    for bone, share in shares.items():
        obj.vertex_groups[bone + SUFFIX].add([index], share / total, "REPLACE")


def thumb_shares(s):
    hand = min(1.0, max(0.0, (HAND_ZERO_S - s) / (HAND_ZERO_S - HAND_FULL_S)))
    centres = (0.5, 1.5, 2.5)
    tents = []
    for k, c in enumerate(centres):
        if k == 0 and s < c:
            tents.append(1.0)
        elif k == 2 and s > c:
            tents.append(1.0)
        else:
            tents.append(max(0.0, 1.0 - abs(s - c)))
    total = sum(tents)
    shares = {"Hand": hand}
    for k, tent in enumerate(tents):
        shares["Thumb_%d" % (k + 1)] = (1.0 - hand) * tent / total
    return {name: share for name, share in shares.items() if share > 1e-4}


def main():
    if bpy.context.scene.get("echo_refine_pass"):
        raise SystemExit("this script matches the hand from before the refinement pass; "
                         "the rebuilt hand gets its bones and weights from refine_echo_model.py")
    cube = bpy.data.objects["Cube"]
    plane = cube.matrix_world.translation.x
    if cube.mode != "OBJECT":
        bpy.context.view_layer.objects.active = cube
        bpy.ops.object.mode_set(mode="OBJECT")
    matrix = cube.matrix_world
    points = np.array([[(matrix @ v.co).x - plane, (matrix @ v.co).y, (matrix @ v.co).z] for v in cube.data.vertices])
    depsgraph = bpy.context.evaluated_depsgraph_get()
    rest_before = np.array([tuple(matrix @ v.co) for v in cube.evaluated_get(depsgraph).to_mesh().vertices])

    # 1. the thumb loops
    thumb = [i for i in range(len(points)) if points[i][0] > THUMB_X and points[i][1] < THUMB_Y]
    axis = np.array(THUMB_AXIS)
    projection = np.array([points[i][:2] @ axis for i in thumb])
    groups = clusters(projection, THUMB_LOOP_GAP)
    if len(groups) != 3 or any(len(g) != 4 for g in groups):
        raise SystemExit("WEIGHT: the thumb has loops of %s vertices, expected 3 x 4" % [len(g) for g in groups])
    loop_at = [float(projection[g].mean()) for g in groups]
    spacing = (loop_at[2] - loop_at[0]) / 2.0
    for g in groups:
        s = 1.0 + (float(projection[g].mean()) - loop_at[0]) / spacing
        for j in g:
            set_weights(cube, thumb[j], thumb_shares(s))
    print("WEIGHT thumb loops:", len(thumb), "vertices, s =", [round(1.0 + (p - loop_at[0]) / spacing, 2) for p in loop_at])

    # 2. the palm wall the thumb is bridged to (also the stacked copies)
    wall = [i for i in range(len(points)) if abs(points[i][1] - PALM_Y) < PALM_Y_TOLERANCE]
    count = 0
    for i in wall:
        if abs(points[i][0] - PALM_WRIST_X) < PALM_X_TOLERANCE:
            set_weights(cube, i, WRIST_SIDE)
            count += 1
        elif abs(points[i][0] - PALM_FINGER_X) < PALM_X_TOLERANCE:
            set_weights(cube, i, FINGER_SIDE)
            count += 1
    print("WEIGHT palm wall:", count, "vertices")

    # 3. the finger base loops
    for name, (low, high) in FINGERS.items():
        inside = [i for i in range(len(points)) if low < points[i][1] < high and points[i][0] > FINGER_MIN_X]
        xs = np.array([points[i][0] for i in inside])
        loops = clusters(xs, LOOP_GAP)
        base = [inside[j] for j in loops[-4]]
        for i in base:
            set_weights(cube, i, {"%s_1" % name: BASE_OWN, "Hand": 1.0 - BASE_OWN})
        print("WEIGHT %s base loop: %d vertices at x=%.4f" % (name, len(base), float(np.mean([points[i][0] for i in base]))))

    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    rest_after = np.array([tuple(matrix @ v.co) for v in cube.evaluated_get(depsgraph).to_mesh().vertices])
    gap = float(np.abs(rest_before - rest_after).max())
    print("WEIGHT rest shape difference: %.8f m" % gap)
    if gap > 1e-5:
        raise SystemExit("WEIGHT: the rest shape changed: not saved")
    if "--no-save" not in sys.argv:
        bpy.ops.wm.save_mainfile()
        print("WEIGHT saved")


main()
