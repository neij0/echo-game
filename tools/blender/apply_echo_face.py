"""Echo's face on the hand-made model: the eyes, option B's mouth and, in one
version, soft brows and a light blush (the applied version: "Eyes+Brows").

History. The user picked face option B "Soft" (2026-12-17), then its eye
variant B+ (2026-12-20). On the model the B+ eyes read tall, narrow and
close-set (cross-eyed), so a wide eye followed (b82008a: 1.40 : 1, a small
round iris, white at both corners). Beside the user's reference picture that
eye read like a plain human eye, not a magical one, so the user asked
(2026-12-20) for the face to follow the reference closely and look premium
in close-ups (proportions and style only: nothing of the picture is copied,
traced or sampled; it stays read only):
- the iris much bigger, a tall oval filling most of the eye's height and
  width; the white only a small sliver at the inner corner and a thin one at
  the outer corner;
- a thick dark navy liner sitting directly ON the top edge (no gap), following
  its curve and ending in the soft outer lash flick; a thin lower line at the
  outer bottom;
- the paint: deep blue-teal at the top fading to bright glowing cyan at the
  bottom, radial streaks, a dark pupil, one big oval highlight at the top and
  two small ones lower, a soft cyan glow in the lower iris;
- the eye big and rounded, the spacing kept; the pupils centred and parallel
  seen from the front and from 3/4 (the head's curvature is measured: see
  gaze_iris_a);
- from the review: no hard line in the inner corner's white (the lid's shade
  is now weighted by height, a smooth function, instead of switching between
  the upper and lower edge: the old switch made the line), and no bump where
  the liner meets the flick (the liner's width is one smooth profile round
  the whole outline, LINER_PROFILE, and the flick is a shape whose edges leave
  the liner's own edges along their tangent, flick_polygon).
Two versions are rendered for the pick (copies: --versions never saves):
"Eyes" (the eyes, B's mouth) and "Eyes+Brows" (the same plus soft thin brows
and a light blush on the cheeks).
The user picked "Eyes+Brows" (2026-12-21), after a sculpt pass on the lower
face (tools/blender/sculpt_echo_face.py: a tiny nose bump, soft cheeks, a
small chin, a smooth chin-to-neck line; it writes BACKUP, the base this
script starts from), with: the blush one soft round patch from every side
(it is painted into the eye texture now, under each eye: the separate blush
decal's flat faces left sharp wedges in it), a bright glowing cyan lower iris
(LOW_GLOW*, a weaker iris edge at the bottom; the glow mask keeps its hue:
a pixel over 1 is scaled by its brightest channel, it clipped to white and
bloomed white before), the brows at 512 x 256, the mouth at MOUTH_Z (the
smooth chin left no crease to find it by) with every shape key but the
first at 0 (Blender adds a key at 1, and the glTF carries the values as the
default weights: the mouth showed all three at once), and DECAL_RINGS rings
of skin round each decal (fewer let its border float off the skin).

What it builds (from BACKUP, the model with the sculpted lower face and no
face parts, written only by sculpt_echo_face.py, never by this script):
- "Eyes": both eyes' decal, one object, one material ("Eyes"), two packed
  textures: "EchoEyes" (TEXTURE, 1024 x 512, her right eye in its left half:
  the colour, lit share baked in, alpha = the outline) and "EchoEyesGlow"
  (GLOW_TEXTURE, 512 x 256, RGB: the glow: the iris, the pupil left out, a
  faint touch on the highlights; liner and white do not glow). The skin's own
  faces round each eye at the game's subdivision, with the skin's bone weights
  and Armature, lifted off the skin ("Lift", the export and the viewport);
  renders lay it onto the finer render skin ("RenderSubdivision" +
  "RenderOnSkin", render only).
- "Mouth": option B's mouth strip, centred on the body's mirror plane, shape
  keys neutral (a gentle smile) / smile / open / sad; material "Mouth".
- with --brows: "Brows", one more decal of the same kind, its own material and
  packed texture (BROW_TEXTURE, no glow), and the blush painted into
  "EchoEyes" under each eye (BLUSH_*). Every decal renders on a finer
  subdivision (RENDER_DECAL_LEVELS) projected onto the skin within
  RENDER_PROJECT_LIMIT (long flat render faces sagged under the curved skin).
- the old "Eye" moves to the excluded collection "Echo sources (not
  exported)" (kept, never exported).

Overwrite guard. Applying saves over MODEL. It refuses (and says what
differs) when MODEL has changes that are not in BACKUP: its body (every
object, mesh, armature, action, material, collection apart from the face
parts) is compared with BACKUP's, and the whole file with the fingerprint
stored at the last apply (FINGERPRINT_PROPERTY: hand edits to the face parts
count too). --force overwrites anyway, after printing the warning.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/apply_echo_face.py
      (applies "Eyes"; -- --brows applies "Eyes+Brows"; -- --force skips the
       guard; -- --output <blend> saves there instead of MODEL)
  ... -- --check              (only the overwrite guard on the open file)
  ... -- --measure            (the design seen from the front; saves nothing)
  ... -- --paint <folder>     (the eye paint and glow previews only)
  ... -- --versions <folder> [--before <close-up jpg>] [--reference <png>]
         (both versions built in memory from BACKUP, nothing saved: per
          version the face front and 3/4, the close-up, the four expressions,
          the full body, both temples; versions_sheet.jpg; --reference: the
          close-ups and the faces beside that picture (read only), written to
          docs/ref/ only)
  ... -- --pictures <folder> [--before <jpg>] [--reference <png>]
         (on the applied model, saves nothing: the same set for that model)

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
Design numbers are millimetres in her left eye's own frame (a = outwards,
away from the nose, b = up, from the eye's centre); the right eye is its mirror.
"""

import hashlib
import math
import os
import sys

import bpy
import numpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_eye_variants as eyes  # noqa: E402  (helpers; nothing runs)

face = eyes.face
ROOT = face.ROOT
PASS_PROPERTY = "echo_face_pass"
FINGERPRINT_PROPERTY = "echo_face_fingerprint"
MODEL = os.path.join("art", "echo", "echo_model.blend")
BACKUP = os.path.join("art", "echo", "backup", "echo_model_before_eyes.blend")
EYES_NAME = "Eyes"
EYES_IMAGE = "EchoEyes"
GLOW_IMAGE = "EchoEyesGlow"
MOUTH_NAME = "Mouth"
BROWS_NAME = "Brows"
BROWS_IMAGE = "EchoBrows"
BLUSH_NAME = "Blush"
# The mouth's height (m, rest pose): in the gentle dip of the sculpted profile
# between the nose and the chin (sculpt_echo_face.py), where B's mouth was
# before the sculpt (it was found from the chin then; the sculpted chin is a
# smooth curve).
MOUTH_Z = 0.8040
BLUSH_IMAGE = "EchoBlush"  # (the blush's own decal before it moved into EchoEyes)
FACE_PARTS = (EYES_NAME, MOUTH_NAME, BROWS_NAME, BLUSH_NAME)
FACE_IMAGES = (EYES_IMAGE, GLOW_IMAGE, BROWS_IMAGE, BLUSH_IMAGE)
COLLECTION = "Echo"
SOURCES = "Echo sources (not exported)"
REFERENCE_COMPARE = os.path.join("docs", "ref", "echo_eyes_vs_reference.jpg")
REFERENCE_FACE_COMPARE = os.path.join("docs", "ref", "echo_face_vs_reference.jpg")
# The profile reference (proportions only, read only) and the comparison.
PROFILE_REFERENCE = os.path.join("docs", "ref", "echo_profile_ref.png")
REFERENCE_PROFILE_COMPARE = os.path.join("docs", "ref", "echo_profile_vs_reference.jpg")
# Pictures of the chin and the neck while the head moves (action, frame) and
# both profiles: rest-pose aim point (x from the mirror plane, y, z), views
# (directions in the head's frame), size, scale (m).
NECK_POSES = (("Idle", 1), ("Idle", 40), ("Swim", 10), ("Swim", 30))
NECK_TARGET = (0.0, -0.072, 0.792)
NECK_VIEWS = {"side": (1.0, 0.0, 0.0), "below": (-0.55, -1.0, -0.55)}
NECK_SIZE = (640, 640)
NECK_SCALE = 0.13
PROFILE_TARGET = (0.0, -0.060, 0.830)
PROFILE_SIZE = (900, 900)
PROFILE_SCALE = 0.19
VERSIONS = (("eyes", "Eyes", False), ("eyes_brows", "Eyes+Brows", True))
GAP = 12

