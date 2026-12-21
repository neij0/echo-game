"""Review pictures of the hand-made Echo's applied face (pictures only: it never
saves the model). Made for the gameplay face polish (2026-12-21), so that a
change to the shape and a change to the light can be told apart: every view is
rendered with the ORIGINAL review studio (make_echo_idle.studio, the camera,
light, exposure and framing of every earlier face picture) and, separately,
with a SOFT review studio (a softer key, a soft fill on her right side, less
contrast). The game's own lights are not touched (they live in Godot).

The set (rest pose unless said; the cameras follow the Head bone):
  front, 34_left, 34_right, profile_left, profile_right, rear34_left,
  rear34_right, back; expr_<neutral|smile|sad|open>_<front|34|profile_left|
  profile_right>; close_<front|34|profile> (nose, mouth and chin);
  neck_<idle1|idle40|swim10|swim30>_<side|below>; and sheets of them.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/review_echo_face.py
      -- --pictures <folder> [--light original|soft|both]
         (<folder>/<light>/*.jpg + <folder>/<light>/sheet_*.jpg)
         [--only <view,view>]  (just those views, no expressions, neck or sheets)
  blender --background --python tools/blender/review_echo_face.py
      -- --compare <before folder> <after folder> <out folder> [--title-before T] [--title-after T]
         (before | after, picture by picture, for every name in both, and
          before / after sheets)

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
"""

import os
import sys

import bpy
import numpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apply_echo_face as face_pass  # noqa: E402  (helpers; nothing runs)

eyes = face_pass.eyes
face = face_pass.face
idle = face.idle

# ------------------------------------------------------------------- views
# name -> (aim point: x from the mirror plane, y, z (rest pose); direction to
# the camera; ortho scale (m); size (px))
HEAD = (0.0, -0.050, 0.835)
FACE = (0.0, -0.090, 0.850)
CLOSE = (0.0, -0.105, 0.808)
VIEWS = {
    "front": (FACE, (0.0, -1.0, 0.0), 0.19, (800, 800)),
    "34_left": (FACE, (0.62, -1.0, 0.08), 0.19, (800, 800)),
    "34_right": (FACE, (-0.62, -1.0, 0.08), 0.19, (800, 800)),
    "profile_left": (HEAD, (1.0, 0.0, 0.0), 0.19, (800, 800)),
    "profile_right": (HEAD, (-1.0, 0.0, 0.0), 0.19, (800, 800)),
    "rear34_left": (HEAD, (0.8, 0.8, 0.12), 0.19, (800, 800)),
    "rear34_right": (HEAD, (-0.8, 0.8, 0.12), 0.19, (800, 800)),
    "back": (HEAD, (0.0, 1.0, 0.10), 0.19, (800, 800)),
    "close_front": (CLOSE, (0.0, -1.0, 0.0), 0.075, (700, 700)),
    "close_34": (CLOSE, (-0.62, -1.0, 0.08), 0.075, (700, 700)),
    "close_profile": (CLOSE, (-1.0, 0.0, 0.0), 0.075, (700, 700)),
}
EXPRESSIONS = ("neutral", "smile", "sad", "open")
EXPRESSION_VIEWS = {
    "front": (FACE, (0.0, -1.0, 0.0), 0.15, (600, 600)),
    "34": (FACE, (-0.62, -1.0, 0.08), 0.15, (600, 600)),
    "profile_left": (FACE, (1.0, 0.0, 0.0), 0.15, (600, 600)),
    "profile_right": (FACE, (-1.0, 0.0, 0.0), 0.15, (600, 600)),
}
# the neck in the Idle and the Swim (as apply_echo_face.neck_pictures)
NECK_POSES = face_pass.NECK_POSES
NECK_VIEWS = face_pass.NECK_VIEWS

# ----------------------------------------------------- the soft review studio
# Review pictures only (not the game's light): the original key softer and a
# little weaker (fewer blown highlights), a soft fill on her right side (the
# side the key lights, whose underside it left dark), the left fill and the
# rim a little weaker, and the AgX base look instead of "Punchy" (less
# contrast, but no ambient: the shadows still show the curvature).
SOFT_LIGHTS = {
    # name: (direction from the model, energy W, size m)
    "key": ((-0.8, -1.0, 0.9), 230.0, 3.2),
    "fill": ((1.0, -0.6, 0.2), 90.0, 2.5),
    "rim": ((0.2, 1.0, 0.6), 150.0, 2.0),
    "fill_right": ((-1.0, -0.35, -0.25), 70.0, 3.0),
}
SOFT_LOOK = "AgX - Base Contrast"
SOFT_EXPOSURE = 0.0
LIGHT_MIDDLE = Vector((0.0, 0.0, 0.58))
LIGHT_DISTANCE = 2.5


