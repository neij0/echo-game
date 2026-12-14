"""Review pictures of the hand-made Echo, always with the same cameras.

Renders the "Echo" collection of art/echo/echo_model.blend (as saved: it changes and
saves nothing) from the front, the side, three quarters and the game's tilted view, in
the rest pose and on frame 1 of her "Idle", plus close views of the face and the hand,
under a plain studio light. Pictures are JPEGs named <state>_<view>.jpg.

    blender --background art/echo/echo_model.blend --python tools/blender/render_echo_views.py -- <folder>

Only the hand, from above, the side and below (rest + Idle frame 1); --sheet on two such
folders makes sheet_hands.jpg:

    blender --background art/echo/echo_model.blend --python tools/blender/render_echo_views.py -- --hands <folder>

The shoulders (rest, arms down / up / forward, Idle frame 1; front, three-quarter and
back); --sheet on two such folders makes sheet_shoulders_<view>.jpg:

    blender --background art/echo/echo_model.blend --python tools/blender/render_echo_views.py -- --shoulders <folder>

A before / after sheet of two such folders (top row = before, bottom row = after, one
sheet per state, plus the close views, and the in-game pictures when both folders have a
"game" folder made by tools/character_test.tscn "-- pictures <folder>/game refine"):

    blender --background --python tools/blender/render_echo_views.py -- --sheet <before> <after> <folder>
"""

import math
import os
import sys

import bpy
import numpy
from mathutils import Matrix, Vector

ACTION_NAME = "Idle"
IDLE_FRAME = 1
STATES = ("rest", "idle")
# view: (direction from the target to the camera, target, orthographic size)
VIEWS = {
    "front": (Vector((0.0, -1.0, 0.0)), Vector((0.0, 0.0, 0.58)), 1.55),
    "side": (Vector((1.0, 0.0, 0.0)), Vector((0.08, 0.0, 0.58)), 1.55),
    "three_quarter": (Vector((0.7, -1.0, 0.18)), Vector((0.0, 0.0, 0.58)), 1.55),
    "game": (Vector((-0.707, -0.707, 1.0)), Vector((0.0, 0.0, 0.62)), 1.45),
}
# close views: (bone the target follows, offset from its head, direction, size)
CLOSE_VIEWS = {
    "face": ("Head", Vector((0.0, -0.02, 0.07)), Vector((0.0, -1.0, 0.05)), 0.30),
    "face_side": ("Head", Vector((0.0, -0.02, 0.07)), Vector((1.0, -0.15, 0.05)), 0.30),
    "hand_top": ("Hand.L", Vector((0.03, -0.02, 0.0)), Vector((0.0, -0.15, 1.0)), 0.16),
    "hand_front": ("Hand.L", Vector((0.03, -0.02, 0.0)), Vector((0.15, -1.0, 0.25)), 0.16),
}
# hand close-ups ("--hands"): from above, from the side and from below (the palm)
HAND_VIEWS = {
    "hand_top": CLOSE_VIEWS["hand_top"],
    "hand_side": CLOSE_VIEWS["hand_front"],
    "hand_palm": ("Hand.L", Vector((0.03, -0.02, 0.0)), Vector((0.0, -0.15, -1.0)), 0.16),
}
# shoulder close-ups ("--shoulders"): views of the chest and both shoulders
SHOULDER_TARGET = Vector((0.0055, -0.05, 0.70))
SHOULDER_VIEWS = {
    "front": (Vector((0.0, -1.0, 0.08)), 0.36),
    "three_quarter": (Vector((0.8, -1.0, 0.3)), 0.36),
    "back": (Vector((0.0, 1.0, 0.08)), 0.36),
}
# poses: bone -> turns (axis in the armature space, degrees), the .R side mirrored;
# "idle" = frame 1 of the Idle
SHOULDER_POSES = {
    "rest": {},
    "arms_down": {"UpperArm": [((0.0, 1.0, 0.0), 70.0)], "LowerArm": [((0.0, 0.0, 1.0), 10.0)]},
    "arms_up": {"UpperArm": [((0.0, 1.0, 0.0), -60.0)]},
    "arms_forward": {"UpperArm": [((0.0, 0.0, 1.0), -80.0)]},
    "idle": None,
}
PICTURE_SIZE = (600, 900)
CLOSE_SIZE = (600, 600)
CAMERA_DISTANCE = 5.0
BACKGROUND = (0.26, 0.28, 0.32)
PICTURE_QUALITY = 90
SHEET_HEIGHT = 450
GAME_FOLDER = "game"
GAME_MOVES = ("1_still", "2_moving_toward", "3_moving_side")
SHEET_GAP = 6
SHEET_GAP_COLOR = (0.08, 0.08, 0.1)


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
    scene = bpy.context.scene
    for engine in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = engine
            break
        except TypeError:
            continue
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.quality = PICTURE_QUALITY
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("ViewsStudio")
    world.color = BACKGROUND
    scene.world = world
    camera = bpy.data.objects.new("ViewsCamera", bpy.data.cameras.new("ViewsCamera"))
    camera.data.type = "ORTHO"
    camera.data.clip_end = 20.0
    scene.collection.objects.link(camera)
    scene.camera = camera
    middle = Vector((0.0, 0.0, 0.58))
    for name, direction, energy in (("key", Vector((-0.8, -1.0, 0.9)), 320.0),
                                    ("fill", Vector((1.0, -0.6, 0.2)), 110.0),
                                    ("rim", Vector((0.2, 1.0, 0.6)), 220.0)):
        light = bpy.data.lights.new("Views" + name, "AREA")
        light.energy = energy
        light.size = 2.0
        item = bpy.data.objects.new("Views" + name, light)
        item.matrix_world = look_at(middle + direction.normalized() * 2.5, middle)
        scene.collection.objects.link(item)
    return camera


