"""Two eye variants on face option B for the hand-made Echo: pictures only.

PICTURES FOR A PICK. Like make_echo_face_options.py it never saves
art/echo/echo_model.blend: every part is a new object or a copy, shown while
rendering and thrown away when Blender quits (--save-blend writes a separate
file to look at). Both variants keep option B's mouth (the four shape keys,
neutral = a gentle smile).

How the eyes are made here. The user's Eye mesh is a thin curved sheet that
goes on under the skin; the eye that shows is where it comes out of the face,
which made the jagged top edge, and a few points of it come out again near the
temples (the small blue triangles). It also depends on the pose: the skin and
the eye move a little apart, so the outline changes with every pose. So the
variants do not show the Eye at all. Each eye is a DECAL: a copy of the skin
faces round the eye (the body's own cage, with its own bone weights and the
same Armature + Subdivision modifiers, so it moves exactly like the skin in
every pose and expression), lifted DECAL_OFFSET off the skin, and the eye's
outline is drawn by the texture's alpha: a smooth closed curve (EYE_OUTLINE)
fitted to B's own visible eye (Idle frame 1, the face option pictures), with
the soft outer flick kept. Nothing else of the eye mesh can show anywhere.

The paint follows the user's notes on the reference study (technique only:
nothing of it is copied or traced): a bold dark upper outline that defines the
shape, radial streaks in the iris coming from the pupil, a strong gradient
(deep at the top, bright glowing cyan at the bottom), a dark pupil area,
two clear highlights (one big, one small, on the same side of both eyes) and a
soft inner glow. No nose, no brows, no blush.
The user picked B+ and asked for it softer (a rounder eye, the top edge near
level, a smooth flick, a thin liner only at the outer top) and in her own
colours (deep teal at the top, glowing cyan at the bottom): EYE_OUTLINE and
the colours below are that version (EYE_OUTLINE_FIRST keeps the first
outline). On the model that eye read tall, narrow and close-set, so the
final face is the wide eye of apply_echo_face.py (its own design numbers;
it uses the decal, iris, mouth and picture helpers of this script).
- "B+": Echo's own eye shape, no white: the whole eye is the painted iris,
  under the bold upper outline that runs out into the soft flick.
- "B-anime": a white sclera round a smaller iris (cut by the upper lid), the
  same iris paint, the bold upper outline with a small outer lash flick and a
  faint lower lash line.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/make_echo_eye_variants.py
  ... -- [--out docs/echo_face/eyes] [--only Bplus,Banime] [--save-blend <path>]
         [--measure <folder>]  (the outline over B's own eye, for fitting it)
         [--reference <png>]   (a picture to set beside the close-ups, read only)
         [--checks <folder>]   (where the two temple checks go; default --out)

Pictures (docs/echo_face/eyes/): per variant the face front and 3/4, the four
expressions, the full body, a big close-up of the eyes and the eye paint;
echo_eye_variants_sheet.jpg (one contact sheet, rows B+ / B-anime) and
check_temple_left / _right.jpg (both temples, where the old eye showed). With
--reference, the close-ups beside that picture go to REFERENCE_COMPARE (in
docs/ref/: the only place an AI reference picture may be kept).

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
Design numbers are millimetres in each eye's own frame: a = outwards (away
from the nose, so both eyes share one design), b = up, from the eye's centre.
"""

import math
import os
import sys

import bmesh
import bpy
import numpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_face_options as face  # noqa: E402  (helpers; nothing runs)

ROOT = face.ROOT
OUT = os.path.join("docs", "echo_face", "eyes")
REFERENCE_COMPARE = os.path.join("docs", "ref", "echo_eyes_vs_reference.jpg")
FRAME = 1
TRIANGLE_BUDGET = 16000
# Face option B: its mouth (the eyes are replaced).
MOUTH = face.OPTIONS["B"]["mouth"]

# ------------------------------------------------------------------- the decal
# Square of skin (and texture) per eye, metres; the texture holds one square
# per eye (her right eye in the left half).
DECAL_EXTENT = 0.056
# The eye's centre: the Eye.L bone's head laid onto the skin, then moved this
# far (a outwards, b up; metres) to the middle of the eye that shows.
EYE_CENTRE_SHIFT = (-0.013, 0.0)
TEXTURE = (2048, 1024)
# Lifted this far off the skin (Displace along the normals). The decal is the
# skin's faces at the game's subdivision (the skin's viewport level, what the
# export applies), so in the game it lies parallel to the skin; in Blender the
# skin renders one level finer, at most ~0.25 mm above those faces.
DECAL_OFFSET = 0.0005
# Cage faces taken round the eye: the faces over the square, then this many
# rings more (so the Subdivision inside the square matches the skin's).
DECAL_RINGS = 2
# The subdivided patch is trimmed to the painted part plus this margin (m).
DECAL_TRIM_MARGIN = 0.0025
# A face counts when it faces the eye's way at least this much and lies this
# close to the eye's centre along its facing (the front of the head only).
DECAL_MIN_FACING = 0.2
DECAL_DEPTH = 0.02

# ----------------------------------------------------------------- the outline
# Her left eye, (a, b) mm, a closed curve through these points (centripetal
# Catmull-Rom), round from the flick tip over the top, down the inner side,
# along the bottom and up the outer side. A point marked True is a corner.
# Started from B's own visible eye (--measure, EYE_OUTLINE_FIRST); after the
# pick made rounder and kinder: the inner top corner raised so the top edge is
# a gentle, nearly level curve, the flick a smooth rounded point (no corner).
EYE_OUTLINE = (
    (13.4, 21.2, False),
    (8.4, 20.5, False),
    (2.2, 20.6, False),
    (-3.8, 19.7, False),
    (-9.0, 16.8, False),
    (-12.6, 11.2, False),
    (-14.2, 3.6, False),
    (-14.4, -5.0, False),
    (-13.6, -12.6, False),
    (-11.0, -18.6, False),
    (-6.0, -21.2, False),
    (0.0, -20.8, False),
    (5.2, -17.6, False),
    (9.4, -11.6, False),
    (12.0, -3.6, False),
    (12.9, 4.5, False),
    (12.6, 11.4, False),
    (12.1, 16.6, False),
)
# The first face-pick outline (B's own eye smoothed, the top sloping down to
# the nose and a sharp corner at the flick), kept for the before / after.
EYE_OUTLINE_FIRST = (
    (13.8, 22.6, True), (6.0, 21.2, False), (-1.5, 17.8, False), (-7.6, 11.6, False),
    (-11.8, 3.6, False), (-13.9, -5.0, False), (-14.0, -13.0, False), (-12.2, -18.9, False),
    (-7.0, -21.2, False), (-0.8, -20.4, False), (4.6, -16.6, False), (9.0, -10.6, False),
    (11.9, -2.6, False), (13.0, 6.0, False), (12.8, 13.0, False), (12.6, 18.0, False),
)
OUTLINE_SAMPLES = 900
# Anti-aliasing width of every painted edge, mm (about a texture pixel).
EDGE_SOFT = 0.07

