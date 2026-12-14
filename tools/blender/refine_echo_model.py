"""The refinement pass of the hand-made Echo (art/echo/echo_model.blend).

ONE PASS, ASKED FOR BY THE USER (2026-12-13): the only script here that changes the
shape of her model, to clean up the quality of the user's own design, never to redesign
it. Her silhouette, colours, materials, vertex colours and parts stay. The file before
the pass is kept in art/echo/backup/echo_model_before_refine.blend.

    blender --background art/echo/echo_model.blend --python tools/blender/refine_echo_model.py

It refuses to run twice on the same file (the scene property "echo_refine_pass");
to run it again (e.g. to change a step), copy
art/echo/backup/echo_model_before_refine.blend over echo_model.blend first: every
step comes out the same unless its values changed. Then run
make_echo_idle.py (the Idle is baked on the old bones) and export_to_godot.py.

What it does, in order:
1. Cleanup: coincident vertices merged (lanterns, chest crystal, ear and tail tips,
   antennae), the Crown's duplicate copy removed, the scale of Tail.001 / TailPath.001
   applied, the even n-gons of the feet split into quads.
2. Proportions: legs LEG_SHORTEN shorter (thigh + shin; the feet keep their size) and
   LEG_THICKEN thicker, the neck NECK_SHORTEN shorter and NECK_THICKEN thicker, the
   head HEAD_SCALE bigger (with the eyes, crown and cheek tufts; the ears and antennae
   keep their size and move with it). The bones move with the mesh.
3. Hands: rebuilt from the wrist loop (palm, four fingers, thumb), smaller, with an
   edge loop at every joint, weighted to the same bones, which are placed on the new
   joints.
4. Petals: every skirt leaf rebuilt as a smooth petal (same root, length, direction,
   width and colours; gently cupped, a pointed tip, smooth shading); the tails cupped,
   thinner and smooth.
5. Eyes: a little bigger, projected onto the face (they floated in front of it).
6. Shoulders (asked for by the user on 2026-12-14, after the review of the
   pass: too narrow and thin, the arm starting right under the neck, a notch
   at the armpit, a pinch when the arms come down): a flatter shoulder line
   and a soft rounded cap (deltoid) a little wider, rounder rings round the
   upper arm instead of a flat slab, re-spaced loops and a new ring between
   the deltoid and the middle of the upper arm, the shoulder joint moved out
   under the cap and the weights of the shoulder rings set by hand (tuned
   with poses: arms down, up, forward, back). Only the shoulder region of
   the body cage changes; the file before it is
   art/echo/backup/echo_model_before_shoulders.blend.
Every value is at the top of the file.
"""

import math
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

MARK = "echo_refine_pass"
RIG = "EchoRig"

# 1. Cleanup
MERGE_DISTANCE = 1e-5
MERGE_PARTS = ("Lantern", "ChestCrystal", "Ear", "Tail", "Tail.001", "Tail.002", "Antenna")
APPLY_SCALE = ("Tail.001", "TailPath.001")

# 2. Proportions (world metres; the floor is z = 0)
Z_ANKLE = 0.075          # below: the feet, unchanged
Z_HIP = 0.475            # the hip joints (UpperLeg heads)
LEG_SHORTEN = 0.92       # thigh + shin length
LEG_THICKEN = 1.10       # round the leg's axis
LEG_THICKEN_RAMP = 0.06  # above the ankle, from 1 to LEG_THICKEN
NECK_SHORTEN = 0.008     # metres off the neck
NECK_THICKEN = 1.12
HEAD_SCALE = 1.10        # about the neck joint (Head bone head)
HEAD_KEEP_SIZE = ("Ear", "Antenna", "Lantern")  # chains that move with the head, same size

# 3. Hands (hand space: a along the forearm, b to the thumb side, c to the back of the hand)
PALM_RING_1 = 0.011      # a of the two palm rings and of the knuckles
PALM_RING_2 = 0.024
RING_1_TOP = (0.0172, 0.0060, -0.0060, -0.0172)
RING_1_C = (0.0072, -0.0066)
RING_1_PATCH = ((0.0050, 0.0045, 0.0080), (0.0050, -0.0045, 0.0080))
# (second version, after the review of 9c2955d: the first fingers were as thick as a
# quarter of their length and read as nubs from above; now a narrower palm, slender
# tapered fingers and a thumb that turns out in the palm plane)
RING_2_B = (0.0138, 0.0048, -0.0041, -0.0166)
RING_2_C = (0.0070, -0.0060)
RING_2_PATCH = ((0.0170, 0.0042, -0.0070), (0.0170, -0.0042, -0.0070))
KNUCKLE_B = (0.0162, 0.0079, -0.0004, -0.0085, -0.0157)
KNUCKLE_A_TOP = (0.0345, 0.0355, 0.0350, 0.0337, 0.0310)
KNUCKLE_A_BOTTOM = 0.0020  # palm side, further out than the back
KNUCKLE_C_TOP = (0.0052, 0.0060, 0.0062, 0.0058, 0.0050)
KNUCKLE_C_BOTTOM = (-0.0050, -0.0052, -0.0052, -0.0051, -0.0047)
KNUCKLE_PATCH = ((0.0290, 0.0168, -0.0026), (0.0290, 0.0168, 0.0026))
# finger: (length, fan degrees to the thumb side, bends at the three joints)
FINGERS = {
    "Index": (0.038, 2.0, (4.0, 7.0, 5.0)),
    "Middle": (0.042, 0.0, (4.0, 8.0, 5.0)),
    "Ring": (0.039, -2.0, (5.0, 8.0, 6.0)),
    "Little": (0.032, -5.0, (6.0, 9.0, 6.0)),
}
FINGER_JOINTS = (0.45, 0.75)            # PIP, DIP along the finger
FINGER_RINGS = (0.12, 0.30, 0.45, 0.62, 0.75, 0.88)
FINGER_WIDTH = (0.74, 0.54)             # of the knuckle column: first ring, last ring
FINGER_HEIGHT = (0.0031, 0.0023)        # half height: first ring, last ring
KNUCKLE_BULGE = {0.45: 1.07, 0.75: 1.04}
TIP_SHARE = 0.6                         # the cap at the tip, of the last ring
THUMB_LENGTH = 0.030
THUMB_DIRECTION = (0.70, 0.70, -0.18)   # in (a, b, c): about 45 degrees out, a little palm-ward
THUMB_JOINTS = (0.38, 0.70)
THUMB_RINGS = (0.15, 0.38, 0.55, 0.70, 0.85)
THUMB_BENDS = (10.0, 8.0)               # towards the fingers, then towards the palm
THUMB_WIDTH = (0.0042, 0.0029)
THUMB_HEIGHT = (0.0038, 0.0027)
HAND_BONE_START = 0.003                 # the wrist joint, past the wrist loop

