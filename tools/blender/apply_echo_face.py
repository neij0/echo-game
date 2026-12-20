"""Applies the picked face to the hand-made Echo: the wide eyes and option B's mouth.

History. The user picked face option B "Soft" (2026-12-17), then its eye
variant B+ (2026-12-20), softened. On the model the B+ eyes read tall, narrow
and close-set, so with the pupils in the middle she looked cross-eyed; the
user then asked (2026-12-20) for eyes with the proportions of their reference
picture (proportions and style only: nothing of it is copied or traced):
- wide almond / rounded eyes, about 1.3-1.5 times as wide as tall, big and soft,
  a little farther apart;
- both pupils centred and parallel, looking straight ahead (the iris is placed
  so that it sits in the middle of the eye seen from the front: the head's
  curvature is measured, see gaze_iris_a);
- a small white sclera showing at the inner and outer corners, NO thin outline
  round it (a soft shade inside the lower edge instead);
- a dark navy upper liner with a small soft outer flick, the top edge a gentle
  arch (no slant towards the nose);
- the iris painting kept: deep teal at the top to glowing cyan at the bottom,
  radial streaks, a dark pupil, two highlights;
- no nose, no brows, no blush; option B's mouth with its four shape keys.
The design numbers are below (OUTLINE, IRIS_*, LINER_*, FLICK, SCLERA*); the
helpers (the decal, the iris paint, the mouth, the pictures) are those of
make_echo_eye_variants.py and make_echo_face_options.py.

What it builds (cleanly re-runnable: it always starts from BACKUP, the model
before any face, which it never writes once it exists, and saves the result
as MODEL):
- "Eyes": both eyes' decal, one object, one material ("Eyes"), two packed
  textures: "EchoEyes" (TEXTURE, 1024 x 512, her right eye in its left half:
  the colour, lit share baked in, alpha = the outline) and "EchoEyesGlow"
  (GLOW_TEXTURE, 512 x 256, RGB: the glow; the iris only, a faint touch on the
  highlights; pupil, liner and sclera do not glow). The skin's own faces round
  each eye at the game's subdivision, with the skin's bone weights and
  Armature, lifted DECAL_OFFSET off the skin ("Lift", the export and the
  viewport); renders lay it onto the finer render skin ("RenderSubdivision" +
  "RenderOnSkin", render only).
- "Mouth": option B's mouth strip, centred on the body's mirror plane, bound
  to the rig with the skin's weights, shape keys neutral (a gentle smile) /
  smile / open / sad; material "Mouth".
- the old "Eye" moves to the excluded collection "Echo sources (not
  exported)" (kept, never exported).

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/apply_echo_face.py
      (opens BACKUP, builds the face, saves MODEL; on a model that never had a
       face it saves BACKUP first)
  ... -- --measure            (the design seen from the front: sizes, gap, the
                               iris against the eye's middle; saves nothing)
  ... -- --pictures docs/echo_face/final [--before <close-up jpg>]
         [--reference <png>]  (on the applied model, saves nothing: face front
         and 3/4, both temples, the four expressions, the close-up, the full
         body, the eye paint and glow; --before: before_after_eye.jpg with that
         close-up beside the new one; --reference: the close-ups beside the eye
         part of that picture (read only), written to REFERENCE_COMPARE in
         docs/ref/ only)

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
Design numbers are millimetres in her left eye's own frame (a = outwards,
away from the nose, b = up, from the eye's centre); the right eye is its mirror.
"""

import math
import os
import sys

import bpy
import numpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_eye_variants as eyes  # noqa: E402  (helpers; nothing runs)

face = eyes.face
ROOT = face.ROOT
PASS_PROPERTY = "echo_face_pass"
MODEL = os.path.join("art", "echo", "echo_model.blend")
BACKUP = os.path.join("art", "echo", "backup", "echo_model_before_eyes.blend")
EYES_NAME = "Eyes"
EYES_IMAGE = "EchoEyes"
GLOW_IMAGE = "EchoEyesGlow"
MOUTH_NAME = "Mouth"
COLLECTION = "Echo"
SOURCES = "Echo sources (not exported)"
REFERENCE_COMPARE = os.path.join("docs", "ref", "echo_eyes_vs_reference.jpg")
GAP = 12