def only_echo():
    """Hides everything outside the Echo collection (references, sources)."""
    echo = bpy.data.collections["Echo"]
    keep = set(echo.all_objects)
    for item in bpy.data.objects:
        if item.type in ("MESH", "CURVE", "EMPTY") and item not in keep:
            item.hide_render = True


def set_state(rig, state):
    scene = bpy.context.scene
    if state == "rest":
        rig.data.pose_position = "REST"
    else:
        rig.data.pose_position = "POSE"
        action = bpy.data.actions.get(ACTION_NAME)
        if action is None:
            raise SystemExit("render_echo_views: no action \"%s\"" % ACTION_NAME)
        rig.animation_data_create()
        rig.animation_data.action = action
        scene.frame_set(IDLE_FRAME)
    bpy.context.view_layer.update()


def shoot(camera, folder, name, direction, target, size, resolution):
    scene = bpy.context.scene
    scene.render.resolution_x, scene.render.resolution_y = resolution
    camera.data.ortho_scale = size
    camera.matrix_world = look_at(target + direction.normalized() * CAMERA_DISTANCE, target)
    scene.render.filepath = os.path.join(folder, name + ".jpg")
    bpy.ops.render.render(write_still=True)
    print("  " + scene.render.filepath)


def render(folder):
    os.makedirs(folder, exist_ok=True)
    only_echo()
    camera = studio()
    rig = bpy.data.objects["EchoRig"]
    for state in STATES:
        set_state(rig, state)
        for view, (direction, target, size) in VIEWS.items():
            shoot(camera, folder, "%s_%s" % (state, view), direction, target, size, PICTURE_SIZE)
        for view, (bone_name, offset, direction, size) in CLOSE_VIEWS.items():
            bone = rig.pose.bones[bone_name]
            target = rig.matrix_world @ bone.head + offset
            shoot(camera, folder, "%s_%s" % (state, view), direction, target, size, CLOSE_SIZE)


def render_hands(folder):
    os.makedirs(folder, exist_ok=True)
    only_echo()
    camera = studio()
    rig = bpy.data.objects["EchoRig"]
    for state in STATES:
        set_state(rig, state)
        for view, (bone_name, offset, direction, size) in HAND_VIEWS.items():
            bone = rig.pose.bones[bone_name]
            target = rig.matrix_world @ bone.head + offset
            shoot(camera, folder, "%s_%s" % (state, view), direction, target, size, CLOSE_SIZE)


def turn_bone(rig, name, axis, degrees):
    """Turns a pose bone about an axis of the armature space (its head stays)."""
    bpy.context.view_layer.update()
    bone = rig.pose.bones[name]
    matrix = bone.matrix.copy()
    head = matrix.translation.copy()
    turned = Matrix.Rotation(math.radians(degrees), 4, Vector(axis))
    matrix = turned @ matrix
    matrix.translation = head
    bone.matrix = matrix
    bpy.context.view_layer.update()


def set_shoulder_pose(rig, pose):
    scene = bpy.context.scene
    if pose == "idle":
        set_state(rig, "idle")
        return
    if rig.animation_data:
        rig.animation_data.action = None
    rig.data.pose_position = "POSE"
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    for name, turns in SHOULDER_POSES[pose].items():
        for suffix, sign in ((".L", 1.0), (".R", -1.0)):
            for axis, degrees in turns:
                # mirrored across x: the axis with its x flipped, the other way round
                if sign > 0:
                    turn_bone(rig, name + suffix, axis, degrees)
                else:
                    turn_bone(rig, name + suffix, (-axis[0], axis[1], axis[2]), -degrees)
    bpy.context.view_layer.update()


