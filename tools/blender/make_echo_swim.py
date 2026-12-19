"""Gives the hand-made Echo her swim animations: "Swim", "Dart" and "Stop".

TECHNICAL WORK ONLY. It never makes or changes a shape: it only turns the
bones of the existing EchoRig and writes keyframes. The poses are the ones
the user picked from the swim options (make_echo_swim_options.py, pictures in
docs/anim/swim_options/): A "Glide" for swimming, C "Dart" for top speed and
the dash. They are rebuilt here from the very same numbers (that script is
imported, so a change to an option there changes the action here).

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/make_echo_swim.py
  ... --python tools/blender/make_echo_swim.py -- [--pictures docs/anim/swim/blender] [--no-save]

The actions (24 fps, every frame baked so the curves can be edited by hand in
the Graph Editor; every bone keyed on every frame so the game blends them
bone for bone):
- "Swim" (loop, pose A): a calm glide cycle. The body undulates softly (a
  wave from the chest down to the hips), the legs kick together, dolphin-like,
  from the hips (the wave goes on down to the feet), the arms drift back along
  the body, and the tails, skirt leaves, ears, antennae and cheek tufts stream
  behind with a wave travelling from root to tip. The last frame repeats the
  first: the loop is seamless.
- "Dart" (loop, pose C): the same idea, tighter, faster, smaller.
- "Stop" (one shot): from Swim's frame 1 into the Idle. The body rights itself
  with a soft overshoot (a little past upright, then back) and settles; the
  soft parts lag behind it joint by joint, keep their momentum, swing forward
  past the body and settle back. It does not ease into a still pose: it eases
  into the Idle while the Idle plays (the Idle frames that lead up to its
  frame 1), so its last frame IS Idle frame 1 (copied exactly) and the motion
  there is the Idle's own: the game hands over to the Idle with no pop and no
  change of speed.
The "Idle" action is never touched (read only, for the Stop). Each action is
checked for parts pushed into one another (the clipping check of
make_echo_idle.py, against the rest pose), the loops for their seam, and the
Stop for its last frame against Idle frame 1.
Export afterwards with tools/blender/export_to_godot.py.

Axes as in make_echo_idle.py: +x her left, -y the way she faces / swims,
+z up; turns in degrees about the armature's axes through the bone's head,
applied after the swim pose (so an x turn is a pitch: body, legs, a streaming
tail going up and down; a z turn a sideways swing).
"""

import math
import os
import sys

import bpy
import numpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_idle as idle  # noqa: E402  (pose helpers + clipping check, nothing runs)
import make_echo_swim_options as options  # noqa: E402  (the poses A / C, nothing runs)

ROOT = idle.ROOT
FPS = 24
FRAME_START = 1
AXES = idle.AXES
TAU = math.pi * 2.0
# The way she swims (the heading frame of the options: -y).
FORWARD = Vector((0.0, -1.0, 0.0))

