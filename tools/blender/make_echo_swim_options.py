"""Swim pose options for the hand-made Echo: still poses on EchoRig, pictures only.
TECHNICAL WORK ONLY: it turns the bones of the existing rig in memory, renders, and
never saves the .blend (no action is written; the chosen option becomes the swim
animation later). She floats and never walks: in the game she always swims / glides.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/make_echo_swim_options.py
  ... -- [--pictures docs/anim/swim_options] [--only A]

The options (every number below is meant to be tuned):
  A "Glide":  calm; the body leans forward ~30 degrees, legs together trailing back,
              toes pointed, arms a little back along the body, tails streaming straight
              behind.
  B "Dancer": graceful; one arm reaching forward, the other back, the legs a little
              apart in a soft scissor, the tails curving.
  C "Dart":   fast and sleek; the body almost horizontal, arms tucked back, legs straight
              and together, ears and tails swept back.

A pose is built from:
- "body": turns of the Hips (they carry the spine, legs, skirt and tails), through the
  hip joint: how far she leans into the swim;
- "pose": turns per bone, as in make_echo_idle.py (degrees about the armature's x / y /
  z through the bone's head, in order; a ".L" entry is mirrored onto ".R" unless the
  ".R" bone is listed; +x = her left, -y = the way she swims, +z = up);
- "aims": a bone, or a whole chain (TailMid, Ear, Skirt3, Antenna...), pointed along a
  direction, in the "heading" frame (upright, facing the swim: for parts the water
  pushes, like the tails) or the "body" frame (leaning with her: for the limbs); a
  chain can curl by a number of degrees per joint about an axis. A bone that is aimed
  is turned after its aim by its "pose" turns (e.g. a twist). A chain's aim eases in
  over its first CHAIN_EASE joints (the root keeps part of its own direction), so
  the root of a tail, which starts inside the body, stays where it is.
Each option is checked for parts pushed into one another (the clipping check of
make_echo_idle.py, against the rest pose) and rendered from the side, front,
three-quarter and the game camera (45 / 45, facing it as in the idle pictures, and
swimming across the screen), then put on one contact sheet labelled A / B / C.
"""

import math
import os
import sys

import bpy
import numpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_idle as idle  # noqa: E402  (pose helpers + clipping check, nothing runs)

ROOT = idle.ROOT
DEFAULT_FOLDER = os.path.join("docs", "anim", "swim_options")