# ------------------------------------------------------------------- the decal
# Square of skin (and texture) per eye, metres.
DECAL_EXTENT = 0.060
# The eye's centre: the Eye.L bone's head laid onto the skin, moved this far
# (a outwards, b up; metres).
EYE_CENTRE_SHIFT = (-0.0045, 0.0)
# A face of the skin counts when it lies this close to the eye's centre along
# its facing (the eye's outer corner reaches round the side of the head).
DECAL_DEPTH = 0.03
# The colour (RGBA) and the glow (RGB), one square per eye in each.
TEXTURE = (1024, 512)
GLOW_TEXTURE = (512, 256)

# ----------------------------------------------------------------- the outline
# Her left eye, (a, b) mm: a smooth closed curve (centripetal Catmull-Rom)
# from the outer corner over the top, down round the inner corner, along the
# bottom and back up. Wide and soft: a gentle arch on top (highest a little
# inside the middle: kind, never sloping down to the nose), a round inner
# corner, a fuller curve below, the outer corner a little higher and tighter
# (where the flick leaves).
OUTLINE = (
    (19.8, 6.0),
    (16.6, 10.0),
    (11.4, 12.6),
    (5.0, 13.6),
    (-1.6, 13.7),
    (-8.0, 12.4),
    (-13.6, 9.2),
    (-17.6, 4.6),
    (-19.2, -0.6),
    (-18.0, -6.0),
    (-14.4, -10.4),
    (-8.4, -13.2),
    (-1.0, -13.8),
    (6.4, -12.6),
    (12.6, -9.4),
    (17.2, -4.2),
    (19.4, 1.4),
)
INNER_CORNER = 8  # the outline point at the inner corner (the liner ends there)
EDGE_SOFT = eyes.EDGE_SOFT

# -------------------------------------------------------------------- the iris
# Radii (a, b) mm and the centre's height; its across position is measured
# (gaze_iris_a) so that the iris sits in the middle of the eye seen from the
# front. Its top goes under the liner, its bottom just under the lower edge.
IRIS_RADII = (12.2, 13.3)
IRIS_B = -0.6
# The pupil from the iris centre (a, b) mm, and its radii.
PUPIL_OFFSET = (0.0, 1.0)
PUPIL_RADII = (4.6, 5.9)
# Highlights: (offset from the pupil centre (screen across: + = the viewer's
# right on both eyes, up), radii, strength), mm.
HIGHLIGHTS = (((-3.4, 3.9), (2.9, 2.5), 1.0), ((3.8, -5.6), (1.25, 1.05), 0.9))
# A soft darker band inside the iris edge (a shade, not a line): from this
# share of the iris radius to its edge, this strong.
IRIS_EDGE = (0.80, 0.50)
IRIS_EDGE_COLOR = (0.000, 0.150, 0.220)

# ----------------------------------------------------------- liner and flick
LINER = eyes.LINER  # dark navy
# Upper liner along the top (from the outer corner to the inner corner):
# width inside / outside the edge (mm) at the outer top, full right to the
# outer corner (grown in over LINER_RAMP, an anti-aliased end), where the
# flick leaves; it keeps LINER_INNER_SHARE of its width at the inner end of its span and
# fades out over the last LINER_FADE share, before the inner corner.
LINER_WIDTH = (2.2, 0.55)
LINER_RAMP = 0.012
LINER_INNER_SHARE = 0.4
LINER_FADE = 0.30
# (shares just below the outer corner count from it backwards: negative)
CORNER_WRAP = 0.1
# The flick: a tapered curved stroke out of the outer corner, up and out:
# start (a, b), bend, tip, width at the start, mm (about the liner's).
FLICK = ((19.0, 6.9), (22.6, 8.0), (25.8, 10.4), 2.4)

