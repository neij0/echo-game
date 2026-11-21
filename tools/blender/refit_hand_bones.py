"""Refits the hand and finger bones of EchoRig to the hand mesh after the
hands were reshaped (shortened) in echo_model.blend. It moves bones only:
no vertex, weight or modifier is touched, and the bone names stay (so every
weight stays). Saves the .blend.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/refit_hand_bones.py

Where the joints go:
- Fingers: every joint is snapped onto the edge loops of the finger in the
  mesh (the mean x of the loop's vertices), found near where the old joint
  was after the hand's length change (HAND_FROM, HAND_SCALE).
- Thumb, wrist: the old joint moved with the same length change (the thumb's
  loops are slanted, so a loop mean would be off the thumb's own axis).
- Hand's tail = the middle finger's base joint.
"""

import sys

import bpy
import numpy as np
from mathutils import Vector

RIG = "EchoRig"
# The hand was shortened along the arm (x) about the last forearm loop.
HAND_FROM = 0.2873
HAND_SCALE = 0.486
# The old joints (rig_echo.py) in the mirror-plane space; the new x is
# HAND_FROM + HAND_SCALE * (x - HAND_FROM).
WRIST_OLD = (0.345, -0.047, 0.732)
HAND_Z = 0.731
FINGERS = {
    "Index": ((0.399, 0.426, 0.450, 0.471), -0.070, (-0.0780, -0.0635)),
    "Middle": ((0.393, 0.4245, 0.4535, 0.4765), -0.053, (-0.0615, -0.0440)),
    "Ring": ((0.3875, 0.416, 0.446, 0.466), -0.035, (-0.0430, -0.0280)),
    "Little": ((0.3835, 0.400, 0.4225, 0.4365), -0.020, (-0.0255, -0.0135)),
}  # name: old joints x, y, the y band of the finger's own vertices
THUMB_OLD = [(0.3804, -0.0744), (0.391, -0.087), (0.4014, -0.0992), (0.410, -0.1074)]
SNAP = 0.004  # how far from the predicted joint a loop may be
SIDES = ((".L", 1.0), (".R", -1.0))


def moved(x):
    return HAND_FROM + HAND_SCALE * (x - HAND_FROM)


def finger_loops(points, band, predicted):
    """The mean x of the vertices near each predicted joint, inside the band."""
    inside = points[(points[:, 1] > band[0]) & (points[:, 1] < band[1])]
    joints = []
    for x in predicted:
        near = inside[np.abs(inside[:, 0] - x) < SNAP]
        if len(near) < 2:
            raise SystemExit("REFIT: no loop near x=%.4f in band %s" % (x, band))
        joints.append(float(near[:, 0].mean()))
    return joints


def main():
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

    plan = {}  # bone name (left) -> (head, tail) in the mirror-plane space
    wrist = Vector((moved(WRIST_OLD[0]), WRIST_OLD[1], WRIST_OLD[2]))
    rings = {}
    for name, (old_xs, y, band) in FINGERS.items():
        rings[name] = finger_loops(points, band, [moved(x) for x in old_xs])
    middle_base = Vector((rings["Middle"][0], FINGERS["Middle"][1], HAND_Z))
    plan["LowerArm"] = (None, wrist)
    plan["Hand"] = (wrist, middle_base)
    for name, (old_xs, y, band) in FINGERS.items():
        joints = [Vector((x, y, HAND_Z)) for x in rings[name]]
        for k in range(3):
            plan["%s_%d" % (name, k + 1)] = (joints[k], joints[k + 1])
    thumb = [Vector((moved(x), y, HAND_Z)) for x, y in THUMB_OLD]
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
        for name, (head, tail) in plan.items():
            bone = edit[name + suffix]
            old_head, old_tail = bone.head.copy(), bone.tail.copy()
            if head is not None:
                bone.head = p(head)
            bone.tail = p(tail)
            if suffix == ".L":
                report.append("%-10s head %s -> %s  tail %s -> %s" % (
                    name, tuple(round(c, 4) for c in old_head), tuple(round(c, 4) for c in bone.head),
                    tuple(round(c, 4) for c in old_tail), tuple(round(c, 4) for c in bone.tail)))
        # Keep the chains joined: a connected child starts where its parent ends.
        for name in plan:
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