# ------------------------------------------------------------------ the paint
# sRGB colours.
LINER = (0.030, 0.045, 0.110)
IRIS_TOP = (0.000, 0.190, 0.270)
IRIS_MID = (0.000, 0.480, 0.600)
IRIS_BOTTOM = (0.200, 0.940, 1.000)
STREAK_LIGHT = (0.550, 0.950, 1.000)
STREAK_DARK = (0.000, 0.120, 0.180)
PUPIL = (0.010, 0.055, 0.100)
INNER_GLOW = (0.050, 0.280, 0.300)
LOW_RIM = (0.000, 0.200, 0.300)
SCLERA = (0.940, 0.970, 1.000)
SCLERA_SHADE = (0.500, 0.620, 0.800)
IRIS_RING = (0.000, 0.130, 0.200)
LOWER_LASH = (0.300, 0.400, 0.560)

VARIANTS = {
    "Bplus": {
        "label": "B+",
        "title": "own shape, no white",
        "sclera": False,
        # The flick: (tip a, tip b) mm, None = the outline's own tip.
        "tip": None,
        # Upper outline: from this share of the way round the outline (0 = the
        # flick tip, going over the top to the inner corner) ...
        "liner_span": (-0.03, 0.24),
        # ... its width inside / outside the edge, mm, at the middle of the
        # top (it tapers to nothing at the inner end, and stays full at the
        # flick, which it fills).
        "liner_width": (1.15, 0.35),
        # Lower rim (the rest of the outline): width inside, mm, and opacity.
        "low_rim": (0.40, 0.70),
        # The iris: centre (a, b) and radii mm; for B+ the iris is the whole
        # eye (its ellipse is only used for the gradient and the streaks).
        "iris_centre": (-0.6, 0.0),
        "iris_radii": (14.0, 21.5),
        "pupil_centre": (-0.8, 2.5),
        "pupil_radii": (5.0, 7.0),
        # Highlights: (offset from the pupil centre (screen across: + = the
        # viewer's right on both eyes, up), radii, strength), mm.
        "highlights": (((-3.6, 3.8), (3.0, 2.6), 1.0), ((3.9, -5.3), (1.3, 1.1), 0.9)),
        "lash": None,
        "lower_lash": None,
    },
    "Banime": {
        "label": "B-anime",
        "title": "white sclera, lash flick",
        "sclera": True,
        "tip": (12.4, 21.6),
        "liner_span": (0.0, 0.30),
        "liner_width": (1.7, 0.6),
        "low_rim": (0.32, 0.85),
        "iris_centre": (-2.4, 0.4),
        "iris_radii": (10.8, 19.4),
        "pupil_centre": (-2.4, 2.2),
        "pupil_radii": (4.0, 5.6),
        "highlights": (((-3.0, 3.6), (2.6, 2.2), 1.0), ((3.3, -5.0), (1.15, 0.95), 0.9)),
        # The lash flick: a tapered curved stroke out of the outer top corner:
        # start (a, b), bend, tip, width at the start, mm.
        "lash": ((10.6, 21.8), (15.0, 23.2), (18.2, 26.2), 1.3),
        # Lower lash line: share of the way round the outline (from the flick
        # tip) where it runs, its width (mm) and opacity.
        "lower_lash": ((-0.42, -0.12), 0.30, 0.55),
    },
}
# Upper-lid shade on the sclera: depth below the upper outline, mm.
SCLERA_SHADE_DEPTH = 3.2
# The iris ring (B-anime): width, mm.
IRIS_RING_WIDTH = 0.55
# Radial streaks: counts (each a thin line), how sharp, strength light / dark.
STREAK_COUNTS = (29, 47, 71)
STREAK_SHARPNESS = 10.0
STREAK_LIGHT_SHARE = 0.42
STREAK_DARK_SHARE = 0.22
# Inner glow: centre (share of the iris radii below its centre) and size.
INNER_GLOW_AT = -0.62
INNER_GLOW_SIZE = 0.75
HIGHLIGHT_SOFT = 0.18
# The upper outline grows in over this share of its span (below the flick on
# the outer side) and thins from this share on, to nothing at the end of its
# span (before the inner corner): strongest at the outer top.
LINER_RAMP = 0.10
LINER_FADE = 0.05

# Material: lit share of the paint (its base colour) and its glow (emission =
# the paint x EYE_GLOW): the liner is dark, so it neither glows nor lights up.
EYE_LIT = 0.30
EYE_GLOW = 0.9
EYE_ROUGHNESS = 0.55
EYE_SPECULAR = 0.04

# ----------------------------------------------------------------- pictures
FACE_SIZE = 800
CLOSE_SIZE = (1300, 650)
CLOSE_SCALE = 0.13
# The close-up looks at the middle of the eyes (rest, follows the head).
CLOSE_CENTRE = Vector((0.0, -0.10, 0.838))
PAINT_PREVIEW_HEIGHT = 384
TILE = 384
LABEL_WIDTH = 320
HEADER = 56
SHEET_COLUMNS = (("face_front", "face front"), ("face_34", "face 3/4"), ("body_front", "body"),
                 ("close", "close-up"), ("expr_smile", "smile"), ("expr_open", "open"), ("expr_sad", "sad"))
# The reference picture: the part with the eyes, as shares of its size
# (left, top, right, bottom), set beside the close-ups.
REFERENCE_CROP = (0.14, 0.30, 0.74, 0.66)


# ------------------------------------------------------------------ helpers
def smoothstep(e0, e1, x):
    return face.smoothstep(e0, e1, x)


def mix(a, b, t):
    """a (H, W, 3) towards colour or array b by t (H, W)."""
    b = numpy.asarray(b, dtype=numpy.float32)
    return a * (1.0 - t[..., None]) + b * t[..., None]


def flip_x(v):
    return Vector((-v.x, v.y, v.z))


class Frames:
    """Both eyes' frames (world space, rest pose). The body is mirrored about
    the skin object's own x = 0 (world x = its origin's x), not world x = 0."""

    def __init__(self, rig, cube, head_tree, shift=None):
        shift = EYE_CENTRE_SHIFT if shift is None else shift
        self.body = cube.matrix_world.copy()
        self.body_inverse = self.body.inverted()
        centre = rig.matrix_world @ rig.data.bones["Eye.L"].head_local
        location, normal = face.hit_front([head_tree], centre.x, centre.z)
        facing = normal.normalized()
        across = Vector((1.0, 0.0, 0.0))
        across = (across - facing * across.dot(facing)).normalized()
        shifted = location + across * shift[0] + Vector((0.0, 0.0, shift[1]))
        location, normal = face.hit_front([head_tree], shifted.x, shifted.z)
        facing = normal.normalized()
        across = (Vector((1.0, 0.0, 0.0)) - facing * facing.x).normalized()
        up = facing.cross(across)
        if up.z < 0.0:
            up = -up
        # Her left eye: outwards = +x.
        self.left = (location.copy(), across, up, facing)
        self.right = (self.mirror(location), flip_x(across), flip_x(up), flip_x(facing))

    def mirror(self, point):
        local = self.body_inverse @ point
        local.x = -local.x
        return self.body @ local

    def side(self, right):
        return self.right if right else self.left

    def design(self, point, right):
        """World point -> (a, b) metres in that eye's frame."""
        centre, across, up, _facing = self.side(right)
        rel = point - centre
        return rel.dot(across), rel.dot(up)

    def world(self, a, b, right, lift=0.0):
        centre, across, up, facing = self.side(right)
        return centre + across * a + up * b + facing * lift

    def middle_x(self):
        return self.body.translation.x