# ------------------------------------------------------------------ the white
SCLERA = (0.880, 0.930, 0.990)
# The upper lid's shade on the white (and a little on the iris): depth below
# the upper edge (mm) and strength.
SCLERA_SHADE = (0.480, 0.590, 0.780)
LID_SHADE = (3.0, 0.75)
LID_SHADE_ON_IRIS = 0.45
# Inside the lower edge: a soft shade, never a line: width (mm), strength.
LOWER_SHADE_COLOR = (0.560, 0.660, 0.820)
LOWER_SHADE = (1.6, 0.55)

# ------------------------------------------------------------- light and glow
# Lit share (the base colour = the paint x this): the white, the liner and the
# highlights are lit like the skin; the iris less, it glows instead.
IRIS_LIT = 0.35
# The glow (the emission texture): the iris paint, the pupil left out; the
# highlights get this share of white (bright in the dark, no bloom).
HIGHLIGHT_GLOW = 0.35
# Emission strength (glTF: the emissive factor; Godot multiplies it by the
# glow energy of "Eyes" in echo_final.tscn).
EYE_GLOW = 0.9
EYE_ROUGHNESS = 0.55
EYE_SPECULAR = 0.04


# ------------------------------------------------------------------- design
def design(iris_a):
    """The iris paint's numbers for eyes.iris_paint."""
    pupil = (iris_a + PUPIL_OFFSET[0], IRIS_B + PUPIL_OFFSET[1])
    return {
        "iris_centre": (iris_a, IRIS_B),
        "iris_radii": IRIS_RADII,
        "pupil_centre": pupil,
        "pupil_radii": PUPIL_RADII,
        "highlights": HIGHLIGHTS,
    }


def polygon():
    return eyes.outline_polygon({"outline": tuple((a, b, False) for a, b in OUTLINE), "tip": None})


def inner_share(dense):
    """The share of the way round the outline (from the outer corner, over
    the top) at the inner corner."""
    closed = numpy.vstack([dense, dense[:1]])
    lengths = numpy.r_[0.0, numpy.cumsum(numpy.linalg.norm(numpy.diff(closed, axis=0), axis=1))]
    per = len(dense) // len(OUTLINE)
    return lengths[INNER_CORNER * per] / lengths[-1]


def trim_box():
    """The painted part of one eye (outline + liner + flick), metres, with the
    trim margin."""
    a = [p[0] for p in OUTLINE] + [p[0] for p in FLICK[:3]]
    b = [p[1] for p in OUTLINE] + [p[1] for p in FLICK[:3]]
    margin = eyes.DECAL_TRIM_MARGIN * 1000.0 + LINER_WIDTH[1]
    return (((min(a) - margin) / 1000.0, (min(b) - margin) / 1000.0),
            ((max(a) + margin) / 1000.0, (max(b) + margin) / 1000.0))


# ------------------------------------------------------- seen from the front
class Front:
    """Design points of her left eye laid on the skin and seen from the front
    (orthographic): x from the mirror plane, z, mm."""

    def __init__(self, frames, head_tree):
        self.frames = frames
        self.tree = head_tree

    def point(self, a, b):
        start = self.frames.world(a / 1000.0, b / 1000.0, False, 0.05)
        facing = self.frames.left[3]
        hit = self.tree.ray_cast(start, -facing, 0.2)
        if hit[0] is None:
            raise SystemExit("FACE: (%.1f, %.1f) mm is off the skin" % (a, b))
        return (hit[0].x - self.frames.middle_x()) * 1000.0, hit[0].z * 1000.0

    def outline(self):
        return [self.point(a, b) for a, b in polygon()[::6]]


