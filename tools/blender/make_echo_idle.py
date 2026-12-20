"""Gives the hand-made Echo her idle animation: a floating, breathing loop.

TECHNICAL WORK ONLY. It never makes or changes a shape: it only turns the
bones of the existing EchoRig and writes the keyframes. The pose it sets up
comes from the user's own drawing (docs/ref/echo_idle_pose.png, the top-left
pair); the numbers below are that pose measured onto this rig, and they are
all meant to be tuned here or by hand in Blender's Graph Editor afterwards.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/make_echo_idle.py
  ... --python tools/blender/make_echo_idle.py -- [--pictures docs/anim/idle] [--no-save]

What it does:
1. builds the base pose (POSE below) on EchoRig;
2. adds the idle motion on top of it (MOTION and CHAINS below): the float
   bob, the breathing, the arms drifting after the bob, and every soft part
   (tails, skirt leaves, ears, antennae, cheek tufts) following through with
   a delay per joint;
3. bakes every frame of frames 1-80 at 24 fps into the action "Idle", so the
   curves can be edited by hand (frame 80 repeats frame 1: the loop is
   seamless);
4. checks the posed mesh for new clipping (a part that pushes into another
   one in the pose but not in the rest pose) and prints a report;
5. saves the .blend (unless --no-save) with the action on the rig, and with
   --pictures renders the front, side and game views of a few frames plus
   the side-by-side comparison with the drawing.

Re-running it replaces the "Idle" action. Export afterwards with
tools/blender/export_to_godot.py.

Axes (the armature's own, metres): +x is her left, -y is the way she faces,
+z is up. Every turn below is given in degrees about one of those axes,
through the bone's own head, and the turns of one bone are applied in the
order they are listed. A ".L" entry is mirrored onto ".R" (the y and z turns
flip) unless the ".R" bone is listed itself.
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

# ----------------------------------------------------------------- timing
FPS = 24
FRAME_START = 1
# Frame 80 repeats frame 1, so one cycle is FRAME_END - FRAME_START frames.
FRAME_END = 80
ACTION_NAME = "Idle"

# ------------------------------------------------------------- base pose
# Her height (the top of her head, crown included) in metres: the bob is a
# share of it. 0.98 since the refinement pass (refine_echo_model.py; 1.007 before).
HEIGHT = 0.98
# The whole body is lifted by this much, so she floats with her toes pointed
# instead of standing (the game lifts her further: CharacterModel.hover_height).
BODY_LIFT = 0.045

# How far each finger joint curls (about the hand's y: the palm faces down),
# and how far each finger fans out (about z), so the hand stays open.
# The refined hands already have a slight curve and fan at rest, so these are
# only what the relaxed pose adds to it.
FINGER_CURL = (4.0, 7.0, 5.0)
FINGER_SPREAD = {"Index": -5.0, "Middle": 0.0, "Ring": 4.0, "Little": 9.0}
THUMB_CURL = (6.0, 8.0, 6.0)
THUMB_SPREAD = -14.0
# Every toe joint, so the toes hang relaxed rather than splayed.
TOE_CURL = 6.0

# Which leg is the straighter, lower one; the other one is bent with the
# foot drawn back (the side drawing).
LOW_LEG = "L"

POSE = {
    # Torso (posture pass, 2026-12-20: she floated leaning forward and the head
    # tilted to one side): upright and elegant. The rest skeleton leans about
    # 3.5 degrees forward from the hips to the neck, so the whole body is
    # turned back by that much at the Hips (the curve of her back, her own
    # shape, is kept as it is): the hips sit under the chest, the line hips ->
    # neck is vertical (within +/- 1 degree while she breathes). The neck is
    # straightened a little and the head turned so its net turn is zero: level,
    # no roll, no turn to the side. Shoulders are mirrored, so level.
    "Hips": [("x", -3.5)],
    "Spine": [("x", 0.0)],
    "Chest": [("x", 0.0)],
    "UpperChest": [("x", 0.0)],
    "Neck": [("x", 2.0)],
    "Head": [("x", 1.5)],
    # Arms: down and clearly away from the body, swept back, with a soft
    # bend at the elbow and the hand relaxed.
    "Shoulder.L": [("y", 5.0), ("z", 6.0)],
    "UpperArm.L": [("y", 25.0), ("z", 20.0)],
    "LowerArm.L": [("y", 4.0), ("z", -8.0)],
    "Hand.L": [("y", -5.0), ("z", -4.0)],
    # Legs: the left one straight and lower, hanging plumb under the hip (the
    # rest leg slopes 5 degrees back; these turns take the Hips turn back out
    # and make it vertical); the right one softly bent, the knee a little
    # forward and the foot drawn back under the body; both feet pointed.
    "UpperLeg.L": [("x", -1.5), ("y", 2.0)],
    "LowerLeg.L": [("x", 3.0)],
    "Foot.L": [("x", 52.0)],
    "Toes.L": [("x", 6.0)],
    "UpperLeg.R": [("x", -7.0), ("y", 0.0)],
    "LowerLeg.R": [("x", 58.0)],
    "Foot.R": [("x", 40.0)],
    "Toes.R": [("x", 6.0)],
    # Ears swept a little further up and back.
    "Ear_1.L": [("x", 4.0)],
}

# ------------------------------------------------------------ idle motion
# The float bob: how far the whole body rises and falls (amplitude, so the
# travel is twice this), and a much smaller drift sideways with it.
BOB_HEIGHT = 0.025 * HEIGHT / 1.007
BOB_SIDE = 0.006
BOB_SIDE_PHASE = 0.25

# bone, axis, degrees, cycles per loop, phase (share of the loop it lags
# behind the bob), mirror (flip the y / z turn on the ".R" side).
MOTION = [
    # Breathing: the chest lifts and settles, a little after the bob.
    ("Spine", "x", -0.8, 1, 0.18, False),
    ("Chest", "x", -0.6, 1, 0.22, False),
    ("UpperChest", "x", -0.5, 1, 0.26, False),
    ("Neck", "x", 0.8, 1, 0.30, False),
    ("Head", "x", 0.6, 1, 0.34, False),
    ("Head", "z", 0.7, 1, 0.08, False),
    ("Hips", "x", 0.6, 1, 0.50, False),
    ("Shoulder.L", "y", -1.3, 1, 0.20, True),
    # Arms drifting after the bob, each joint a little later than the last.
    ("UpperArm.L", "y", -2.6, 1, 0.12, True),
    ("UpperArm.L", "z", 1.3, 1, 0.16, True),
    ("LowerArm.L", "y", -2.1, 1, 0.18, True),
    ("Hand.L", "y", -2.5, 1, 0.24, True),
    ("Hand.L", "z", 1.2, 1, 0.28, True),
    # Legs: a tiny lazy sway, the feet stay pointed.
    ("UpperLeg.L", "x", 1.1, 1, 0.20, False),
    ("UpperLeg.L", "y", 0.8, 1, 0.26, True),
    ("LowerLeg.L", "x", 0.9, 1, 0.28, False),
    ("Foot.L", "x", 0.7, 1, 0.34, False),
    ("UpperLeg.R", "x", 1.1, 1, 0.26, False),
    ("UpperLeg.R", "y", -0.8, 1, 0.32, False),
    ("LowerLeg.R", "x", 0.9, 1, 0.34, False),
    ("Foot.R", "x", 0.7, 1, 0.40, False),
]

# Soft parts. Per chain: how far it swings sideways (about z), how far it
# lifts (about x), a smaller second wave at twice the speed (about x), the
# phase of the chain, how much later each joint moves than the one before
# it, and how much softer each joint is than the one before it.
TAIL = (2.6, 2.2, 0.9, 0.30, 0.085, 0.84)
TAIL_PHASE = {"TailMid": 0.0, "TailLeft": 0.05, "TailRight": -0.05}
SKIRT = (2.6, 2.0, 0.8, 0.22, 0.10, 0.80)
# Each skirt leaf moves a little later than the one before it.
SKIRT_PHASE_STEP = 0.045
EAR = (1.1, 1.5, 0.4, 0.26, 0.09, 0.85)
ANTENNA = (1.8, 1.4, 0.6, 0.20, 0.10, 0.88)
CHEEK = (1.2, 1.0, 0.0, 0.30, 0.0, 1.0)
# Chains whose joints are not named <prefix>_<i>: the extra tip bones.
CHAIN_TIPS = {"Antenna": ["Lantern"]}

# ---------------------------------------------------------------- checks
# Mesh parts whose overlap is checked against the rest pose, and the frames
# the check looks at.
CHECK_FRAMES = (1, 10, 20, 30, 40, 50, 60, 70)
# A bone's region, for finding a hand or a toe pushed into the body (the
# longest matching prefix wins).
REGIONS = {
    "Hips": "torso", "Spine": "torso", "Chest": "torso", "UpperChest": "torso",
    "Neck": "head", "Head": "head", "Eye": "head", "Crown": "head",
    "Ear": "head", "Antenna": "head", "Lantern": "head", "CheekTuft": "head",
    "Shoulder": "torso", "UpperArm": "arm", "LowerArm": "arm",
    "Hand": "hand", "Index": "hand", "Middle": "hand", "Ring": "hand",
    "Little": "hand", "Thumb": "hand",
    "UpperLeg": "leg", "LowerLeg": "leg", "Foot": "foot", "Toes": "foot",
    "Toe": "foot", "Skirt": "skirt", "Tail": "tail",
}
# Region pairs that must not push into each other (parts that touch in the
# rest pose are only reported when the pose makes it worse).
REGION_PAIRS = (
    ("hand", "torso"), ("hand", "leg"), ("hand", "head"), ("hand", "hand"),
    ("foot", "foot"), ("foot", "leg"), ("arm", "torso"), ("arm", "leg"),
)
# Parts of a layered character always push into each other a little (the
# skirt sits over the hips, the three tails start inside the body). Only an
# overlap that is new, or this much bigger than the rest pose's, is a fault.
NEW_OVERLAP_SHARE = 2.0
NEW_OVERLAP_FACES = 10

# -------------------------------------------------------------- pictures
# The pair of drawings in docs/ref/echo_idle_pose.png the pose came from
# (first column, first row, end column, end row), for the comparison sheet.
REFERENCE_SHEET = os.path.join("docs", "ref", "echo_idle_pose.png")
REFERENCE_PAIR = (60, 0, 700, 510)
PICTURE_FRAMES = (1, 20, 40, 60)
PICTURE_SIZE = (600, 900)
# The views: name -> (the direction the camera sits in from the point it
# looks at, how high that point is, how many metres the picture is tall).
# The game view is the tilted 45 / 45 camera of the real game.
VIEWS = {
    "front": (Vector((0.0, -1.0, 0.0)), 0.58, 1.55),
    "side": (Vector((1.0, 0.0, 0.0)), 0.58, 1.55),
    "game": (Vector((-0.707, -0.707, 1.0)), 0.70, 1.45),
}
CAMERA_DISTANCE = 5.0
BACKGROUND = (0.26, 0.28, 0.32)
# Review pictures are JPEGs, like the rest of docs/ (they go in git).
PICTURE_QUALITY = 90

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
AXES = {"x": Vector((1.0, 0.0, 0.0)), "y": Vector((0.0, 1.0, 0.0)), "z": Vector((0.0, 0.0, 1.0))}
TAU = math.pi * 2.0


# ----------------------------------------------------------------- pose
def mirrored(turns):
    """The same turns on the other side of the body (x keeps its sign)."""
    return [(axis, value if axis == "x" else -value) for axis, value in turns]


def finger_pose():
    """The open, relaxed hand: a small curl and a fan, the same on both sides."""
    pose = {}
    for finger, spread in FINGER_SPREAD.items():
        for joint, curl in enumerate(FINGER_CURL, start=1):
            pose["%s_%d.L" % (finger, joint)] = [("y", curl), ("z", spread if joint == 1 else 0.0)]
    for joint, curl in enumerate(THUMB_CURL, start=1):
        pose["Thumb_%d.L" % joint] = [("x", curl), ("z", THUMB_SPREAD if joint == 1 else 0.0)]
    for toe in range(1, 6):
        for joint in (1, 2):
            pose["Toe%d_%d.L" % (toe, joint)] = [("x", TOE_CURL)]
    return pose


def full_pose():
    """POSE with the hands and toes added, and every ".L" bone mirrored."""
    pose = dict(POSE)
    pose.update(finger_pose())
    for name, turns in list(pose.items()):
        if name.endswith(".L"):
            other = name[:-2] + ".R"
            if other not in pose:
                pose[other] = mirrored(turns)
    return pose


def turn_matrix(turns):
    """One rotation from a list of (axis, degrees), applied in order."""
    matrix = Matrix.Identity(3)
    for axis, degrees in turns:
        if abs(degrees) < 1e-9:
            continue
        matrix = Matrix.Rotation(math.radians(degrees), 3, AXES[axis]) @ matrix
    return matrix


# ------------------------------------------------------------- the rig
def ordered_bones(rig):
    """Every pose bone, parents before their children."""
    order = []

    def walk(bone):
        order.append(bone)
        for child in bone.children:
            walk(child)

    for bone in rig.pose.bones:
        if bone.parent is None:
            walk(bone)
    return order


def chain_bones(rig, prefix, side=""):
    """<prefix>_1 ... in order, plus the chain's extra tip bones."""
    names = []
    index = 1
    while True:
        name = "%s_%d%s" % (prefix, index, side)
        if name not in rig.pose.bones:
            break
        names.append(name)
        index += 1
    for tip in CHAIN_TIPS.get(prefix, []):
        if tip + side in rig.pose.bones:
            names.append(tip + side)
    return names