# 4. Petals
PETAL_ROWS = (0.0, 0.22, 0.44, 0.64, 0.82)
PETAL_WIDEST = 0.40
PETAL_TIP_ROUND = 0.6
PETAL_CUP = 0.22                        # of the half width
SKIRT_PARTS = ("SkirtSide", "SkirtFront", "SkirtBack")
# How much of the body weights each petal row takes, from the root down (the
# tops of the old leaves lay on the body with its weights, so they moved with
# the chest; the rest follows the skirt bones as before).
PETAL_ROOT_BODY = (1.0, 0.35)
# The back petal lies over the side petals and the middle tail: lifted off them
# this much (metres) below its root, tip included, so the Idle sway never pushes
# them through it.
PETAL_LAYER_GAP = {"SkirtBack": 0.005}
BODY_AXIS = Vector((0.006, -0.03))      # the cup bulges away from it
TAIL_PARTS = ("Tail", "Tail.001", "Tail.002")
TAIL_CUP = 0.20
TAIL_THICKNESS = 0.008

# 5. Eyes
EYE_GROW = 1.10
EYE_LIFT = 0.0
EYE_SURFACE_OFFSET = 0.0012

# 6. Shoulders (the left half of the body cage, world metres; the Mirror makes
# the right). Rings round the upper arm, from the torso out: tf / tb = top
# front / back, bf / bb = bottom front / back (the front is -y). SHOULDER_FIND:
# where each vertex is after steps 1-5 (found within SHOULDER_FIND_TOLERANCE);
# SHOULDER_SHAPE: where it goes. R4 (the middle of the upper arm) and
# everything further out stay; a new ring R3b is cut half way from R3 to R4.
SHOULDER_FIND_TOLERANCE = 0.0012
SHOULDER_FIND = {
    "R0_bf": (0.0573, -0.1013, 0.7037), "R0_bb": (0.0574, -0.0003, 0.7037),
    "R0_tf": (0.0566, -0.0637, 0.7466), "R0_tb": (0.0570, -0.0068, 0.7470),
    "R1_bf": (0.0664, -0.0982, 0.7049), "R1_bb": (0.0664, -0.0025, 0.7049),
    "R1_tf": (0.0668, -0.0644, 0.7505), "R1_tb": (0.0671, -0.0084, 0.7508),
    "R2_bf": (0.0768, -0.0952, 0.7046), "R2_bb": (0.0768, -0.0045, 0.7046),
    "R2_tf": (0.0768, -0.0651, 0.7461), "R2_tb": (0.0773, -0.0099, 0.7465),
    "R3_bf": (0.0961, -0.0895, 0.7041), "R3_bb": (0.0961, -0.0083, 0.7041),
    "R3_tf": (0.0961, -0.0666, 0.7357), "R3_tb": (0.0961, -0.0126, 0.7361),
    "R4_bf": (0.1578, -0.0715, 0.7024), "R4_bb": (0.1578, -0.0206, 0.7024),
    "R4_tf": (0.1578, -0.0715, 0.7270), "R4_tb": (0.1578, -0.0206, 0.7270),
}
SHOULDER_SHAPE = {
    # R0: where the arm leaves the torso (top: the end of the shoulder line;
    # bottom: the armpit, a little lower so it rounds off instead of a notch)
    "R0_tf": (0.0600, -0.0680, 0.7510), "R0_tb": (0.0600, -0.0060, 0.7510),
    "R0_bf": (0.0560, -0.1000, 0.7000), "R0_bb": (0.0560, -0.0010, 0.7000),
    # R1: the shoulder point on top, the armpit folds (chest / back) below
    "R1_tf": (0.0735, -0.0740, 0.7555), "R1_tb": (0.0735, -0.0065, 0.7555),
    "R1_bf": (0.0690, -0.0880, 0.7005), "R1_bb": (0.0690, -0.0060, 0.7005),
    # R2: the deltoid cap at its fullest (wider on top than below)
    "R2_tf": (0.0875, -0.0775, 0.7550), "R2_tb": (0.0875, -0.0110, 0.7550),
    "R2_bf": (0.0850, -0.0720, 0.7005), "R2_bb": (0.0850, -0.0200, 0.7005),
    # R3: the deltoid tapering into the arm
    "R3_tf": (0.1030, -0.0740, 0.7440), "R3_tb": (0.1030, -0.0150, 0.7440),
    "R3_bf": (0.1020, -0.0700, 0.7015), "R3_bb": (0.1020, -0.0220, 0.7015),
    # R3b (new): half way to R4
    "R3b_tf": (0.1280, -0.0715, 0.7325), "R3b_tb": (0.1280, -0.0190, 0.7325),
    "R3b_bf": (0.1280, -0.0710, 0.7020), "R3b_bb": (0.1280, -0.0210, 0.7020),
}
# weights per ring and side (t = the two top vertices, b = the two bottom ones);
# they replace the ring's weights of SHOULDER_GROUPS
SHOULDER_WEIGHTS = {
    "R0_t": {"Neck": 0.08, "UpperChest": 0.17, "Shoulder.L": 0.55, "UpperArm.L": 0.20},
    "R0_b": {"Chest": 0.05, "UpperChest": 0.40, "Shoulder.L": 0.15, "UpperArm.L": 0.40},
    "R1_t": {"UpperChest": 0.05, "Shoulder.L": 0.45, "UpperArm.L": 0.50},
    "R1_b": {"UpperChest": 0.25, "Shoulder.L": 0.15, "UpperArm.L": 0.60},
    "R2_t": {"Shoulder.L": 0.35, "UpperArm.L": 0.65},
    "R2_b": {"UpperChest": 0.10, "Shoulder.L": 0.10, "UpperArm.L": 0.80},
    "R3_t": {"Shoulder.L": 0.03, "UpperArm.L": 0.97},
    "R3_b": {"UpperArm.L": 1.0},
    "R3b_t": {"UpperArm.L": 1.0},
    "R3b_b": {"UpperArm.L": 1.0},
}
SHOULDER_GROUPS = ("Neck", "Chest", "UpperChest", "Shoulder.L", "UpperArm.L", "LowerArm.L")
# the shoulder joint (UpperArm head = Shoulder tail): out under the cap and a
# little forward (searched with poses: no surface crossing, least squashing)
SHOULDER_JOINT = (0.0730, -0.0500, 0.7270)

AXES = ("x", "y", "z")


def log(text):
    print("REFINE: " + text)


# ---------------------------------------------------------------- helpers

def echo_meshes():
    return [item for item in bpy.data.collections["Echo"].all_objects if item.type == "MESH"]


def islands(bm):
    seen = set()
    out = []
    for vert in bm.verts:
        if vert.index in seen:
            continue
        stack = [vert]
        seen.add(vert.index)
        group = []
        while stack:
            current = stack.pop()
            group.append(current)
            for edge in current.link_edges:
                other = edge.other_vert(current)
                if other.index not in seen:
                    seen.add(other.index)
                    stack.append(other)
        out.append(group)
    return out


def weights_of(item, vertex):
    names = {group.index: group.name for group in item.vertex_groups}
    return {names[g.group]: g.weight for g in vertex.groups if g.weight > 0.0}


def descendants(rig, name):
    out = set()
    stack = [rig.data.bones[name]]
    while stack:
        bone = stack.pop()
        out.add(bone.name)
        stack.extend(bone.children)
    return out