# ------------------------------------------------------------------ the options
OPTIONS = {
    "A": {
        "name": "Glide",
        "body": [("x", 30.0)],
        "pose": {
            "Neck": [("x", -12.0)],
            "Head": [("x", -12.0)],
            "Hand.L": [("y", 4.0)],
            "Toes.L": [("x", 10.0)],
            "Ear_1.L": [("z", 6.0)],
            "Antenna_1.L": [("x", -8.0)],
        },
        "aims": {
            "UpperArm.L": ("body", (0.44, 0.40, -0.80)),
            "LowerArm.L": ("body", (0.38, 0.56, -0.74)),
            "Hand.L": ("body", (0.32, 0.62, -0.72)),
            "UpperLeg.L": ("body", (-0.04, 0.10, -1.0)),
            "LowerLeg.L": ("body", (-0.02, 0.20, -1.0)),
            "Foot.L": ("body", (0.0, 0.42, -0.91)),
            "TailMid": ("heading", (0.0, 1.0, -0.22), "x", 1.5),
            "TailLeft": ("heading", (0.16, 1.0, -0.20), "x", 1.5),
            "TailRight": ("heading", (-0.16, 1.0, -0.26), "x", 1.5),
        },
        "skirt_back": 10.0,
    },
    "B": {
        "name": "Dancer",
        "body": [("x", 22.0), ("z", 6.0)],
        "pose": {
            "Spine": [("z", -3.0)],
            "UpperChest": [("y", -4.0), ("z", 6.0)],
            "Neck": [("x", -8.0)],
            "Head": [("x", -10.0), ("z", 12.0), ("y", 4.0)],
            "Hand.L": [("y", -6.0)],
            "Toes.L": [("x", 10.0)],
            "Ear_1.L": [("z", 4.0)],
        },
        "aims": {
            # her left arm reaches forward and a little up and out ...
            "UpperArm.L": ("body", (0.42, -0.86, 0.18)),
            "LowerArm.L": ("body", (0.30, -0.94, 0.20)),
            "Hand.L": ("body", (0.26, -0.95, 0.12)),
            # ... her right arm sweeps back and down
            "UpperArm.R": ("body", (-0.40, 0.62, -0.68)),
            "LowerArm.R": ("body", (-0.30, 0.80, -0.52)),
            "Hand.R": ("body", (-0.24, 0.86, -0.46)),
            # a soft scissor: the left leg forward, the right one back, knee soft
            "UpperLeg.L": ("body", (0.02, -0.26, -1.0)),
            "LowerLeg.L": ("body", (0.0, -0.10, -1.0)),
            "Foot.L": ("body", (0.0, 0.20, -0.98)),
            "UpperLeg.R": ("body", (-0.04, 0.34, -0.94)),
            "LowerLeg.R": ("body", (-0.02, 0.62, -0.79)),
            "Foot.R": ("body", (0.0, 0.80, -0.60)),
            # the tails curve: down and back first, then curling up behind her
            "TailMid": ("heading", (0.0, 0.68, -0.73), "x", 9.0),
            "TailLeft": ("heading", (0.24, 0.66, -0.71), "x", 7.0),
            "TailRight": ("heading", (-0.22, 0.74, -0.64), "x", 11.0),
        },
        "skirt_back": 6.0,
    },
    "C": {
        "name": "Dart",
        "body": [("x", 74.0)],
        "pose": {
            "Neck": [("x", -22.0)],
            "Head": [("x", -24.0)],
            "Toes.L": [("x", 12.0)],
        },
        "aims": {
            "Shoulder.L": ("body", (1.0, 0.10, -0.04)),
            "UpperArm.L": ("body", (0.42, 0.40, -0.81)),
            "LowerArm.L": ("body", (0.34, 0.50, -0.80)),
            "Hand.L": ("body", (0.28, 0.54, -0.79)),
            "UpperLeg.L": ("body", (-0.035, 0.05, -1.0)),
            "LowerLeg.L": ("body", (-0.01, 0.06, -1.0)),
            "Foot.L": ("body", (0.0, 0.26, -0.97)),
            "Ear": ("heading", (0.42, 1.0, -0.02), "z", 0.0),
            "Antenna": ("heading", (0.10, 1.0, 0.55), "x", 4.0),
            "TailMid": ("heading", (0.0, 1.0, 0.08), "x", 0.0),
            "TailLeft": ("heading", (0.14, 1.0, 0.10), "x", 0.0),
            "TailRight": ("heading", (-0.14, 1.0, 0.10), "x", 0.0),
        },
        "skirt_back": 10.0,
    },
}
# Chains an aim can name (their joints: <name>_1 ... plus the tip bones of
# make_echo_idle.CHAIN_TIPS); a chain on both sides (Ear, Antenna) is aimed on
# both, the direction mirrored.
SIDED_CHAINS = ("Ear", "Antenna", "CheekTuft")
# joint k of an aimed chain turns (k + 1) / (CHAIN_EASE + 1) of the way (at most all)
CHAIN_EASE = 2
SKIRT_CHAINS = ["Skirt%d" % number for number in range(1, 8)] + ["SkirtFront", "SkirtBack"]
# how much of an option's "skirt_back" each leaf takes (1 when not listed): the
# front petal lies on the legs, pushed back it would go into them
SKIRT_BACK_SHARE = {"SkirtFront": 0.0}

# ------------------------------------------------------------------ pictures
TILE = (720, 720)
# view -> camera direction from the point it looks at (heading frame, before the
# game camera's own turn)
VIEWS = {
    "side": Vector((1.0, 0.0, 0.0)),
    "front": Vector((0.0, -1.0, 0.0)),
    "three_quarter": Vector((0.8, -1.0, 0.35)),
    "game": Vector((-0.707, -0.707, 1.0)),
    "game_across": Vector((-0.707, -0.707, 1.0)),
}
# the heading for game_across: she swims to the right of the screen
ACROSS_TURN = 45.0
FRAME_MARGIN = 1.12        # the picture is this much bigger than the biggest pose
LABEL_SIZE = 0.045         # of the picture height
LABEL_COLOR = (1.0, 0.86, 0.45)
SHEET_GAP = 8
SHEET_GAP_COLOR = (0.08, 0.08, 0.1)
SHEET_VIEWS = ("side", "front", "three_quarter", "game", "game_across")