def chain_specs(rig):
    """Every soft chain: (bone names in order, swing, lift, ripple, phase,
    delay per joint, falloff per joint)."""
    specs = []
    for prefix, phase_shift in TAIL_PHASE.items():
        swing, lift, ripple, phase, delay, falloff = TAIL
        specs.append((chain_bones(rig, prefix), swing, lift, ripple, phase + phase_shift, delay, falloff))
    skirts = ["Skirt%d" % number for number in range(1, 8)] + ["SkirtFront", "SkirtBack"]
    for number, prefix in enumerate(skirts):
        swing, lift, ripple, phase, delay, falloff = SKIRT
        for side in (".L", ".R", ""):
            names = chain_bones(rig, prefix, side)
            if names:
                specs.append((names, swing, lift, ripple, phase + number * SKIRT_PHASE_STEP, delay, falloff))
    for prefix, values in (("Ear", EAR), ("Antenna", ANTENNA), ("CheekTuft", CHEEK)):
        swing, lift, ripple, phase, delay, falloff = values
        for index, side in enumerate((".L", ".R")):
            names = chain_bones(rig, prefix, side)
            if names:
                specs.append((names, swing, lift, ripple, phase + index * 0.07, delay, falloff))
    return specs


def missing_chains(rig):
    """Soft parts the drawing moves that have no bones to move them."""
    missing = []
    for mesh in bpy.data.collections["Echo"].all_objects:
        if mesh.type != "MESH":
            continue
        bones = [group.name for group in mesh.vertex_groups if group.name in rig.pose.bones]
        if not bones:
            missing.append(mesh.name)
    return missing