def gaze_iris_a(front):
    """The iris's across position (mm) that puts its middle, seen from the
    front, on the middle of the eye seen from the front: both irises centred
    and parallel, looking straight ahead (the outer side of the eye turns
    away with the head, so the iris moves a little inwards in the design)."""
    xs = [x for x, _z in front.outline()]
    goal = 0.5 * (min(xs) + max(xs))

    def middle(ia):
        return 0.5 * (front.point(ia - IRIS_RADII[0], IRIS_B)[0] + front.point(ia + IRIS_RADII[0], IRIS_B)[0])
    lo, hi = -6.0, 6.0
    for _step in range(40):
        mid = 0.5 * (lo + hi)
        if middle(mid) < goal:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def report(front, iris_a):
    outline = front.outline()
    xs = [x for x, _z in outline]
    zs = [z for _x, z in outline]
    width, height = max(xs) - min(xs), max(zs) - min(zs)
    left = front.point(iris_a - IRIS_RADII[0], IRIS_B)[0]
    right = front.point(iris_a + IRIS_RADII[0], IRIS_B)[0]
    pupil = front.point(iris_a + PUPIL_OFFSET[0], IRIS_B + PUPIL_OFFSET[1])
    print("  seen from the front (mm): eye %.1f wide x %.1f tall (%.2f : 1), inner corner x %.1f,"
          " outer x %.1f; gap between the eyes %.1f"
          % (width, height, width / height, min(xs), max(xs), 2.0 * min(xs)))
    print("  iris: design a %.2f mm; seen from the front %.1f..%.1f, middle %.2f (eye middle %.2f);"
          " white inside %.1f, outside %.1f; pupil at x %.1f z %.1f"
          % (iris_a, left, right, 0.5 * (left + right), 0.5 * (min(xs) + max(xs)),
             left - min(xs), max(xs) - right, pupil[0], pupil[1]))
    return width / height


# -------------------------------------------------------------------- paint
def pixel_mm(size):
    width, height = size[0] // 2, size[1]
    rows, columns = numpy.mgrid[0:height, 0:width].astype(numpy.float64)
    a = ((columns + 0.5) / width - 0.5) * DECAL_EXTENT * 1000.0
    b = ((rows + 0.5) / height - 0.5) * DECAL_EXTENT * 1000.0
    return a, b


def paint_eye(iris_a, field, top_share, a, b, screen):
    """One eye's square: (colour RGBA with the lit share baked in, glow RGB,
    the plain paint RGBA for the preview)."""
    distance, share = field
    smooth = eyes.smoothstep
    inside = smooth(-EDGE_SOFT, EDGE_SOFT, distance)
    # share from the outer corner (0) over the top to the inner corner
    # (top_share), negative just below the outer corner
    share = numpy.where(share > 1.0 - CORNER_WRAP, share - 1.0, share)
    upper = (share >= 0.0) & (share <= top_share)
    lower = ~upper
    numbers = design(iris_a)
    iris, shine, iris_edge = eyes.iris_paint(numbers, a, b, screen)
    soft = EDGE_SOFT / min(IRIS_RADII)
    iris_cover = 1.0 - smooth(1.0 - soft, 1.0 + soft, iris_edge)
    pa, pb = numbers["pupil_centre"]
    pupil = 1.0 - smooth(0.75, 1.05, numpy.hypot((a - pa) / PUPIL_RADII[0], (b - pb) / PUPIL_RADII[1]))
    # the iris's soft dark edge (under the highlights)
    iris = eyes.mix(iris, IRIS_EDGE_COLOR, smooth(IRIS_EDGE[0], 1.0, iris_edge) * IRIS_EDGE[1] * (1.0 - shine))
    # the white, the lid's shade over it and over the iris
    lid = numpy.where(upper, 1.0 - smooth(0.0, LID_SHADE[0], distance), 0.0) * LID_SHADE[1]
    white = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
    white[:] = SCLERA
    white = eyes.mix(white, SCLERA_SHADE, lid)
    iris = eyes.mix(iris, numpy.asarray(eyes.IRIS_TOP) * 0.6, lid * LID_SHADE_ON_IRIS * (1.0 - shine))
    colour = eyes.mix(white, iris, iris_cover)
    # the soft shade inside the lower edge (no line)
    width, strength = LOWER_SHADE
    low = numpy.where(lower, 1.0 - smooth(0.0, width, distance), 0.0) * strength * (1.0 - shine)
    colour = eyes.mix(colour, LOWER_SHADE_COLOR, low * (1.0 - iris_cover) + low * 0.4 * iris_cover)
    # the upper liner: strongest at the outer top, thinner inwards, fading out
    # before the inner corner, and the flick
    along = numpy.clip(share / top_share, 0.0, 1.0)
    taper = numpy.where(upper, (1.0 - (1.0 - LINER_INNER_SHARE) * along) * (1.0 - smooth(1.0 - LINER_FADE, 1.0, along))
                        * smooth(0.0, LINER_RAMP, share), 0.0)
    w_in, w_out = LINER_WIDTH
    liner = (smooth(-w_out * taper - EDGE_SOFT, -w_out * taper + EDGE_SOFT, distance)
             * (1.0 - smooth(w_in * taper - EDGE_SOFT, w_in * taper + EDGE_SOFT, distance))) * (taper > 0.02)
    p0, p1, p2, stroke = FLICK
    liner = numpy.maximum(liner, eyes.stroke_field(p0, p1, p2, stroke, a, b))
    colour = eyes.mix(colour, LINER, liner)
    alpha = numpy.maximum(inside, liner)
    # lit share and glow
    lit = 1.0 - (1.0 - IRIS_LIT) * iris_cover * (1.0 - shine) * (1.0 - liner)
    base = colour * lit[..., None]
    weight = (iris_cover * (1.0 - pupil) * (1.0 - shine) + shine * HIGHLIGHT_GLOW) * inside * (1.0 - liner)
    glow = colour * weight[..., None]
    plain = numpy.dstack([colour, alpha]).astype(numpy.float32)
    return numpy.dstack([base, alpha]).astype(numpy.float32), glow.astype(numpy.float32), plain