AXES = idle.AXES


# ------------------------------------------------------------------ the pose
def mirror_direction(direction):
    return Vector((-direction[0], direction[1], direction[2]))


def expand(rig, option):
    """bone name -> (frame, direction) for every aimed bone, chains unrolled,
    ".L" mirrored onto ".R" unless the ".R" bone has its own aim."""
    aims = {}
    for name, spec in option["aims"].items():
        frame, direction = spec[0], Vector(spec[1]).normalized()
        curl_axis = spec[2] if len(spec) > 2 else "x"
        curl = spec[3] if len(spec) > 3 else 0.0
        if name in rig.pose.bones:
            aims[name] = (frame, direction, 1.0)
            continue
        sides = ((".L", 1.0), (".R", -1.0)) if name in SIDED_CHAINS else (("", 1.0),)
        for side, sign in sides:
            bones = idle.chain_bones(rig, name, side)
            if not bones:
                raise SystemExit("SWIM: no bone or chain \"%s\"" % name)
            base = direction if sign > 0 else mirror_direction(direction)
            axis = AXES[curl_axis].copy()
            turn = curl if (sign > 0 or curl_axis == "x") else -curl
            for joint, bone in enumerate(bones):
                share = min(1.0, (joint + 1.0) / (CHAIN_EASE + 1.0))
                aims[bone] = (frame, Matrix.Rotation(math.radians(turn * joint), 3, axis) @ base, share)
    for name in list(aims):
        if name.endswith(".L"):
            other = name[:-2] + ".R"
            if other not in aims and other in rig.pose.bones and other[:-2] + ".R" not in option["aims"]:
                frame, direction, share = aims[name]
                aims[other] = (frame, mirror_direction(direction), share)
    return aims


def turns_of(rig, option):
    """bone name -> turns: the relaxed hands and toes of the idle, the option's
    own turns (mirrored), the skirt leaves pushed back by the water."""
    turns = dict(idle.finger_pose())
    turns.update(option["pose"])
    for prefix in SKIRT_CHAINS:
        for side in (".L", ".R", ""):
            bones = idle.chain_bones(rig, prefix, side)
            if bones:
                turns.setdefault(bones[0], [])
                back = option.get("skirt_back", 0.0) * SKIRT_BACK_SHARE.get(prefix, 1.0)
                turns[bones[0]] = turns[bones[0]] + [("x", back)]
    for name, value in list(turns.items()):
        if name.endswith(".L"):
            other = name[:-2] + ".R"
            if other not in turns:
                turns[other] = idle.mirrored(value)
    return turns


def apply(rig, option, heading_degrees=0.0):
    """Poses the rig: the heading (a turn of the whole rig about the vertical
    through the origin), the body lean, the aims, then the turns."""
    heading = Matrix.Rotation(math.radians(heading_degrees), 3, AXES["z"])
    body = heading @ idle.turn_matrix(option["body"])
    aims = expand(rig, option)
    turns = turns_of(rig, option)
    poses = {}
    for bone in idle.ordered_bones(rig):
        rest = bone.bone.matrix_local
        if bone.parent is None:
            inherited = rest.copy()
        else:
            inherited = poses[bone.parent.name] @ bone.parent.bone.matrix_local.inverted() @ rest
        head = inherited.translation.copy()
        rotation = Matrix.Identity(3)
        if bone.parent is None:
            rotation = heading
        elif bone.name == "Hips":
            rotation = idle.turn_matrix(option["body"])
            rotation = heading @ rotation @ heading.inverted()
        if bone.name in aims:
            frame, direction, share = aims[bone.name]
            target = (body if frame == "body" else heading) @ direction
            current = (rotation @ inherited.to_3x3()) @ Vector((0.0, 1.0, 0.0))
            turn = Quaternion().slerp(current.rotation_difference(target), share)
            rotation = turn.to_matrix() @ rotation
        extra = idle.turn_matrix(turns.get(bone.name, []))
        rotation = (heading @ extra @ heading.inverted()) @ rotation
        matrix = Matrix.Translation(head) @ rotation.to_4x4() @ Matrix.Translation(-head) @ inherited
        poses[bone.name] = matrix
        location, quaternion, scale = (inherited.inverted() @ matrix).decompose()
        bone.rotation_mode = "QUATERNION"
        bone.location = location
        bone.rotation_quaternion = quaternion
        bone.scale = scale
    bpy.context.view_layer.update()