# ------------------------------------------------------------------ the cycles
# Per cycle:
#   "frames": frames per cycle (the action has frames + 1 keys: the last one
#             repeats the first);
#   "bob" / "surge": the whole body rising and falling (z) / pushed forward and
#             back (y) by each kick, in metres, and its phase (share of the cycle);
#   "motion": (bone, axis, degrees, cycles per loop, phase, mirror) as in
#             make_echo_idle.MOTION: a ".L" bone with mirror = True also moves
#             its ".R" twin (an x turn keeps its sign: both legs kick together);
#   "chains": chain kind -> (up / down degrees per joint, sideways degrees per
#             joint, phase of the root joint, phase added per joint (the wave
#             travels root to tip), amplitude change per joint (1 = the same));
#   "skirt_step": each skirt leaf a little later than the one before;
#   "ramp": chain kind -> joints over which the wave grows in from the root
#             (the first joints of a tail start inside the body: a full wave
#             there would push the tail into it).
SWIM = {
    "action": "Swim",
    "option": "A",
    "frames": 40,
    "bob": (0.007, 0.08),
    "surge": (0.004, 0.33),
    "motion": [
        # The body: a soft wave from the chest down to the hips, the head
        # turning a little against it so her gaze stays steady.
        ("UpperChest", "x", 1.3, 1, 0.00, False),
        ("Chest", "x", 1.5, 1, 0.05, False),
        ("Spine", "x", 1.8, 1, 0.10, False),
        ("Hips", "x", 2.4, 1, 0.16, False),
        ("Neck", "x", -1.6, 1, 0.02, False),
        ("Head", "x", -1.2, 1, 0.05, False),
        # The kick: both legs together from the hips, the wave running on
        # down to the pointed feet (the foot whips last).
        ("UpperLeg.L", "x", 4.5, 1, 0.24, True),
        ("LowerLeg.L", "x", 5.0, 1, 0.32, True),
        ("Foot.L", "x", 7.5, 1, 0.41, True),
        ("Toes.L", "x", 4.5, 1, 0.48, True),
        # The arms drift back and forth along the body, after the chest.
        ("Shoulder.L", "x", 1.0, 1, 0.18, True),
        ("UpperArm.L", "x", 2.8, 1, 0.26, True),
        ("UpperArm.L", "y", 1.4, 1, 0.30, True),
        ("LowerArm.L", "x", 3.2, 1, 0.34, True),
        ("Hand.L", "x", 5.0, 1, 0.42, True),
    ],
    "chains": {
        "Tail": (3.2, 1.3, 0.30, 0.07, 1.0),
        "Skirt": (2.6, 0.8, 0.22, 0.08, 1.0),
        "Ear": (2.2, 0.9, 0.12, 0.09, 1.0),
        "Antenna": (2.6, 1.1, 0.08, 0.08, 0.95),
        "CheekTuft": (1.6, 0.6, 0.14, 0.0, 1.0),
    },
    "skirt_step": 0.03,
    "ramp": {"Tail": 2},
}
DART = {
    "action": "Dart",
    "option": "C",
    "frames": 20,
    "bob": (0.004, 0.08),
    "surge": (0.002, 0.33),
    "motion": [
        ("UpperChest", "x", 0.7, 1, 0.00, False),
        ("Chest", "x", 0.8, 1, 0.05, False),
        ("Spine", "x", 1.0, 1, 0.10, False),
        ("Hips", "x", 1.3, 1, 0.16, False),
        ("Neck", "x", -0.9, 1, 0.02, False),
        ("Head", "x", -0.7, 1, 0.05, False),
        ("UpperLeg.L", "x", 3.2, 1, 0.24, True),
        ("LowerLeg.L", "x", 3.8, 1, 0.32, True),
        ("Foot.L", "x", 5.5, 1, 0.41, True),
        ("Toes.L", "x", 3.0, 1, 0.48, True),
        ("UpperArm.L", "x", 1.2, 1, 0.26, True),
        ("LowerArm.L", "x", 1.4, 1, 0.34, True),
        ("Hand.L", "x", 2.4, 1, 0.42, True),
    ],
    "chains": {
        "Tail": (1.9, 0.8, 0.30, 0.07, 1.0),
        "Skirt": (1.6, 0.5, 0.22, 0.08, 1.0),
        "Ear": (1.4, 0.6, 0.12, 0.09, 1.0),
        "Antenna": (1.8, 0.8, 0.08, 0.08, 0.95),
        "CheekTuft": (1.0, 0.4, 0.14, 0.0, 1.0),
    },
    "skirt_step": 0.03,
    "ramp": {"Tail": 3},
}
CYCLES = (SWIM, DART)