def paint(iris_a):
    """Both eyes (her right eye in the left half): colour RGBA at TEXTURE,
    glow RGB at GLOW_TEXTURE, and the plain paint for the preview."""
    a, b = pixel_mm(TEXTURE)
    dense = polygon()
    field = eyes.outline_field(dense, a, b)
    top = inner_share(dense)
    # her right eye: +a (outwards) is the viewer's left
    halves = [paint_eye(iris_a, field, top, a, b, screen) for screen in (-1.0, 1.0)]
    colour = numpy.concatenate([h[0] for h in halves], axis=1)
    glow = numpy.concatenate([h[1] for h in halves], axis=1)
    plain = numpy.concatenate([h[2] for h in halves], axis=1)
    factor = TEXTURE[0] // GLOW_TEXTURE[0]
    rows, columns = glow.shape[0] // factor, glow.shape[1] // factor
    glow = glow.reshape(rows, factor, columns, factor, 3).mean(axis=(1, 3))
    return colour, glow, plain


def packed_image(name, pixels, alpha):
    height, width = pixels.shape[:2]
    if not alpha:
        pixels = numpy.dstack([pixels, numpy.ones((height, width), dtype=numpy.float32)])
    image = bpy.data.images.new(name, width, height, alpha=alpha)
    image.alpha_mode = "STRAIGHT" if alpha else "NONE"
    image.pixels.foreach_set(numpy.ascontiguousarray(pixels, dtype=numpy.float32).ravel())
    image.pack()
    return image


def eye_material(colour, glow):
    """Both eyes' one material: the colour texture is the base colour (its
    alpha the coverage, blended), the glow texture the emission (x EYE_GLOW).
    glTF: baseColorTexture, emissiveTexture + emissive factor, alpha BLEND."""
    material = bpy.data.materials.new(EYES_NAME)
    material.use_nodes = True
    try:
        material.surface_render_method = "BLENDED"
    except (AttributeError, TypeError):
        material.blend_method = "BLEND"
    try:
        material.use_backface_culling = True
    except AttributeError:
        pass
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    shader = nodes.get("Principled BSDF")
    for image, inputs, location in ((packed_image(EYES_IMAGE, colour, True), ("Base Color", "Alpha"), -600),
                                    (packed_image(GLOW_IMAGE, glow, False), ("Emission Color",), -300)):
        texture = nodes.new("ShaderNodeTexImage")
        texture.image = image
        texture.interpolation = "Linear"
        texture.extension = "EXTEND"  # the texture's edges are transparent / dark
        texture.location = (location, 0)
        links.new(texture.outputs["Color"], shader.inputs[inputs[0]])
        if len(inputs) > 1:
            links.new(texture.outputs["Alpha"], shader.inputs[inputs[1]])
    shader.inputs["Emission Strength"].default_value = EYE_GLOW
    shader.inputs["Roughness"].default_value = EYE_ROUGHNESS
    shader.inputs["Specular IOR Level"].default_value = EYE_SPECULAR
    return material


