"""Refits the finger and thumb bones of EchoRig to the hand mesh of
echo_model.blend, after the hands were reshaped by hand. It moves bones only:
no vertex, weight or modifier is touched and the bone names stay. The wrist
(LowerArm tail / Hand head) is left where it is. Saves the .blend (only when
the rest shape is unchanged).

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/refit_hand_bones.py

Where the joints go (all in the mirror-plane space of the +X half):
- Fingers: a finger's own vertices are those inside its y band; their x
  clusters are its edge loops. The last four loops are the base, two inner
  loops and the tip: the joints sit on them (the loop's mean x).
- Thumb: the vertices past the palm side (x > THUMB_X, y < THUMB_Y) form
  three loops of four (sorted along the thumb). The joints are the loops'
  centres; its first joint is on the palm wall where the thumb is bridged
  to it (the centre of the vertices at PALM_Y).
- Hand's tail = the middle finger's base joint.
"""

import sys

import bpy
import numpy as np
from mathutils import Vector

RIG = "EchoRig"
HAND_Z = 0.731
FINGERS = {  # name: (y of the finger's middle, y band of its own vertices)
    "Index": (-0.070, (-0.0775, -0.0630)),
    "Middle": (-0.053, (-0.0610, -0.0450)),
    "Ring": (-0.035, (-0.0430, -0.0265)),
    "Little": (-0.020, (-0.0260, -0.0135)),
}
FINGER_MIN_X = 0.295
LOOP_GAP = 0.0025
THUMB_X = 0.300
THUMB_Y = -0.0785
THUMB_AXIS = (0.83, -0.557)  # across the thumb's sides: both sides of a loop project alike
THUMB_LOOP_GAP = 0.004
PALM_Y = -0.0738
PALM_Y_TOLERANCE = 0.0012
PALM_X = (0.300, 0.325)
SIDES = ((".L", 1.0), (".R", -1.0))


def clusters(values, gap):
    order = np.argsort(values)
    groups = [[int(order[0])]]
    for i in order[1:]:
        if values[i] - values[groups[-1][-1]] > gap:
            groups.append([int(i)])
        else:
            groups[-1].append(int(i))
    return groups


def finger_joints(points, band):
    inside = points[(points[:, 1] > band[0]) & (points[:, 1] < band[1]) & (points[:, 0] > FINGER_MIN_X)]
    groups = clusters(inside[:, 0], LOOP_GAP)
    if len(groups) < 4:
        raise SystemExit("REFIT: only %d loops in band %s" % (len(groups), band))
    return [float(inside[g, 0].mean()) for g in groups[-4:]]


def thumb_joints(points):
    thumb = points[(points[:, 0] > THUMB_X) & (points[:, 1] < THUMB_Y)]
    axis = np.array(THUMB_AXIS)
    groups = clusters(thumb[:, :2] @ axis, THUMB_LOOP_GAP)
    centres = [thumb[g].mean(axis=0) for g in groups]
    if len(centres) != 3 or any(len(g) != 4 for g in groups):
        raise SystemExit("REFIT: the thumb has loops of %s vertices, expected 3 x 4" % [len(g) for g in groups])
    palm = points[(np.abs(points[:, 1] - PALM_Y) < PALM_Y_TOLERANCE) & (points[:, 0] > PALM_X[0]) & (points[:, 0] < PALM_X[1])]
    unique = np.unique(np.round(palm, 4), axis=0)
    root = np.array([unique[:, 0].mean(), unique[:, 1].mean(), centres[0][2]])
    return [Vector(root)] + [Vector(c) for c in centres]


def main():
    if bpy.context.scene.get("echo_refine_pass"):
        raise SystemExit("this script matches the hand from before the refinement pass; "
                         "the rebuilt hand gets its bones and weights from refine_echo_model.py")
    rig = bpy.data.objects[RIG]
    cube = bpy.data.objects["Cube"]
    plane = cube.matrix_world.translation.x
    if cube.mode != "OBJECT":
        bpy.context.view_layer.objects.active = cube
        bpy.ops.object.mode_set(mode="OBJECT")
    matrix = cube.matrix_world
    points = np.array([[(matrix @ v.co).x - plane, (matrix @ v.co).y, (matrix @ v.co).z] for v in cube.data.vertices])
    points = points[points[:, 0] > 0.0]
    depsgraph = bpy.context.evaluated_depsgraph_get()
    rest_before = np.array([tuple(matrix @ v.co) for v in cube.evaluated_get(depsgraph).to_mesh().vertices])

    plan = {}  # bone (left) -> (head, tail) in the mirror-plane space
    middle_base = None
    for name, (y, band) in FINGERS.items():
        joints = [Vector((x, y, HAND_Z)) for x in finger_joints(points, band)]
        if name == "Middle":
            middle_base = joints[0]
        for k in range(3):
            plan["%s_%d" % (name, k + 1)] = (joints[k], joints[k + 1])
    thumb = thumb_joints(points)
    for k in range(3):
        plan["Thumb_%d" % (k + 1)] = (thumb[k], thumb[k + 1])

    bpy.context.view_layer.objects.active = rig
    for obj in bpy.context.view_layer.objects:
        obj.select_set(False)
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = rig.data.edit_bones
    report = []
    for suffix, sign in SIDES:
        def p(v):
            return Vector((v.x * sign, v.y, v.z))
        hand = edit["Hand" + suffix]
        old = (hand.head.copy(), hand.tail.copy())
        hand.tail = p(middle_base)
        if suffix == ".L":
            report.append("Hand       tail %s -> %s" % (tuple(round(c, 4) for c in old[1]), tuple(round(c, 4) for c in hand.tail)))
        for name, (head, tail) in plan.items():
            bone = edit[name + suffix]
            old = (bone.head.copy(), bone.tail.copy())
            bone.head = p(head)
            bone.tail = p(tail)
            if suffix == ".L":
                report.append("%-10s head %s -> %s  tail %s -> %s" % (
                    name, tuple(round(c, 4) for c in old[0]), tuple(round(c, 4) for c in bone.head),
                    tuple(round(c, 4) for c in old[1]), tuple(round(c, 4) for c in bone.tail)))
        for name in plan:  # keep the chains joined
            bone = edit[name + suffix]
            if bone.use_connect and bone.parent is not None:
                bone.head = bone.parent.tail
    bpy.ops.object.mode_set(mode="OBJECT")
    for line in report:
        print("REFIT", line)

    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    rest_after = np.array([tuple(matrix @ v.co) for v in cube.evaluated_get(depsgraph).to_mesh().vertices])
    gap = float(np.abs(rest_before - rest_after).max()) if rest_before.shape == rest_after.shape else -1.0
    print("REFIT rest shape difference: %.8f m" % gap)
    if gap < 0 or gap > 1e-5:
        raise SystemExit("REFIT: the rest shape changed: not saved")
    if "--no-save" not in sys.argv:
        bpy.ops.wm.save_mainfile()
        print("REFIT saved")


main()