# ------------------------------------------------------------------ outline
def catmull_rom(points, samples):
    """Centripetal Catmull-Rom through points (open chain, ends repeated)."""
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = (numpy.asarray(p, dtype=float) for p in pts[i - 1:i + 3])

        def knot(t, a, b):
            return t + max(numpy.linalg.norm(b - a), 1e-9) ** 0.5
        t0 = 0.0
        t1 = knot(t0, p0, p1)
        t2 = knot(t1, p1, p2)
        t3 = knot(t2, p2, p3)
        for k in range(samples):
            t = t1 + (t2 - t1) * k / samples
            a1 = (t1 - t) / (t1 - t0) * p0 + (t - t0) / (t1 - t0) * p1 if t1 > t0 else p1
            a2 = (t2 - t) / (t2 - t1) * p1 + (t - t1) / (t2 - t1) * p2
            a3 = (t3 - t) / (t3 - t2) * p2 + (t - t2) / (t3 - t2) * p3 if t3 > t2 else p2
            b1 = (t2 - t) / (t2 - t0) * a1 + (t - t0) / (t2 - t0) * a2
            b2 = (t3 - t) / (t3 - t1) * a2 + (t - t1) / (t3 - t1) * a3
            out.append((t2 - t) / (t2 - t1) * b1 + (t - t1) / (t2 - t1) * b2)
    out.append(numpy.asarray(points[-1], dtype=float))
    return out


