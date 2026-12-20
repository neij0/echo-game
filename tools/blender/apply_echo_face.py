"""Applies the picked face to the hand-made Echo: the B+ eyes and option B's mouth.

The user picked face option B "Soft" (2026-12-17) and its eye variant B+
(2026-12-20), softened as asked: a rounder eye with the top edge near level, a
smooth outer flick, a thin liner only at the outer top, the iris in her own
colours (deep teal at the top, glowing cyan at the bottom). Every number of
the eyes and the mouth is in make_echo_eye_variants.py (EYE_OUTLINE, the
colours, VARIANTS["Bplus"]) and make_echo_face_options.py (the mouth): this
script only builds them into the model, with the same code that made the
pictures.

What it changes in art/echo/echo_model.blend (run once; it refuses a file
that already had it: scene property "echo_face_pass"; the file before it is
saved first to BACKUP):
- "Eyes": both eyes' decal, one object, one material ("Eyes"), one packed
  texture ("EchoEyes", 2048 x 1024, her right eye in its left half). The
  skin's own faces round each eye at the game's subdivision, with the skin's
  bone weights and Armature, lifted DECAL_OFFSET off the skin ("Lift", the
  export and the viewport); renders lay it onto the finer render skin
  ("RenderSubdivision" + "RenderOnSkin", render only). The eye's outline is
  the texture's alpha.
- "Mouth": option B's mouth strip, centred on the body's mirror plane, bound
  to the rig with the skin's weights, shape keys neutral (a gentle smile) /
  smile / open / sad; material "Mouth".
- the old "Eye" moves to the excluded collection "Echo sources (not
  exported)" (kept, never exported).

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/apply_echo_face.py
  ... -- --pictures docs/echo_face/final   (on the applied model, saves nothing:
         face front and 3/4, the four expressions, the close-up, the full body,
         and before_after_eye.jpg: the B+ close-up the user picked beside the
         softened one)
"""

import os
import sys

import bpy
import numpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_eye_variants as eyes  # noqa: E402  (helpers; nothing runs)

face = eyes.face
ROOT = face.ROOT
PASS_PROPERTY = "echo_face_pass"
BACKUP = os.path.join("art", "echo", "backup", "echo_model_before_eyes.blend")
VARIANT = "Bplus"
EYES_NAME = "Eyes"
EYES_IMAGE = "EchoEyes"
MOUTH_NAME = "Mouth"
COLLECTION = "Echo"
SOURCES = "Echo sources (not exported)"
# The close-up the user picked from (make_echo_eye_variants.py, cb30c12).
BEFORE_CLOSE = os.path.join("docs", "echo_face", "eyes", "Bplus_close.jpg")
GAP = 12


def sources_collection():
    collection = bpy.data.collections.get(SOURCES)
    if collection is None:
        raise SystemExit("FACE: the collection '%s' is missing" % SOURCES)
    return collection


def apply_face():
    scene = bpy.context.scene
    if scene.get(PASS_PROPERTY):
        raise SystemExit("FACE: this file already has the face (scene property %s)" % PASS_PROPERTY)
    rig = bpy.data.objects.get("EchoRig")
    eye = bpy.data.objects.get("Eye")
    cube = bpy.data.objects.get("Cube")
    echo = bpy.data.collections.get(COLLECTION)
    if rig is None or eye is None or cube is None or echo is None:
        raise SystemExit("FACE: EchoRig, Eye, Cube and the Echo collection are needed")
    if bpy.data.objects.get(EYES_NAME) or bpy.data.objects.get(MOUTH_NAME):
        raise SystemExit("FACE: '%s' or '%s' already exists" % (EYES_NAME, MOUTH_NAME))
    sources = sources_collection()
    backup = os.path.join(ROOT, BACKUP)
    os.makedirs(os.path.dirname(backup), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=backup, copy=True)
    print("  backup: %s" % BACKUP)

    before = face.model_triangles()
    action = face.rig_to_rest(rig)
    frame = scene.frame_current
    head_tree = face.surface_tree(cube)
    frames = eyes.Frames(rig, cube, head_tree)
    weights_of = face.skin_weights(cube)
    eye_bottom, chin = eyes.face_landmarks(eye, head_tree, frames.middle_x())
    mouth_z = eye_bottom - face.MOUTH_SHARE * (eye_bottom - chin)

    mouth = eyes.build_mouth(eyes.MOUTH, frames.middle_x(), mouth_z, head_tree, echo, rig, weights_of)
    mouth.name = MOUTH_NAME
    mouth.data.name = MOUTH_NAME
    mouth.data.materials[0].name = MOUTH_NAME
    colour = eyes.paint(eyes.VARIANTS[VARIANT])
    material = eyes.eye_material(EYES_NAME, colour, EYES_IMAGE)
    decal = eyes.build_decal(EYES_NAME, cube, rig, frames, echo, material)

    # The old Eye: kept, never exported.
    for collection in list(eye.users_collection):
        collection.objects.unlink(eye)
    sources.objects.link(eye)

    rig.animation_data.action = action
    scene.frame_set(frame)
    scene[PASS_PROPERTY] = True
    bpy.context.view_layer.update()
    after = face.model_triangles()
    print("  Eyes %d triangles, Mouth %d (shape keys %s); the model %d -> %d triangles"
          % (face.triangles(decal), face.triangles(mouth),
             ", ".join(key.name for key in mouth.data.shape_keys.key_blocks), before, after))
    bpy.ops.wm.save_mainfile()
    print("FACE: applied, saved %s" % bpy.data.filepath)


def pictures(folder):
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    mouth = bpy.data.objects.get(MOUTH_NAME)
    if not bpy.context.scene.get(PASS_PROPERTY) or mouth is None or rig is None:
        raise SystemExit("FACE: pictures need the applied model")
    os.makedirs(folder, exist_ok=True)
    action = face.rig_to_rest(rig)
    frames = eyes.Frames(rig, cube, face.surface_tree(cube))
    rig.animation_data.action = action
    bpy.context.scene.frame_set(eyes.FRAME)
    bpy.context.view_layer.update()
    studio = face.Studio()
    files = eyes.render_variant(studio, "final", folder, rig, mouth, frames)
    for path in files.values():
        print("  %s" % path)
    eyes.paint_preview(folder, "final", eyes.paint(eyes.VARIANTS[VARIANT]))
    before_after(studio, folder, files["close"])
    print("FACE: pictures done, nothing saved")


def before_after(studio, folder, after_path):
    tall = eyes.CLOSE_SIZE[1]
    columns = []
    for title, path in (("before: B+ as picked", os.path.join(ROOT, BEFORE_CLOSE)),
                        ("after: softer, teal / cyan", after_path)):
        panel = eyes.tile_of(path, tall)
        label = face.label_pixels(title, panel.shape[1], eyes.HEADER, 28.0, studio)
        columns.append(numpy.concatenate([label, panel], axis=0))
    gap = numpy.zeros((columns[0].shape[0], GAP, 4), dtype=numpy.float32)
    sheet = numpy.concatenate([columns[0], gap, columns[1]], axis=1)
    sheet[..., 3] = 1.0
    path = os.path.join(folder, "before_after_eye.jpg")
    face.write_image(path, sheet)
    print("  before / after: %s" % path)


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    print("FACE %s" % bpy.data.filepath)
    if "--pictures" in arguments:
        pictures(os.path.abspath(os.path.join(ROOT, arguments[arguments.index("--pictures") + 1])))
    else:
        apply_face()


if __name__ == "__main__":
    main()