# ------------------------------------------------------------- the pose
def wave(share, cycles, phase):
    return math.sin(TAU * (cycles * share - phase))


def frame_turns(rig, share):
    """bone name -> the list of turns for this moment of the loop."""
    turns = {name: list(value) for name, value in full_pose().items()}
    for name, axis, degrees, cycles, phase, mirror in MOTION:
        for bone in (name, name[:-2] + ".R") if (mirror and name.endswith(".L")) else (name,):
            if bone not in rig.pose.bones:
                continue
            sign = -1.0 if (mirror and bone.endswith(".R") and axis != "x") else 1.0
            turns.setdefault(bone, []).append((axis, sign * degrees * wave(share, cycles, phase)))
    for names, swing, lift, ripple, phase, delay, falloff in chain_specs(rig):
        for joint, bone in enumerate(names):
            soft = falloff ** joint
            joint_phase = phase + joint * delay
            turns.setdefault(bone, []).extend([
                ("z", swing * soft * wave(share, 1, joint_phase)),
                ("x", lift * soft * wave(share, 1, joint_phase + 0.25)),
                ("x", ripple * soft * wave(share, 2, joint_phase)),
            ])
    return turns


def apply_pose(rig, turns, offset, previous=None):
    """Sets every pose bone from world-space turns about its own head.
    offset moves the whole body (the bob). previous keeps the quaternions
    continuous from frame to frame. Returns the new quaternions and the
    bones' armature-space matrices."""
    poses = {}
    quaternions = {}
    for bone in ordered_bones(rig):
        rest = bone.bone.matrix_local
        if bone.parent is None:
            inherited = rest.copy()
        else:
            inherited = poses[bone.parent.name] @ bone.parent.bone.matrix_local.inverted() @ rest
        rotation = turn_matrix(turns.get(bone.name, []))
        head = inherited.translation.copy()
        matrix = Matrix.Translation(head) @ rotation.to_4x4() @ Matrix.Translation(-head) @ inherited
        if bone.parent is None:
            matrix.translation = matrix.translation + offset
        poses[bone.name] = matrix
        location, quaternion, scale = (inherited.inverted() @ matrix).decompose()
        earlier = previous.get(bone.name) if previous else None
        if earlier is not None and quaternion.dot(earlier) < 0.0:
            quaternion = Quaternion((-quaternion.w, -quaternion.x, -quaternion.y, -quaternion.z))
        bone.rotation_mode = "QUATERNION"
        bone.location = location
        bone.rotation_quaternion = quaternion
        bone.scale = scale
        quaternions[bone.name] = quaternion
    return quaternions, poses