# ------------------------------------------------------------------- the decal
# Square of skin (and texture) per eye, metres.
DECAL_EXTENT = 0.060
# The eye's centre: the Eye.L bone's head laid onto the skin, moved this far
# (a outwards, b up; metres): keeps the inner corners 28 mm apart.
EYE_CENTRE_SHIFT = (-0.0069, 0.0)
# A face of the skin counts when it lies this close to the eye's centre along
# its facing (the eye's outer corner reaches round the side of the head).
DECAL_DEPTH = 0.03
# The colour (RGBA) and the glow (RGB), one square per eye in each.
TEXTURE = (1024, 512)
GLOW_TEXTURE = (512, 256)

# ----------------------------------------------------------------- the outline
# Her left eye, (a, b) mm: a smooth closed curve (centripetal Catmull-Rom)
# from the outer corner over the top, down round the inner corner, along the
# bottom and back up. Big and rounded: the outer corner high (where the flick
# leaves), a gentle arch on top, a round inner side, a full round bottom.
OUTLINE = (
    (16.0, 13.4),
    (11.8, 17.2),
    (6.3, 18.9),
    (0.4, 19.1),
    (-5.3, 17.9),
    (-10.3, 14.7),
    (-14.2, 9.7),
    (-16.2, 3.1),
    (-16.2, -4.2),
    (-14.4, -11.0),
    (-10.3, -16.3),
    (-4.6, -19.0),
    (1.7, -18.9),
    (7.5, -16.5),
    (12.3, -11.7),
    (15.5, -5.1),
    (16.9, 2.2),
    (16.9, 8.6),
)
EDGE_SOFT = eyes.EDGE_SOFT

# ------------------------------------------------------------ liner and flick
LINER = (0.030, 0.050, 0.125)  # dark navy
# The liner's width (mm) inside / outside the edge at each OUTLINE point,
# one smooth profile round the whole eye (periodic Catmull-Rom between the
# points): thick on the top, thickest at the outer top, wrapping round the
# inner corner and thinning down the inner side, nothing along the bottom,
# then the thin lower line up the outer bottom and side into the corner.
LINER_PROFILE = (
    (2.6, 0.75),
    (2.9, 0.85),
    (2.8, 0.80),
    (2.5, 0.70),
    (2.1, 0.60),
    (1.7, 0.50),
    (1.25, 0.40),
    (0.85, 0.25),
    (0.40, 0.10),
    (0.0, 0.0),
    (0.0, 0.0),
    (0.0, 0.0),
    (0.0, 0.0),
    (0.16, 0.10),
    (0.38, 0.22),
    (0.42, 0.24),
    (0.08, 0.05),
    (0.0, 0.0),
)
# The flick: its edges leave the liner's own edges this far along the top
# (mm from the outer corner), along the liner's direction there, and meet at
# the tip (from the outer corner, a, b mm); BEND = how far each edge keeps
# the liner's direction before it turns to the tip (upper, lower; mm).
FLICK_START = 3.6
FLICK_TIP = (8.6, 3.6)
FLICK_BEND = (3.4, 4.6)
FLICK_SAMPLES = 40

# -------------------------------------------------------------------- the iris
# A tall oval: radii (a, b) mm and the centre's height; its across position
# is measured (gaze_iris_a) so that the iris sits in the middle of the eye
# seen from the front. Its top goes under the liner, its bottom meets the
# lower edge; the white shows only at the sides.
IRIS_RADII = (13.4, 18.8)
IRIS_B = -0.6
IRIS_TOP = (0.020, 0.170, 0.360)     # deep blue-teal
IRIS_MID = (0.050, 0.600, 0.860)
IRIS_BOTTOM = (0.250, 0.850, 0.980)  # bright glowing cyan
# Where (iris share up, + = up) the colour is all top / middle / all bottom.
IRIS_GRADIENT = (0.62, 0.05, -0.45)
# A darker cap at the top, the lid's shadow on the iris: from / to (share up),
# its colour and strength.
IRIS_CAP = (0.30, 0.85)
IRIS_CAP_COLOR = (0.008, 0.060, 0.170)
IRIS_CAP_SHARE = 0.75
# Radial streaks from the pupil out (three sets of light lines, one dark).
STREAK_COUNTS = (31, 53, 79)
STREAK_SHARPNESS = 9.0
STREAK_LIGHT = (0.520, 0.880, 1.000)
STREAK_LIGHT_SHARE = 0.30
STREAK_DARK = (0.000, 0.090, 0.200)
STREAK_DARK_SHARE = 0.24
# The soft cyan glow in the lower iris: centre (share up), size (share of the
# radii), colour, strength.
LOW_GLOW_AT = -0.55
LOW_GLOW_SIZE = (0.92, 0.62)
LOW_GLOW = (0.380, 0.930, 1.000)
LOW_GLOW_SHARE = 0.80
# ... and this much more glow there (the emission texture).
LOW_GLOW_EMISSION = 1.8
# A soft darker band inside the iris edge (a shade, not a line).
IRIS_EDGE = (0.82, 0.55)
IRIS_EDGE_COLOR = (0.005, 0.080, 0.210)
# ... only this share of it at the bottom (from / to share up), so the lower
# iris glows right down to the edge.
IRIS_EDGE_LOW = 0.30
IRIS_EDGE_LOW_SPAN = (-0.65, 0.15)
# The pupil from the iris centre (a, b) mm, its radii, colour.
PUPIL_OFFSET = (0.0, 2.4)
PUPIL_RADII = (4.6, 7.0)
PUPIL = (0.020, 0.065, 0.185)
# Highlights: (offset from the pupil centre (screen across: + = the viewer's
# right on both eyes, up), radii, strength), mm: the big oval at the top, two
# small ones lower.
HIGHLIGHTS = (
    ((-3.5, 3.4), (3.0, 4.1), 1.0),
    ((3.2, -11.6), (1.4, 1.05), 0.9),
    ((-4.4, -10.2), (0.72, 0.64), 0.75),
)
HIGHLIGHT_SOFT = 0.14

# ------------------------------------------------------------------ the white
SCLERA = (0.870, 0.925, 0.990)
# The upper lid's shade on the white (and a little on the iris): depth inside
# the edge (mm) and strength, weighted by height (LID_SPLIT: b mm where it is
# none / all): one smooth function, no line where the edges meet.
SCLERA_SHADE = (0.470, 0.580, 0.770)
LID_SHADE = (3.0, 0.70)
LID_SPLIT = (-5.0, 5.0)
LID_SHADE_ON_IRIS = 0.40
# Inside the lower edge: a soft shade, never a line: width (mm), strength.
LOWER_SHADE_COLOR = (0.560, 0.660, 0.820)
LOWER_SHADE = (1.6, 0.50)
LOWER_SHADE_ON_IRIS = 0.08

# ------------------------------------------------------------- light and glow
# Lit share (the base colour = the paint x this): the white, the liner and the
# highlights are lit like the skin; the iris less, it glows instead.
IRIS_LIT = 0.35
# ... except in the lower glow, which is this much more lit (bright cyan in
# any light, not only where it blooms).
LOW_GLOW_LIT = 0.6
# The glow (the emission texture): the iris paint, the pupil left out; the
# highlights get this share of white (bright in the dark, no bloom).
HIGHLIGHT_GLOW = 0.35
# Emission strength (glTF: the emissive factor; Godot multiplies it by the
# glow energy of "Eyes" in echo_final.tscn).
EYE_GLOW = 0.9
EYE_ROUGHNESS = 0.55
EYE_SPECULAR = 0.04