# ------------------------------------------------------------------ the stop
STOP_ACTION = "Stop"
# Frames from Swim's frame 1 to Idle frame 1 (18 = 0.75 s).
STOP_FRAMES = 18
# Each part goes from the swim into the Idle like a spring let go: the
# moment of its first swing past the Idle (share of the Stop, counted from
# when that part starts) and how far past it goes (share of the way).
# delay: when the part starts (share of the Stop); per joint: how much later
# each joint of a chain starts than the one before (the wave from root to tip).
#   group: (delay, delay per joint, first peak, overshoot)
STOP_SPRINGS = {
    "body": (0.00, 0.0, 0.42, 0.14),
    "limbs": (0.04, 0.0, 0.44, 0.12),
    "Tail": (0.04, 0.035, 0.38, 0.20),
    "Skirt": (0.03, 0.04, 0.36, 0.26),
    "Ear": (0.05, 0.04, 0.38, 0.26),
    "Antenna": (0.05, 0.035, 0.36, 0.28),
    "CheekTuft": (0.05, 0.0, 0.36, 0.22),
}
# The momentum of the soft parts: an extra swing forward (towards where she
# was swimming), in degrees per joint, peaking at this share of the Stop
# after the joint starts.
STOP_SWING = {
    "Tail": (3.5, 0.30),
    "Skirt": (6.0, 0.28),
    "Ear": (5.0, 0.30),
    "Antenna": (4.5, 0.28),
    "CheekTuft": (3.0, 0.28),
}
# Skirt leaves that hang backwards (behind her hips) would swing forward into
# the hips and legs: a leaf swings forward this much less per unit of its
# backward lean at rest (its root bone's y), never below STOP_SKIRT_MIN of the
# full swing, and fans out sideways instead (degrees per joint per unit of
# backward lean; the middle back leaf has no side and only swings less).
STOP_SKIRT_BACK_DAMP = 1.4
STOP_SKIRT_MIN = 0.2
STOP_SKIRT_SPREAD = 4.0
# The side tails fan out a little while they swing (degrees per joint, away
# from her middle, with the same timing as their forward swing), so they pass
# beside her legs, not through them (her right knee is bent, its foot drawn
# back, in the Idle).
STOP_SPREAD = {"TailLeft": 4.0, "TailRight": 4.0}
# From this share of the Stop on, what is left of the swim and of the swing
# fades out smoothly (nothing left, and nothing moving, on the last frame
# but the Idle itself).
STOP_TAPER_START = 0.5
LIMB_PREFIXES = ("Shoulder", "UpperArm", "LowerArm", "Hand", "Index", "Middle", "Ring", "Little",
                 "Thumb", "UpperLeg", "LowerLeg", "Foot", "Toes", "Toe")

# ------------------------------------------------------------------ checks
# Frames of each action the clipping check looks at (every n-th, and the
# last): every frame of the Stop, the moment that matters most.
CHECK_EVERY = {"Swim": 3, "Dart": 2, "Stop": 1}
# Largest difference allowed between Stop's last frame and Idle frame 1, and
# between a loop's two ends (quaternion / location components).
MAX_SEAM = 1e-4

# ------------------------------------------------------------------ pictures
TILE = (420, 420)
# action -> (frames per picture, view metres)
PICTURE_ACTIONS = {"Swim": (4, 1.9), "Dart": (2, 2.0), "Stop": (1, 1.5)}
PICTURE_VIEWS = {"side": Vector((1.0, 0.0, 0.0)), "game": Vector((-0.707, -0.707, 1.0))}
PICTURE_TARGET = Vector((0.0, 0.05, 0.55))
STRIP_COLUMNS = 7

SKIRT_CHAINS = options.SKIRT_CHAINS


# ------------------------------------------------------------------ the rig
def chains(rig):
    """(kind, bone names root to tip, order) for every soft chain."""
    found = []
    for prefix in ("TailMid", "TailLeft", "TailRight"):
        found.append(("Tail", idle.chain_bones(rig, prefix), 0))
    for number, prefix in enumerate(SKIRT_CHAINS):
        for side in (".L", ".R", ""):
            names = idle.chain_bones(rig, prefix, side)
            if names:
                found.append(("Skirt", names, number))
    for kind in ("Ear", "Antenna", "CheekTuft"):
        for side in (".L", ".R"):
            names = idle.chain_bones(rig, kind, side)
            if names:
                found.append((kind, names, 0))
    return found


def group_of(rig, name, chain_of):
    if name in chain_of:
        return chain_of[name][0]
    for prefix in LIMB_PREFIXES:
        if name.startswith(prefix):
            return "limbs"
    return "body"


def reset(rig):
    options.reset(rig)


def read_pose(rig):
    """bone name -> (location, quaternion) of the pose the rig holds now."""
    return {bone.name: (bone.location.copy(), bone.rotation_quaternion.copy() if bone.rotation_mode == "QUATERNION"
                        else bone.matrix_basis.to_quaternion())
            for bone in rig.pose.bones}