def outline_polygon(variant):
    """The closed outline as a dense polygon (N, 2) in mm, starting at the
    flick tip and going over the top (counter-clockwise for her left eye)."""
    outline = variant.get("outline", EYE_OUTLINE)
    points = [(a, b) for a, b, _corner in outline]
    if variant["tip"] is not None:
        points[0] = variant["tip"]
    corners = [i for i, (_a, _b, corner) in enumerate(outline) if corner]
    per = max(4, OUTLINE_SAMPLES // len(points))
    if not corners:
        # A smooth closed loop: each span uses its wrapped neighbours.
        dense = []
        count = len(points)
        for i in range(count):
            chain = [points[(i - 1) % count], points[i], points[(i + 1) % count], points[(i + 2) % count]]
            dense.extend(catmull_rom(chain, per)[per:2 * per])
        return numpy.asarray(dense, dtype=numpy.float64)
    # Split the loop at the corners into open chains.
    start = corners[0]
    loop = points[start:] + points[:start] + [points[start]]
    marks = [(i - start) % len(points) for i in corners] + [len(points)]
    dense = []
    for c0, c1 in zip(marks, marks[1:]):
        chain = loop[c0:c1 + 1]
        dense.extend(catmull_rom(chain, per)[:-1])
    return numpy.asarray(dense, dtype=numpy.float64)


def outline_field(polygon, a, b):
    """Signed distance (mm, + inside) to the closed polygon at every pixel,
    and the share of the way round it (0..1 from its first point) of the
    nearest point."""
    best = numpy.full(a.shape, 1e9)
    share = numpy.zeros(a.shape)
    inside = numpy.zeros(a.shape, dtype=bool)
    lengths = numpy.r_[0.0, numpy.cumsum(numpy.linalg.norm(numpy.diff(numpy.vstack([polygon, polygon[:1]]), axis=0), axis=1))]
    total = lengths[-1]
    count = len(polygon)
    for i in range(count):
        x0, y0 = polygon[i]
        x1, y1 = polygon[(i + 1) % count]
        dx, dy = x1 - x0, y1 - y0
        length2 = max(dx * dx + dy * dy, 1e-12)
        t = numpy.clip(((a - x0) * dx + (b - y0) * dy) / length2, 0.0, 1.0)
        distance = numpy.hypot(a - (x0 + t * dx), b - (y0 + t * dy))
        closer = distance < best
        best = numpy.where(closer, distance, best)
        share = numpy.where(closer, (lengths[i] + t * math.sqrt(length2)) / total, share)
        crosses = ((y0 > b) != (y1 > b)) & (a < (x1 - x0) * (b - y0) / (y1 - y0 if y1 != y0 else 1e-12) + x0)
        inside ^= crosses
    return numpy.where(inside, best, -best), share


def stroke_field(p0, p1, p2, width, a, b, samples=80):
    """Coverage of a tapered quadratic stroke p0 -> p2 (bend p1), width at
    p0 tapering to a point at p2 (mm)."""
    t = numpy.linspace(0.0, 1.0, samples)
    p0, p1, p2 = (numpy.asarray(p, dtype=float) for p in (p0, p1, p2))
    curve = ((1 - t) ** 2)[:, None] * p0 + (2 * (1 - t) * t)[:, None] * p1 + (t ** 2)[:, None] * p2
    coverage = numpy.zeros(a.shape)
    for i in range(samples - 1):
        x0, y0 = curve[i]
        x1, y1 = curve[i + 1]
        dx, dy = x1 - x0, y1 - y0
        length2 = max(dx * dx + dy * dy, 1e-12)
        s = numpy.clip(((a - x0) * dx + (b - y0) * dy) / length2, 0.0, 1.0)
        distance = numpy.hypot(a - (x0 + s * dx), b - (y0 + s * dy))
        along = (i + s) / (samples - 1)
        half = 0.5 * width * (1.0 - along) ** 0.8
        coverage = numpy.maximum(coverage, 1.0 - smoothstep(half - EDGE_SOFT, half + EDGE_SOFT, distance))
    return coverage


# -------------------------------------------------------------------- paint
def pixel_mm():
    """The (a, b) mm of every pixel of one eye's square (rows from the bottom,
    as Blender stores them)."""
    width, height = TEXTURE[0] // 2, TEXTURE[1]
    rows, columns = numpy.mgrid[0:height, 0:width].astype(numpy.float64)
    a = ((columns + 0.5) / width - 0.5) * DECAL_EXTENT * 1000.0
    b = ((rows + 0.5) / height - 0.5) * DECAL_EXTENT * 1000.0
    return a, b


def iris_paint(variant, a, b, screen):
    """The iris (gradient, streaks, pupil, inner glow, highlights) over the
    whole square; returns (colour, shine)."""
    ca, cb = variant["iris_centre"]
    ra, rb = variant["iris_radii"]
    qy = (b - cb) / rb
    colour = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
    colour[:] = IRIS_TOP
    colour = mix(colour, IRIS_MID, smoothstep(0.85, -0.05, qy))
    colour = mix(colour, IRIS_BOTTOM, smoothstep(0.05, -0.85, qy))
    pa, pb = variant["pupil_centre"]
    pra, prb = variant["pupil_radii"]
    angle = numpy.arctan2((b - pb) / prb, (a - pa) / pra)
    radius = numpy.hypot((a - pa) / pra, (b - pb) / prb)
    edge = numpy.hypot((a - ca) / ra, (b - cb) / rb)
    # Thin radial streaks from the pupil out (three sets of lines, their
    # phases wobbling a little so they never look like a ruled pattern).
    light = numpy.zeros(a.shape)
    for index, count in enumerate(STREAK_COUNTS):
        wobble = 0.9 * numpy.sin(angle * (3 + 2 * index) + index * 1.7)
        light = numpy.maximum(light, (0.5 + 0.5 * numpy.cos(count * angle + wobble + index)) ** STREAK_SHARPNESS)
    dark = (0.5 + 0.5 * numpy.cos(37 * angle + 0.6 * numpy.sin(5 * angle) + 2.1)) ** STREAK_SHARPNESS
    band = smoothstep(0.85, 1.35, radius) * (1.0 - smoothstep(0.80, 1.0, edge))
    upper = 0.55 + 0.45 * smoothstep(-0.2, 0.6, qy)
    colour = mix(colour, STREAK_LIGHT, light * band * upper * STREAK_LIGHT_SHARE)
    colour = mix(colour, STREAK_DARK, dark * band * STREAK_DARK_SHARE)
    # Soft inner glow low in the iris.
    glow = 1.0 - smoothstep(0.0, 1.0, numpy.hypot((a - ca) / ra, (b - (cb + INNER_GLOW_AT * rb)) / rb) / INNER_GLOW_SIZE)
    colour = numpy.clip(colour + numpy.asarray(INNER_GLOW, dtype=numpy.float32) * (glow ** 1.6)[..., None], 0.0, 1.0)
    # The dark pupil area: soft edge, darkest in the middle.
    colour = mix(colour, PUPIL, (1.0 - smoothstep(0.75, 1.05, radius)) * 0.92)
    # Highlights: on the same side of both eyes (screen = +1 when +a is the
    # viewer's right).
    shine = numpy.zeros(a.shape)
    for (ox, oy), (rx, ry), strength in variant["highlights"]:
        hx = pa + ox * screen
        hy = pb + oy
        oval = numpy.hypot((a - hx) / rx, (b - hy) / ry)
        shine = numpy.maximum(shine, (1.0 - smoothstep(1.0 - HIGHLIGHT_SOFT, 1.0, oval)) * strength)
    colour = mix(colour, (1.0, 1.0, 1.0), shine)
    return colour, shine, edge


def paint_eye(variant, polygon_field, a, b, screen):
    """One eye's square: colour RGBA (alpha = coverage)."""
    distance, share = polygon_field
    inside = smoothstep(-EDGE_SOFT, EDGE_SOFT, distance)
    iris, shine, iris_edge = iris_paint(variant, a, b, screen)
    if variant["sclera"]:
        colour = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
        colour[:] = SCLERA
        span0, span1 = variant["liner_span"]
        wrapped = numpy.where(share > 0.5, share - 1.0, share)
        in_lid = (wrapped >= span0) & (wrapped <= span1)
        shade = numpy.where(in_lid, 1.0 - smoothstep(0.0, SCLERA_SHADE_DEPTH, distance), 0.0)
        colour = mix(colour, SCLERA_SHADE, shade * 0.85)
        # The iris, cut by the eye's own outline, with a dark ring.
        iris_cover = 1.0 - smoothstep(1.0 - EDGE_SOFT / min(variant["iris_radii"]), 1.0, iris_edge)
        ring_inner = 1.0 - IRIS_RING_WIDTH / min(variant["iris_radii"])
        ring = smoothstep(ring_inner - 0.03, ring_inner, iris_edge)
        iris = mix(iris, IRIS_RING, ring * 0.9 * (1.0 - shine))
        # The lid's shadow falls over the iris too.
        iris = mix(iris, numpy.asarray(IRIS_TOP) * 0.6, shade * 0.45 * (1.0 - shine))
        colour = mix(colour, iris, iris_cover)
    else:
        colour = iris
    # The lower rim along the rest of the outline.
    span0, span1 = variant["liner_span"]
    share = numpy.where(share > 0.5, share - 1.0, share)  # before the tip = negative
    rim_width, rim_share = variant["low_rim"]
    low = (share > span1) | (share < span0)
    rim = numpy.where(low, 1.0 - smoothstep(rim_width * 0.5, rim_width, distance), 0.0) * (distance > -EDGE_SOFT)
    colour = mix(colour, LOW_RIM, rim * rim_share)
    # The bold upper outline: full at the flick, widest over the top, tapering
    # to nothing at the inner corner.
    along = numpy.clip((share - span0) / (span1 - span0), 0.0, 1.0)
    taper = numpy.where((share >= span0) & (share <= span1),
                        smoothstep(0.0, LINER_RAMP, along) * (1.0 - smoothstep(LINER_FADE, 1.0, along)), 0.0)
    w_in, w_out = variant["liner_width"]
    liner = (smoothstep(-w_out * taper - EDGE_SOFT, -w_out * taper + EDGE_SOFT, distance)
             * (1.0 - smoothstep(w_in * taper - EDGE_SOFT, w_in * taper + EDGE_SOFT, distance))) * (taper > 0.02)
    if variant["lash"] is not None:
        p0, p1, p2, width = variant["lash"]
        liner = numpy.maximum(liner, stroke_field(p0, p1, p2, width, a, b))
    if variant["lower_lash"] is not None:
        (l0, l1), width, opacity = variant["lower_lash"]
        mid = 0.5 * (l0 + l1)
        fade = numpy.clip(1.0 - numpy.abs(share - mid) / (0.5 * (l1 - l0)), 0.0, 1.0) ** 0.6
        lash = (smoothstep(-width - EDGE_SOFT, -width + EDGE_SOFT, distance)
                * (1.0 - smoothstep(0.05, 0.05 + 2 * EDGE_SOFT, distance))) * fade * opacity
        colour = mix(colour, LOWER_LASH, lash)
        inside = numpy.maximum(inside, lash)
    colour = mix(colour, LINER, liner)
    alpha = numpy.maximum(inside, liner)
    return numpy.dstack([colour, alpha]).astype(numpy.float32)


def paint(variant):
    """Both eyes in one texture (RGBA), her right eye in the left half."""
    a, b = pixel_mm()
    field = outline_field(outline_polygon(variant), a, b)
    # her right eye: +a (outwards) is the viewer's left
    return numpy.concatenate([paint_eye(variant, field, a, b, screen) for screen in (-1.0, 1.0)], axis=1)


def eye_material(name, colour, image_name=None):
    """Both eyes' one material and one texture: the paint is the colour (lit
    at EYE_LIT of it: a Mix multiply, which glTF exports as the base colour
    factor) and the glow (emission = the paint x EYE_GLOW), its alpha the
    coverage; blended. glTF exports it as baseColorTexture + factor,
    emissiveTexture + strength, alpha mode BLEND."""
    height, width = colour.shape[:2]
    image = bpy.data.images.new(image_name or (name + "Paint"), width, height, alpha=True)
    image.alpha_mode = "STRAIGHT"
    image.pixels.foreach_set(numpy.ascontiguousarray(colour).ravel())
    image.pack()
    material = bpy.data.materials.new(name)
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
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.interpolation = "Linear"
    texture.extension = "EXTEND"  # the texture's edges are transparent
    lit = nodes.new("ShaderNodeMix")
    lit.data_type = "RGBA"
    lit.blend_type = "MULTIPLY"
    lit.inputs["Factor"].default_value = 1.0
    links.new(texture.outputs["Color"], lit.inputs["A"])
    lit.inputs["B"].default_value = (EYE_LIT, EYE_LIT, EYE_LIT, 1.0)
    links.new(lit.outputs["Result"], shader.inputs["Base Color"])
    links.new(texture.outputs["Color"], shader.inputs["Emission Color"])
    shader.inputs["Emission Strength"].default_value = EYE_GLOW
    shader.inputs["Roughness"].default_value = EYE_ROUGHNESS
    shader.inputs["Specular IOR Level"].default_value = EYE_SPECULAR
    links.new(texture.outputs["Alpha"], shader.inputs["Alpha"])
    return material


# -------------------------------------------------------------------- decal
def cage_mesh(cube):
    """The skin's own cage with only its Mirror applied (bone weights kept),
    in the skin object's space."""
    saved = [(modifier, modifier.show_viewport) for modifier in cube.modifiers]
    for modifier in cube.modifiers:
        modifier.show_viewport = modifier.type == "MIRROR"
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(cube.evaluated_get(depsgraph), preserve_all_data_layers=True,
                                           depsgraph=depsgraph)
    for modifier, shown in saved:
        modifier.show_viewport = shown
    bpy.context.view_layer.update()
    return mesh


def pick_faces(bm, frames, matrix, right, extent=None, depth=None):
    centre, across, up, facing = frames.side(right)
    turn = matrix.to_3x3()
    half = (extent or DECAL_EXTENT) * 0.5
    depth = depth or DECAL_DEPTH
    chosen = set()
    for f in bm.faces:
        middle = matrix @ f.calc_center_median()
        rel = middle - centre
        normal = (turn @ f.normal).normalized()
        if (abs(rel.dot(across)) <= half and abs(rel.dot(up)) <= half
                and abs(rel.dot(facing)) <= depth and normal.dot(facing) >= DECAL_MIN_FACING):
            chosen.add(f)
    for _ring in range(DECAL_RINGS):
        grown = set(chosen)
        for f in chosen:
            for vertex in f.verts:
                grown.update(vertex.link_faces)
        chosen = grown
    return chosen


def subdivided(mesh, cube, levels):
    """A patch of the cage subdivided like the skin (its Subdivision
    settings at these levels), bone weights and face attributes carried."""
    holder = bpy.data.objects.new("DecalPatch", mesh)
    bpy.context.scene.collection.objects.link(holder)
    source = next(m for m in cube.modifiers if m.type == "SUBSURF")
    modifier = holder.modifiers.new("Subdivision", "SUBSURF")
    for key in ("quality", "uv_smooth", "boundary_smooth", "use_limit_surface", "use_creases", "use_custom_normals"):
        setattr(modifier, key, getattr(source, key))
    modifier.levels = levels
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    result = bpy.data.meshes.new_from_object(holder.evaluated_get(depsgraph), preserve_all_data_layers=True,
                                             depsgraph=depsgraph)
    bpy.data.objects.remove(holder)
    return result


def patch_mesh(cube, frames, levels, extent=None, box=None, depth=None):
    """Both eyes' skin patches (separate, so each keeps its own eye), cut
    from the cage with DECAL_RINGS rings round the eye (the subdivision
    inside matches the skin's), subdivided, then trimmed to the painted
    part (box: ((a0, b0), (a1, b1)) metres, default paint_box()). extent:
    the square per eye (default DECAL_EXTENT); depth: how deep along the
    eye's facing a face may lie (default DECAL_DEPTH)."""
    extent = extent or DECAL_EXTENT
    mesh = cage_mesh(cube)
    matrix = cube.matrix_world
    bm = bmesh.new()
    bm.from_mesh(mesh)
    # (a new layer invalidates face references: made before picking)
    side = bm.faces.layers.int.new("eye_side")
    bm.faces.ensure_lookup_table()
    left = pick_faces(bm, frames, matrix, False, extent, depth)
    right = pick_faces(bm, frames, matrix, True, extent, depth)
    copied = bmesh.ops.duplicate(bm, geom=list(right) + list({v for f in right for v in f.verts})
                                 + list({e for f in right for e in f.edges}))
    new_faces = [g for g in copied["geom"] if isinstance(g, bmesh.types.BMFace)]
    for f in new_faces:
        f[side] = 1
    keep = left | set(new_faces)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f not in keep], context="FACES_ONLY")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.to_mesh(mesh)
    bm.free()
    fine = subdivided(mesh, cube, levels)
    bpy.data.meshes.remove(mesh)
    # Trim: keep the faces that reach the painted part (with a margin).
    lo, hi = box or paint_box()
    bm = bmesh.new()
    bm.from_mesh(fine)
    # (the subdivision does not carry the eye_side tag: the eye is the nearer
    # one; the two patches only meet between the eyes, which is trimmed)
    left_centre, right_centre = frames.left[0], frames.right[0]
    sides = {}
    drop = []
    for f in bm.faces:
        middle = matrix @ f.calc_center_median()
        is_right = (middle - right_centre).length < (middle - left_centre).length
        sides[f] = is_right
        points = [frames.design(matrix @ v.co, is_right) for v in f.verts]
        a0, a1 = min(p[0] for p in points), max(p[0] for p in points)
        b0, b1 = min(p[1] for p in points), max(p[1] for p in points)
        facing = frames.side(is_right)[3]
        if (a1 < lo[0] or a0 > hi[0] or b1 < lo[1] or b0 > hi[1]
                or (matrix.to_3x3() @ f.normal).dot(facing) < DECAL_MIN_FACING):
            drop.append(f)
    bmesh.ops.delete(bm, geom=drop, context="FACES_ONLY")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    uv = bm.loops.layers.uv.new("EyeUV")
    # One texture: her right eye in its left half. A trimmed face may reach a
    # little past its eye's square: there the texture is transparent (the
    # other eye's inner margin, or the clamped edge).
    for f in bm.faces:
        is_right = sides[f]
        f.material_index = 0
        for loop in f.loops:
            a, b = frames.design(matrix @ loop.vert.co, is_right)
            loop[uv].uv = ((0.0 if is_right else 0.5) + (0.5 + a / extent) * 0.5, 0.5 + b / extent)
    bm.to_mesh(fine)
    bm.free()
    return fine