# --------------------------------------------------------- brows and blush
# Decals of their own, in their own frames (centre from the eye's centre,
# a outwards, b up, mm), square size (m; as big as the eyes': a smaller square
# catches none of the cage's faces), texture (both sides), the painted part
# (a0, b0, a1, b1 mm: the decal is trimmed to it).
# Brows: thin soft crescents over the inner half of each eye, the inner end
# lower and blunt, rising to a peak and tapering to a point outwards; pale
# blue-grey, a little lighter at the edges.
BROW_OFFSET = (-4.6, 26.0)
BROW_EXTENT = DECAL_EXTENT
BROW_TEXTURE = (512, 256)
# Upper and lower edge: quadratic (inner end, bend, outer tip), mm.
BROW_UPPER = ((-10.0, -1.2), (-1.8, 7.4), (9.8, -0.3))
BROW_LOWER = ((-9.7, -3.2), (-0.8, 4.6), (9.8, -0.3))
BROW_COLOR = (0.470, 0.540, 0.680)
BROW_EDGE_COLOR = (0.640, 0.700, 0.820)
BROW_ALPHA = 0.92
BROW_BOX = (-11.5, -5.5, 11.5, 9.0)
BROW_SOFT = 0.30
# Blush (with the brows): a soft pink oval on each cheek, under the eye's
# outer corner (second review: below the outer half of the iris it sat on the
# front of the face, on the snout seen in profile), painted into the eyes' own texture under the eye (no decal
# of its own: one edge less to cut it, and no triangles of its own): centre
# from the eye's centre (a outwards, b up, mm), radii, colour, strength; it
# fades out before the texture's border (BLUSH_BORDER mm inside it), and the
# eyes' decal reaches over it (BLUSH_REACH radii).
# Gameplay polish (2026-12-21): it read as two small pink dots (a steep
# falloff, exp(-2.2 r^2), radii 11.5 x 7 mm, strength 0.45), so it is wider and
# softer now: a gentle falloff (BLUSH_FALLOFF), a lower peak, a slightly warmer
# centre (BLUSH_CENTRE_COLOR) fading into a cooler pink edge, and it fades out
# well inside the texture (BLUSH_BORDER) so no edge of it is ever straight.
BLUSH_OFFSET = (13.5, -19.5)
BLUSH_RADII = (13.0, 8.5)
BLUSH_COLOR = (0.960, 0.620, 0.680)
BLUSH_CENTRE_COLOR = (0.975, 0.540, 0.560)
BLUSH_CENTRE_SHARE = 2.5   # the warm centre: exp(-this x r^2)
BLUSH_FALLOFF = 1.5        # strength exp(-this x r^2), r = 1 on the radii
BLUSH_CUT = (1.6, 2.1)     # ... and to nothing between these r
BLUSH_ALPHA = 0.34
BLUSH_BORDER = 5.0
BLUSH_REACH = 2.1
# The texture is laid flat in the eye's frame, and under the eye's outer
# corner the cheek turns to the side: an oval painted flat came out as a long
# streak round the cheek. So the oval is measured along the skin (the
# distance over the surface from its centre, along a and along b), measured
# once per build (measure_blush_surface: rays along the eye's facing, every
# BLUSH_SURFACE_STEP pixels). None = flat (no skin measured).
BLUSH_SURFACE = None
BLUSH_SURFACE_STEP = 2
# Off the skin (m): under the eyes' lift where the decals overlap.
EXTRA_LIFT = 0.0003
# Rings of the skin's cage faces round each decal's faces before the patch is
# subdivided on its own (the variants' helpers used 2): the patch's border
# does not follow the skin (a border keeps to the cage, up to 20 mm off the
# coarse head), and the faces kept after the trim must lie well inside it,
# or a decal floats off the cheek's side. More rings add no triangles: the
# trim keeps the same faces.
DECAL_RINGS = 4
eyes.DECAL_RINGS = DECAL_RINGS
# The decals keep the skin's faces that turn this far from the eye's facing
# (its dot product with their normal; the helper's 0.2 cut the blush on the
# cheek, where the skin turns to the side, in a straight edge).
DECAL_MIN_FACING = 0.0
eyes.DECAL_MIN_FACING = DECAL_MIN_FACING
# Renders only: how far (m) a decal's point may move to reach the finer render
# skin (it is 1-2 mm at most). Unlimited, a point on the cheek could snap out
# onto the cheek tuft's surface (slivers and streaks of paint in the pictures).
RENDER_PROJECT_LIMIT = 0.004
# Renders only: the decals' own subdivision before they are laid on the render
# skin (the variants' helpers used 1): a long flat face sags under the curved
# skin by more than the lift (the skin shows through it in thin wedges).
RENDER_DECAL_LEVELS = 3


def render_settings(decal, lift):
    wrap = decal.modifiers["RenderOnSkin"]
    wrap.offset = lift
    wrap.project_limit = RENDER_PROJECT_LIMIT
    decal.modifiers["RenderSubdivision"].render_levels = RENDER_DECAL_LEVELS


# ------------------------------------------------------------------- design
def polygon():
    return eyes.outline_polygon({"outline": tuple((a, b, False) for a, b in OUTLINE), "tip": None})


def shares_of(dense):
    closed = numpy.vstack([dense, dense[:1]])
    lengths = numpy.r_[0.0, numpy.cumsum(numpy.linalg.norm(numpy.diff(closed, axis=0), axis=1))]
    return lengths[:-1] / lengths[-1], lengths


def liner_profile(dense):
    """(w_in, w_out) mm at every sample of the dense outline: periodic
    Catmull-Rom between the LINER_PROFILE values (C1: no kink, no bump)."""
    keys = numpy.asarray(LINER_PROFILE, dtype=numpy.float64)
    count = len(keys)
    per = len(dense) // count
    values = numpy.empty((len(dense), 2))
    for index in range(len(dense)):
        span, step = divmod(index, per)
        t = step / per
        p0, p1, p2, p3 = (keys[(span + k) % count] for k in (-1, 0, 1, 2))
        values[index] = 0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
                               + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t ** 3)
    return numpy.maximum(values, 0.0)


def quadratic(p0, p1, p2, samples):
    t = numpy.linspace(0.0, 1.0, samples)[:, None]
    return (1 - t) ** 2 * p0 + 2 * (1 - t) * t * p1 + t ** 2 * p2


def flick_polygon(dense, profile):
    """The flick as a closed shape: its upper edge leaves the liner's outer
    edge, its lower edge the liner's inner edge, FLICK_START along the top,
    both along the liner's direction there (so the liner runs into it with no
    step), and they meet at the tip."""
    _shares, lengths = shares_of(dense)
    k = int(numpy.searchsorted(lengths, FLICK_START))
    point = dense[k]
    toward = dense[k - 1] - dense[k + 1]
    toward /= numpy.linalg.norm(toward)
    normal = numpy.array((-toward[1], toward[0]))
    if normal.dot(point) < 0.0:
        normal = -normal
    w_in, w_out = profile[k]
    upper0 = point + normal * w_out
    lower0 = point - normal * w_in
    tip = dense[0] + numpy.asarray(FLICK_TIP)
    upper = quadratic(upper0, upper0 + toward * FLICK_BEND[0], tip, FLICK_SAMPLES)
    lower = quadratic(lower0, lower0 + toward * FLICK_BEND[1], tip, FLICK_SAMPLES)
    return numpy.vstack([upper, lower[::-1][1:]])


def trim_box(flick):
    """The painted part of one eye (outline + liner + flick), metres, with the
    trim margin."""
    a = [p[0] for p in OUTLINE] + list(flick[:, 0])
    b = [p[1] for p in OUTLINE] + list(flick[:, 1])
    margin = eyes.DECAL_TRIM_MARGIN * 1000.0 + max(w for _w, w in LINER_PROFILE)
    return (((min(a) - margin) / 1000.0, (min(b) - margin) / 1000.0),
            ((max(a) + margin) / 1000.0, (max(b) + margin) / 1000.0))


def shapes():
    dense = polygon()
    profile = liner_profile(dense)
    return dense, profile, flick_polygon(dense, profile)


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
    top = front.point(iris_a, max(b for _a, b in OUTLINE) - LINER_PROFILE[3][0])[1]
    bottom = front.point(iris_a, IRIS_B - IRIS_RADII[1])[1]
    print("  seen from the front (mm): eye %.1f wide x %.1f tall (%.2f : 1), inner corner x %.1f,"
          " outer x %.1f; gap between the eyes %.1f"
          % (width, height, width / height, min(xs), max(xs), 2.0 * min(xs)))
    print("  iris: design a %.2f mm; seen from the front %.1f..%.1f (%.0f %% of the eye's width), middle %.2f"
          " (eye middle %.2f); white inside %.1f, outside %.1f; shows %.1f mm tall (%.0f %% of the eye);"
          " pupil at x %.1f z %.1f"
          % (iris_a, left, right, 100.0 * (right - left) / width, 0.5 * (left + right),
             0.5 * (min(xs) + max(xs)), left - min(xs), max(xs) - right,
             top - max(bottom, min(zs)), 100.0 * (top - max(bottom, min(zs))) / height, pupil[0], pupil[1]))
    return width / height


# -------------------------------------------------------------------- paint
def pixel_mm(size, extent=DECAL_EXTENT):
    width, height = size[0] // 2, size[1]
    rows, columns = numpy.mgrid[0:height, 0:width].astype(numpy.float64)
    a = ((columns + 0.5) / width - 0.5) * extent * 1000.0
    b = ((rows + 0.5) / height - 0.5) * extent * 1000.0
    return a, b