class SoftStudio(face.Studio):
    """The original studio with the soft review lights."""

    def __init__(self):
        super().__init__()
        scene = bpy.context.scene
        by_name = {light.name.replace("Idle", ""): light for light in self.lights}
        for name, (direction, energy, size) in SOFT_LIGHTS.items():
            item = by_name.get(name)
            if item is None:
                data = bpy.data.lights.new("Idle" + name, "AREA")
                item = bpy.data.objects.new("Idle" + name, data)
                scene.collection.objects.link(item)
                self.lights.append(item)
            item.data.energy = energy
            item.data.size = size
            item.matrix_world = idle.look_at(LIGHT_MIDDLE + Vector(direction).normalized() * LIGHT_DISTANCE,
                                             LIGHT_MIDDLE)

    def mode(self, game, head_matrix):
        super().mode(game, head_matrix)
        if not game:
            scene = bpy.context.scene
            scene.view_settings.exposure = SOFT_EXPOSURE
            try:
                scene.view_settings.look = SOFT_LOOK
            except TypeError:
                pass


# ----------------------------------------------------------------- shooting
def head_frame(rig):
    bone = rig.pose.bones["Head"]
    return rig.matrix_world @ bone.matrix @ bone.bone.matrix_local.inverted()


def shoot(studio, folder, name, rig, cube, view):
    aim, direction, scale, size = view
    head = head_frame(rig)
    point = head @ Vector((cube.matrix_world.translation.x + aim[0], aim[1], aim[2]))
    turned = head.to_3x3() @ Vector(direction)
    path = os.path.join(folder, name + ".jpg")
    studio.shoot(path, point, turned, scale, size)
    return path


def set_expression(mouth, name):
    for key in mouth.data.shape_keys.key_blocks[1:]:
        key.value = 1.0 if key.name == name else 0.0


def render_light(studio, folder, only=()):
    """Every picture of the set (only: just these VIEWS, no sheets)."""
    rig = bpy.data.objects["EchoRig"]
    cube = bpy.data.objects["Cube"]
    mouth = bpy.data.objects.get(face_pass.MOUTH_NAME)
    scene = bpy.context.scene
    os.makedirs(folder, exist_ok=True)
    action = face.rig_to_rest(rig)
    studio.mode(False, rig.matrix_world)
    files = {}
    if mouth is not None:
        set_expression(mouth, "neutral")
    for name, view in VIEWS.items():
        if not only or name in only:
            files[name] = shoot(studio, folder, name, rig, cube, view)
    if only:
        rig.animation_data.action = action
        return files
    if mouth is not None:
        for expression in EXPRESSIONS:
            set_expression(mouth, expression)
            for view_name, view in EXPRESSION_VIEWS.items():
                name = "expr_%s_%s" % (expression, view_name)
                files[name] = shoot(studio, folder, name, rig, cube, view)
        set_expression(mouth, "neutral")
    for pose, number in NECK_POSES:
        if bpy.data.actions.get(pose) is None:
            continue
        rig.animation_data.action = bpy.data.actions[pose]
        scene.frame_set(number)
        bpy.context.view_layer.update()
        for view_name, direction in NECK_VIEWS.items():
            target, turned = face_pass.head_view(rig, cube, face_pass.NECK_TARGET, direction)
            name = "neck_%s%d_%s" % (pose.lower(), number, view_name)
            path = os.path.join(folder, name + ".jpg")
            studio.shoot(path, target, turned, face_pass.NECK_SCALE, face_pass.NECK_SIZE)
            files[name] = path
    rig.animation_data.action = action
    scene.frame_set(eyes.FRAME)
    bpy.context.view_layer.update()
    sheets(studio, folder, files)
    return files


# ------------------------------------------------------------------- sheets
SHEETS = {
    "turnaround": ("front", "34_left", "34_right", "profile_left", "profile_right", "rear34_left",
                   "rear34_right", "back"),
    "close": ("close_front", "close_34", "close_profile"),
    "neck": tuple("neck_%s%d_%s" % (p.lower(), n, v) for p, n in NECK_POSES for v in NECK_VIEWS),
}
TILE = 360


def tile(path, height):
    return eyes.tile_of(path, height)


def labelled(studio, title, pixels):
    label = face.label_pixels(title, pixels.shape[1], eyes.HEADER, 24.0, studio)
    return numpy.concatenate([label, pixels[..., :4]], axis=0)