def moving_bones(rig):
    """The bones the motion touches: they get a key on every frame."""
    names = {"Root"}
    for name, _axis, _degrees, _cycles, _phase, mirror in MOTION:
        names.add(name)
        if mirror and name.endswith(".L"):
            names.add(name[:-2] + ".R")
    for chain in chain_specs(rig):
        names.update(chain[0])
    return {name for name in names if name in rig.pose.bones}


# ------------------------------------------------------------- the bake
def new_action(rig):
    old = bpy.data.actions.get(ACTION_NAME)
    if old is not None:
        bpy.data.actions.remove(old)
    action = bpy.data.actions.new(ACTION_NAME)
    data = rig.animation_data or rig.animation_data_create()
    data.action = action
    return action


def key(bone, frame):
    bone.keyframe_insert("rotation_quaternion", frame=frame, group=bone.name)
    bone.keyframe_insert("location", frame=frame, group=bone.name)


def bake(rig):
    """Writes every frame of the loop into a fresh "Idle" action."""
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.frame_start = FRAME_START
    scene.frame_end = FRAME_END
    action = new_action(rig)
    period = float(FRAME_END - FRAME_START)
    moving = moving_bones(rig)
    posed = set(full_pose()) | moving
    previous = None
    error = 0.0
    for frame in range(FRAME_START, FRAME_END + 1):
        share = (frame - FRAME_START) / period
        offset = Vector((BOB_SIDE * wave(share, 1, BOB_SIDE_PHASE), 0.0,
                         BODY_LIFT + BOB_HEIGHT * wave(share, 1, 0.0)))
        previous, poses = apply_pose(rig, frame_turns(rig, share), offset, previous)
        if frame == FRAME_START:
            bpy.context.view_layer.update()
            for name, matrix in poses.items():
                error = max(error, max(abs(matrix[row][column] - rig.pose.bones[name].matrix[row][column])
                                       for row in range(4) for column in range(4)))
        for name in sorted(posed):
            if name in moving or frame in (FRAME_START, FRAME_END):
                key(rig.pose.bones[name], frame)
    action.use_frame_range = True
    action.frame_start = FRAME_START
    action.frame_end = FRAME_END
    if hasattr(action, "use_cyclic"):
        action.use_cyclic = True
    smooth(rig, action)
    print("  bake: frames %d-%d at %d fps, %d bone(s) keyed (%d on every frame)"
          % (FRAME_START, FRAME_END, FPS, len(posed), len(moving)))
    print("  bake: pose rebuilt to within %.2e of Blender's own (0 = exact)" % error)
    return action