def iris_paint(iris_a, a, b, screen):
    """The iris over the whole square: (colour, shine, edge share, pupil,
    the lower glow's shape)."""
    smooth, mix = eyes.smoothstep, eyes.mix
    ca, cb = iris_a, IRIS_B
    ra, rb = IRIS_RADII
    qx, qy = (a - ca) / ra, (b - cb) / rb
    edge = numpy.hypot(qx, qy)
    colour = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
    colour[:] = IRIS_TOP
    top, middle, bottom = IRIS_GRADIENT
    colour = mix(colour, IRIS_MID, smooth(top, middle, qy))
    colour = mix(colour, IRIS_BOTTOM, smooth(middle, bottom, qy))
    colour = mix(colour, IRIS_CAP_COLOR, smooth(IRIS_CAP[0], IRIS_CAP[1], qy) * IRIS_CAP_SHARE)
    pa, pb = ca + PUPIL_OFFSET[0], cb + PUPIL_OFFSET[1]
    pra, prb = PUPIL_RADII
    angle = numpy.arctan2((b - pb) / prb, (a - pa) / pra)
    radius = numpy.hypot((a - pa) / pra, (b - pb) / prb)
    light = numpy.zeros(a.shape)
    for index, count in enumerate(STREAK_COUNTS):
        wobble = 0.9 * numpy.sin(angle * (3 + 2 * index) + index * 1.7)
        light = numpy.maximum(light, (0.5 + 0.5 * numpy.cos(count * angle + wobble + index)) ** STREAK_SHARPNESS)
    dark = (0.5 + 0.5 * numpy.cos(41 * angle + 0.6 * numpy.sin(5 * angle) + 2.1)) ** STREAK_SHARPNESS
    band = smooth(0.85, 1.4, radius) * (1.0 - smooth(0.80, 1.0, edge))
    upper = 0.6 + 0.4 * smooth(-0.6, 0.5, qy)
    colour = mix(colour, STREAK_LIGHT, light * band * upper * STREAK_LIGHT_SHARE)
    colour = mix(colour, STREAK_DARK, dark * band * STREAK_DARK_SHARE)
    glow = 1.0 - smooth(0.0, 1.0, numpy.hypot(qx / LOW_GLOW_SIZE[0], (qy - LOW_GLOW_AT) / LOW_GLOW_SIZE[1]))
    colour = mix(colour, LOW_GLOW, glow ** 1.5 * LOW_GLOW_SHARE)
    edge_share = IRIS_EDGE_LOW + (1.0 - IRIS_EDGE_LOW) * smooth(IRIS_EDGE_LOW_SPAN[0], IRIS_EDGE_LOW_SPAN[1], qy)
    colour = mix(colour, IRIS_EDGE_COLOR, smooth(IRIS_EDGE[0], 1.0, edge) * IRIS_EDGE[1] * edge_share)
    pupil = 1.0 - smooth(0.62, 1.08, radius)
    colour = mix(colour, PUPIL, pupil * 0.95)
    shine = numpy.zeros(a.shape)
    for (ox, oy), (rx, ry), strength in HIGHLIGHTS:
        oval = numpy.hypot((a - (pa + ox * screen)) / rx, (b - (pb + oy)) / ry)
        shine = numpy.maximum(shine, (1.0 - smooth(1.0 - HIGHLIGHT_SOFT, 1.0, oval)) * strength)
    colour = mix(colour, (1.0, 1.0, 1.0), shine)
    return colour, shine, edge, pupil, glow ** 1.5


def paint_eye(iris_a, fields, a, b, screen):
    """One eye's square: (colour RGBA with the lit share baked in, glow RGB,
    the plain paint RGBA for the preview)."""
    distance, w_in, w_out, flick_distance = fields
    smooth, mix = eyes.smoothstep, eyes.mix
    inside = smooth(-EDGE_SOFT, EDGE_SOFT, distance)
    band = (smooth(-w_out - EDGE_SOFT, -w_out + EDGE_SOFT, distance)
            * (1.0 - smooth(w_in - EDGE_SOFT, w_in + EDGE_SOFT, distance))
            * smooth(0.03, 0.15, w_in + w_out))
    liner = numpy.maximum(band, smooth(-EDGE_SOFT, EDGE_SOFT, flick_distance))
    iris, shine, iris_edge, pupil, low_glow = iris_paint(iris_a, a, b, screen)
    soft = EDGE_SOFT / min(IRIS_RADII)
    iris_cover = 1.0 - smooth(1.0 - soft, 1.0 + soft, iris_edge)
    # the lids' shades: by the distance to the edge (continuous) x a smooth
    # weight by height (upper lid above, lower edge below)
    up = smooth(LID_SPLIT[0], LID_SPLIT[1], b)
    lid = (1.0 - smooth(0.0, LID_SHADE[0], distance)) * LID_SHADE[1] * up
    low = (1.0 - smooth(0.0, LOWER_SHADE[0], distance)) * LOWER_SHADE[1] * (1.0 - up)
    white = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
    white[:] = SCLERA
    white = mix(white, SCLERA_SHADE, lid)
    white = mix(white, LOWER_SHADE_COLOR, low)
    iris = mix(iris, IRIS_CAP_COLOR, lid * LID_SHADE_ON_IRIS * (1.0 - shine))
    iris = mix(iris, LOWER_SHADE_COLOR, low * LOWER_SHADE_ON_IRIS * (1.0 - shine))
    colour = mix(white, iris, iris_cover)
    colour = mix(colour, LINER, liner)
    alpha = numpy.maximum(inside, liner)
    lit = 1.0 - (1.0 - IRIS_LIT) * iris_cover * (1.0 - shine) * (1.0 - liner) * (1.0 - LOW_GLOW_LIT * low_glow)
    base = colour * lit[..., None]
    weight = (iris_cover * (1.0 - pupil) * (1.0 - shine) * (1.0 + LOW_GLOW_EMISSION * low_glow)
              + shine * HIGHLIGHT_GLOW) * inside * (1.0 - liner)
    glow = colour * weight[..., None]
    # The mask is 8-bit: a channel over 1 would clip, and the cyan of the lower
    # glow (0.38, 0.93, 1.0) x 2.8 would clip to white (it bloomed white).
    # Scale each pixel by its brightest channel instead: the hue stays.
    glow = glow / numpy.maximum(1.0, glow.max(axis=-1))[..., None]
    plain = numpy.dstack([colour, alpha]).astype(numpy.float32)
    return numpy.dstack([base, alpha]).astype(numpy.float32), glow.astype(numpy.float32), plain


def paint(iris_a, blush=False):
    """Both eyes (her right eye in the left half): colour RGBA at TEXTURE,
    glow RGB at GLOW_TEXTURE, and the plain paint for the preview; with the
    blush under them if asked."""
    a, b = pixel_mm(TEXTURE)
    dense, profile, flick = shapes()
    distance, share = eyes.outline_field(dense, a, b)
    shares, _lengths = shares_of(dense)
    wrap = numpy.r_[shares - 1.0, shares, shares + 1.0]
    w_in = numpy.interp(share, wrap, numpy.tile(profile[:, 0], 3))
    w_out = numpy.interp(share, wrap, numpy.tile(profile[:, 1], 3))
    flick_distance, _share = eyes.outline_field(flick, a, b)
    fields = (distance, w_in, w_out, flick_distance)
    # her right eye: +a (outwards) is the viewer's left
    halves = [paint_eye(iris_a, fields, a, b, screen) for screen in (-1.0, 1.0)]
    if blush:
        halves = [(with_blush(h[0], a, b), h[1], with_blush(h[2], a, b)) for h in halves]
    colour = numpy.concatenate([h[0] for h in halves], axis=1)
    glow = numpy.concatenate([h[1] for h in halves], axis=1)
    plain = numpy.concatenate([h[2] for h in halves], axis=1)
    factor = TEXTURE[0] // GLOW_TEXTURE[0]
    rows, columns = glow.shape[0] // factor, glow.shape[1] // factor
    glow = glow.reshape(rows, factor, columns, factor, 3).mean(axis=(1, 3))
    return colour, glow, plain