# --------------------------------------------------------------------- apply
def sources_collection():
    collection = bpy.data.collections.get(SOURCES)
    if collection is None:
        raise SystemExit("FACE: the collection '%s' is missing" % SOURCES)
    return collection


def open_backup():
    """Starts from BACKUP (the model before any face). On a model that never
    had a face, BACKUP is made from it first; BACKUP is never written again."""
    backup = os.path.normcase(os.path.abspath(os.path.join(ROOT, BACKUP)))
    if os.path.normcase(os.path.abspath(bpy.data.filepath)) == backup:
        return
    if not os.path.exists(backup):
        if bpy.context.scene.get(PASS_PROPERTY):
            raise SystemExit("FACE: %s is missing and this file already has a face" % BACKUP)
        os.makedirs(os.path.dirname(backup), exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=backup, copy=True)
        print("  backup made: %s" % BACKUP)
    bpy.ops.wm.open_mainfile(filepath=backup)
    print("  starting from %s" % BACKUP)


def measured(rig, cube):
    """The eye frames and the iris position, rest pose."""
    head_tree = face.surface_tree(cube)
    frames = eyes.Frames(rig, cube, head_tree, EYE_CENTRE_SHIFT)
    front = Front(frames, head_tree)
    iris_a = gaze_iris_a(front)
    return head_tree, frames, front, iris_a


def apply_face():
    open_backup()
    scene = bpy.context.scene
    if scene.get(PASS_PROPERTY):
        raise SystemExit("FACE: %s already has a face (scene property %s)" % (BACKUP, PASS_PROPERTY))
    rig = bpy.data.objects.get("EchoRig")
    eye = bpy.data.objects.get("Eye")
    cube = bpy.data.objects.get("Cube")
    echo = bpy.data.collections.get(COLLECTION)
    if rig is None or eye is None or cube is None or echo is None:
        raise SystemExit("FACE: EchoRig, Eye, Cube and the Echo collection are needed")
    if bpy.data.objects.get(EYES_NAME) or bpy.data.objects.get(MOUTH_NAME):
        raise SystemExit("FACE: '%s' or '%s' already exists" % (EYES_NAME, MOUTH_NAME))
    sources = sources_collection()

    before = face.model_triangles()
    action = face.rig_to_rest(rig)
    frame = scene.frame_current
    head_tree, frames, front, iris_a = measured(rig, cube)
    report(front, iris_a)
    weights_of = face.skin_weights(cube)
    eye_bottom, chin = eyes.face_landmarks(eye, head_tree, frames.middle_x())
    mouth_z = eye_bottom - face.MOUTH_SHARE * (eye_bottom - chin)

    mouth = eyes.build_mouth(eyes.MOUTH, frames.middle_x(), mouth_z, head_tree, echo, rig, weights_of)
    mouth.name = MOUTH_NAME
    mouth.data.name = MOUTH_NAME
    mouth.data.materials[0].name = MOUTH_NAME
    colour, glow, _plain = paint(iris_a)
    material = eye_material(colour, glow)
    decal = eyes.build_decal(EYES_NAME, cube, rig, frames, echo, material, DECAL_EXTENT, trim_box(), DECAL_DEPTH)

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
    model = os.path.abspath(os.path.join(ROOT, MODEL))
    bpy.ops.wm.save_as_mainfile(filepath=model)
    print("FACE: applied, saved %s (%s untouched)" % (MODEL, BACKUP))