def channelbags(rig, action):
    data = rig.animation_data
    for layer in action.layers:
        for strip in layer.strips:
            bag = strip.channelbag(data.action_slot)
            if bag is not None:
                yield bag


def smooth(rig, action):
    """Soft, hand-editable curves: no overshoot between the baked frames."""
    curves = 0
    for bag in channelbags(rig, action):
        for curve in bag.fcurves:
            curves += 1
            for point in curve.keyframe_points:
                point.interpolation = "BEZIER"
                point.handle_left_type = "AUTO_CLAMPED"
                point.handle_right_type = "AUTO_CLAMPED"
            curve.update()
    print("  bake: %d curve(s), auto-clamped so nothing overshoots" % curves)


def loop_error(rig, action):
    """How far frame 80 is from frame 1 (0 = a seamless loop)."""
    worst = 0.0
    for bag in channelbags(rig, action):
        for curve in bag.fcurves:
            first = curve.evaluate(FRAME_START)
            last = curve.evaluate(FRAME_END)
            worst = max(worst, abs(first - last))
    return worst


# ------------------------------------------------------------- clipping
def world_mesh(item, depsgraph):
    evaluated = item.evaluated_get(depsgraph)
    mesh = evaluated.to_mesh()
    matrix = evaluated.matrix_world
    vertices = [matrix @ vertex.co for vertex in mesh.vertices]
    polygons = [list(polygon.vertices) for polygon in mesh.polygons]
    groups = [max(vertex.groups, key=lambda g: g.weight).group if vertex.groups else -1
              for vertex in mesh.vertices]
    evaluated.to_mesh_clear()
    return vertices, polygons, groups