def paint_brows():
    """Both brows (the same design: a is outwards on both sides): RGBA."""
    smooth, mix = eyes.smoothstep, eyes.mix
    a, b = pixel_mm(BROW_TEXTURE, BROW_EXTENT)
    upper = quadratic(*(numpy.asarray(p) for p in BROW_UPPER), FLICK_SAMPLES)
    lower = quadratic(*(numpy.asarray(p) for p in BROW_LOWER), FLICK_SAMPLES)
    shape = numpy.vstack([upper, lower[::-1][1:]])
    distance, _share = eyes.outline_field(shape, a, b)
    cover = smooth(-BROW_SOFT, BROW_SOFT, distance)
    colour = numpy.zeros(a.shape + (3,), dtype=numpy.float32)
    colour[:] = BROW_EDGE_COLOR
    colour = mix(colour, BROW_COLOR, smooth(0.0, 0.6, distance))
    half = numpy.dstack([colour, cover * BROW_ALPHA]).astype(numpy.float32)
    return numpy.concatenate([half, half], axis=1)


def measure_blush_surface(frames, head_tree):
    """The distance over the skin from the blush's centre, along a and along
    b (mm), on one eye's square (her left eye; the right is its mirror)."""
    global BLUSH_SURFACE
    a, b = pixel_mm(TEXTURE)
    step = BLUSH_SURFACE_STEP
    coarse_a, coarse_b = a[::step, ::step], b[::step, ::step]
    centre, across, up, facing = frames.side(False)
    depth = numpy.zeros(coarse_a.shape)
    for (row, column), value in numpy.ndenumerate(coarse_a):
        origin = centre + across * (value / 1000.0) + up * (coarse_b[row, column] / 1000.0) + facing * 0.05
        hit = head_tree.ray_cast(origin, -facing, 0.2)
        depth[row, column] = (hit[0] - centre).dot(facing) * 1000.0 if hit[0] is not None else numpy.nan
    # past the head's edge: the last depth along the row (no slope there)
    for row in depth:
        good = numpy.flatnonzero(~numpy.isnan(row))
        if len(good):
            row[:] = numpy.interp(numpy.arange(len(row)), good, row[good])
    depth = numpy.nan_to_num(depth)
    da = coarse_a[0, 1] - coarse_a[0, 0]
    db = coarse_b[1, 0] - coarse_b[0, 0]
    along_a = numpy.sqrt(1.0 + numpy.gradient(depth, da, axis=1) ** 2) * da
    along_b = numpy.sqrt(1.0 + numpy.gradient(depth, db, axis=0) ** 2) * db
    u = numpy.cumsum(along_a, axis=1)
    v = numpy.cumsum(along_b, axis=0)
    column = int(numpy.argmin(numpy.abs(coarse_a[0] - BLUSH_OFFSET[0])))
    row = int(numpy.argmin(numpy.abs(coarse_b[:, 0] - BLUSH_OFFSET[1])))
    u = u - u[:, column:column + 1]
    v = v - v[row:row + 1, :]
    u = numpy.repeat(numpy.repeat(u, step, axis=0), step, axis=1)[:a.shape[0], :a.shape[1]]
    v = numpy.repeat(numpy.repeat(v, step, axis=0), step, axis=1)[:a.shape[0], :a.shape[1]]
    BLUSH_SURFACE = (u, v)


def blush_oval(a, b):
    """How far out on the blush's oval (1 = its radii), over the skin if it
    was measured."""
    if BLUSH_SURFACE is not None and BLUSH_SURFACE[0].shape == a.shape:
        du, dv = BLUSH_SURFACE
    else:
        du, dv = a - BLUSH_OFFSET[0], b - BLUSH_OFFSET[1]
    return numpy.hypot(du / BLUSH_RADII[0], dv / BLUSH_RADII[1])


def blush_cover(a, b):
    """The blush's strength over one eye's square (a outwards, b up, mm)."""
    smooth = eyes.smoothstep
    oval = blush_oval(a, b)
    half = DECAL_EXTENT * 500.0
    border = ((1.0 - smooth(half - BLUSH_BORDER, half, numpy.abs(a)))
              * (1.0 - smooth(half - BLUSH_BORDER, half, numpy.abs(b))))
    return (numpy.exp(-BLUSH_FALLOFF * oval ** 2) * (1.0 - smooth(BLUSH_CUT[0], BLUSH_CUT[1], oval)) * border
            * BLUSH_ALPHA)


def blush_colour(a, b):
    """The blush's colour: warmer in the centre, a cooler pink outwards."""
    centre = numpy.exp(-BLUSH_CENTRE_SHARE * blush_oval(a, b) ** 2)
    return eyes.mix(numpy.broadcast_to(numpy.asarray(BLUSH_COLOR, dtype=numpy.float32), a.shape + (3,)),
                    BLUSH_CENTRE_COLOR, centre)


def with_blush(colour, a, b):
    """One eye's colour RGBA (straight alpha) over the blush."""
    cover = blush_cover(a, b)
    alpha = colour[..., 3]
    total = alpha + cover * (1.0 - alpha)
    rgb = (colour[..., :3] * alpha[..., None]
           + blush_colour(a, b) * (cover * (1.0 - alpha))[..., None])
    rgb = rgb / numpy.maximum(total, 1e-6)[..., None]
    return numpy.dstack([rgb, total]).astype(numpy.float32)


def eyes_box(flick, blush):
    """The eyes' decal trim: the eye's painted part, and the blush's."""
    (a0, b0), (a1, b1) = trim_box(flick)
    if not blush:
        return (a0, b0), (a1, b1)
    margin = eyes.DECAL_TRIM_MARGIN
    a, b = pixel_mm(TEXTURE)
    inside = blush_oval(a, b) <= BLUSH_REACH
    ba0, ba1 = a[inside].min() / 1000.0, a[inside].max() / 1000.0
    bb0, bb1 = b[inside].min() / 1000.0, b[inside].max() / 1000.0
    return ((min(a0, ba0 - margin), min(b0, bb0 - margin)),
            (max(a1, ba1 + margin), max(b1, bb1 + margin)))


def extra_box(box):
    margin = eyes.DECAL_TRIM_MARGIN * 1000.0
    return (((box[0] - margin) / 1000.0, (box[1] - margin) / 1000.0),
            ((box[2] + margin) / 1000.0, (box[3] + margin) / 1000.0))


def packed_image(name, pixels, alpha):
    height, width = pixels.shape[:2]
    if not alpha:
        pixels = numpy.dstack([pixels, numpy.ones((height, width), dtype=numpy.float32)])
    image = bpy.data.images.new(name, width, height, alpha=alpha)
    image.alpha_mode = "STRAIGHT" if alpha else "NONE"
    image.pixels.foreach_set(numpy.ascontiguousarray(pixels, dtype=numpy.float32).ravel())
    image.pack()
    return image


def blended_material(name):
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
    return material


def add_texture(material, image, inputs, location):
    nodes = material.node_tree.nodes
    shader = nodes.get("Principled BSDF")
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.interpolation = "Linear"
    texture.extension = "EXTEND"  # the texture's edges are transparent / dark
    texture.location = (location, 0)
    links = material.node_tree.links
    links.new(texture.outputs["Color"], shader.inputs[inputs[0]])
    if len(inputs) > 1:
        links.new(texture.outputs["Alpha"], shader.inputs[inputs[1]])
    return shader


def eye_material(colour, glow):
    """Both eyes' one material: the colour texture is the base colour (its
    alpha the coverage, blended), the glow texture the emission (x EYE_GLOW).
    glTF: baseColorTexture, emissiveTexture + emissive factor, alpha BLEND."""
    material = blended_material(EYES_NAME)
    add_texture(material, packed_image(EYES_IMAGE, colour, True), ("Base Color", "Alpha"), -600)
    shader = add_texture(material, packed_image(GLOW_IMAGE, glow, False), ("Emission Color",), -300)
    shader.inputs["Emission Strength"].default_value = EYE_GLOW
    shader.inputs["Roughness"].default_value = EYE_ROUGHNESS
    shader.inputs["Specular IOR Level"].default_value = EYE_SPECULAR
    return material


def extra_material(name, image_name, pixels):
    material = blended_material(name)
    shader = add_texture(material, packed_image(image_name, pixels, True), ("Base Color", "Alpha"), -400)
    shader.inputs["Roughness"].default_value = 0.85
    shader.inputs["Specular IOR Level"].default_value = 0.1
    return material


# --------------------------------------------------------------------- build
def sources_collection():
    collection = bpy.data.collections.get(SOURCES)
    if collection is None:
        raise SystemExit("FACE: the collection '%s' is missing" % SOURCES)
    return collection


def measured(rig, cube):
    """The eye frames and the iris position, rest pose."""
    head_tree = face.surface_tree(cube)
    frames = eyes.Frames(rig, cube, head_tree, EYE_CENTRE_SHIFT)
    front = Front(frames, head_tree)
    iris_a = gaze_iris_a(front)
    return head_tree, frames, front, iris_a