def paint_box():
    """The painted part of one eye (outline, outer liner, lash), (a, b)
    metres, with DECAL_TRIM_MARGIN round it."""
    points = [(a, b) for a, b, _corner in EYE_OUTLINE]
    for variant in VARIANTS.values():
        if variant["lash"] is not None:
            points.extend(variant["lash"][:3])
    a = [p[0] for p in points]
    b = [p[1] for p in points]
    margin = DECAL_TRIM_MARGIN * 1000.0
    return ((min(a) - margin) / 1000.0, (min(b) - margin) / 1000.0), ((max(a) + margin) / 1000.0, (max(b) + margin) / 1000.0)


def build_decal(name, cube, rig, frames, collection, material, extent=None, box=None, depth=None):
    """Both eyes' decal as one object with one material, the skin's faces at
    the game's subdivision, bound like the skin, lifted DECAL_OFFSET off it
    (extent, box, depth: see patch_mesh)."""
    levels = next(m for m in cube.modifiers if m.type == "SUBSURF").levels
    decal_mesh = patch_mesh(cube, frames, levels, extent, box, depth)
    decal_mesh.name = name
    decal_mesh.materials.clear()  # (the cage brings the skin's own material)
    decal_mesh.materials.append(material)
    for layer in [layer for layer in decal_mesh.uv_layers if layer.name != "EyeUV"]:
        decal_mesh.uv_layers.remove(layer)
    for polygon in decal_mesh.polygons:
        polygon.use_smooth = True
    item = bpy.data.objects.new(name, decal_mesh)
    collection.objects.link(item)
    for group in cube.vertex_groups:
        item.vertex_groups.new(name=group.name)
    item.parent = cube.parent
    item.parent_type = cube.parent_type
    item.matrix_parent_inverse = cube.matrix_parent_inverse.copy()
    item.matrix_basis = cube.matrix_basis.copy()
    source = next(m for m in cube.modifiers if m.type == "ARMATURE")
    modifier = item.modifiers.new(source.name, "ARMATURE")
    for key in ("object", "use_vertex_groups", "use_bone_envelopes", "use_deform_preserve_volume"):
        setattr(modifier, key, getattr(source, key))
    # The game (the export and the viewport): the skin's own faces, lifted.
    lift = item.modifiers.new("Lift", "DISPLACE")
    lift.direction = "NORMAL"
    lift.mid_level = 0.0
    lift.strength = DECAL_OFFSET
    lift.show_render = False
    # Renders: the skin renders a level finer, so the decal is subdivided as
    # much more and laid onto the rendered skin, DECAL_OFFSET above it.
    skin_subdivision = next(m for m in cube.modifiers if m.type == "SUBSURF")
    finer = item.modifiers.new("RenderSubdivision", "SUBSURF")
    finer.levels = 0
    finer.render_levels = max(skin_subdivision.render_levels - skin_subdivision.levels, 0)
    finer.subdivision_type = "SIMPLE"  # (no shrinking at the trimmed border; the wrap smooths)
    finer.show_viewport = False
    wrap = item.modifiers.new("RenderOnSkin", "SHRINKWRAP")
    wrap.target = cube
    wrap.wrap_method = "PROJECT"  # along the normals: no sideways slide of the paint
    wrap.use_negative_direction = True
    wrap.use_positive_direction = True
    wrap.wrap_mode = "ABOVE_SURFACE"
    wrap.offset = DECAL_OFFSET
    wrap.show_viewport = False
    try:
        item.visible_shadow = False
    except AttributeError:
        pass
    return item