def region_of(name):
    best = ""
    for prefix in REGIONS:
        if name.startswith(prefix) and len(prefix) > len(best):
            best = prefix
    return REGIONS.get(best, "other")


def overlaps(depsgraph, meshes):
    """How many polygons of each pair of parts, and of each pair of regions
    of the body, push into each other."""
    counts = {}
    trees = {}
    for item in meshes:
        vertices, polygons, groups = world_mesh(item, depsgraph)
        if not polygons:
            continue
        trees[item.name] = BVHTree.FromPolygons(vertices, polygons, all_triangles=False)
        if item.name != "Cube":
            continue
        names = {group.index: region_of(group.name) for group in item.vertex_groups}
        by_region = {}
        for polygon in polygons:
            regions = {names.get(groups[vertex], "other") for vertex in polygon}
            if len(regions) == 1:
                by_region.setdefault(regions.pop(), []).append(polygon)
        for region, faces in by_region.items():
            trees["body:" + region] = BVHTree.FromPolygons(vertices, faces, all_triangles=False)
    names = sorted(trees)
    for first in range(len(names)):
        for second in range(first + 1, len(names)):
            one, two = names[first], names[second]
            if one.startswith("body:") and two.startswith("body:"):
                # Two parts of the body itself: only the pairs that must
                # never meet (a hand in the skirt-less body, a toe in a leg).
                if (one[5:], two[5:]) not in REGION_PAIRS and (two[5:], one[5:]) not in REGION_PAIRS:
                    continue
            elif one.startswith("body:") or two.startswith("body:"):
                # A part of the body against another object: the hand or a
                # foot in the skirt or a tail. "Cube" itself covers the rest.
                if "Cube" in (one, two):
                    continue
            hits = trees[one].overlap(trees[two])
            if hits:
                counts[(one, two)] = len(hits)
    return counts