def swim_pose(rig, letter):
    """The local pose of swim option A / C, exactly as make_echo_swim_options
    builds it (heading 0)."""
    reset(rig)
    options.apply(rig, options.OPTIONS[letter])
    pose = read_pose(rig)
    reset(rig)
    return pose


def idle_pose(rig, idle_action, frame):
    """The Idle's local pose at a frame, as Blender evaluates it (bones the
    Idle does not key are at rest)."""
    data = rig.animation_data
    data.action = idle_action
    if len(idle_action.slots):
        data.action_slot = idle_action.slots[0]
    for bone in rig.pose.bones:
        bone.rotation_mode = "QUATERNION"
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.scene.frame_set(frame)
    pose = read_pose(rig)
    data.action = None
    return pose


# ------------------------------------------------------------------ building a frame
def negated(quaternion):
    return Quaternion((-quaternion.w, -quaternion.x, -quaternion.y, -quaternion.z))


def local_matrix(location, quaternion):
    return Matrix.Translation(location) @ quaternion.to_matrix().to_4x4()


def resolve_axis(axis, inherited):
    """An axis name, "forward" (the axis that swings this bone towards where
    she swims, perpendicular to the bone and the heading) or a direction
    vector (the axis that swings the bone towards it)."""
    if isinstance(axis, str) and axis != "forward":
        return AXES[axis]
    direction = inherited.to_3x3() @ Vector((0.0, 1.0, 0.0))
    axis_vector = direction.cross(FORWARD if axis == "forward" else axis)
    return axis_vector.normalized() if axis_vector.length > 1e-5 else None


def build(rig, base, turns, offset, previous=None):
    """Sets every bone: its base local pose, then world turns about its own
    head (parents first: a child is carried by its parent's turn), and the
    whole body moved by offset. Returns bone -> (location, quaternion)."""
    poses = {}
    result = {}
    for bone in idle.ordered_bones(rig):
        rest = bone.bone.matrix_local
        if bone.parent is None:
            carried = rest.copy()
        else:
            carried = poses[bone.parent.name] @ bone.parent.bone.matrix_local.inverted() @ rest
        location, quaternion = base[bone.name]
        inherited = carried @ local_matrix(location, quaternion)
        rotation = Matrix.Identity(3)
        for axis, degrees in turns.get(bone.name, []):
            if abs(degrees) < 1e-9:
                continue
            vector = resolve_axis(axis, Matrix.Translation(inherited.translation) @ rotation.to_4x4() @
                                  Matrix.Translation(-inherited.translation) @ inherited)
            if vector is not None:
                rotation = Matrix.Rotation(math.radians(degrees), 3, vector) @ rotation
        head = inherited.translation.copy()
        matrix = Matrix.Translation(head) @ rotation.to_4x4() @ Matrix.Translation(-head) @ inherited
        if bone.parent is None:
            matrix.translation = matrix.translation + offset
        poses[bone.name] = matrix
        new_location, new_quaternion, _scale = (carried.inverted() @ matrix).decompose()
        earlier = previous.get(bone.name) if previous else None
        if earlier is not None and new_quaternion.dot(earlier[1]) < 0.0:
            new_quaternion = negated(new_quaternion)
        result[bone.name] = (new_location, new_quaternion)
    return result


def set_pose(rig, pose):
    for bone in rig.pose.bones:
        location, quaternion = pose[bone.name]
        bone.rotation_mode = "QUATERNION"
        bone.location = location
        bone.rotation_quaternion = quaternion
        bone.scale = Vector((1.0, 1.0, 1.0))


# ------------------------------------------------------------------ the cycles
def wave(share, cycles, phase):
    return math.sin(TAU * (cycles * share - phase))