def extra_decal(name, image_name, pixels, offset, extent, box, rig, cube, head_tree, echo):
    shift = (EYE_CENTRE_SHIFT[0] + offset[0] / 1000.0, EYE_CENTRE_SHIFT[1] + offset[1] / 1000.0)
    frames = eyes.Frames(rig, cube, head_tree, shift)
    material = extra_material(name, image_name, pixels)
    decal = eyes.build_decal(name, cube, rig, frames, echo, material, extent, extra_box(box), DECAL_DEPTH)
    decal.modifiers["Lift"].strength = EXTRA_LIFT
    render_settings(decal, EXTRA_LIFT)
    return decal


def build_face(brows):
    """Builds the face in the open BACKUP (rest pose for the measuring, the
    action put back after). Returns the new objects by name."""
    scene = bpy.context.scene
    if scene.get(PASS_PROPERTY):
        raise SystemExit("FACE: %s already has a face (scene property %s)" % (bpy.data.filepath, PASS_PROPERTY))
    rig = bpy.data.objects.get("EchoRig")
    eye = bpy.data.objects.get("Eye")
    cube = bpy.data.objects.get("Cube")
    echo = bpy.data.collections.get(COLLECTION)
    if rig is None or eye is None or cube is None or echo is None:
        raise SystemExit("FACE: EchoRig, Eye, Cube and the Echo collection are needed")
    for name in FACE_PARTS:
        if bpy.data.objects.get(name):
            raise SystemExit("FACE: '%s' already exists" % name)
    sources = sources_collection()

    before = face.model_triangles()
    action = face.rig_to_rest(rig)
    frame = scene.frame_current
    head_tree, frames, front, iris_a = measured(rig, cube)
    report(front, iris_a)
    if brows:
        measure_blush_surface(frames, head_tree)
    weights_of = face.skin_weights(cube)
    mouth_z = MOUTH_Z

    parts = {}
    mouth = eyes.build_mouth(eyes.MOUTH, frames.middle_x(), mouth_z, head_tree, echo, rig, weights_of)
    mouth.name = MOUTH_NAME
    mouth.data.name = MOUTH_NAME
    mouth.data.materials[0].name = MOUTH_NAME
    # Blender adds every shape key at 1.0 and the export carries the values
    # as the mesh's default weights (Godot shows them): the neutral smile
    # alone, the expressions off.
    for key in mouth.data.shape_keys.key_blocks[1:]:
        key.value = 0.0
    parts[MOUTH_NAME] = mouth
    colour, glow, _plain = paint(iris_a, brows)
    material = eye_material(colour, glow)
    _dense, _profile, flick = shapes()
    parts[EYES_NAME] = eyes.build_decal(EYES_NAME, cube, rig, frames, echo, material, DECAL_EXTENT,
                                        eyes_box(flick, brows), DECAL_DEPTH)
    render_settings(parts[EYES_NAME], eyes.DECAL_OFFSET)
    if brows:
        parts[BROWS_NAME] = extra_decal(BROWS_NAME, BROWS_IMAGE, paint_brows(), BROW_OFFSET, BROW_EXTENT, BROW_BOX,
                                        rig, cube, head_tree, echo)

    # The old Eye: kept, never exported.
    for collection in list(eye.users_collection):
        collection.objects.unlink(eye)
    sources.objects.link(eye)

    rig.animation_data.action = action
    scene.frame_set(frame)
    scene[PASS_PROPERTY] = True
    bpy.context.view_layer.update()
    after = face.model_triangles()
    print("  %s; Mouth shape keys %s; the model %d -> %d triangles"
          % (", ".join("%s %d triangles" % (name, face.triangles(item)) for name, item in parts.items()),
             ", ".join(key.name for key in mouth.data.shape_keys.key_blocks), before, after))
    return parts


# ----------------------------------------------------------- overwrite guard
def _digest(values):
    hasher = hashlib.sha1()
    for value in values:
        if isinstance(value, numpy.ndarray):
            hasher.update(numpy.round(value.astype(numpy.float64), 5).tobytes())
        else:
            hasher.update(repr(value).encode("utf-8"))
    return hasher.hexdigest()


def _rounded(matrix):
    return tuple(round(v, 5) for row in matrix for v in row)


def _settings(item):
    """The simple settings of a modifier / constraint (name -> value)."""
    values = []
    for prop in item.bl_rna.properties:
        if prop.is_readonly or prop.identifier in ("rna_type", "show_expanded", "is_active"):
            continue  # (read only: derived or per session, e.g. session_uid)
        try:
            value = getattr(item, prop.identifier)
        except AttributeError:
            continue
        if prop.type in ("BOOLEAN", "INT", "FLOAT", "ENUM", "STRING"):
            if getattr(prop, "is_array", False) or (prop.type != "STRING" and hasattr(value, "__len__")
                                                    and not isinstance(value, (str, set))):
                value = tuple(round(v, 5) if isinstance(v, float) else v for v in value)
            elif isinstance(value, float):
                value = round(value, 5)
            elif isinstance(value, set):
                value = tuple(sorted(value))
            values.append((prop.identifier, value))
        elif prop.type == "POINTER" and value is not None and hasattr(value, "name"):
            values.append((prop.identifier, value.name))
    return values


def _array(collection, key, width, dtype=numpy.float64):
    data = numpy.empty(len(collection) * width, dtype=dtype)
    if len(collection):
        collection.foreach_get(key, data)
    return data


def _attribute_values(attribute):
    for key, width in (("value", 1), ("vector", 3), ("color", 4)):
        try:
            sample = getattr(attribute.data[0], key) if len(attribute.data) else None
        except (AttributeError, IndexError):
            continue
        if sample is None:
            return numpy.empty(0)
        size = len(sample) if hasattr(sample, "__len__") else 1
        try:
            return _array(attribute.data, key, size)
        except (TypeError, RuntimeError):
            continue
    return numpy.asarray([len(attribute.data)], dtype=numpy.float64)


def _action_curves(action):
    try:
        return list(action.fcurves)
    except AttributeError:
        pass
    curves = []
    for layer in action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                curves.extend(bag.fcurves)
    return curves


def fingerprint(include_face):
    """A digest per datablock of what the model is made of (only datablocks
    in use). include_face False leaves out everything the face pass adds or
    moves (the face parts, their meshes / materials / images, where the old
    Eye lives, the pass's scene properties): the body, to compare with
    BACKUP."""
    skip = set() if include_face else set(FACE_PARTS)
    skip_images = set() if include_face else set(FACE_IMAGES)
    out = {}
    for item in bpy.data.objects:
        if item.users == 0 or item.name in skip:
            continue
        collections = () if (not include_face and item.name == "Eye") else \
            tuple(sorted(c.name for c in item.users_collection))
        out["object " + item.name] = _digest([
            item.type, item.parent.name if item.parent else "", item.parent_type, item.parent_bone,
            _rounded(item.matrix_basis), item.data.name if item.data else "", item.hide_render,
            collections, [(m.name, m.type, _settings(m)) for m in item.modifiers],
            [(c.name, c.type, _settings(c)) for c in item.constraints],
            [g.name for g in item.vertex_groups],
            item.animation_data.action.name if item.animation_data and item.animation_data.action else ""])
    for mesh in bpy.data.meshes:
        if mesh.users == 0 or mesh.name in skip:
            continue
        values = [len(mesh.vertices), len(mesh.polygons), _array(mesh.loops, "vertex_index", 1, numpy.int64),
                  [m.name if m else "" for m in mesh.materials]]
        for attribute in sorted(mesh.attributes, key=lambda x: x.name):
            if attribute.name.startswith("."):
                continue
            values.extend([attribute.name, attribute.domain, attribute.data_type, _attribute_values(attribute)])
        for layer in mesh.uv_layers:
            values.extend([layer.name, _array(layer.uv, "vector", 2)])
        weights = []
        for vertex in mesh.vertices:
            weights.extend((vertex.index, g.group, round(g.weight, 5)) for g in vertex.groups)
        values.append(_digest(weights))
        if mesh.shape_keys:
            for key in mesh.shape_keys.key_blocks:
                values.extend([key.name, round(key.value, 5), _array(key.data, "co", 3)])
        out["mesh " + mesh.name] = _digest(values)
    for armature in bpy.data.armatures:
        if armature.users == 0:
            continue
        out["armature " + armature.name] = _digest([
            (bone.name, bone.parent.name if bone.parent else "", _rounded(bone.matrix_local),
             tuple(round(v, 5) for v in bone.tail_local), bone.use_deform) for bone in armature.bones])
    for action in bpy.data.actions:
        if action.users == 0:
            continue
        out["action " + action.name] = _digest(
            [(curve.data_path, curve.array_index, _array(curve.keyframe_points, "co", 2))
             for curve in _action_curves(action)])
    for material in bpy.data.materials:
        if material.users == 0 or material.name in skip:
            continue
        values = [tuple(round(v, 5) for v in material.diffuse_color)]
        if material.node_tree:
            for node in sorted(material.node_tree.nodes, key=lambda n: n.name):
                values.append((node.name, node.bl_idname))
                for socket in node.inputs:
                    if hasattr(socket, "default_value") and not socket.is_linked:
                        value = socket.default_value
                        values.append(tuple(round(v, 5) for v in value) if hasattr(value, "__len__")
                                      else (round(value, 5) if isinstance(value, float) else value))
            values.append(sorted((l.from_node.name, l.from_socket.identifier, l.to_node.name,
                                  l.to_socket.identifier) for l in material.node_tree.links))
        out["material " + material.name] = _digest(values)
    for image in bpy.data.images:
        if image.users == 0 or image.name in skip_images:
            continue
        # (relative paths differ between files in different folders)
        path = os.path.normcase(os.path.abspath(bpy.path.abspath(image.filepath))) if image.filepath else ""
        out["image " + image.name] = _digest([tuple(image.size), path])
    for curve in bpy.data.curves:
        if curve.users:
            out["curve " + curve.name] = _digest([_settings(curve), [len(s.points) + len(s.bezier_points)
                                                                     for s in curve.splines]])
    for collection in bpy.data.collections:
        if collection.users == 0:
            continue
        names = sorted(o.name for o in collection.objects if include_face or (o.name not in skip and o.name != "Eye"))
        out["collection " + collection.name] = _digest([names, sorted(c.name for c in collection.children),
                                                        collection.hide_render])
    scene = bpy.context.scene
    properties = sorted((key, repr(scene[key])) for key in scene.keys()
                        if key not in (PASS_PROPERTY, FINGERPRINT_PROPERTY, "echo_sculpt_fingerprint")
                        and not key.startswith("_"))
    out["scene"] = _digest([scene.frame_start, scene.frame_end, scene.render.fps, properties])
    return out