def check_clipping(rig, action):
    """Parts that push into each other in the animation but not at rest."""
    meshes = [item for item in bpy.data.collections["Echo"].all_objects if item.type == "MESH"]
    data = rig.animation_data
    kept = data.action
    data.action = None
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    rest = overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
    data.action = kept
    problems = 0
    deeper = 0
    for frame in CHECK_FRAMES:
        bpy.context.scene.frame_set(frame)
        bpy.context.view_layer.update()
        found = overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
        for pair, count in sorted(found.items()):
            at_rest = rest.get(pair, 0)
            if count <= at_rest:
                continue
            if at_rest == 0 or count > at_rest * NEW_OVERLAP_SHARE + NEW_OVERLAP_FACES:
                problems += 1
                print("  CLIPPING frame %d: %s into %s (%d faces, %d at rest)"
                      % (frame, pair[0], pair[1], count, at_rest))
            else:
                deeper += 1
    if deeper:
        print("  check: %d case(s) of parts that already touch at rest touching a little more"
              % deeper)
    lowest = None
    for frame in CHECK_FRAMES:
        bpy.context.scene.frame_set(frame)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        for item in meshes:
            vertices, _polygons, _groups = world_mesh(item, depsgraph)
            for vertex in vertices:
                lowest = vertex.z if lowest is None else min(lowest, vertex.z)
    bpy.context.scene.frame_set(FRAME_START)
    print("  check: %d part(s) pushed into another one by the pose" % problems)
    print("  check: lowest point of the animation z = %.3f m" % lowest)
    print("  check: the loop closes to within %.2e (frame %d against frame %d)"
          % (loop_error(rig, action), FRAME_END, FRAME_START))
    return problems


# -------------------------------------------------------------- pictures
def look_at(location, target):
    forward = (location - target).normalized()
    right = Vector((0.0, 0.0, 1.0)).cross(forward)
    if right.length < 1e-4:
        right = Vector((1.0, 0.0, 0.0))
    right.normalize()
    up = forward.cross(right)
    basis = Matrix.Identity(3)
    basis.col[0], basis.col[1], basis.col[2] = right, up, forward
    return Matrix.Translation(location) @ basis.to_4x4()


def studio():
    """A camera and three lights, added after the .blend is saved."""
    scene = bpy.context.scene
    for engine in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = engine
            break
        except TypeError:
            continue
    print("  pictures: %s" % scene.render.engine)
    scene.render.resolution_x, scene.render.resolution_y = PICTURE_SIZE
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.quality = PICTURE_QUALITY
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("IdleStudio")
    world.color = BACKGROUND
    scene.world = world
    camera = bpy.data.objects.new("IdleCamera", bpy.data.cameras.new("IdleCamera"))
    camera.data.type = "ORTHO"
    scene.collection.objects.link(camera)
    scene.camera = camera
    middle = Vector((0.0, 0.0, 0.58))
    for name, direction, energy in (("key", Vector((-0.8, -1.0, 0.9)), 320.0),
                                    ("fill", Vector((1.0, -0.6, 0.2)), 110.0),
                                    ("rim", Vector((0.2, 1.0, 0.6)), 220.0)):
        light = bpy.data.lights.new("Idle" + name, "AREA")
        light.energy = energy
        light.size = 2.0
        item = bpy.data.objects.new("Idle" + name, light)
        item.matrix_world = look_at(middle + direction.normalized() * 2.5, middle)
        scene.collection.objects.link(item)
    return camera


def picture_pixels(path):
    image = bpy.data.images.load(path)
    width, height = image.size
    rows = []
    pixels = list(image.pixels[:])
    for row in range(height - 1, -1, -1):
        start = row * width * 4
        rows.append(pixels[start:start + width * 4])
    bpy.data.images.remove(image)
    return rows, width, height