def cycle_turns(rig, cycle, share, chain_list):
    turns = {}
    for name, axis, degrees, cycles, phase, mirror in cycle["motion"]:
        for bone in (name, name[:-2] + ".R") if (mirror and name.endswith(".L")) else (name,):
            if bone not in rig.pose.bones:
                raise SystemExit("SWIM: no bone \"%s\"" % bone)
            sign = -1.0 if (mirror and bone.endswith(".R") and axis != "x") else 1.0
            turns.setdefault(bone, []).append((axis, sign * degrees * wave(share, cycles, phase)))
    for kind, names, order in chain_list:
        lift, swing, phase, delay, growth = cycle["chains"][kind]
        phase += order * cycle.get("skirt_step", 0.0) if kind == "Skirt" else 0.0
        side = -1.0 if names[0].endswith(".R") else 1.0
        ramp = cycle.get("ramp", {}).get(kind, 0)
        for joint, bone in enumerate(names):
            size = growth ** joint * (min(1.0, (joint + 1.0) / (ramp + 1.0)) if ramp else 1.0)
            joint_phase = phase + joint * delay
            turns.setdefault(bone, []).extend([
                ("x", lift * size * wave(share, 1, joint_phase)),
                ("z", side * swing * size * wave(share, 1, joint_phase + 0.25)),
            ])
    return turns


def cycle_offset(cycle, share):
    bob, bob_phase = cycle["bob"]
    surge, surge_phase = cycle["surge"]
    return Vector((0.0, surge * wave(share, 1, surge_phase), bob * wave(share, 1, bob_phase)))


def cycle_frame(rig, cycle, base, share, chain_list, previous=None):
    return build(rig, base, cycle_turns(rig, cycle, share, chain_list), cycle_offset(cycle, share), previous)


# ------------------------------------------------------------------ the stop
def spring(u, delay, peak, overshoot):
    """0 -> 1 like a spring let go at u = delay (u = share of the Stop): it
    starts still, first passes 1 at about `peak` after its start, swings
    `overshoot` past it and is brought to exactly 1, still, at u = 1."""
    if u <= delay:
        return 0.0
    span = max(1.0 - delay, 1e-6)
    v = (u - delay) / span
    peak_v = peak / span
    log = math.log(max(overshoot, 1e-4))
    damping = -log / math.sqrt(math.pi * math.pi + log * log)
    damped = math.pi / peak_v
    natural = damped / math.sqrt(1.0 - damping * damping)
    response = 1.0 - math.exp(-damping * natural * v) * (
        math.cos(damped * v) + damping * natural / damped * math.sin(damped * v))
    return 1.0 - (1.0 - response) * taper(u)


def taper(u):
    """1 until STOP_TAPER_START, then smoothly to 0 (and still) at u = 1."""
    if u <= STOP_TAPER_START:
        return 1.0
    x = min(1.0, (u - STOP_TAPER_START) / (1.0 - STOP_TAPER_START))
    return 1.0 - x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


def pulse(u, start, peak):
    """A swing that starts still at u = start, peaks (1) `peak` later and dies
    away; tapered to 0 (still) at the end."""
    if u <= start:
        return 0.0
    x = (u - start) / max(peak, 1e-6)
    return x * x * math.exp(2.0 * (1.0 - x)) * taper(u)


def toward(q_from, q_to, amount):
    """q_from turned `amount` of the way to q_to (beyond 1 = past it)."""
    if q_from.dot(q_to) < 0.0:
        q_to = negated(q_to)
    difference = q_from.inverted() @ q_to
    axis, angle = difference.to_axis_angle()
    if angle > math.pi:
        angle -= TAU
    return q_from @ Quaternion(axis, angle * amount)


def skirt_leaves(rig, chain_list):
    """Skirt bone -> (share of the forward swing, sideways spread degrees,
    side) from how far its leaf hangs backwards at rest."""
    leaves = {}
    for kind, names, _order in chain_list:
        if kind != "Skirt":
            continue
        bone = rig.data.bones[names[0]]
        back = max(0.0, (bone.tail_local - bone.head_local).normalized().y)
        side = 1.0 if names[0].endswith(".L") else (-1.0 if names[0].endswith(".R") else 0.0)
        for name in names:
            leaves[name] = (max(STOP_SKIRT_MIN, 1.0 - back * STOP_SKIRT_BACK_DAMP), STOP_SKIRT_SPREAD * back, side)
    return leaves