def whole_digest(prints):
    return _digest(sorted(prints.items()))


def differences(mine, theirs):
    keys = sorted(set(mine) | set(theirs))
    return [("changed " if key in mine and key in theirs else ("only in the model " if key in mine
                                                               else "missing in the model ")) + key
            for key in keys if mine.get(key) != theirs.get(key)]


def guard(target):
    """The overwrite guard: problems (a list of lines) when the file at
    target has changes that are not in BACKUP. Opens target, then BACKUP."""
    problems = []
    bpy.ops.wm.open_mainfile(filepath=target)
    has_face = bool(bpy.context.scene.get(PASS_PROPERTY))
    stored = bpy.context.scene.get(FINGERPRINT_PROPERTY, "")
    if has_face and stored:
        now = whole_digest(fingerprint(True))
        if now != stored:
            problems.append("the model changed since the face was last applied (the whole-file fingerprint differs)")
    body = fingerprint(False)
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(os.path.join(ROOT, BACKUP)))
    backup = fingerprint(False)
    problems.extend(differences(body, backup))
    if has_face and not stored:
        print("  (no stored fingerprint: the face parts themselves are not compared)")
    return problems


def warn(target, problems, force):
    print("FACE WARNING: %s has changes that are not in %s:" % (os.path.relpath(target, ROOT), BACKUP))
    for line in problems[:30]:
        print("    %s" % line)
    if len(problems) > 30:
        print("    ... %d more" % (len(problems) - 30))
    if force:
        print("FACE WARNING: --force: overwriting anyway; those changes are lost")
    else:
        raise SystemExit("FACE: refused to overwrite (carry the changes into %s first, or run with --force)"
                         % BACKUP)


# --------------------------------------------------------------------- apply
def make_backup_if_missing():
    backup = os.path.abspath(os.path.join(ROOT, BACKUP))
    if os.path.exists(backup):
        return
    if bpy.context.scene.get(PASS_PROPERTY):
        raise SystemExit("FACE: %s is missing and this file already has a face" % BACKUP)
    os.makedirs(os.path.dirname(backup), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=backup, copy=True)
    print("  backup made: %s" % BACKUP)


def open_backup():
    backup = os.path.abspath(os.path.join(ROOT, BACKUP))
    if os.path.normcase(os.path.abspath(bpy.data.filepath)) != os.path.normcase(backup):
        bpy.ops.wm.open_mainfile(filepath=backup)
    print("  starting from %s" % BACKUP)


def apply_face(brows, force, output):
    make_backup_if_missing()
    target = os.path.abspath(output) if output else os.path.abspath(os.path.join(ROOT, MODEL))
    if os.path.exists(target):
        problems = guard(target)
        if problems:
            warn(target, problems, force)
        else:
            print("  guard: %s has no changes beyond the face" % os.path.relpath(target, ROOT))
    open_backup()
    build_face(brows)
    scene = bpy.context.scene
    scene[FINGERPRINT_PROPERTY] = ""
    # (the stored fingerprint is of the saved file: datablocks in use only)
    scene[FINGERPRINT_PROPERTY] = whole_digest(fingerprint(True))
    bpy.ops.wm.save_as_mainfile(filepath=target)
    print("FACE: applied (%s), saved %s (%s untouched)"
          % ("Eyes+Brows" if brows else "Eyes", os.path.relpath(target, ROOT), BACKUP))


def check_only():
    path = os.path.abspath(bpy.data.filepath)
    problems = guard(path)
    if problems:
        print("FACE CHECK: %s has changes that are not in %s:" % (os.path.relpath(path, ROOT), BACKUP))
        for line in problems[:30]:
            print("    %s" % line)
        raise SystemExit(1)
    print("FACE CHECK: %s has no changes beyond the face" % os.path.relpath(path, ROOT))


def measure_only():
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    face.rig_to_rest(rig)
    _tree, frames, front, iris_a = measured(rig, cube)
    print("  eye centre (rest) %s, facing %s"
          % (tuple(round(c, 4) for c in frames.left[0]), tuple(round(c, 3) for c in frames.left[3])))
    report(front, iris_a)
    return iris_a


# ------------------------------------------------------------------ pictures
def paint_previews(folder, iris_a, tag, blush=None):
    if blush is None:  # the applied face: the blush comes with the brows
        blush = bpy.data.objects.get(BROWS_NAME) is not None
    _colour, glow, plain = paint(iris_a, blush)
    out = [eyes.paint_preview(folder, tag, plain)]
    glow_preview = numpy.dstack([glow[::-1], numpy.ones(glow.shape[:2], dtype=numpy.float32)])
    path = os.path.join(folder, "%s_eye_glow.jpg" % tag)
    face.write_image(path, glow_preview)
    out.append(path)
    return out


def render_set(studio, folder, tag, frames):
    """The pictures of one face: face front and 3/4, close-up, body, the four
    expressions (render_variant), and both temples."""
    rig = bpy.data.objects.get("EchoRig")
    mouth = bpy.data.objects.get(MOUTH_NAME)
    files = eyes.render_variant(studio, tag, folder, rig, mouth, frames)
    for name, path in zip(("left", "right"), eyes.side_checks(studio, folder, rig, frames)):
        renamed = os.path.join(folder, "%s_check_temple_%s.jpg" % (tag, name))
        os.replace(path, renamed)
        files["temple_" + name] = renamed
    for path in files.values():
        print("  %s" % path)
    return files


def posed_frames():
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    action = face.rig_to_rest(rig)
    tree, frames, front, iris_a = measured(rig, cube)
    report(front, iris_a)
    measure_blush_surface(frames, tree)
    rig.animation_data.action = action
    bpy.context.scene.frame_set(eyes.FRAME)
    bpy.context.view_layer.update()
    return frames, iris_a


def versions(folder, before, reference):
    """Both versions from BACKUP, in memory: nothing is saved."""
    os.makedirs(folder, exist_ok=True)
    open_backup()
    studio = None
    results = {}
    for tag, label, brows in VERSIONS:
        open_backup()
        build_face(brows)
        frames, iris_a = posed_frames()
        if studio is None:
            studio = face.Studio()
            for path in paint_previews(folder, iris_a, "eyes"):
                print("  %s" % path)
        results[tag] = render_set(studio, folder, tag, frames)
    sheet(studio, folder, results)
    compare(studio, results, before, reference)
    print("FACE: versions done, nothing saved")