def render_shoulders(folder):
    os.makedirs(folder, exist_ok=True)
    only_echo()
    camera = studio()
    rig = bpy.data.objects["EchoRig"]
    for pose in SHOULDER_POSES:
        set_shoulder_pose(rig, "idle" if pose == "idle" else pose)
        for view, (direction, size) in SHOULDER_VIEWS.items():
            target = SHOULDER_TARGET + (Vector((0.0, 0.0, 0.03)) if pose == "idle" else Vector())
            shoot(camera, folder, "%s_%s" % (pose, view), direction, target, size, CLOSE_SIZE)


def load(path):
    image = bpy.data.images.load(path)
    width, height = image.size
    pixels = numpy.array(image.pixels[:], dtype=numpy.float32).reshape(height, width, 4)
    bpy.data.images.remove(image)
    return pixels[::-1, :, :3]


def resized(pixels, height):
    old_height, old_width = pixels.shape[:2]
    width = max(1, int(round(old_width * height / float(old_height))))
    rows = (numpy.arange(height) * old_height // height).clip(0, old_height - 1)
    columns = (numpy.arange(width) * old_width // width).clip(0, old_width - 1)
    return pixels[rows][:, columns]


def save(pixels, path):
    height, width = pixels.shape[:2]
    image = bpy.data.images.new("sheet", width, height, alpha=False)
    rgba = numpy.ones((height, width, 4), dtype=numpy.float32)
    rgba[:, :, :3] = pixels[::-1]
    image.pixels.foreach_set(rgba.ravel())
    image.filepath_raw = path
    image.file_format = "JPEG"
    try:
        image.save(quality=PICTURE_QUALITY)
    except TypeError:
        image.save()
    bpy.data.images.remove(image)
    print("  " + path)


def row_of(folder, names, height):
    parts = []
    for name in names:
        path = os.path.join(folder, name + ".jpg")
        if os.path.exists(path):
            parts.append(resized(load(path), height))
            gap = numpy.empty((height, SHEET_GAP, 3), dtype=numpy.float32)
            gap[:] = SHEET_GAP_COLOR
            parts.append(gap)
    return numpy.concatenate(parts[:-1], axis=1)


def sheet(before, after, folder):
    os.makedirs(folder, exist_ok=True)
    groups = {"sheet_%s" % state: ["%s_%s" % (state, view) for view in VIEWS] for state in STATES}
    groups["sheet_close"] = ["idle_%s" % view for view in CLOSE_VIEWS]
    for view in SHOULDER_VIEWS:
        groups["sheet_shoulders_%s" % view] = ["%s_%s" % (pose, view) for pose in SHOULDER_POSES]
    groups["sheet_hands"] = ["%s_%s" % (state, view) for state in STATES for view in HAND_VIEWS]
    # the real game camera in the game darkness (tools/character_test.tscn
    # "-- pictures <folder>/game refine"), when both folders have them
    if os.path.isdir(os.path.join(before, GAME_FOLDER)) and os.path.isdir(os.path.join(after, GAME_FOLDER)):
        for view in ("close", "game"):
            groups["sheet_game_%s" % view] = [os.path.join(GAME_FOLDER, "refine_%s_%s" % (view, move)) for move in GAME_MOVES]
    for name, names in groups.items():
        if not all(os.path.exists(os.path.join(folder_, n + ".jpg")) for folder_ in (before, after) for n in names):
            continue  # a set one of the folders does not have
        top = row_of(before, names, SHEET_HEIGHT)
        bottom = row_of(after, names, SHEET_HEIGHT)
        width = max(top.shape[1], bottom.shape[1])
        gap = numpy.empty((SHEET_GAP, width, 3), dtype=numpy.float32)
        gap[:] = SHEET_GAP_COLOR
        rows = []
        for row in (top, bottom):
            padded = numpy.empty((row.shape[0], width, 3), dtype=numpy.float32)
            padded[:] = SHEET_GAP_COLOR
            padded[:, :row.shape[1]] = row
            rows.append(padded)
        save(numpy.concatenate([rows[0], gap, rows[1]], axis=0), os.path.join(folder, name + ".jpg"))


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if not arguments:
        raise SystemExit("render_echo_views: give an output folder (or --sheet <before> <after> <folder>)")
    if arguments[0] == "--shoulders":
        render_shoulders(os.path.abspath(arguments[1]))
        return
    if arguments[0] == "--hands":
        render_hands(os.path.abspath(arguments[1]))
        return
    if arguments[0] == "--sheet":
        sheet(*[os.path.abspath(path) for path in arguments[1:4]])
        return
    render(os.path.abspath(arguments[0]))


main()