def render_state(decal, on):
    """Shows the decal as it renders (on) or as it exports (off), in the
    viewport (for measuring)."""
    for modifier in decal.modifiers:
        if modifier.name == "Lift":
            modifier.show_viewport = not on
        elif modifier.name in ("RenderSubdivision", "RenderOnSkin"):
            modifier.show_viewport = on
            if modifier.type == "SUBSURF":
                modifier.levels = modifier.render_levels if on else 0
    bpy.context.view_layer.update()


# -------------------------------------------------------------------- mouth
def build_mouth(shapes, centre_x, centre_z, head_tree, collection, rig, weights_of):
    """Option B's mouth (make_echo_face_options.build_mouth), centred on the
    body's mirror plane (that script put it at world x = 0, about 5 mm to her
    right)."""
    rows = {}
    for name in face.EXPRESSIONS:
        kind, values = shapes[name]
        top, bottom = face.mouth_outline(kind, values)
        points = [(x + centre_x, z + centre_z) for x, z in top] + [(x + centre_x, z + centre_z) for x, z in bottom]
        rows[name] = face.on_surface([head_tree], points)
    count = face.MOUTH_COLUMNS
    faces = [(i, i + 1, count + i + 1, count + i) for i in range(count - 1)]
    mesh = bpy.data.meshes.new("MouthVariant")
    mesh.from_pydata([tuple(p) for p in rows["neutral"]], [], faces)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    mesh.update()
    if mesh.polygons[0].normal.y > 0.0:
        mesh.flip_normals()
    item = bpy.data.objects.new("MouthVariant", mesh)
    collection.objects.link(item)
    material = bpy.data.materials.new("MouthVariant")
    material.use_nodes = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = face.MOUTH_COLOR
    shader.inputs["Roughness"].default_value = 0.6
    mesh.materials.append(material)
    item.shape_key_add(name="neutral", from_mix=False)
    for name in face.EXPRESSIONS[1:]:
        key = item.shape_key_add(name=name, from_mix=False)
        for index, point in enumerate(rows[name]):
            key.data[index].co = point
    weights = {index: weights_of(point) for index, point in enumerate(rows["neutral"])}
    face.parent_to_rig(item, rig, weights)
    return item


def face_landmarks(eye, head_tree, centre_x):
    """face_options.face_landmarks on the body's mirror plane."""
    eye_bottom = min((eye.matrix_world @ v.co).z for v in eye.data.vertices)
    previous = None
    z = eye_bottom
    while z > eye_bottom - 0.08:
        location, _normal = face.hit_front([head_tree], centre_x, z)
        if location is None or (previous is not None and location.y - previous > 0.004):
            return eye_bottom, z
        previous = location.y
        z -= 0.0005
    raise SystemExit("EYES: no chin found under the eyes")