SHEET_COLUMNS = (("face_front", "front"), ("face_34", "3/4"), ("close", "close-up"),
                 ("expr_smile", "smile"), ("expr_open", "open"), ("expr_sad", "sad"))


def sheet(studio, folder, results):
    tile = 384
    rows = []
    header = [face.label_pixels("", eyes.LABEL_WIDTH, eyes.HEADER, 1.0, studio)]
    for key, title in SHEET_COLUMNS:
        width = eyes.tile_of(results[VERSIONS[0][0]][key], tile).shape[1]
        header.append(face.label_pixels(title, width, eyes.HEADER, 28.0, studio))
    rows.append(numpy.concatenate(header, axis=1))
    for tag, label, _brows in VERSIONS:
        tiles = [face.label_pixels(label, eyes.LABEL_WIDTH, tile, 30.0, studio)]
        tiles.extend(eyes.tile_of(results[tag][key], tile) for key, _title in SHEET_COLUMNS)
        rows.append(numpy.concatenate(tiles, axis=1))
    picture = numpy.concatenate(rows, axis=0)
    picture[..., 3] = 1.0
    path = os.path.join(folder, "versions_sheet.jpg")
    face.write_image(path, picture)
    print("  sheet: %s" % path)


def compare(studio, results, before, reference):
    """Beside the reference (read only), in docs/ref/ only: the close-ups,
    and the faces."""
    if not reference:
        return
    full = read_reference(reference)
    tall = eyes.CLOSE_SIZE[1]
    panels = [("reference (proportions / style only)", face.fit(reference_crop(full), tall)[..., :4])]
    if before:
        panels.append(("before", eyes.tile_of(before, tall)))
    for tag, label, _brows in VERSIONS:
        panels.append((label, eyes.tile_of(results[tag]["close"], tall)))
    side_by_side(studio, os.path.join(ROOT, REFERENCE_COMPARE), panels)
    tall = eyes.FACE_SIZE
    panels = [("reference (proportions / style only)", face.fit(full, tall)[..., :4])]
    for tag, label, _brows in VERSIONS:
        panels.append(("%s, front" % label, eyes.tile_of(results[tag]["face_front"], tall)))
    panels.append(("%s, 3/4" % VERSIONS[-1][1], eyes.tile_of(results[VERSIONS[-1][0]]["face_34"], tall)))
    side_by_side(studio, os.path.join(ROOT, REFERENCE_FACE_COMPARE), panels)


def head_view(rig, cube, target, direction):
    """A rest-pose aim point and direction carried with the head bone."""
    bone = rig.pose.bones["Head"]
    now = rig.matrix_world @ bone.matrix
    rest = rig.matrix_world @ bone.bone.matrix_local
    point = Vector((cube.matrix_world.translation.x + target[0], target[1], target[2]))
    turn = now.to_3x3() @ rest.to_3x3().inverted()
    return now @ (rest.inverted() @ point), turn @ Vector(direction)


def neck_pictures(studio, folder):
    """The chin and the neck in the Idle and the Swim (side, from below)."""
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    scene = bpy.context.scene
    action, frame = rig.animation_data.action, scene.frame_current
    studio.mode(False, rig.matrix_world)
    files = []
    for name, number in NECK_POSES:
        if bpy.data.actions.get(name) is None:
            continue
        rig.animation_data.action = bpy.data.actions[name]
        scene.frame_set(number)
        bpy.context.view_layer.update()
        for view, direction in NECK_VIEWS.items():
            target, turned = head_view(rig, cube, NECK_TARGET, direction)
            path = os.path.join(folder, "final_neck_%s%d_%s.jpg" % (name.lower(), number, view))
            studio.shoot(path, target, turned, NECK_SCALE, NECK_SIZE)
            files.append(path)
    rig.animation_data.action = action
    scene.frame_set(frame)
    return files


def profile_pictures(studio, folder):
    """Both profiles in the rest pose: (her left side, her right side)."""
    rig = bpy.data.objects.get("EchoRig")
    cube = bpy.data.objects.get("Cube")
    action = face.rig_to_rest(rig)
    studio.mode(False, rig.matrix_world)
    target = Vector((cube.matrix_world.translation.x + PROFILE_TARGET[0], PROFILE_TARGET[1], PROFILE_TARGET[2]))
    files = []
    for side, direction in (("left", Vector((1.0, 0.0, 0.0))), ("right", Vector((-1.0, 0.0, 0.0)))):
        path = os.path.join(folder, "final_profile_%s.jpg" % side)
        studio.shoot(path, target, direction, PROFILE_SCALE, PROFILE_SIZE)
        files.append(path)
    rig.animation_data.action = action
    bpy.context.scene.frame_set(eyes.FRAME)
    return files


def pictures(folder, before, reference):
    """The applied model's pictures (saves nothing)."""
    rig = bpy.data.objects.get("EchoRig")
    if not bpy.context.scene.get(PASS_PROPERTY) or bpy.data.objects.get(MOUTH_NAME) is None or rig is None:
        raise SystemExit("FACE: pictures need the applied model")
    os.makedirs(folder, exist_ok=True)
    frames, iris_a = posed_frames()
    studio = face.Studio()
    files = render_set(studio, folder, "final", frames)
    for path in paint_previews(folder, iris_a, "final"):
        print("  %s" % path)
    for path in neck_pictures(studio, folder):
        print("  %s" % path)
    profiles = profile_pictures(studio, folder)
    profile_reference = os.path.join(ROOT, PROFILE_REFERENCE)
    if os.path.exists(profile_reference):
        tall = PROFILE_SIZE[1]
        side_by_side(studio, os.path.join(ROOT, REFERENCE_PROFILE_COMPARE),
                     (("reference (proportions only)", face.fit(read_reference(profile_reference), tall)[..., :4]),
                      ("left profile", eyes.tile_of(profiles[0], tall)),
                      ("right profile", eyes.tile_of(profiles[1], tall))))
    if before:
        side_by_side(studio, os.path.join(folder, "before_after_eye.jpg"),
                     (("before", eyes.tile_of(before, eyes.CLOSE_SIZE[1])),
                      ("after", eyes.tile_of(files["close"], eyes.CLOSE_SIZE[1]))))
    if reference:
        tall = eyes.CLOSE_SIZE[1]
        panels = [("reference (proportions / style only)",
                   face.fit(reference_crop(read_reference(reference)), tall)[..., :4])]
        if before:
            panels.append(("before", eyes.tile_of(before, tall)))
        panels.append(("now", eyes.tile_of(files["close"], tall)))
        side_by_side(studio, os.path.join(ROOT, REFERENCE_COMPARE), panels)
        tall = eyes.FACE_SIZE
        side_by_side(studio, os.path.join(ROOT, REFERENCE_FACE_COMPARE),
                     (("reference (proportions / style only)", face.fit(read_reference(reference), tall)[..., :4]),
                      ("now, front", eyes.tile_of(files["face_front"], tall)),
                      ("now, 3/4", eyes.tile_of(files["face_34"], tall))))
    print("FACE: pictures done, nothing saved")


def read_reference(path):
    """The reference picture (read only), top row first."""
    image = bpy.data.images.load(path, check_existing=False)
    width, height = image.size
    pixels = numpy.empty(width * height * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    return pixels.reshape(height, width, 4)[::-1].copy()


def reference_crop(pixels):
    """The part of the reference picture with the eyes."""
    height, width = pixels.shape[:2]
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
    picture = numpy.concatenate(joined[:-1], axis=1)
    picture[..., 3] = 1.0
    face.write_image(path, picture)
    print("  side by side: %s" % path)


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []

    def option(name):
        return arguments[arguments.index(name) + 1] if name in arguments else ""

    def project_path(value):
        return os.path.abspath(os.path.join(ROOT, value)) if value else ""
    print("FACE %s" % bpy.data.filepath)
    before = option("--before")
    before = os.path.abspath(before) if before else ""
    reference = option("--reference")
    if "--measure" in arguments:
        measure_only()
    elif "--check" in arguments:
        check_only()
    elif "--paint" in arguments:
        folder = project_path(option("--paint"))
        os.makedirs(folder, exist_ok=True)
        iris_a = measure_only()
        for path in paint_previews(folder, iris_a, "eyes", "--brows" in arguments):
            print("  %s" % path)
    elif "--versions" in arguments:
        versions(project_path(option("--versions")), before, reference)
    elif "--pictures" in arguments:
        pictures(project_path(option("--pictures")), before, reference)
    else:
        apply_face("--brows" in arguments, "--force" in arguments, option("--output"))


if __name__ == "__main__":
    main()