def grid(studio, rows, path):
    """rows: list of lists of (title, pixels)."""
    lines = []
    for row in rows:
        cells = [labelled(studio, title, pixels) for title, pixels in row]
        tall = max(cell.shape[0] for cell in cells)
        joined = []
        for cell in cells:
            if cell.shape[0] < tall:
                cell = numpy.concatenate([cell, numpy.zeros((tall - cell.shape[0],) + cell.shape[1:],
                                                            dtype=numpy.float32)], axis=0)
            joined.extend([cell, numpy.zeros((tall, face_pass.GAP, 4), dtype=numpy.float32)])
        lines.append(numpy.concatenate(joined[:-1], axis=1))
    wide = max(line.shape[1] for line in lines)
    padded = []
    for line in lines:
        if line.shape[1] < wide:
            line = numpy.concatenate([line, numpy.zeros((line.shape[0], wide - line.shape[1], 4),
                                                        dtype=numpy.float32)], axis=1)
        padded.extend([line, numpy.zeros((face_pass.GAP, wide, 4), dtype=numpy.float32)])
    picture = numpy.concatenate(padded[:-1], axis=0)
    picture[..., 3] = 1.0
    face.write_image(path, picture)
    print("  sheet: %s" % path)


def sheets(studio, folder, files):
    for sheet, names in SHEETS.items():
        present = [n for n in names if n in files]
        if not present:
            continue
        per_row = 4
        rows = [[(n, tile(files[n], TILE)) for n in present[i:i + per_row]]
                for i in range(0, len(present), per_row)]
        grid(studio, rows, os.path.join(folder, "sheet_%s.jpg" % sheet))
    expressions = [[("%s, %s" % (e, v), tile(files["expr_%s_%s" % (e, v)], 300)) for v in EXPRESSION_VIEWS]
                   for e in EXPRESSIONS if "expr_%s_front" % e in files]
    if expressions:
        grid(studio, expressions, os.path.join(folder, "sheet_expressions.jpg"))


def compare(before, after, out, title_before, title_after):
    """before | after for every picture in both folders, and sheets."""
    os.makedirs(out, exist_ok=True)
    studio = face.Studio()
    names = sorted(os.path.splitext(n)[0] for n in os.listdir(before)
                   if n.endswith(".jpg") and not n.startswith("sheet_")
                   and os.path.exists(os.path.join(after, n)))
    for name in names:
        a = os.path.join(before, name + ".jpg")
        b = os.path.join(after, name + ".jpg")
        height = face.read_image(a).shape[0]
        grid(studio, [[("%s: %s" % (title_before, name), tile(a, height)),
                       ("%s: %s" % (title_after, name), tile(b, height))]],
             os.path.join(out, "%s.jpg" % name))
    for sheet, wanted in (("turnaround", SHEETS["turnaround"]), ("close", SHEETS["close"]),
                          ("neck", SHEETS["neck"]),
                          ("expressions", tuple("expr_%s_%s" % (e, v) for e in EXPRESSIONS
                                                for v in EXPRESSION_VIEWS))):
        present = [n for n in wanted if n in names]
        if not present:
            continue
        lines = []
        for i in range(0, len(present), 4):
            chunk = present[i:i + 4]
            lines.append([("%s %s" % (title_before, n), tile(os.path.join(before, n + ".jpg"), 280)) for n in chunk])
            lines.append([("%s %s" % (title_after, n), tile(os.path.join(after, n + ".jpg"), 280)) for n in chunk])
        grid(studio, lines, os.path.join(out, "sheet_%s.jpg" % sheet))
    print("REVIEW: compared %d pictures -> %s" % (len(names), out))


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []

    def option(name, default=""):
        return arguments[arguments.index(name) + 1] if name in arguments else default

    if "--compare" in arguments:
        at = arguments.index("--compare")
        before, after, out = (os.path.abspath(p) for p in arguments[at + 1:at + 4])
        compare(before, after, out, option("--title-before", "before"), option("--title-after", "after"))
        return
    folder = os.path.abspath(option("--pictures"))
    if not folder:
        raise SystemExit("REVIEW: --pictures <folder> or --compare <before> <after> <out>")
    light = option("--light", "both")
    only = tuple(n for n in option("--only").split(",") if n)
    if light in ("original", "both"):
        render_light(face.Studio(), os.path.join(folder, "original"), only)
    if light in ("soft", "both"):
        # a fresh studio: the original's lights are changed in place
        for item in [o for o in bpy.context.scene.objects if o.name.startswith(("Idle", "FaceLightGame"))]:
            bpy.data.objects.remove(item)
        render_light(SoftStudio(), os.path.join(folder, "soft"), only)
    print("REVIEW: pictures done, nothing saved")


if __name__ == "__main__":
    main()