# ------------------------------------------------------------------ measure
def measure(folder, rig, eye, cube, head_tree, frames):
    """B's own eye (the face option's eye copy, red) seen along her left
    eye's frame, the outline drawn over it in green: for fitting EYE_OUTLINE."""
    collection = bpy.data.collections.new("Measure")
    bpy.context.scene.collection.children.link(collection)
    item = face.eye_copy(eye, "M", collection)
    bpy.context.view_layer.update()
    option = face.OPTIONS["B"]
    face.scale_eyes(item, option["eye_scale"], option["eye_push"], head_tree)
    red = bpy.data.materials.new("MeasureRed")
    red.use_nodes = True
    shader = red.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (0.0, 0.0, 0.0, 1.0)
    shader.inputs["Emission Color"].default_value = (1.0, 0.0, 0.0, 1.0)
    shader.inputs["Emission Strength"].default_value = 5.0
    item.data.materials.clear()
    item.data.materials.append(red)
    eye.hide_render = True
    action = rig.animation_data.action if rig.animation_data else None
    camera = face.idle.studio()
    scene = bpy.context.scene
    scene.view_settings.view_transform = "Standard"
    size = 1024
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.render.image_settings.file_format = "PNG"
    camera.data.ortho_scale = DECAL_EXTENT
    polygon = outline_polygon(VARIANTS["Bplus"])
    for tag, pose in (("rest", False), ("frame1", True)):
        if pose and action is not None:
            rig.animation_data.action = action
            scene.frame_set(FRAME)
        bpy.context.view_layer.update()
        head = rig.matrix_world @ rig.pose.bones["Head"].matrix @ rig.pose.bones["Head"].bone.matrix_local.inverted()
        centre, across, up, facing = frames.left
        centre = head @ centre
        turn = head.to_3x3()
        across, up, facing = turn @ across, turn @ up, turn @ facing
        camera.matrix_world = Matrix.Translation(centre + facing * 3.0) @ Matrix((
            (across.x, up.x, facing.x, 0.0), (across.y, up.y, facing.y, 0.0),
            (across.z, up.z, facing.z, 0.0), (0.0, 0.0, 0.0, 1.0)))
        path = os.path.join(folder, "measure_%s.png" % tag)
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        pixels = face.read_image(path)  # top row first
        for a, b in polygon:
            column = int((a / 1000.0 / DECAL_EXTENT + 0.5) * size)
            row = int((0.5 - b / 1000.0 / DECAL_EXTENT) * size)
            if 0 <= row < size and 0 <= column < size:
                pixels[max(row - 1, 0):row + 2, max(column - 1, 0):column + 2, :3] = (0.0, 1.0, 0.0)
        for mm in range(-25, 26, 5):  # a 5 mm grid
            index = int((mm / 1000.0 / DECAL_EXTENT + 0.5) * size)
            if 0 <= index < size:
                pixels[index, :, :3] = numpy.maximum(pixels[index, :, :3], 0.25)
                pixels[:, index, :3] = numpy.maximum(pixels[:, index, :3], 0.25)
        face.write_image(path.replace(".png", ".jpg"), pixels)
        os.remove(path)
        print("  measure: %s" % path.replace(".png", ".jpg"))


# ----------------------------------------------------------------- pictures
def render_variant(studio, tag, folder, rig, mouth, frames):
    head = rig.matrix_world @ rig.pose.bones["Head"].matrix @ rig.pose.bones["Head"].bone.matrix_local.inverted()
    middle = Vector((frames.middle_x(), 0.0, 0.0))
    face_centre = head @ (face.FACE_CENTRE + middle - Vector((rig.matrix_world.translation.x, 0.0, 0.0)))
    close_centre = head @ (CLOSE_CENTRE + middle - Vector((rig.matrix_world.translation.x, 0.0, 0.0)))
    turn = head.to_3x3()
    keys = mouth.data.shape_keys.key_blocks
    files = {}

    def expression(name):
        for key in keys[1:]:
            key.value = 1.0 if key.name == name else 0.0

    expression("neutral")
    studio.mode(False, head)
    for name, direction in face.FACE_VIEWS.items():
        path = os.path.join(folder, "%s_%s.jpg" % (tag, name))
        studio.shoot(path, face_centre, turn @ direction, face.FACE_SCALE, (FACE_SIZE, FACE_SIZE))
        files[name] = path
    path = os.path.join(folder, "%s_close.jpg" % tag)
    studio.shoot(path, close_centre, turn @ Vector((0.0, -1.0, 0.0)), CLOSE_SCALE, CLOSE_SIZE)
    files["close"] = path
    path = os.path.join(folder, "%s_body_front.jpg" % tag)
    studio.shoot(path, Vector((frames.middle_x(), 0.0, face.BODY_HEIGHT)), Vector((0.0, -1.0, 0.0)),
                 face.BODY_SCALE, face.BODY_SIZE)
    files["body_front"] = path
    for name in face.EXPRESSIONS:
        expression(name)
        path = os.path.join(folder, "%s_expr_%s.jpg" % (tag, name))
        studio.shoot(path, face_centre, turn @ Vector((0.0, -1.0, 0.0)), face.FACE_SCALE, (FACE_SIZE, FACE_SIZE))
        files["expr_" + name] = path
    expression("neutral")
    return files


def side_checks(studio, folder, rig, frames):
    """Both temples from the side and from behind-3/4 (the old eye showed
    specks there): pictures to check, not for the sheet."""
    head = rig.matrix_world @ rig.pose.bones["Head"].matrix @ rig.pose.bones["Head"].bone.matrix_local.inverted()
    middle = Vector((frames.middle_x() - rig.matrix_world.translation.x, 0.0, 0.0))
    target = head @ (face.FACE_CENTRE + middle)
    turn = head.to_3x3()
    out = []
    for name, direction in (("left", Vector((1.0, -0.35, 0.05))), ("right", Vector((-1.0, -0.35, 0.05)))):
        path = os.path.join(folder, "check_temple_%s.jpg" % name)
        studio.shoot(path, target, turn @ direction, face.FACE_SCALE, (FACE_SIZE, FACE_SIZE))
        out.append(path)
    return out


def tile_of(path, height):
    return face.fit(face.read_image(path), height)[..., :4]


def contact_sheet(studio, folder, files, tags):
    rows = []
    header = [face.label_pixels("", LABEL_WIDTH, HEADER, 1.0, studio)]
    widths = {}
    for key, title in SHEET_COLUMNS:
        width = tile_of(files[tags[0]][key], TILE).shape[1]
        widths[key] = width
        header.append(face.label_pixels(title, width, HEADER, 28.0, studio))
    rows.append(numpy.concatenate(header, axis=1))
    for tag in tags:
        variant = VARIANTS[tag]
        tiles = [face.label_pixels("%s\n%s" % (variant["label"], variant["title"]), LABEL_WIDTH, TILE, 22.0, studio)]
        for key, _title in SHEET_COLUMNS:
            tiles.append(tile_of(files[tag][key], TILE))
        rows.append(numpy.concatenate(tiles, axis=1))
    width = max(row.shape[1] for row in rows)
    rows = [numpy.concatenate([row, numpy.zeros((row.shape[0], width - row.shape[1], 4), dtype=numpy.float32)], axis=1)
            if row.shape[1] < width else row for row in rows]
    sheet = numpy.concatenate(rows, axis=0)
    sheet[..., 3] = 1.0
    path = os.path.join(folder, "echo_eye_variants_sheet.jpg")
    face.write_image(path, sheet)
    print("  sheet: %s" % path)