def stop_frame(rig, start, target, u, groups, chain_of, previous, leaves):
    """One frame of the Stop: each bone from the swim towards the (playing)
    Idle along its spring, then the soft parts' forward swing."""
    base = {}
    for bone in rig.pose.bones:
        name = bone.name
        group = groups[name]
        delay, per_joint, peak, overshoot = STOP_SPRINGS[group]
        joint = chain_of[name][1] if name in chain_of else 0
        amount = spring(u, delay + per_joint * joint, peak, overshoot)
        location_s, quaternion_s = start[name]
        location_t, quaternion_t = target[name]
        base[name] = (location_s + (location_t - location_s) * amount, toward(quaternion_s, quaternion_t, amount))
    turns = {}
    for name, (kind, joint) in chain_of.items():
        degrees, peak = STOP_SWING[kind]
        delay, per_joint, _peak, _overshoot = STOP_SPRINGS[kind]
        shape = pulse(u, delay + per_joint * joint, peak)
        if shape:
            share, spread, side = leaves.get(name, (1.0, 0.0, 0.0))
            turns[name] = [("forward", degrees * share * shape)]
            if spread and side:
                turns[name].append((Vector((side, 0.0, 0.0)), spread * shape))
            for prefix, spread in STOP_SPREAD.items():
                if name.startswith(prefix):
                    side = 1.0 if "Left" in prefix else -1.0
                    turns[name].append((Vector((side, 0.0, 0.0)), spread * shape))
    return build(rig, base, turns, Vector(), previous)


# ------------------------------------------------------------------ the bake
def new_action(rig, name):
    old = bpy.data.actions.get(name)
    if old is not None:
        bpy.data.actions.remove(old)
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    data = rig.animation_data or rig.animation_data_create()
    data.action = action
    return action


def key_all(rig, frame):
    for bone in rig.pose.bones:
        bone.keyframe_insert("rotation_quaternion", frame=frame, group=bone.name)
        bone.keyframe_insert("location", frame=frame, group=bone.name)


def finish(rig, action, last, cyclic):
    action.use_frame_range = True
    action.frame_start = FRAME_START
    action.frame_end = last
    if hasattr(action, "use_cyclic"):
        action.use_cyclic = cyclic
    idle.smooth(rig, action)


def bake_cycle(rig, cycle, chain_list):
    base = swim_pose(rig, cycle["option"])
    action = new_action(rig, cycle["action"])
    frames = cycle["frames"]
    previous = None
    first = None
    for index in range(frames + 1):
        pose = cycle_frame(rig, cycle, base, index / float(frames), chain_list, previous)
        if index == 0:
            first = pose
        if index == frames:
            # The last key repeats the first exactly: a seamless loop.
            pose = {name: (location.copy(), quaternion.copy() if quaternion.dot(previous[name][1]) >= 0.0
                           else negated(quaternion)) for name, (location, quaternion) in first.items()}
        set_pose(rig, pose)
        key_all(rig, FRAME_START + index)
        previous = pose
    finish(rig, action, FRAME_START + frames, True)
    print("  %s: pose %s, %d frames a cycle (%.2f s), %d bones keyed on every frame"
          % (action.name, cycle["option"], frames, frames / float(FPS), len(rig.pose.bones)))
    return action, first


def bake_stop(rig, idle_action, swim_start, chain_list):
    """Swim's frame 1 into the Idle as it plays towards its frame 1."""
    idle_last = int(round(idle_action.frame_range[1]))
    idle_period = idle_last - FRAME_START
    if STOP_FRAMES >= idle_period:
        raise SystemExit("SWIM: the Stop must be shorter than the Idle loop")
    targets = []
    for index in range(STOP_FRAMES + 1):
        frame = idle_last - STOP_FRAMES + index
        targets.append(idle_pose(rig, idle_action, FRAME_START if index == STOP_FRAMES else frame))
    chain_of = {}
    for kind, names, _order in chain_list:
        for joint, name in enumerate(names):
            chain_of[name] = (kind, joint)
    groups = {bone.name: group_of(rig, bone.name, chain_of) for bone in rig.pose.bones}
    leaves = skirt_leaves(rig, chain_list)
    action = new_action(rig, STOP_ACTION)
    previous = None
    for index in range(STOP_FRAMES + 1):
        u = index / float(STOP_FRAMES)
        if index == STOP_FRAMES:
            # Exactly Idle frame 1, as Blender evaluates the Idle.
            pose = {name: (location.copy(), quaternion.copy()) for name, (location, quaternion) in targets[-1].items()}
            if previous:
                for name, (location, quaternion) in pose.items():
                    if quaternion.dot(previous[name][1]) < 0.0:
                        pose[name] = (location, negated(quaternion))
        else:
            pose = stop_frame(rig, swim_start, targets[index], u, groups, chain_of, previous, leaves)
        set_pose(rig, pose)
        key_all(rig, FRAME_START + index)
        previous = pose
    finish(rig, action, FRAME_START + STOP_FRAMES, False)
    print("  %s: Swim frame 1 -> Idle frame 1 in %d frames (%.2f s)" % (action.name, STOP_FRAMES, STOP_FRAMES / float(FPS)))
    return action, targets[-1]