def measure_only():
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    face.rig_to_rest(rig)
    _tree, frames, front, iris_a = measured(rig, cube)
    print("  eye centre (rest) %s, facing %s"
          % (tuple(round(c, 4) for c in frames.left[0]), tuple(round(c, 3) for c in frames.left[3])))
    report(front, iris_a)


# ------------------------------------------------------------------ pictures
def pictures(folder, before, reference):
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    mouth = bpy.data.objects.get(MOUTH_NAME)
    if not bpy.context.scene.get(PASS_PROPERTY) or mouth is None or rig is None:
        raise SystemExit("FACE: pictures need the applied model")
    os.makedirs(folder, exist_ok=True)
    action = face.rig_to_rest(rig)
    _tree, frames, front, iris_a = measured(rig, cube)
    report(front, iris_a)
    rig.animation_data.action = action
    bpy.context.scene.frame_set(eyes.FRAME)
    bpy.context.view_layer.update()
    studio = face.Studio()
    files = eyes.render_variant(studio, "final", folder, rig, mouth, frames)
    for path in files.values():
        print("  %s" % path)
    for path in eyes.side_checks(studio, folder, rig, frames):
        print("  %s" % path)
    colour, glow, plain = paint(iris_a)
    print("  %s" % eyes.paint_preview(folder, "final", plain))
    glow_preview = numpy.dstack([glow[::-1], numpy.ones(glow.shape[:2], dtype=numpy.float32)])
    path = os.path.join(folder, "final_eye_glow.jpg")
    face.write_image(path, glow_preview)
    print("  %s" % path)
    if before:
        side_by_side(studio, os.path.join(folder, "before_after_eye.jpg"),
                     (("before: B+ softened (tall, close-set)", eyes.tile_of(before, eyes.CLOSE_SIZE[1])),
                      ("after: wide, white corners, centred gaze", eyes.tile_of(files["close"], eyes.CLOSE_SIZE[1]))))
    if reference:
        crop = reference_crop(reference)
        panels = [("reference (proportions / style only)", face.fit(crop, eyes.CLOSE_SIZE[1])[..., :4])]
        if before:
            panels.append(("before", eyes.tile_of(before, eyes.CLOSE_SIZE[1])))
        panels.append(("now", eyes.tile_of(files["close"], eyes.CLOSE_SIZE[1])))
        side_by_side(studio, os.path.join(ROOT, REFERENCE_COMPARE), panels)
    print("FACE: pictures done, nothing saved")


def reference_crop(path):
    """The part of the reference picture with the eyes (read only)."""
    image = bpy.data.images.load(path, check_existing=False)
    width, height = image.size
    pixels = numpy.empty(width * height * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    pixels = pixels.reshape(height, width, 4)[::-1]
    left, top, right, bottom = eyes.REFERENCE_CROP
    return pixels[int(top * height):int(bottom * height), int(left * width):int(right * width)]


def side_by_side(studio, path, panels):
    columns = []
    for title, panel in panels:
        label = face.label_pixels(title, panel.shape[1], eyes.HEADER, 26.0, studio)
        columns.append(numpy.concatenate([label, panel[..., :4]], axis=0))
    tall = max(column.shape[0] for column in columns)
    joined = []
    for column in columns:
        if column.shape[0] < tall:
            column = numpy.concatenate([column, numpy.zeros((tall - column.shape[0],) + column.shape[1:],
                                                            dtype=numpy.float32)], axis=0)
        joined.extend([column, numpy.zeros((tall, GAP, 4), dtype=numpy.float32)])
    sheet = numpy.concatenate(joined[:-1], axis=1)
    sheet[..., 3] = 1.0
    face.write_image(path, sheet)
    print("  side by side: %s" % path)


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []

    def option(name):
        return arguments[arguments.index(name) + 1] if name in arguments else ""
    print("FACE %s" % bpy.data.filepath)
    if "--measure" in arguments:
        measure_only()
    elif "--pictures" in arguments:
        before = option("--before")
        reference = option("--reference")
        pictures(os.path.abspath(os.path.join(ROOT, option("--pictures"))),
                 os.path.abspath(before) if before else "", reference)
    else:
        apply_face()


if __name__ == "__main__":
    main()