def reset(rig):
    if rig.animation_data:
        rig.animation_data.action = None
    rig.data.pose_position = "POSE"
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()


# ------------------------------------------------------------------ checks
def check(rig, meshes, rest, letter):
    found = idle.overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
    problems = 0
    for pair, count in sorted(found.items()):
        at_rest = rest.get(pair, 0)
        if count <= at_rest:
            continue
        if at_rest == 0 or count > at_rest * idle.NEW_OVERLAP_SHARE + idle.NEW_OVERLAP_FACES:
            problems += 1
            print("  CLIPPING %s: %s into %s (%d faces, %d at rest)" % (letter, pair[0], pair[1], count, at_rest))
    return problems


def bounds(meshes):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    low = Vector((1e9, 1e9, 1e9))
    high = -low
    points = []
    for item in meshes:
        vertices, _polygons, _groups = idle.world_mesh(item, depsgraph)
        points.extend(vertices)
    for point in points:
        low = Vector(map(min, low, point))
        high = Vector(map(max, high, point))
    return low, high, points


# ------------------------------------------------------------------ pictures
def label(scene, text):
    curve = bpy.data.curves.new("SwimLabel", "FONT")
    curve.body = text
    curve.align_x = "LEFT"
    curve.align_y = "TOP"
    item = bpy.data.objects.new("SwimLabel", curve)
    material = bpy.data.materials.new("SwimLabel")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    nodes.clear()
    emission = nodes.new("ShaderNodeEmission")
    emission.inputs["Color"].default_value = LABEL_COLOR + (1.0,)
    emission.inputs["Strength"].default_value = 1.0
    output = nodes.new("ShaderNodeOutputMaterial")
    material.node_tree.links.new(emission.outputs[0], output.inputs[0])
    curve.materials.append(material)
    scene.collection.objects.link(item)
    return item


def view_axes(direction):
    forward = direction.normalized()
    right = Vector((0.0, 0.0, 1.0)).cross(forward)
    if right.length < 1e-4:
        right = Vector((1.0, 0.0, 0.0))
    right.normalize()
    return forward, right, forward.cross(right)


def extent(points, direction):
    """Width / height of the points seen along direction, and their middle."""
    _forward, right, up = view_axes(direction)
    xs = [p.dot(right) for p in points]
    ys = [p.dot(up) for p in points]
    middle = right * ((min(xs) + max(xs)) * 0.5) + up * ((min(ys) + max(ys)) * 0.5)
    return max(xs) - min(xs), max(ys) - min(ys), middle