def smoothstep(edge0, edge1, value):
    t = min(max((value - edge0) / (edge1 - edge0), 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


def set_active(item):
    for other in bpy.context.view_layer.objects:
        other.select_set(False)
    bpy.context.view_layer.objects.active = item
    item.select_set(True)


# ---------------------------------------------------------------- 1. cleanup

def cleanup():
    for name in MERGE_PARTS:
        item = bpy.data.objects[name]
        bm = bmesh.new()
        bm.from_mesh(item.data)
        before = len(bm.verts)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=MERGE_DISTANCE)
        bm.to_mesh(item.data)
        bm.free()
        log("%s: %d coincident vertex(es) merged" % (name, before - len(item.data.vertices)))
    crown = bpy.data.objects["Crown"]
    bm = bmesh.new()
    bm.from_mesh(crown.data)
    parts = islands(bm)
    if len(parts) == 2:
        first = sorted(v.co.to_tuple(5) for v in parts[0])
        second = sorted(v.co.to_tuple(5) for v in parts[1])
        if first == second:
            bmesh.ops.delete(bm, geom=parts[1], context="VERTS")
            log("Crown: its duplicate copy removed")
    bm.to_mesh(crown.data)
    bm.free()
    for name in APPLY_SCALE:
        item = bpy.data.objects[name]
        scale = item.scale.copy()
        if item.type == "CURVE":
            for spline in item.data.splines:
                for point in spline.bezier_points:
                    for attribute in ("co", "handle_left", "handle_right"):
                        setattr(point, attribute, Vector([c * s for c, s in zip(getattr(point, attribute), scale)]))
                for point in spline.points:
                    point.co = Vector([point.co[i] * scale[i] for i in range(3)] + [point.co[3]])
        else:
            for vertex in item.data.vertices:
                vertex.co = Vector([c * s for c, s in zip(vertex.co, scale)])
        item.scale = (1.0, 1.0, 1.0)
        log("%s: scale %s applied" % (name, tuple(round(s, 3) for s in scale)))
    split_ngons(bpy.data.objects["Cube"])


def split_ngons(item):
    """Even n-gons -> a ladder of quads, the ladder that keeps the quads squarest."""
    bm = bmesh.new()
    bm.from_mesh(item.data)
    count = 0
    for face in [f for f in bm.faces if len(f.verts) > 4 and len(f.verts) % 2 == 0]:
        verts = list(face.verts)
        n = len(verts)
        best = None
        for start in range(n // 2):
            ring = verts[start:] + verts[:start]
            quads = []
            left, right = 0, n - 1
            while right - left > 2:
                quads.append((ring[left], ring[left + 1], ring[right - 1], ring[right]))
                left += 1
                right -= 1
            if right - left == 2:
                continue
            score = 0.0
            for quad in quads:
                for i in range(4):
                    a = quad[i - 1].co - quad[i].co
                    b = quad[(i + 1) % 4].co - quad[i].co
                    if a.length > 0 and b.length > 0:
                        score += abs(a.angle(b) - math.pi / 2.0)
            if best is None or score < best[0]:
                best = (score, quads)
        if best is None:
            continue
        smooth = face.smooth
        material = face.material_index
        bmesh.ops.delete(bm, geom=[face], context="FACES_ONLY")
        for quad in best[1]:
            new = bm.faces.new(quad)
            new.smooth = smooth
            new.material_index = material
        count += 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(item.data)
    bm.free()
    log("%s: %d even n-gon(s) split into quads" % (item.name, count))


# ---------------------------------------------------------------- 2. proportions

def leg_axis(rig_points, z):
    hip, knee, ankle = rig_points
    if z >= knee.z:
        t = (z - knee.z) / max(hip.z - knee.z, 1e-6)
        return knee.lerp(hip, min(max(t, 0.0), 1.0))
    t = (z - ankle.z) / max(knee.z - ankle.z, 1e-6)
    return ankle.lerp(knee, min(max(t, 0.0), 1.0))


def leg_z(z):
    if z <= Z_ANKLE:
        return z
    if z <= Z_HIP:
        return Z_ANKLE + (z - Z_ANKLE) * LEG_SHORTEN
    return z - (1.0 - LEG_SHORTEN) * (Z_HIP - Z_ANKLE)


HIP_SHIFT = None


def proportions():
    global HIP_SHIFT
    rig = bpy.data.objects[RIG]
    to_world = rig.matrix_world
    bones = rig.data.bones
    HIP_SHIFT = leg_z(1.0) - 1.0
    legs = {}
    for side in ("L", "R"):
        legs[side] = (to_world @ bones["UpperLeg." + side].head_local,
                      to_world @ bones["LowerLeg." + side].head_local,
                      to_world @ bones["LowerLeg." + side].tail_local)
    head_tree = descendants(rig, "Head")
    keep_size = {name for name in head_tree if name.startswith(HEAD_KEEP_SIZE)}
    neck_base = (to_world @ bones["Neck"].head_local).z
    neck_top = (to_world @ bones["Neck"].tail_local).z
    neck_axis = (to_world @ bones["Neck"].head_local, to_world @ bones["Neck"].tail_local)

    def after_legs(point):
        return Vector((point.x, point.y, leg_z(point.z)))

    pivot = after_legs(to_world @ bones["Head"].head_local) - Vector((0.0, 0.0, NECK_SHORTEN))

    def scaled(point):
        return pivot + (point - pivot) * HEAD_SCALE

    chain_shift = {}
    for name in keep_size:
        root = bones[name]
        while root.parent and root.parent.name in keep_size:
            root = root.parent
        base = after_legs(to_world @ root.head_local) - Vector((0.0, 0.0, NECK_SHORTEN))
        chain_shift[name] = scaled(base) - base

    def head_move(point, name):
        """Where the neck + head change takes a point that follows bone `name`."""
        moved = point - Vector((0.0, 0.0, NECK_SHORTEN))
        if name in keep_size:
            return moved + chain_shift[name]
        return scaled(moved)

    tail_parts = [bpy.data.objects[name] for name in TAIL_PARTS]
    for item in echo_meshes():
        if item in tail_parts:
            continue
        to_local = item.matrix_world.inverted()
        clip = any(m.type == "MIRROR" and m.use_clip for m in item.modifiers)
        for vertex in item.data.vertices:
            on_plane = clip and abs(vertex.co.x) < 1e-5
            point = item.matrix_world @ vertex.co
            weights = weights_of(item, vertex)
            side = "L" if point.x >= rig.matrix_world.translation.x else "R"
            if item.name == "Cube":
                leg = sum(w for n, w in weights.items() if n.startswith(("UpperLeg", "LowerLeg")))
                if leg > 0.0:
                    axis = leg_axis(legs[side], point.z)
                    grow = 1.0 + (LEG_THICKEN - 1.0) * leg * smoothstep(Z_ANKLE, Z_ANKLE + LEG_THICKEN_RAMP, point.z)
                    point = Vector((axis.x + (point.x - axis.x) * grow, axis.y + (point.y - axis.y) * grow, point.z))
                neck = weights.get("Neck", 0.0)
                if neck > 0.0:
                    t = (point.z - neck_axis[0].z) / max(neck_axis[1].z - neck_axis[0].z, 1e-6)
                    axis = neck_axis[0].lerp(neck_axis[1], min(max(t, 0.0), 1.0))
                    grow = 1.0 + (NECK_THICKEN - 1.0) * neck
                    point = Vector((axis.x + (point.x - axis.x) * grow, axis.y + (point.y - axis.y) * grow, point.z))
            point = after_legs(point)
            total = sum(weights.values())
            head_part = Vector()
            head_weight = 0.0
            for name, weight in weights.items():
                if name in head_tree:
                    head_part += (head_move(point, name) - point) * (weight / total)
                    head_weight += weight / total
            neck = weights.get("Neck", 0.0) / total if total > 0 else 0.0
            if neck > 0.0:
                t = (point.z - leg_z(neck_base)) / max(neck_top - neck_base, 1e-6)
                head_part.z -= NECK_SHORTEN * neck * min(max(t, 0.0), 1.0)
            vertex.co = to_local @ (point + head_part)
            if on_plane:
                vertex.co.x = 0.0
    for item in bpy.data.objects:
        if item.name.startswith(("Tail", "TailPath")) and item.name in bpy.data.collections["Echo"].all_objects:
            item.location.z += HIP_SHIFT
    set_active(rig)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = rig.data.edit_bones
    to_arm = to_world.inverted()
    moved = {}
    for bone in edit:
        ends = []
        for end, point in enumerate((bone.head.copy(), bone.tail.copy())):
            world = to_world @ point
            if bone.name.startswith("Tail"):
                world = world + Vector((0.0, 0.0, HIP_SHIFT))
            else:
                world = after_legs(world)
            if bone.name in head_tree:
                world = head_move(world, bone.name)
            elif bone.name == "Neck" and end == 1:
                world = world - Vector((0.0, 0.0, NECK_SHORTEN))
            ends.append(to_arm @ world)
        moved[bone.name] = ends
    for bone in edit:
        bone.head, bone.tail = moved[bone.name]
    bpy.ops.object.mode_set(mode="OBJECT")
    log("legs x%.2f long, x%.2f thick (everything above the hips %.1f mm lower); neck %.1f mm shorter, x%.2f thick; head x%.2f" % (
        LEG_SHORTEN, LEG_THICKEN, -HIP_SHIFT * 1000.0, NECK_SHORTEN * 1000.0, NECK_THICKEN, HEAD_SCALE))


# ---------------------------------------------------------------- 3. hands

def rotate(vector, axis, degrees):
    return Matrix.Rotation(math.radians(degrees), 3, axis.normalized()) @ vector


def build_hand():
    rig = bpy.data.objects[RIG]
    cube = bpy.data.objects["Cube"]
    world = cube.matrix_world
    to_local = world.inverted()
    bm = bmesh.new()
    bm.from_mesh(cube.data)
    bm.verts.ensure_lookup_table()
    deform = bm.verts.layers.deform.verify()
    groups = {group.name: group.index for group in cube.vertex_groups}

    def group(name):
        if name not in groups:
            groups[name] = cube.vertex_groups.new(name=name).index
        return groups[name]

    # The wrist loop: the forearm's last ring of four (the loop the old hand grew from).
    hand_x = max((world @ v.co).x for v in bm.verts)
    old_hand = [v for v in bm.verts if (world @ v.co).x > 0.2855]
    wrist = [v for v in bm.verts if abs((world @ v.co).x - 0.2851) < 0.0008]
    if len(wrist) != 4:
        raise SystemExit("REFINE: expected a wrist loop of 4 vertices at x 0.285, found %d" % len(wrist))
    previous = set()
    for vertex in wrist:
        for edge in vertex.link_edges:
            other = edge.other_vert(vertex)
            if other not in wrist and other not in old_hand:
                previous.add(other)
    bmesh.ops.delete(bm, geom=old_hand, context="VERTS")
    log("hand: %d old vertices removed (tip was at x %.3f)" % (len(old_hand), hand_x))
    centre = sum(((world @ v.co) for v in wrist), Vector()) / 4.0
    before = sum(((world @ v.co) for v in previous), Vector()) / max(len(previous), 1)
    u = (centre - before).normalized()
    top = [v for v in wrist if (world @ v.co).z > centre.z]
    front_top = min(top, key=lambda v: (world @ v.co).y)
    back_top = max(top, key=lambda v: (world @ v.co).y)
    bottom = [v for v in wrist if v not in top]
    front_bottom = min(bottom, key=lambda v: (world @ v.co).y)
    back_bottom = max(bottom, key=lambda v: (world @ v.co).y)
    across = (world @ front_top.co) - (world @ back_top.co)
    v_axis = (across - u * across.dot(u)).normalized()
    w_axis = u.cross(v_axis).normalized()
    if w_axis.z < 0.0:
        w_axis = -w_axis

    def at(a, b, c):
        return centre + u * a + v_axis * b + w_axis * c

    made = []

    def vert(point, weights):
        new = bm.verts.new(to_local @ point)
        for name, weight in weights.items():
            new[deform][group(name)] = weight
        made.append(new)
        return new

    faces = []

    def face(*verts):
        new = bm.faces.new(verts)
        new.smooth = True
        faces.append(new)
        return new

    palm = {"Hand.L": 1.0}
    wrist_side = {"Hand.L": 0.75, "LowerArm.L": 0.25}
    thumb_side = {"Hand.L": 0.65, "Thumb_1.L": 0.35}
    # ring 1: top row of four (front -> back), bottom back, bottom front
    r1_top = [vert(at(PALM_RING_1, b, RING_1_C[0]), thumb_side if i == 0 else wrist_side) for i, b in enumerate(RING_1_TOP)]
    r1_bottom_back = vert(at(PALM_RING_1, RING_1_TOP[3], RING_1_C[1]), wrist_side)
    r1_bottom_front = vert(at(PALM_RING_1, RING_1_TOP[0], RING_1_C[1]), thumb_side)
    m1, m2 = [vert(at(*p), wrist_side) for p in RING_1_PATCH]
    face(r1_top[0], r1_top[1], m1, front_top)
    face(r1_top[1], r1_top[2], m2, m1)
    face(r1_top[2], r1_top[3], back_top, m2)
    face(front_top, m1, m2, back_top)
    face(back_top, r1_top[3], r1_bottom_back, back_bottom)
    face(back_bottom, r1_bottom_back, r1_bottom_front, front_bottom)
    face(front_bottom, r1_bottom_front, r1_top[0], front_top)
    # ring 2: four on top, four below (front -> back)
    r2_top = [vert(at(PALM_RING_2, b, RING_2_C[0]), thumb_side if i == 0 else palm) for i, b in enumerate(RING_2_B)]
    r2_bottom = [vert(at(PALM_RING_2, b, RING_2_C[1] + (0.0008 if 0 < i < 3 else 0.0)), thumb_side if i == 0 else palm)
                 for i, b in enumerate(RING_2_B)]
    for i in range(3):
        face(r1_top[i], r2_top[i], r2_top[i + 1], r1_top[i + 1])
    face(r1_top[3], r2_top[3], r2_bottom[3], r1_bottom_back)
    n1, n2 = [vert(at(*p), palm) for p in RING_2_PATCH]
    face(r2_bottom[0], r2_bottom[1], n1, r1_bottom_front)
    face(r2_bottom[1], r2_bottom[2], n2, n1)
    face(r2_bottom[2], r2_bottom[3], r1_bottom_back, n2)
    face(r1_bottom_front, n1, n2, r1_bottom_back)
    thumb_base = [r1_bottom_front, r2_bottom[0], r2_top[0], r1_top[0]]  # left open: the thumb
    # knuckles: five on top, five below (front -> back)
    finger_names = list(FINGERS)
    knuckle_top = []
    knuckle_bottom = []
    for i in range(5):
        owners = [finger_names[j] for j in (i - 1, i) if 0 <= j < 4]
        weights = {"Hand.L": 0.55}
        for owner in owners:
            weights[owner + "_1.L"] = 0.45 / len(owners)
        knuckle_top.append(vert(at(KNUCKLE_A_TOP[i], KNUCKLE_B[i], KNUCKLE_C_TOP[i]), weights))
        knuckle_bottom.append(vert(at(KNUCKLE_A_TOP[i] + KNUCKLE_A_BOTTOM, KNUCKLE_B[i], KNUCKLE_C_BOTTOM[i]), weights))
    for i in range(3):
        face(r2_top[i], knuckle_top[i + 1], knuckle_top[i + 2], r2_top[i + 1])
        face(r2_bottom[i + 1], knuckle_bottom[i + 2], knuckle_bottom[i + 1], r2_bottom[i])
    face(r2_top[3], knuckle_top[4], knuckle_bottom[4], r2_bottom[3])
    p1, p2 = [vert(at(*p), {"Hand.L": 0.8, "Index_1.L": 0.2}) for p in KNUCKLE_PATCH]
    # front patch: R2 front edge (bottom, top) -> b1, b0, t0, t1
    face(knuckle_bottom[1], knuckle_bottom[0], p1, r2_bottom[0])
    face(knuckle_bottom[0], knuckle_top[0], p2, p1)
    face(knuckle_top[0], knuckle_top[1], r2_top[0], p2)
    face(r2_bottom[0], p1, p2, r2_top[0])
    joints = {}
    for index, name in enumerate(finger_names):
        length, fan, bends = FINGERS[name]
        base = [knuckle_top[index], knuckle_top[index + 1], knuckle_bottom[index + 1], knuckle_bottom[index]]
        points = [world @ v.co for v in base]
        start = sum(points, Vector()) / 4.0
        side = ((points[1] + points[2]) - (points[0] + points[3])).normalized()
        half_width = ((points[1] + points[2]) - (points[0] + points[3])).length / 4.0
        direction = rotate(u, w_axis, fan)
        direction = (direction - side * direction.dot(side)).normalized()
        stations = [(0.0, start, direction)]
        position = start
        joint_shares = (0.0,) + FINGER_JOINTS
        rings = []
        segment_directions = []
        current = direction
        for k, bend in enumerate(bends):
            current = rotate(current, side, -bend if side.cross(current).dot(w_axis) > 0 else bend)
            segment_directions.append(current.copy())

        def axis_point(share):
            point = start.copy()
            done = 0.0
            for k, limit in enumerate(FINGER_JOINTS + (1.0,)):
                step = min(share, limit) - done
                if step <= 0:
                    break
                point += segment_directions[k] * step * length
                done = min(share, limit)
            return point

        def segment_at(share):
            for k, limit in enumerate(FINGER_JOINTS):
                if share < limit - 1e-6:
                    return k
            return 2

        def bone_weights(share):
            pip, dip = FINGER_JOINTS
            names = [name + "_%d.L" % k for k in (1, 2, 3)]
            if share <= FINGER_RINGS[0] + 1e-6:
                return {names[0]: 0.8, "Hand.L": 0.2}
            if abs(share - pip) < 1e-6:
                return {names[0]: 0.5, names[1]: 0.5}
            if abs(share - dip) < 1e-6:
                return {names[1]: 0.5, names[2]: 0.5}
            return {names[segment_at(share)]: 1.0}

        previous_ring = base
        for share in FINGER_RINGS:
            k = segment_at(share)
            dir_here = segment_directions[k]
            up = side.cross(dir_here).normalized()
            if up.dot(w_axis) < 0:
                up = -up
            t = (share - FINGER_RINGS[0]) / (FINGER_RINGS[-1] - FINGER_RINGS[0])
            width = half_width * (FINGER_WIDTH[0] + (FINGER_WIDTH[1] - FINGER_WIDTH[0]) * t)
            height = FINGER_HEIGHT[0] + (FINGER_HEIGHT[1] - FINGER_HEIGHT[0]) * t
            bulge = KNUCKLE_BULGE.get(share, 1.0)
            middle = axis_point(share) + up * (height * (bulge - 1.0))
            ring = [vert(middle + side * (s * width * bulge) + up * (h * height * bulge), bone_weights(share))
                    for s, h in ((-1, 1), (1, 1), (1, -1), (-1, -1))]
            for j in range(4):
                face(previous_ring[j], ring[j], ring[(j + 1) % 4], previous_ring[(j + 1) % 4])
            previous_ring = ring
            rings.append((share, middle))
            last = (width, height, up)
        width, height, up = last
        tip_centre = axis_point(1.0)
        cap = [vert(tip_centre + side * (s * width * TIP_SHARE) + up * (h * height * TIP_SHARE), {name + "_3.L": 1.0})
               for s, h in ((-1, 1), (1, 1), (1, -1), (-1, -1))]
        for j in range(4):
            face(previous_ring[j], cap[j], cap[(j + 1) % 4], previous_ring[(j + 1) % 4])
        face(cap[3], cap[2], cap[1], cap[0])
        joints[name] = (start, axis_point(FINGER_JOINTS[0]), axis_point(FINGER_JOINTS[1]), tip_centre)
    # thumb
    points = [world @ v.co for v in thumb_base]
    start = sum(points, Vector()) / 4.0
    direction = (u * THUMB_DIRECTION[0] + v_axis * THUMB_DIRECTION[1] + w_axis * THUMB_DIRECTION[2]).normalized()
    directions = [direction]
    turn_axis = direction.cross(u)
    second = rotate(direction, turn_axis, THUMB_BENDS[0])
    directions.append(second)
    palm_axis = second.cross(w_axis)
    directions.append(rotate(second, palm_axis, -THUMB_BENDS[1] if rotate(second, palm_axis, -THUMB_BENDS[1]).dot(w_axis) < second.dot(w_axis) else THUMB_BENDS[1]))

    def thumb_point(share):
        point = start.copy()
        done = 0.0
        for k, limit in enumerate(THUMB_JOINTS + (1.0,)):
            step = min(share, limit) - done
            if step <= 0:
                break
            point += directions[k] * step * THUMB_LENGTH
            done = min(share, limit)
        return point

    def thumb_weights(share):
        names = ["Thumb_%d.L" % k for k in (1, 2, 3)]
        if share <= THUMB_RINGS[0] + 1e-6:
            return {names[0]: 0.85, "Hand.L": 0.15}
        if abs(share - THUMB_JOINTS[0]) < 1e-6:
            return {names[0]: 0.5, names[1]: 0.5}
        if abs(share - THUMB_JOINTS[1]) < 1e-6:
            return {names[1]: 0.5, names[2]: 0.5}
        k = 0 if share < THUMB_JOINTS[0] else (1 if share < THUMB_JOINTS[1] else 2)
        return {names[k]: 1.0}

    previous_ring = thumb_base
    last = None
    for share in THUMB_RINGS:
        k = 0 if share < THUMB_JOINTS[0] - 1e-6 else (1 if share < THUMB_JOINTS[1] - 1e-6 else 2)
        dir_here = directions[k]
        side = (u - dir_here * u.dot(dir_here)).normalized()
        up = dir_here.cross(side).normalized()
        if up.dot(w_axis) < 0:
            up = -up
        t = (share - THUMB_RINGS[0]) / (THUMB_RINGS[-1] - THUMB_RINGS[0])
        width = THUMB_WIDTH[0] + (THUMB_WIDTH[1] - THUMB_WIDTH[0]) * t
        height = THUMB_HEIGHT[0] + (THUMB_HEIGHT[1] - THUMB_HEIGHT[0]) * t
        middle = thumb_point(share)
        ring = [vert(middle + side * (s * width) + up * (h * height), thumb_weights(share))
                for s, h in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for j in range(4):
            face(previous_ring[j], ring[j], ring[(j + 1) % 4], previous_ring[(j + 1) % 4])
        previous_ring = ring
        last = (width, height, side, up)
    width, height, side, up = last
    tip_centre = thumb_point(1.0)
    cap = [vert(tip_centre + side * (s * width * TIP_SHARE) + up * (h * height * TIP_SHARE), {"Thumb_3.L": 1.0})
           for s, h in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for j in range(4):
        face(previous_ring[j], cap[j], cap[(j + 1) % 4], previous_ring[(j + 1) % 4])
    face(cap[3], cap[2], cap[1], cap[0])
    joints["Thumb"] = (start, thumb_point(THUMB_JOINTS[0]), thumb_point(THUMB_JOINTS[1]), tip_centre)
    # normals: outward, like the forearm's faces
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    flips = 0
    agree = 0
    for vertex in wrist:
        for edge in vertex.link_edges:
            if len(edge.link_faces) != 2:
                continue
            a, b = edge.link_faces
            if (a in faces) == (b in faces):
                continue
            same = None
            for loop_a in a.loops:
                if loop_a.edge == edge:
                    for loop_b in b.loops:
                        if loop_b.edge == edge:
                            same = loop_a.vert == loop_b.vert
            if same is True:
                flips += 1
            elif same is False:
                agree += 1
    if flips > agree:
        bmesh.ops.reverse_faces(bm, faces=faces)
    bm.to_mesh(cube.data)
    bm.free()
    log("hand: %d vertices, %d faces (palm, 4 fingers, thumb)" % (len(made), len(faces)))
    place_hand_bones(rig, centre + u * HAND_BONE_START, joints)
    return joints


def place_hand_bones(rig, wrist_joint, joints):
    to_arm = rig.matrix_world.inverted()
    set_active(rig)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = rig.data.edit_bones
    for suffix, sign in ((".L", 1.0), (".R", -1.0)):
        def arm(point):
            local = to_arm @ point
            return Vector((local.x * sign, local.y, local.z))
        hand = edit["Hand" + suffix]
        hand.head = arm(wrist_joint)
        edit["LowerArm" + suffix].tail = hand.head
        hand.tail = arm(joints["Middle"][0])
        for name, (start, first, second, tip) in joints.items():
            for k, (head, tail) in enumerate(((start, first), (first, second), (second, tip)), start=1):
                bone = edit["%s_%d%s" % (name, k, suffix)]
                bone.head = arm(head)
                bone.tail = arm(tail)
    bpy.ops.object.mode_set(mode="OBJECT")
    log("hand bones placed on the new joints (both sides)")


# ---------------------------------------------------------------- 4. petals

def principal(points):
    data = np.array([p.to_tuple() for p in points])
    mean = data.mean(axis=0)
    _, _, vectors = np.linalg.svd(data - mean)
    return Vector(mean), [Vector(v) for v in vectors]


def petal_width(share, root, widest):
    if share <= PETAL_WIDEST:
        return root + (widest - root) * math.sin(math.pi * 0.5 * share / PETAL_WIDEST)
    t = (share - PETAL_WIDEST) / (1.0 - PETAL_WIDEST)
    return widest * max(1.0 - t * t, 0.0) ** PETAL_TIP_ROUND


def body_weights():
    """point (world) -> {group name: weight} of the nearest body vertices, the
    mirrored half included (.L / .R swapped)."""
    from mathutils.kdtree import KDTree
    cube = bpy.data.objects["Cube"]
    world = cube.matrix_world
    names = {g.index: g.name for g in cube.vertex_groups}
    points = [world @ v.co for v in cube.data.vertices]
    tree = KDTree(len(points))
    for i, point in enumerate(points):
        tree.insert(point, i)
    tree.balance()
    plane = world.translation.x
    side = 1.0 if sum(p.x - plane for p in points) >= 0.0 else -1.0
    weights = [{names[g.group]: g.weight for g in v.groups if g.group in names} for v in cube.data.vertices]

    def swap(name):
        if name.endswith(".L"):
            return name[:-2] + ".R"
        if name.endswith(".R"):
            return name[:-2] + ".L"
        return name

    def at(point):
        query = point.copy()
        mirrored = (query.x - plane) * side < 0.0
        if mirrored:
            query.x = 2.0 * plane - query.x
        out = {}
        total = 0.0
        for _co, index, distance in tree.find_n(query, 4):
            w = 1.0 / (1e-5 + distance)
            total += w
            for name, value in weights[index].items():
                key = swap(name) if mirrored else name
                out[key] = out.get(key, 0.0) + value * w
        return {name: value / total for name, value in out.items()}
    return at


def rebuild_petal(item, bm, verts, mirror_x, body=None):
    """Rebuilds one leaf (an island of bm) as a smooth, cupped petal with a pointed tip.
    mirror_x: the leaf is a half on the mirror plane at this local x (None: whole)."""
    world = item.matrix_world
    to_local = world.inverted()
    deform = bm.verts.layers.deform.verify()
    colours = bm.loops.layers.color.get("Attribute")
    uv = bm.loops.layers.uv.active
    crease = bm.verts.layers.float.get("crease_vert")
    points = [world @ v.co for v in verts]
    top = sorted(points, key=lambda p: -p.z)[:3]
    root = sum(top, Vector()) / len(top)
    tip_vertex = max(verts, key=lambda v: ((world @ v.co) - root).length)
    tip = world @ tip_vertex.co
    if mirror_x is not None:
        plane = (world @ Vector((mirror_x, 0.0, 0.0))).x
        root.x = plane
        tip.x = plane
    axis = tip - root
    length = axis.length
    axis.normalize()
    _, vectors = principal(points)
    across = vectors[0] - axis * vectors[0].dot(axis)
    if across.length < 0.3:
        across = vectors[1] - axis * vectors[1].dot(axis)
    across.normalize()
    if mirror_x is not None:
        across = Vector((1.0, 0.0, 0.0)) - axis * axis.x
        across.normalize()
    normal = axis.cross(across).normalized()
    middle_xy = Vector(((root.x + tip.x) * 0.5, (root.y + tip.y) * 0.5))
    if mirror_x is not None:
        middle_xy.x = world.translation.x
    outward = Vector((middle_xy.x - BODY_AXIS.x, middle_xy.y - BODY_AXIS.y, 0.0))
    if normal.dot(outward) < 0.0:
        normal = -normal
    # old leaf, measured: share along, offset across, bend out of plane, colour, weights
    old = []
    for vertex, point in zip(verts, points):
        offset = point - root
        old.append((offset.dot(axis) / length, offset.dot(across), offset.dot(normal), vertex))
    bins = len(PETAL_ROWS)
    centres = []
    widths = []
    bends = []
    for k in range(bins + 1):
        low, high = k / (bins + 1.0), (k + 1) / (bins + 1.0)
        inside = [o for o in old if low - 0.08 <= o[0] <= high + 0.08] or old
        lateral = [o[1] for o in inside]
        if mirror_x is not None:
            widths.append(2.0 * max(abs(v) for v in lateral))
            centres.append(0.0)
        else:
            widths.append(max(lateral) - min(lateral))
            centres.append((max(lateral) + min(lateral)) * 0.5)
        bends.append(sum(o[2] for o in inside) / len(inside))
    widest = max(widths)
    root_width = min(widths[0], widest)

    def sample(table, share):
        x = share * (len(table) - 1)
        i = min(int(x), len(table) - 2)
        f = x - i
        return table[i] * (1 - f) + table[i + 1] * f

    old_loops = []
    for face in {f for v in verts for f in v.link_faces}:
        for loop in face.loops:
            offset = (world @ loop.vert.co) - root
            share = offset.dot(axis) / length
            half = max(petal_width(min(max(share, 0.0), 1.0), root_width, widest) * 0.5, 1e-4)
            old_loops.append((share, abs(offset.dot(across)) / half, Vector(loop[colours]) if colours else None))

    def colour_at(share, lateral):
        best = sorted(old_loops, key=lambda o: (o[0] - share) ** 2 + (0.35 * (o[1] - lateral)) ** 2)[:3]
        total = Vector((0, 0, 0, 0))
        weight_sum = 0.0
        for o in best:
            w = 1.0 / (1e-4 + math.sqrt((o[0] - share) ** 2 + (0.35 * (o[1] - lateral)) ** 2))
            total += o[2] * w
            weight_sum += w
        return total / weight_sum

    old_weights = []
    for vertex in verts:
        old_weights.append((world @ vertex.co, dict(vertex[deform].items())))

    def weights_at(point):
        near = sorted(old_weights, key=lambda o: (o[0] - point).length)[:3]
        out = {}
        weight_sum = 0.0
        for position, weights in near:
            w = 1.0 / (1e-5 + (position - point).length)
            weight_sum += w
            for group, value in weights.items():
                out[group] = out.get(group, 0.0) + value * w
        return {g: v / weight_sum for g, v in out.items()}

    material = next(iter(verts[0].link_faces)).material_index if verts[0].link_faces else 0
    new_points = []
    rows = []
    for share in PETAL_ROWS:
        half = petal_width(share, root_width, widest) * 0.5
        lift = PETAL_LAYER_GAP.get(item.name, 0.0) * min(share / PETAL_ROWS[1], 1.0)
        centre = (root + axis * (share * length) + across * sample(centres, share)
                  + normal * (sample(bends, share) + lift))
        if mirror_x is not None:
            columns = ((0.0, 1.0), (0.5, 1.0 - 0.25), (1.0, 0.0))
        else:
            columns = ((-1.0, 0.0), (0.0, 1.0), (1.0, 0.0))
        row = []
        for lateral, cup in columns:
            point = centre + across * (lateral * half) + normal * (cup * PETAL_CUP * half)
            if mirror_x is not None and lateral == 0.0:
                local = to_local @ point
                local.x = mirror_x
                point = world @ local
            row.append((point, share, abs(lateral)))
        rows.append(row)
    tip_point = tip + normal * PETAL_LAYER_GAP.get(item.name, 0.0)
    if mirror_x is not None:
        local = to_local @ tip_point
        local.x = mirror_x
        tip_point = world @ local
    # replace the old leaf
    bmesh.ops.delete(bm, geom=verts, context="VERTS")
    def group_index(name):
        group = item.vertex_groups.get(name) or item.vertex_groups.new(name=name)
        return group.index

    made_rows = []
    for k, row in enumerate(rows):
        made = []
        stick = PETAL_ROOT_BODY[k] if body is not None and k < len(PETAL_ROOT_BODY) else 0.0
        for point, share, lateral in row:
            vertex = bm.verts.new(to_local @ point)
            weights = {g: v * (1.0 - stick) for g, v in weights_at(point).items()}
            if stick > 0.0:
                for name, value in body(point).items():
                    index = group_index(name)
                    weights[index] = weights.get(index, 0.0) + value * stick
            for group, value in weights.items():
                vertex[deform][group] = value
            if crease:
                vertex[crease] = 0.0
            made.append((vertex, share, lateral))
        made_rows.append(made)
    tip_new = bm.verts.new(to_local @ tip_point)
    for group, value in weights_at(tip_point).items():
        tip_new[deform][group] = value
    if crease:
        tip_new[crease] = 1.0
    new_faces = []
    for k in range(len(made_rows) - 1):
        a, b = made_rows[k], made_rows[k + 1]
        for j in range(len(a) - 1):
            new_faces.append(bm.faces.new((a[j][0], a[j + 1][0], b[j + 1][0], b[j][0])))
    last = made_rows[-1]
    if len(last) == 3:
        new_faces.append(bm.faces.new((last[0][0], last[1][0], last[2][0], tip_new)))
    info = {v: (s, l) for row in made_rows for v, s, l in row}
    info[tip_new] = (1.0, 0.0)
    for face in new_faces:
        face.smooth = True
        face.material_index = material
        for loop in face.loops:
            share, lateral = info[loop.vert]
            if colours:
                loop[colours] = colour_at(share, lateral)
            if uv:
                loop[uv].uv = (lateral, share)
    # every petal faces outward (its Solidify then grows towards the body)
    bm.normal_update()
    centre_normal = sum((f.normal for f in new_faces), Vector())
    if centre_normal.dot(world.to_3x3().inverted().transposed() @ normal) < 0:
        bmesh.ops.reverse_faces(bm, faces=new_faces)
    return len(new_faces)


def petals():
    body = body_weights()
    for name in SKIRT_PARTS:
        item = bpy.data.objects[name]
        if "crease_vert" not in item.data.attributes:
            item.data.attributes.new("crease_vert", "FLOAT", "POINT")
        mirror = next((m for m in item.modifiers if m.type == "MIRROR"), None)
        bm = bmesh.new()
        bm.from_mesh(item.data)
        bm.verts.ensure_lookup_table()
        leaves = islands(bm)
        made = 0
        for leaf in leaves:
            xs = [v.co.x for v in leaf]
            half = mirror is not None and mirror.use_clip
            made += rebuild_petal(item, bm, leaf, 0.0 if half else None, body)
        bm.to_mesh(item.data)
        bm.free()
        for polygon in item.data.polygons:
            polygon.use_smooth = True
        log("%s: %d leaf / leaves rebuilt as petals (%d faces)" % (name, len(leaves), made))
    for name in TAIL_PARTS:
        item = bpy.data.objects[name]
        bm = bmesh.new()
        bm.from_mesh(item.data)
        centre = [v for v in bm.verts if abs(v.co.z) < 1e-5]
        if len(centre) < 4:
            rungs = [e for e in bm.edges if abs(e.verts[0].co.x - e.verts[1].co.x) < 1e-4
                     and e.verts[0].co.z * e.verts[1].co.z < 0.0]
            bmesh.ops.subdivide_edges(bm, edges=rungs, cuts=1, use_grid_fill=False)
            centre = [v for v in bm.verts if abs(v.co.z) < 1e-5]
        tip_x = max(v.co.x for v in bm.verts)
        for vertex in centre:
            edge_verts = [v for v in bm.verts if abs(v.co.x - vertex.co.x) < 1e-4 and abs(v.co.z) > 1e-5]
            half = max((abs(v.co.z) for v in edge_verts), default=0.0)
            vertex.co.y += TAIL_CUP * half
        crease = bm.verts.layers.float.get("crease_vert") or bm.verts.layers.float.new("crease_vert")
        for vertex in bm.verts:
            vertex[crease] = 1.0 if vertex.co.x > tip_x - 1e-5 else 0.0
        bm.to_mesh(item.data)
        bm.free()
        for polygon in item.data.polygons:
            polygon.use_smooth = True
        for modifier in item.modifiers:
            if modifier.type == "SOLIDIFY":
                modifier.thickness = TAIL_THICKNESS
                modifier.use_even_offset = True
        log("%s: cupped, %.0f mm thick, smooth (centre line: %d vertices)" % (name, TAIL_THICKNESS * 1000.0, len(centre)))


# ---------------------------------------------------------------- 5. eyes

def eyes():
    eye = bpy.data.objects["Eye"]
    cube = bpy.data.objects["Cube"]
    depsgraph = bpy.context.evaluated_depsgraph_get()
    evaluated = cube.evaluated_get(depsgraph)
    mesh = evaluated.to_mesh()
    to_world = cube.matrix_world
    points = [to_world @ v.co for v in mesh.vertices]
    tree = BVHTree.FromPolygons(points, [tuple(p.vertices) for p in mesh.polygons])
    evaluated.to_mesh_clear()
    world = eye.matrix_world
    to_local = world.inverted()
    vertices = eye.data.vertices
    centre = sum((world @ v.co for v in vertices), Vector()) / len(vertices)
    moved = 0
    for vertex in vertices:
        point = centre + (world @ vertex.co - centre) * EYE_GROW + Vector((0.0, 0.0, EYE_LIFT))
        location, normal, _, _ = tree.find_nearest(point)
        if location is None:
            continue
        vertex.co = to_local @ (location + normal * EYE_SURFACE_OFFSET)
        moved += 1
    log("eyes: x%.2f, %d vertices laid on the face (%.1f mm above it)" % (EYE_GROW, moved, EYE_SURFACE_OFFSET * 1000.0))


# ---------------------------------------------------------------- 6. shoulders

def shoulders():
    rig = bpy.data.objects[RIG]
    cube = bpy.data.objects["Cube"]
    world = cube.matrix_world
    to_local = world.inverted()
    bm = bmesh.new()
    bm.from_mesh(cube.data)
    bm.verts.ensure_lookup_table()
    deform = bm.verts.layers.deform.verify()
    groups = {group.name: group.index for group in cube.vertex_groups}
    found = {}
    for role, where in SHOULDER_FIND.items():
        near = [v for v in bm.verts if ((world @ v.co) - Vector(where)).length < SHOULDER_FIND_TOLERANCE]
        if len(near) != 1:
            raise SystemExit("REFINE: shoulder vertex %s: %d found near %s" % (role, len(near), where))
        found[role] = near[0]
    # the new ring R3b: the four edges R3 -> R4 split in the middle, then each face cut
    for corner in ("tf", "tb", "bf", "bb"):
        a, b = found["R3_" + corner], found["R4_" + corner]
        edge = next((e for e in a.link_edges if e.other_vert(a) is b), None)
        if edge is None:
            raise SystemExit("REFINE: no edge R3_%s - R4_%s" % (corner, corner))
        _, found["R3b_" + corner] = bmesh.utils.edge_split(edge, a, 0.5)
    new_ring = [found["R3b_" + corner] for corner in ("tf", "tb", "bf", "bb")]
    split = []  # in a fixed order (a set's order changes from run to run)
    for vertex in new_ring:
        split.extend(f for f in vertex.link_faces if f not in split)
    for face in split:
        inside = [v for v in face.verts if v in new_ring]
        if len(inside) == 2 and len(face.verts) == 6:
            bmesh.utils.face_split(face, inside[0], inside[1])
    for role, where in SHOULDER_SHAPE.items():
        found[role].co = to_local @ Vector(where)
    weighted = 0
    for role, vertex in found.items():
        ring, corner = role.rsplit("_", 1)
        weights = SHOULDER_WEIGHTS.get(ring + "_" + corner[0])
        if weights is None:
            continue
        weighted += 1
        for name in SHOULDER_GROUPS:
            if name in groups and groups[name] in vertex[deform]:
                del vertex[deform][groups[name]]
        for name, weight in weights.items():
            vertex[deform][groups[name]] = weight
    bm.to_mesh(cube.data)
    bm.free()
    cube.data.update()
    set_active(rig)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = rig.data.edit_bones
    # every bone keeps its roll axis (moving a joint must not twist any bone)
    axes = {bone.name: bone.z_axis.copy() for bone in edit}
    joint = rig.matrix_world.inverted() @ Vector(SHOULDER_JOINT)
    for suffix, sign in ((".L", 1.0), (".R", -1.0)):
        point = Vector((joint.x * sign, joint.y, joint.z))
        edit["UpperArm" + suffix].head = point
        edit["Shoulder" + suffix].tail = point
    for bone in edit:
        bone.align_roll(axes[bone.name])
    bpy.ops.object.mode_set(mode="OBJECT")
    log("shoulders: %d cage vertices placed (ring R3b added), weights of %d set, joint at %s" % (
        len(SHOULDER_SHAPE), weighted, tuple(round(c, 4) for c in SHOULDER_JOINT)))


# ---------------------------------------------------------------- main

def main():
    scene = bpy.context.scene
    if scene.get(MARK) and "--force" not in sys.argv:
        raise SystemExit("REFINE: this file has had the refinement pass already (copy the backup back to run it again)")
    rig = bpy.data.objects[RIG]
    pose_position = rig.data.pose_position
    rig.data.pose_position = "REST"
    bpy.context.view_layer.update()
    cleanup()
    proportions()
    build_hand()
    petals()
    bpy.context.view_layer.update()
    eyes()
    shoulders()
    rig.data.pose_position = pose_position
    scene[MARK] = 1
    if "--no-save" in sys.argv:
        log("not saved (--no-save)")
        return
    bpy.ops.wm.save_mainfile()
    log("saved " + bpy.data.filepath)


main()