def reference_compare(studio, files, tags, reference):
    """The close-ups beside the eye part of a reference picture (read only),
    to REFERENCE_COMPARE."""
    image = bpy.data.images.load(reference, check_existing=False)
    width, height = image.size
    pixels = numpy.empty(width * height * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    pixels = pixels.reshape(height, width, 4)[::-1]
    left, top, right, bottom = REFERENCE_CROP
    crop = pixels[int(top * height):int(bottom * height), int(left * width):int(right * width)]
    tall = CLOSE_SIZE[1]
    panels = [("reference (technique only)", face.fit(crop, tall))]
    for tag in tags:
        panels.append((VARIANTS[tag]["label"], tile_of(files[tag]["close"], tall)))
    columns = []
    for title, panel in panels:
        label = face.label_pixels(title, panel.shape[1], HEADER, 28.0, studio)
        columns.append(numpy.concatenate([label, panel[..., :4]], axis=0))
    gap = numpy.zeros((columns[0].shape[0], 12, 4), dtype=numpy.float32)
    joined = []
    for column in columns:
        joined.extend([column, gap])
    sheet = numpy.concatenate(joined[:-1], axis=1)
    sheet[..., 3] = 1.0
    path = os.path.join(ROOT, REFERENCE_COMPARE)
    face.write_image(path, sheet)
    print("  beside the reference: %s" % path)


def paint_preview(folder, tag, colour):
    """The eye paint over a mid grey (alpha shown), for the review."""
    preview = colour[::-1].copy()
    grey = numpy.asarray((0.55, 0.57, 0.6), dtype=numpy.float32)
    preview[..., :3] = preview[..., :3] * preview[..., 3:4] + grey * (1.0 - preview[..., 3:4])
    preview[..., 3] = 1.0
    path = os.path.join(folder, "%s_eye_paint.jpg" % tag)
    face.write_image(path, preview)
    return path


# --------------------------------------------------------------------- main
def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []

    def option(name, default=""):
        return arguments[arguments.index(name) + 1] if name in arguments else default
    folder = os.path.abspath(os.path.join(ROOT, option("--out", OUT)))
    tags = option("--only", ",".join(VARIANTS)).split(",")
    save_blend = option("--save-blend")
    reference = option("--reference")
    measure_folder = option("--measure")
    rig = bpy.data.objects.get("EchoRig")
    eye = bpy.data.objects.get("Eye")
    cube = bpy.data.objects.get("Cube")
    if rig is None or eye is None or cube is None:
        raise SystemExit("EYES: EchoRig, Eye and Cube are needed in %s" % bpy.data.filepath)
    print("EYE VARIANTS %s" % bpy.data.filepath)
    base_triangles = face.model_triangles()
    eye_triangles = face.triangles(eye)
    action = face.rig_to_rest(rig)
    head_tree = face.surface_tree(cube)
    frames = Frames(rig, cube, head_tree)
    print("  eye centres (rest): left %s, right %s; mirror plane x %.4f"
          % (tuple(round(c, 4) for c in frames.left[0]), tuple(round(c, 4) for c in frames.right[0]), frames.middle_x()))
    if measure_folder:
        os.makedirs(measure_folder, exist_ok=True)
        rig.animation_data.action = action
        face.rig_to_rest(rig)
        rig.animation_data.action = action
        measure(measure_folder, rig, eye, cube, head_tree, frames)
        return
    os.makedirs(folder, exist_ok=True)
    weights_of = face.skin_weights(cube)
    eye_bottom, chin = face_landmarks(eye, head_tree, frames.middle_x())
    mouth_z = eye_bottom - face.MOUTH_SHARE * (eye_bottom - chin)

    collection = bpy.data.collections.new("Eye variants (not exported)")
    bpy.context.scene.collection.children.link(collection)
    mouth = build_mouth(MOUTH, frames.middle_x(), mouth_z, head_tree, collection, rig, weights_of)
    built = {}
    for tag in tags:
        variant = VARIANTS[tag]
        colour = paint(variant)
        print("  %s: painted" % variant["label"])
        material = eye_material("EyeVariant" + tag, colour)
        decal = build_decal("EyeDecal" + tag, cube, rig, frames, collection, material)
        built[tag] = decal
        paint_preview(folder, tag, colour)
        bpy.context.view_layer.update()
        decal_triangles = face.triangles(decal)
        added = decal_triangles + face.triangles(mouth) - eye_triangles
        print("  %s: eye decal %d triangles (the Eye had %d), mouth %d"
              " -> the model would have %d (budget %d)%s"
              % (variant["label"], decal_triangles, eye_triangles, face.triangles(mouth),
                 base_triangles + added, TRIANGLE_BUDGET,
                 "" if base_triangles + added <= TRIANGLE_BUDGET else "  OVER BUDGET"))

    # How far the decal sits off the skin at the eyes (rest), as rendered.
    for tag, decal in built.items():
        skin_subdivision = next(m for m in cube.modifiers if m.type == "SUBSURF")
        viewport_levels = skin_subdivision.levels
        skin_subdivision.levels = skin_subdivision.render_levels  # (the wrap's target as rendered)
        render_state(decal, True)
        tree = face.surface_tree(decal)
        render_state(decal, False)
        skin_subdivision.levels = viewport_levels
        gaps = []
        for right in (False, True):
            for a in (-0.012, -0.004, 0.004):
                for b in (-0.012, 0.0, 0.012):
                    point = frames.world(a, b, right, 0.05)
                    facing = frames.side(right)[3]
                    on_skin = head_tree.ray_cast(point, -facing, 0.2)
                    on_decal = tree.ray_cast(point, -facing, 0.2)
                    if on_skin[0] is not None and on_decal[0] is not None:
                        gaps.append(on_skin[3] - on_decal[3])
        print("  %s: decal over the skin by %.3f..%.3f mm" % (VARIANTS[tag]["label"], min(gaps) * 1e3, max(gaps) * 1e3))
        break

    rig.animation_data.action = action
    bpy.context.scene.frame_set(FRAME)
    bpy.context.view_layer.update()
    studio = face.Studio()
    eye.hide_render = True
    files = {}
    for tag in tags:
        for other, decal in built.items():
            decal.hide_render = other != tag
        files[tag] = render_variant(studio, tag, folder, rig, mouth, frames)
        print("  %s: %d picture(s)" % (VARIANTS[tag]["label"], len(files[tag])))
    checks = os.path.abspath(os.path.join(ROOT, option("--checks", folder)))
    os.makedirs(checks, exist_ok=True)
    for path in side_checks(studio, checks, rig, frames):
        print("  check: %s" % path)
    contact_sheet(studio, folder, files, tags)
    if reference:
        reference_compare(studio, files, tags, reference)
    if save_blend:
        for tag, decal in built.items():
            decal.hide_render = tag != tags[0]
            decal.hide_set(tag != tags[0])
        eye.hide_set(True)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(os.path.join(ROOT, save_blend)), copy=True)
        print("  saved a copy with the variants: %s" % save_blend)
    eye.hide_render = False
    print("EYE VARIANTS: %s done, echo_model.blend not changed" % ", ".join(VARIANTS[t]["label"] for t in tags))


if __name__ == "__main__":
    main()