# ------------------------------------------------------------------ checks
def evaluate(rig, action, frame):
    data = rig.animation_data
    data.action = action
    if len(action.slots):
        data.action_slot = action.slots[0]
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.scene.frame_set(frame)
    return read_pose(rig)


def difference(one, two):
    worst = 0.0
    for name, (location, quaternion) in one.items():
        other_location, other_quaternion = two[name]
        if quaternion.dot(other_quaternion) < 0.0:
            other_quaternion = negated(other_quaternion)
        worst = max(worst, (location - other_location).length,
                    max(abs(a - b) for a, b in zip(quaternion, other_quaternion)))
    return worst


def check_clipping(rig, action, meshes, rest):
    last = int(round(action.frame_range[1]))
    frames = sorted(set(list(range(FRAME_START, last + 1, CHECK_EVERY[action.name])) + [last]))
    problems = 0
    deeper = 0
    touching = {}
    for frame in frames:
        evaluate(rig, action, frame)
        bpy.context.view_layer.update()
        found = idle.overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
        for pair, count in sorted(found.items()):
            at_rest = rest.get(pair, 0)
            if count <= at_rest:
                continue
            if at_rest == 0 or count > at_rest * idle.NEW_OVERLAP_SHARE + idle.NEW_OVERLAP_FACES:
                problems += 1
                print("  CLIPPING %s frame %d: %s into %s (%d faces, %d at rest)"
                      % (action.name, frame, pair[0], pair[1], count, at_rest))
            else:
                deeper += 1
                touching[pair] = max(touching.get(pair, 0), count - at_rest)
    print("  check %s: %d frame(s) looked at, %d part(s) pushed into another one%s"
          % (action.name, len(frames), problems,
             (", %d case(s) of parts touching at rest touching a little more" % deeper) if deeper else ""))
    if touching:
        print("    (at most this many faces more than at rest: %s)" % ", ".join(
            "%s / %s +%d" % (one, two, count) for (one, two), count in sorted(touching.items())))
    return problems


def check(rig, actions, idle_action, meshes):
    reset(rig)
    data = rig.animation_data
    data.action = None
    bpy.context.view_layer.update()
    rest = idle.overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
    problems = 0
    for action in actions:
        problems += check_clipping(rig, action, meshes, rest)
        last = int(round(action.frame_range[1]))
        if action.name == STOP_ACTION:
            seam = difference(evaluate(rig, action, last), evaluate(rig, idle_action, FRAME_START))
            start = difference(evaluate(rig, action, FRAME_START),
                               evaluate(rig, bpy.data.actions[SWIM["action"]], FRAME_START))
            print("  check Stop: last frame against Idle frame 1: %.2e; first frame against Swim frame 1: %.2e"
                  % (seam, start))
            if seam > MAX_SEAM or start > MAX_SEAM:
                problems += 1
                print("  SEAM: the Stop does not meet the Idle / the Swim")
        else:
            seam = difference(evaluate(rig, action, last), evaluate(rig, action, FRAME_START))
            print("  check %s: the loop closes to within %.2e" % (action.name, seam))
            if seam > MAX_SEAM:
                problems += 1
                print("  SEAM: %s does not loop" % action.name)
    return problems