def render(folder, rig, meshes, letters):
    os.makedirs(folder, exist_ok=True)
    camera = idle.studio()
    scene = bpy.context.scene
    scene.render.resolution_x, scene.render.resolution_y = TILE
    text = label(scene, "")
    # one scale per view for every option, so the three compare 1:1
    measured = {}
    for letter in letters:
        for view, direction in VIEWS.items():
            reset(rig)
            apply(rig, OPTIONS[letter], ACROSS_TURN if view == "game_across" else 0.0)
            _low, _high, points = bounds(meshes)
            measured[(letter, view)] = extent(points, direction)
    sizes = {view: max(max(measured[(l, view)][0], measured[(l, view)][1]) for l in letters) * FRAME_MARGIN
             for view in VIEWS}
    for letter in letters:
        option = OPTIONS[letter]
        for view, direction in VIEWS.items():
            reset(rig)
            apply(rig, option, ACROSS_TURN if view == "game_across" else 0.0)
            _width, _height, middle = measured[(letter, view)]
            forward, right, up = view_axes(direction)
            # the middle seen along the view, put back on the depth of the body
            target = middle + forward * 0.0
            size = sizes[view]
            camera.data.ortho_scale = size
            camera.matrix_world = idle.look_at(target + forward * idle.CAMERA_DISTANCE, target)
            text.data.body = "%s  %s   %s" % (letter, option["name"], view.replace("_", " "))
            text.data.size = size * LABEL_SIZE
            text.matrix_world = camera.matrix_world.copy()
            text.location = target + forward * 2.0 - right * (size * 0.47) + up * (size * 0.47)
            scene.render.filepath = os.path.join(folder, "option_%s_%s.jpg" % (letter, view))
            bpy.ops.render.render(write_still=True)
            print("  " + scene.render.filepath)
    contact_sheet(folder, letters)


def load(path):
    image = bpy.data.images.load(path)
    width, height = image.size
    pixels = numpy.array(image.pixels[:], dtype=numpy.float32).reshape(height, width, 4)
    bpy.data.images.remove(image)
    return pixels[::-1, :, :3]


def contact_sheet(folder, letters):
    """Columns A / B / C, a row per view."""
    rows = []
    for view in SHEET_VIEWS:
        parts = []
        for letter in letters:
            parts.append(load(os.path.join(folder, "option_%s_%s.jpg" % (letter, view))))
            gap = numpy.empty((TILE[1], SHEET_GAP, 3), dtype=numpy.float32)
            gap[:] = SHEET_GAP_COLOR
            parts.append(gap)
        rows.append(numpy.concatenate(parts[:-1], axis=1))
        gap = numpy.empty((SHEET_GAP, rows[-1].shape[1], 3), dtype=numpy.float32)
        gap[:] = SHEET_GAP_COLOR
        rows.append(gap)
    pixels = numpy.concatenate(rows[:-1], axis=0)
    height, width = pixels.shape[:2]
    image = bpy.data.images.new("swim_sheet", width, height, alpha=False)
    rgba = numpy.ones((height, width, 4), dtype=numpy.float32)
    rgba[:, :, :3] = pixels[::-1]
    image.pixels.foreach_set(rgba.ravel())
    image.filepath_raw = os.path.join(folder, "swim_options_sheet.jpg")
    image.file_format = "JPEG"
    image.save(quality=idle.PICTURE_QUALITY)
    bpy.data.images.remove(image)
    print("  " + os.path.join(folder, "swim_options_sheet.jpg"))


# ------------------------------------------------------------------ main
def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    folder = ""
    if "--pictures" in arguments:
        index = arguments.index("--pictures")
        given = arguments[index + 1] if index + 1 < len(arguments) else DEFAULT_FOLDER
        folder = os.path.abspath(os.path.join(ROOT, given))
    letters = list(OPTIONS)
    if "--only" in arguments:
        letters = [arguments[arguments.index("--only") + 1]]
    rig = bpy.data.objects.get("EchoRig")
    if rig is None:
        raise SystemExit("SWIM: no EchoRig in %s" % bpy.data.filepath)
    meshes = [item for item in bpy.data.collections["Echo"].all_objects if item.type == "MESH"]
    reset(rig)
    rest = idle.overlaps(bpy.context.evaluated_depsgraph_get(), meshes)
    total = 0
    for letter in letters:
        reset(rig)
        apply(rig, OPTIONS[letter])
        problems = check(rig, meshes, rest, letter)
        low, high, _points = bounds(meshes)
        print("SWIM %s %-6s: %d clipping problem(s), %.2f x %.2f x %.2f m" % (
            letter, OPTIONS[letter]["name"], problems, *(high - low)))
        total += problems
    if folder:
        render(folder, rig, meshes, letters)
    print("SWIM: %d clipping problem(s) (nothing saved)" % total)


# Run by Blender (--python) the script is "__main__"; make_echo_swim.py imports
# it for the poses A / C and their helpers without rendering anything.
if __name__ == "__main__":
    main()