def scaled(rows, width, height, new_height):
    """Nearest-neighbour, keeping the shape (pictures only)."""
    new_width = max(1, int(round(width * new_height / float(height))))
    out = []
    for row in range(new_height):
        source = rows[min(height - 1, int(row * height / new_height))]
        line = []
        for column in range(new_width):
            at = min(width - 1, int(column * width / new_width)) * 4
            line.extend(source[at:at + 4])
        out.append(line)
    return out, new_width


def comparison(folder, frame):
    """Frame 1's front and side beside the pair of drawings they came from."""
    sheet = os.path.join(ROOT, REFERENCE_SHEET)
    if not os.path.exists(sheet):
        print("  pictures: no %s, no comparison sheet" % REFERENCE_SHEET)
        return
    rows, width, height = picture_pixels(sheet)
    x0, y0, x1, y1 = REFERENCE_PAIR
    pair = [row[x0 * 4:x1 * 4] for row in rows[y0:y1]]
    parts = []
    tall = PICTURE_SIZE[1]
    reference, reference_width = scaled(pair, x1 - x0, y1 - y0, tall)
    parts.append((reference, reference_width))
    for view in ("front", "side"):
        path = os.path.join(folder, "idle_%s_f%02d.jpg" % (view, frame))
        view_rows, view_width, view_height = picture_pixels(path)
        rows_out, out_width = scaled(view_rows, view_width, view_height, tall)
        parts.append((rows_out, out_width))
    total = sum(width for _rows, width in parts)
    out = bpy.data.images.new("comparison", total, tall, alpha=False)
    flat = []
    for row in range(tall - 1, -1, -1):
        for part, _width in parts:
            flat.extend(part[row])
    out.pixels = flat
    out.file_format = "JPEG"
    out.filepath_raw = os.path.join(folder, "idle_pose_against_drawing.jpg")
    out.save(quality=PICTURE_QUALITY)
    bpy.data.images.remove(out)
    print("  pictures: idle_pose_against_drawing.jpg (the drawing, then the front and side of frame %d)" % frame)


def render(folder):
    os.makedirs(folder, exist_ok=True)
    camera = studio()
    scene = bpy.context.scene
    for frame in PICTURE_FRAMES:
        scene.frame_set(frame)
        for name, (direction, height, metres) in VIEWS.items():
            target = Vector((0.0, 0.0, height))
            camera.data.ortho_scale = metres
            camera.matrix_world = look_at(target + direction.normalized() * CAMERA_DISTANCE, target)
            scene.render.filepath = os.path.join(folder, "idle_%s_f%02d.jpg" % (name, frame))
            bpy.ops.render.render(write_still=True)
    print("  pictures: %d view(s) of frames %s -> %s"
          % (len(VIEWS), ", ".join(str(f) for f in PICTURE_FRAMES), folder))
    comparison(folder, PICTURE_FRAMES[0])


# ------------------------------------------------------------------ main
def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    pictures = ""
    if "--pictures" in arguments:
        index = arguments.index("--pictures")
        pictures = os.path.abspath(os.path.join(ROOT, arguments[index + 1])) \
            if index + 1 < len(arguments) else os.path.join(ROOT, "docs", "anim", "idle")
    rig = bpy.data.objects.get("EchoRig")
    if rig is None:
        raise SystemExit("IDLE: no EchoRig in %s" % bpy.data.filepath)
    print("IDLE %s" % bpy.data.filepath)
    without_bones = missing_chains(rig)
    if without_bones:
        print("  NO BONES (not animated): %s" % ", ".join(without_bones))
    action = bake(rig)
    problems = check_clipping(rig, action)
    if "--no-save" not in arguments:
        bpy.ops.wm.save_mainfile()
        print("  saved %s with the action \"%s\" on %s" % (bpy.data.filepath, action.name, rig.name))
    if pictures:
        render(pictures)
    print("IDLE: %d clipping problem(s)" % problems)


# Run by Blender (--python) the script is "__main__"; make_echo_swim_options.py
# imports it for its pose helpers and the clipping check without baking anything.
if __name__ == "__main__":
    main()