# ------------------------------------------------------------------ pictures
def render(folder, rig, actions):
    """A strip per action and view (review pictures, not used by the game)."""
    os.makedirs(folder, exist_ok=True)
    camera = idle.studio()
    scene = bpy.context.scene
    scene.render.resolution_x, scene.render.resolution_y = TILE
    for action in actions:
        step, metres = PICTURE_ACTIONS[action.name]
        last = int(round(action.frame_range[1]))
        frames = list(range(FRAME_START, last + 1, step))
        if frames[-1] != last:
            frames.append(last)
        for view, direction in PICTURE_VIEWS.items():
            camera.data.ortho_scale = metres
            camera.matrix_world = idle.look_at(PICTURE_TARGET + direction.normalized() * idle.CAMERA_DISTANCE,
                                               PICTURE_TARGET)
            paths = []
            for frame in frames:
                evaluate(rig, action, frame)
                path = os.path.join(folder, "_tile_%s_%s_%03d.jpg" % (action.name, view, frame))
                scene.render.filepath = path
                bpy.ops.render.render(write_still=True)
                paths.append(path)
            strip(os.path.join(folder, "blender_%s_%s.jpg" % (action.name.lower(), view)), paths)
            for path in paths:
                os.remove(path)


def strip(out, paths):
    tiles = [options.load(path) for path in paths]
    rows = []
    for start in range(0, len(tiles), STRIP_COLUMNS):
        row = tiles[start:start + STRIP_COLUMNS]
        while len(row) < STRIP_COLUMNS:
            row.append(numpy.full_like(tiles[0], 0.08))
        rows.append(numpy.concatenate(row, axis=1))
    pixels = numpy.concatenate(rows, axis=0)
    height, width = pixels.shape[:2]
    image = bpy.data.images.new("swim_strip", width, height, alpha=False)
    rgba = numpy.ones((height, width, 4), dtype=numpy.float32)
    rgba[:, :, :3] = pixels[::-1]
    image.pixels.foreach_set(rgba.ravel())
    image.filepath_raw = out
    image.file_format = "JPEG"
    image.save(quality=idle.PICTURE_QUALITY)
    bpy.data.images.remove(image)
    print("  " + out)


# ------------------------------------------------------------------ main
def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    folder = ""
    if "--pictures" in arguments:
        index = arguments.index("--pictures")
        given = arguments[index + 1] if index + 1 < len(arguments) else os.path.join("docs", "anim", "swim", "blender")
        folder = os.path.abspath(os.path.join(ROOT, given))
    rig = bpy.data.objects.get("EchoRig")
    if rig is None:
        raise SystemExit("SWIM: no EchoRig in %s" % bpy.data.filepath)
    idle_action = bpy.data.actions.get(idle.ACTION_NAME)
    if idle_action is None:
        raise SystemExit("SWIM: no \"%s\" action: run make_echo_idle.py first" % idle.ACTION_NAME)
    print("SWIM %s" % bpy.data.filepath)
    scene = bpy.context.scene
    scene.render.fps = FPS
    kept_frame = (scene.frame_start, scene.frame_end, scene.frame_current)
    data = rig.animation_data or rig.animation_data_create()
    kept_slot = data.action_slot
    chain_list = chains(rig)
    actions = []
    swim_start = None
    for cycle in CYCLES:
        action, first = bake_cycle(rig, cycle, chain_list)
        actions.append(action)
        if cycle is SWIM:
            swim_start = first
    stop, _end = bake_stop(rig, idle_action, swim_start, chain_list)
    actions.append(stop)
    meshes = [item for item in bpy.data.collections["Echo"].all_objects if item.type == "MESH"]
    problems = check(rig, actions, idle_action, meshes)
    # The rig keeps the Idle as its own action, as before.
    reset(rig)
    data.action = idle_action
    if kept_slot is not None:
        data.action_slot = kept_slot
    elif len(idle_action.slots):
        data.action_slot = idle_action.slots[0]
    scene.frame_start, scene.frame_end = kept_frame[0], kept_frame[1]
    scene.frame_set(kept_frame[2])
    if "--no-save" not in arguments:
        bpy.ops.wm.save_mainfile()
        print("  saved %s with the actions %s (the rig plays \"%s\")"
              % (bpy.data.filepath, ", ".join('"%s"' % a.name for a in actions), idle_action.name))
    if folder:
        render(folder, rig, actions)
        data.action = idle_action
    print("SWIM: %d problem(s)" % problems)


if __name__ == "__main__":
    main()
