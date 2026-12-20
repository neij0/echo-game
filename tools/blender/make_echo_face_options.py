"""Face options for the hand-made Echo: three eye + mouth versions, pictures only.

PICTURES FOR A PICK. It never saves art/echo/echo_model.blend and never
touches the user's own parts: every option is built from COPIES (the eyes are
copied, the mouth and the lid are new small meshes), shown in place of the
real eyes while rendering, and thrown away when Blender quits. The model's
look reference stays docs/ref/echo_final_ref.png (cyan crystal spirit eyes,
a minimal cute face: no lashes, no nose, no blush). The "Wisp" face from
another AI was only a reference for how alive eyes can look (highlights,
depth, gradient); nothing of its style is copied.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/make_echo_face_options.py
  ... -- [--out docs/echo_face] [--save-blend <path>] [--only A,B]

The options (every number is at the top of the file):
- A "Minimal": the eyes get life (a gradient from light cyan at the bottom to
  a deeper teal at the top, a soft inner glow, faint crystal facets, a soft
  deep core, a subtle darker rim along the eye's own outline, one big and one
  small white highlight on the same side of both eyes), and a tiny mouth: a
  short soft line.
- B "Soft": the same eyes, slightly bigger and rounder (the eye copy scaled
  about its centre and laid back onto the face), a small mouth with a gentle
  smile curve.
- C "Expressive": the same eyes plus a very subtle upper lid (a thin band of
  skin over the top of each eye, a soft shade at its lower edge), a small mouth
  that can open into a round "o".
Every mouth has shape keys: "neutral" (the basis), "smile", "open" and "sad",
for expressions in cutscenes later. The eyes use a painted texture (one per
option, made here from the eye's real outline), mapped by new UVs on the copy.

Pictures (docs/echo_face/): per option the face close-up front and 3/4, the
full body front, the game camera close and at its real size (1080p, the
nearest zoom, enlarged x4 pixel for pixel), and the four expressions; plus
echo_face_options_sheet.jpg, one contact sheet labelled A / B / C. All on Idle
frame 1 (the upright posture).

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
"""

import math
import os
import sys

import bmesh
import bpy
import numpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_idle as idle  # noqa: E402  (studio, look_at; nothing runs)

ROOT = idle.ROOT
OUT = os.path.join("docs", "echo_face")
# The Idle frame every picture shows (frame 1: the upright float).
FRAME = 1
TRIANGLE_BUDGET = 16000

# ----------------------------------------------------------------- the options
# eye_scale: (across, up) about each eye's centre, and eye_push: metres moved
# forward, out of the face (1, 1 and 0 = the user's own size and outline). mouth: shape -> (kind, values):
#   "line": (width, corner lift (+ = corners up), thickness), metres;
#   "oval": (width, height), metres.
# lid: whether the option has the upper lid band.
OPTIONS = {
    "A": {
        "title": "Minimal",
        "eye_scale": (1.0, 1.0),
        "eye_push": 0.0,
        "mouth": {
            "neutral": ("line", (0.0092, 0.0001, 0.0017)),
            "smile": ("line", (0.0104, 0.0019, 0.0018)),
            "open": ("oval", (0.0050, 0.0044)),
            "sad": ("line", (0.0088, -0.0015, 0.0017)),
        },
        "lid": False,
    },
    "B": {
        "title": "Soft",
        "eye_scale": (1.04, 1.10),
        "eye_push": 0.0012,
        "mouth": {
            "neutral": ("line", (0.0104, 0.0012, 0.0018)),
            "smile": ("line", (0.0116, 0.0026, 0.0020)),
            "open": ("oval", (0.0062, 0.0048)),
            "sad": ("line", (0.0096, -0.0014, 0.0018)),
        },
        "lid": False,
    },
    "C": {
        "title": "Expressive",
        "eye_scale": (1.0, 1.0),
        "eye_push": 0.0,
        "mouth": {
            "neutral": ("line", (0.0090, 0.0004, 0.0017)),
            "smile": ("line", (0.0106, 0.0021, 0.0019)),
            "open": ("oval", (0.0060, 0.0064)),
            "sad": ("line", (0.0090, -0.0016, 0.0017)),
        },
        "lid": True,
    },
}
EXPRESSIONS = ("neutral", "smile", "open", "sad")

# ------------------------------------------------------------------- the mouth
# Where the mouth sits: this share of the way from the lowest point of the
# eyes down to the chin (measured on the face at x = 0).
MOUTH_SHARE = 0.42
# Columns of the mouth strip (2 triangles each between two columns).
MOUTH_COLUMNS = 12
# A line keeps this share of its thickness at its ends (soft round tips).
LINE_TIP = 0.30
# How far the mouth and the lid float over the surface under them.
SURFACE_OFFSET = 0.0006
MOUTH_COLOR = (0.13, 0.22, 0.31, 1.0)

# --------------------------------------------------------------------- the lid
# The band follows the top of the eye (its upper convex outline, so it bridges
# the small notch by the outer flick), from this share of the way along.
LID_START = 0.10
LID_SAMPLES = 10
# The band's rows, from the bottom up: where each sits (metres along the
# outline's upward normal at the band's middle, tapering to nothing at both
# ends; - = down over the eye) and its colour (RGBA). A soft teal-grey crease
# at its lower edge, then the lid (skin colour) over the top of the eye, then
# the skin above it, fully see-through so the band fades in with no seam.
LID_ROWS = (
    (-0.0021, (0.30, 0.43, 0.56, 1.0)),
    (-0.0012, (0.74, 0.79, 0.86, 1.0)),
    (0.0002, (0.807, 0.839, 0.888, 1.0)),
    (0.0014, (0.807, 0.839, 0.888, 0.0)),
)
LID_TAPER = 0.6

# -------------------------------------------------------------- the eye paint
EYE_TEXTURE = (512, 256)  # one half per eye: her right eye left, her left eye right
EYE_MARGIN = 0.06
# eye_push fades out towards the outer end of each eye: full up to the first
# share of the half-width outwards from the eye's centre, none from the second.
EYE_PUSH_FADE = (0.25, 0.65)
# A pixel of the eye counts as visible when no skin is more than this in
# front of it (seen from the front).
EYE_VISIBLE_MARGIN = 0.0002
# sRGB colours. q below is the eye's own frame: -1..1 across its box (+ =
# towards her left, the same way for both eyes, so the highlights sit on the
# same side of both) and -1..1 up it.
EYE_TOP = (0.0, 0.42, 0.56)
EYE_BOTTOM = (0.52, 0.97, 1.0)
EYE_GRADIENT = (0.75, -0.85)  # q.y where it is all top / all bottom
# The core, the inner glow and the highlights are placed from the widest
# point inside the eye's own outline (its "middle": the farthest from the
# edge) and sized by that distance R, so they always sit in the body of the
# eye and never on the thin flick at its outer corner. Offsets and radii
# below are shares of R: (+ across = towards her left on both eyes, + up).
EYE_CORE = (0.01, 0.19, 0.29)
EYE_CORE_AT = (0.0, 0.15)
EYE_CORE_SIZE = (0.50, 0.80)
EYE_CORE_SHARE = 0.45
EYE_INNER_GLOW = (0.22, 0.30, 0.26)
EYE_INNER_AT = (0.0, -0.75)
EYE_INNER_SIZE = 1.3
EYE_FACETS = 7
EYE_FACET_SHARE = 0.10
EYE_RIM = (0.02, 0.17, 0.29)
# The rim: full within the first share of the eye's height from its outline,
# gone by the second.
EYE_RIM_WIDTH = (0.03, 0.15)
EYE_RIM_SHARE = 0.72
# Highlights: (centre q, radii q, strength). White, and they glow more.
EYE_HIGHLIGHTS = (((-0.36, 0.42), (0.40, 0.34), 1.0), ((0.44, -0.40), (0.17, 0.15), 0.9))
EYE_HIGHLIGHT_SOFT = 0.25
# Blender material: a crystal that glows from inside, so the lit colour is
# the paint x EYE_LIT and the glow (emission) the paint x EYE_GLOW; little
# shine from the lights (it washed the colour out to white).
EYE_LIT = 0.30
EYE_GLOW = 1.4
EYE_HIGHLIGHT_BOOST = 4.0
EYE_ROUGHNESS = 0.45
EYE_SPECULAR = 0.15

# ------------------------------------------------------------------ pictures
FACE_SIZE = 800
FACE_SCALE = 0.19
FACE_CENTRE = Vector((0.0, -0.09, 0.85))  # rest pose, follows the Head bone
FACE_VIEWS = {
    "face_front": Vector((0.0, -1.0, 0.0)),
    "face_34": Vector((-0.62, -1.0, 0.08)),
}
BODY_SIZE = (600, 900)
BODY_SCALE = 1.5
BODY_HEIGHT = 0.62
# The real game camera: yaw 45, pitch 45 (SharedCamera), a view 14 units tall
# at 1080p (min_size, the closest zoom) and the Echo drawn x1.3
# (echo_final.tscn): 1080 / 14 x 1.3 pixels per Blender metre.
GAME_DIRECTION = Vector((-0.707, -0.707, 1.0))
GAME_PIXELS_PER_METRE = 1080.0 / 14.0 * 1.3
GAME_REAL_SIZE = 128
GAME_REAL_ENLARGE = 4
GAME_CLOSE_SIZE = 800
GAME_CLOSE_SCALE = 0.30
# The close game view looks at the face centre raised by this much.
GAME_CLOSE_RAISE = 0.05
GAME_CENTRE = Vector((0.0, -0.05, 0.66))
# The game's darkness: a near-black world and the Echo's FaceLight (2.2
# energy, 0.55 in front of her and 1.75 up in game units = / 1.3 here).
GAME_WORLD = (0.004, 0.007, 0.014)
GAME_FACE_LIGHT = (0.42, 1.35, 30.0)
STUDIO_TRANSFORM = "AgX"
# The view transform and the exposure per mode (AgX, like the other review
# pictures made with the same studio lights).
STUDIO_EXPOSURE = 0.0
STUDIO_LOOK = "AgX - Punchy"
GAME_EXPOSURE = 0.0
PICTURE_QUALITY = 92
# The sheet.
TILE = 384
LABEL_WIDTH = 220
HEADER = 56
SHEET_COLUMNS = (("face_front", "face front"), ("face_34", "face 3/4"), ("body_front", "body"),
                 ("game_close", "game camera, close"), ("game_real_x4", "game camera, real size x4"),
                 ("expr_smile", "smile"), ("expr_open", "open"), ("expr_sad", "sad"))
FONT = r"C:\Windows\Fonts\segoeui.ttf"


# ----------------------------------------------------------------- helpers
def smoothstep(edge0, edge1, x):
    t = numpy.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def mix(a, b, t):
    t = t[..., None]
    return a * (1.0 - t) + numpy.asarray(b, dtype=numpy.float32) * t


def rig_to_rest(rig):
    """Rest pose, the action kept aside. Returns the action to put back."""
    data = rig.animation_data
    action = data.action
    data.action = None
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    return action


def surface_tree(item):
    """A BVH of a part in world space at the current pose, at its render
    subdivision (what the pictures show)."""
    kept = []
    for modifier in item.modifiers:
        if modifier.type == "SUBSURF" and modifier.levels != modifier.render_levels:
            kept.append((modifier, modifier.levels))
            modifier.levels = modifier.render_levels
    bpy.context.view_layer.update()
    evaluated = item.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = evaluated.to_mesh()
    vertices = [evaluated.matrix_world @ vertex.co for vertex in mesh.vertices]
    polygons = [list(polygon.vertices) for polygon in mesh.polygons]
    evaluated.to_mesh_clear()
    for modifier, levels in kept:
        modifier.levels = levels
    return BVHTree.FromPolygons(vertices, polygons)


def hit_front(trees, x, z):
    """The frontmost surface point at (x, z), seen from the front, and its normal."""
    best = None
    for tree in trees:
        location, normal, _index, distance = tree.ray_cast(Vector((x, -1.0, z)), Vector((0.0, 1.0, 0.0)), 2.0)
        if location is not None and (best is None or distance < best[2]):
            best = (location, normal, distance)
    if best is None:
        return None, None
    normal = best[1] if best[1].y < 0.0 else -best[1]
    return best[0], normal


def on_surface(trees, points):
    """2D (x, z) points laid onto the surface, SURFACE_OFFSET over it."""
    out = []
    for x, z in points:
        location, normal = hit_front(trees, x, z)
        if location is None:
            raise SystemExit("FACE: nothing under (%.4f, %.4f)" % (x, z))
        out.append(location + normal * SURFACE_OFFSET)
    return out


def flipped(name):
    if name.endswith(".L"):
        return name[:-2] + ".R"
    if name.endswith(".R"):
        return name[:-2] + ".L"
    return name


def skin_weights(cube):
    """A lookup: world point (rest) -> the bone weights of the nearest skin
    vertex (the Cube's mirrored half included)."""
    names = {group.index: group.name for group in cube.vertex_groups}
    points = []
    for vertex in cube.data.vertices:
        groups = [(names[g.group], g.weight) for g in vertex.groups if g.weight > 0.0]
        points.append((cube.matrix_world @ vertex.co, groups))
        mirrored = vertex.co.copy()
        mirrored.x = -mirrored.x
        points.append((cube.matrix_world @ mirrored, [(flipped(n), w) for n, w in groups]))
    tree = KDTree(len(points))
    for index, (point, _groups) in enumerate(points):
        tree.insert(point, index)
    tree.balance()

    def lookup(point):
        _co, index, _distance = tree.find(point)
        return points[index][1]
    return lookup


def parent_to_rig(item, rig, weights):
    """Bound to the rig like the user's own parts: an Armature modifier and the
    weights of the skin under each vertex."""
    item.parent = rig
    item.matrix_parent_inverse = rig.matrix_world.inverted()
    for index, groups in weights.items():
        for name, weight in groups:
            group = item.vertex_groups.get(name) or item.vertex_groups.new(name=name)
            group.add([index], weight, "REPLACE")
    modifier = item.modifiers.new("Armature", "ARMATURE")
    modifier.object = rig


# -------------------------------------------------------------------- eyes
def eye_copy(eye, letter, collection):
    """The user's Eye, copied, with its mirror applied (each eye gets its own
    half of the texture), still bound to the Eye.L / Eye.R bones."""
    item = eye.copy()
    item.data = eye.data.copy()
    item.name = "EyeOption" + letter
    item.data.name = item.name
    collection.objects.link(item)
    armatures = [m for m in item.modifiers if m.type == "ARMATURE"]
    for modifier in armatures:
        modifier.show_viewport = False
    bpy.context.view_layer.update()
    evaluated = item.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = bpy.data.meshes.new_from_object(evaluated, preserve_all_data_layers=True,
                                           depsgraph=bpy.context.evaluated_depsgraph_get())
    old = item.data
    item.data = mesh
    mesh.name = item.name
    bpy.data.meshes.remove(old)
    for modifier in list(item.modifiers):
        if modifier.type == "MIRROR":
            item.modifiers.remove(modifier)
    for modifier in armatures:
        modifier.show_viewport = True
    return item


def eye_halves(mesh):
    """Vertex indices of each eye: (her right (x < 0), her left)."""
    right = [v.index for v in mesh.vertices if v.co.x < 0.0]
    left = [v.index for v in mesh.vertices if v.co.x >= 0.0]
    return right, left


def scale_eyes(item, scale, push, head_tree):
    """Each eye scaled about its centre (across, up), laid back onto the face
    as far over it as it was, then moved push metres forward. The eye mesh
    goes on under the skin and only the part in front of the face shows, so
    moving it forward grows the visible eye evenly all round its outline:
    bigger and rounder without new pieces coming out of the face (scaling
    alone made a sliver come out under each eye)."""
    if scale == (1.0, 1.0) and push == 0.0:
        return
    mesh = item.data
    matrix = item.matrix_world
    inverse = matrix.inverted()
    for indices in eye_halves(mesh):
        points = [matrix @ mesh.vertices[i].co for i in indices]
        lo_x, hi_x = min(p.x for p in points), max(p.x for p in points)
        lo_z, hi_z = min(p.z for p in points), max(p.z for p in points)
        centre_x, centre_z = (lo_x + hi_x) * 0.5, (lo_z + hi_z) * 0.5
        for index, point in zip(indices, points):
            before, _n = hit_front([head_tree], point.x, point.z)
            over = point.y - before.y
            x = centre_x + (point.x - centre_x) * scale[0]
            z = centre_z + (point.z - centre_z) * scale[1]
            after, _n = hit_front([head_tree], x, z)
            # The outer end of the eye mesh runs on round the side of the
            # head (a few specks of it show there): it is not moved, or it
            # would come out there too.
            outward = (point.x - centre_x) * (1.0 if centre_x > 0.0 else -1.0) / ((hi_x - lo_x) * 0.5)
            share = 1.0 - float(smoothstep(EYE_PUSH_FADE[0], EYE_PUSH_FADE[1], outward))
            mesh.vertices[index].co = inverse @ Vector((x, after.y + over - push * share, z))
    mesh.update()


def eye_frame(mesh, matrix, indices):
    """An eye's own 2D frame: its centre, across (towards +x for both eyes),
    up, and its average facing."""
    points = [matrix @ mesh.vertices[i].co for i in indices]
    chosen = set(indices)
    facing = Vector((0.0, 0.0, 0.0))
    for polygon in mesh.polygons:
        if all(v in chosen for v in polygon.vertices):
            facing += (matrix.to_3x3() @ polygon.normal) * polygon.area
    facing.normalize()
    if facing.y > 0.0:
        facing = -facing
    across = Vector((1.0, 0.0, 0.0))
    across = (across - facing * across.dot(facing)).normalized()
    up = facing.cross(across)
    if up.z < 0.0:
        up = -up
    centre = sum(points, Vector((0.0, 0.0, 0.0))) / len(points)
    return centre, across, up


def eye_uvs(item):
    """New UVs on the eye copy (a projection along each eye's own facing),
    and each eye's triangles in texture space (with their rest positions)."""
    mesh = item.data
    matrix = item.matrix_world
    outlines = []
    uv = mesh.uv_layers.new(name="EyeUV")
    mesh.uv_layers.active = uv
    for half, indices in enumerate(eye_halves(mesh)):
        centre, across, up = eye_frame(mesh, matrix, indices)
        flat = {i: Vector(((matrix @ mesh.vertices[i].co - centre).dot(across),
                           (matrix @ mesh.vertices[i].co - centre).dot(up))) for i in indices}
        lo = Vector((min(p.x for p in flat.values()), min(p.y for p in flat.values())))
        hi = Vector((max(p.x for p in flat.values()), max(p.y for p in flat.values())))
        size = max(hi.x - lo.x, hi.y - lo.y)
        scale = (1.0 - 2.0 * EYE_MARGIN) / size
        middle = (lo + hi) * 0.5

        def local(point):
            return Vector((0.5 + (point.x - middle.x) * scale, 0.5 + (point.y - middle.y) * scale))
        for polygon in mesh.polygons:
            for loop_index in polygon.loop_indices:
                vertex = mesh.loops[loop_index].vertex_index
                if vertex in flat:
                    at = local(flat[vertex])
                    uv.data[loop_index].uv = ((half + at.x) * 0.5, at.y)
        corners = []
        chosen = set(indices)
        for polygon in mesh.polygons:
            if not all(v in chosen for v in polygon.vertices):
                continue
            ring = [(local(flat[v]), matrix @ mesh.vertices[v].co) for v in polygon.vertices]
            for index in range(1, len(ring) - 1):
                corners.append((ring[0], ring[index], ring[index + 1]))
        outlines.append({"triangles": corners})
    return outlines


def pixel_grid():
    width, height = EYE_TEXTURE[0] // 2, EYE_TEXTURE[1]
    ys, xs = numpy.mgrid[0:height, 0:width].astype(numpy.float32)
    return (xs + 0.5) / width, (ys + 0.5) / height


def visible_eye(info, head_tree):
    """The part of one eye that shows. The user's eye mesh goes on under the
    skin (only the part in front of the face shows: its flick and notch are
    where it comes out of the face), so every texture pixel is followed to its
    point on the eye at rest and kept when no skin is in front of it (seen
    from the front). Adds to info: "visible" (pixel mask), "distance" (to the
    visible outline, + inside, texture units), "points" (rest position of
    every pixel), "box" (the visible part's box)."""
    u, v = pixel_grid()
    points = numpy.zeros(u.shape + (3,), dtype=numpy.float32)
    covered = numpy.zeros(u.shape, dtype=bool)
    for (a, pa), (b, pb), (c, pc) in info["triangles"]:
        e0x, e0y, e1x, e1y = b.x - a.x, b.y - a.y, c.x - a.x, c.y - a.y
        denominator = e0x * e1y - e1x * e0y
        if abs(denominator) < 1e-12:
            continue
        rx, ry = u - a.x, v - a.y
        wb = (rx * e1y - e1x * ry) / denominator
        wc = (e0x * ry - rx * e0y) / denominator
        wa = 1.0 - wb - wc
        inside = (wa >= -1e-4) & (wb >= -1e-4) & (wc >= -1e-4) & ~covered
        points[inside] = (wa[inside, None] * numpy.asarray(pa) + wb[inside, None] * numpy.asarray(pb)
                          + wc[inside, None] * numpy.asarray(pc))
        covered |= inside
    visible = numpy.zeros(u.shape, dtype=bool)
    for row, column in numpy.argwhere(covered):
        x, y, z = points[row, column]
        location, _normal = hit_front([head_tree], float(x), float(z))
        visible[row, column] = location is None or y <= location.y + EYE_VISIBLE_MARGIN
    # Only the main part counts (the user's eye mesh also shows as a few tiny
    # specks at the sides of the head: they are left as they are).
    all_visible = visible
    visible = largest_part(visible)
    # Distance to the visible outline: to the nearest edge pixel.
    shifted = numpy.ones(u.shape, dtype=bool)
    for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        shifted &= numpy.roll(numpy.roll(visible, dr, axis=0), dc, axis=1)
    edge = visible & ~shifted
    edge_u, edge_v = u[edge], v[edge]
    distance = numpy.full(u.shape, 1e9, dtype=numpy.float32)
    for start in range(0, len(edge_u), 256):
        du = u[..., None] - edge_u[None, None, start:start + 256]
        dv = v[..., None] - edge_v[None, None, start:start + 256]
        distance = numpy.minimum(distance, numpy.sqrt(du * du + dv * dv).min(axis=2))
    info["visible"] = visible
    info["distance"] = numpy.where(visible, distance, -distance)
    info["all_visible"] = all_visible
    info["points"] = points
    rows, columns = numpy.nonzero(visible)
    info["box"] = (Vector((u[0, columns.min()], v[rows.min(), 0])), Vector((u[0, columns.max()], v[rows.max(), 0])))
    return info


def largest_part(mask):
    """The biggest connected patch of a pixel mask."""
    seen = numpy.zeros(mask.shape, dtype=bool)
    best = numpy.zeros(mask.shape, dtype=bool)
    best_count = 0
    height, width = mask.shape
    for row, column in numpy.argwhere(mask):
        if seen[row, column]:
            continue
        patch = [(row, column)]
        seen[row, column] = True
        index = 0
        while index < len(patch):
            r, c = patch[index]
            index += 1
            for nr, nc in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                if 0 <= nr < height and 0 <= nc < width and mask[nr, nc] and not seen[nr, nc]:
                    seen[nr, nc] = True
                    patch.append((nr, nc))
        if len(patch) > best_count:
            best_count = len(patch)
            best = numpy.zeros(mask.shape, dtype=bool)
            rows, columns = zip(*patch)
            best[list(rows), list(columns)] = True
    return best


def visible_top_edge(info):
    """The top edge of the visible eye, (x, z) at rest, from the inner corner
    to the outer one."""
    visible = info["visible"]
    edge = []
    for column in range(visible.shape[1]):
        rows = numpy.nonzero(visible[:, column])[0]
        if len(rows):
            x, _y, z = info["points"][rows.max(), column]
            edge.append(Vector((float(x), float(z))))
    return edge


def paint_half(info):
    """One eye's paint (RGBA float, rows from the bottom up, as Blender
    stores them): alpha is the highlight mask. Everything is laid out on
    the visible part of the eye (visible_eye)."""
    u, v = pixel_grid()
    (lo, hi) = info["box"]
    box_h = hi.y - lo.y
    qy = (v - (lo.y + hi.y) * 0.5) / (box_h * 0.5)
    distance = info["distance"] / box_h

    colour = mix(numpy.zeros(u.shape + (3,), dtype=numpy.float32) + numpy.asarray(EYE_TOP, dtype=numpy.float32),
                 EYE_BOTTOM, smoothstep(EYE_GRADIENT[0], EYE_GRADIENT[1], qy))
    # The middle of the eye (the farthest point from its visible outline) and R.
    deepest = numpy.unravel_index(numpy.argmax(distance), distance.shape)
    middle_u, middle_v = u[deepest], v[deepest]
    reach = distance[deepest] * box_h
    mx = (u - middle_u) / reach
    my = (v - middle_v) / reach
    # The inner glow, low in the eye.
    glow = 1.0 - smoothstep(0.0, 1.0, numpy.hypot(mx - EYE_INNER_AT[0], my - EYE_INNER_AT[1]) / EYE_INNER_SIZE)
    colour = numpy.clip(colour + numpy.asarray(EYE_INNER_GLOW, dtype=numpy.float32) * (glow ** 1.5)[..., None], 0.0, 1.0)
    # Faint crystal facets: rays out of the core.
    angle = numpy.arctan2(my - EYE_CORE_AT[1], mx - EYE_CORE_AT[0])
    radius = numpy.hypot(mx - EYE_CORE_AT[0], my - EYE_CORE_AT[1])
    rays = smoothstep(0.72, 1.0, 0.5 + 0.5 * numpy.cos(EYE_FACETS * angle + 0.4))
    band = smoothstep(0.35, 0.6, radius) * (1.0 - smoothstep(1.1, 1.6, radius))
    colour = mix(colour, EYE_BOTTOM, rays * band * EYE_FACET_SHARE)
    # The soft deep core.
    core = numpy.hypot((mx - EYE_CORE_AT[0]) / EYE_CORE_SIZE[0], (my - EYE_CORE_AT[1]) / EYE_CORE_SIZE[1])
    colour = mix(colour, EYE_CORE, (1.0 - smoothstep(0.55, 1.0, core)) * EYE_CORE_SHARE)
    # The darker rim along the visible outline (outside it too, so the
    # texture filtering at the edge never pulls in another colour).
    rim = 1.0 - smoothstep(EYE_RIM_WIDTH[0], EYE_RIM_WIDTH[1], distance)
    colour = mix(colour, EYE_RIM, rim * EYE_RIM_SHARE)
    # The highlights.
    shine = numpy.zeros(u.shape, dtype=numpy.float32)
    for (cx, cy), (rx, ry), strength in EYE_HIGHLIGHTS:
        oval = numpy.hypot((mx - cx) / rx, (my - cy) / ry)
        shine = numpy.maximum(shine, (1.0 - smoothstep(1.0 - EYE_HIGHLIGHT_SOFT, 1.0, oval)) * strength)
    shine *= (distance > 0.0)
    colour = mix(colour, (1.0, 1.0, 1.0), shine)
    return numpy.dstack([colour, shine]).astype(numpy.float32)


def eye_material(letter, eyes):
    width, height = EYE_TEXTURE
    pixels = numpy.concatenate([paint_half(info) for info in eyes], axis=1)
    image = bpy.data.images.new("EyePaint" + letter, width, height, alpha=True)
    image.alpha_mode = "CHANNEL_PACKED"
    image.pixels.foreach_set(pixels.ravel())
    image.pack()
    material = bpy.data.materials.new("EyeOption" + letter)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    shader = nodes.get("Principled BSDF")
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.interpolation = "Linear"
    coords = nodes.new("ShaderNodeUVMap")
    coords.uv_map = "EyeUV"
    links.new(coords.outputs["UV"], texture.inputs["Vector"])
    boost = nodes.new("ShaderNodeMath")
    boost.operation = "MULTIPLY_ADD"
    boost.inputs[1].default_value = EYE_HIGHLIGHT_BOOST
    boost.inputs[2].default_value = 1.0
    links.new(texture.outputs["Alpha"], boost.inputs[0])
    glow = nodes.new("ShaderNodeVectorMath")
    glow.operation = "SCALE"
    links.new(texture.outputs["Color"], glow.inputs[0])
    links.new(boost.outputs[0], glow.inputs["Scale"])
    lit = nodes.new("ShaderNodeVectorMath")
    lit.operation = "SCALE"
    lit.inputs["Scale"].default_value = EYE_LIT
    links.new(texture.outputs["Color"], lit.inputs[0])
    links.new(lit.outputs[0], shader.inputs["Base Color"])
    shader.inputs["Specular IOR Level"].default_value = EYE_SPECULAR
    links.new(glow.outputs[0], shader.inputs["Emission Color"])
    shader.inputs["Emission Strength"].default_value = EYE_GLOW
    shader.inputs["Roughness"].default_value = EYE_ROUGHNESS
    return material, image, pixels


# ------------------------------------------------------------------- mouth
def mouth_outline(kind, values):
    """(top row, bottom row) of the mouth strip, (x, z) around (0, 0)."""
    top, bottom = [], []
    for column in range(MOUTH_COLUMNS):
        s = -math.cos(math.pi * column / (MOUTH_COLUMNS - 1))
        if kind == "line":
            width, lift, thickness = values
            x = s * width * 0.5
            z = lift * s * s
            # The centre line's normal, so a curved line keeps its thickness.
            slope = 2.0 * lift * s / (width * 0.5)
            normal = Vector((-slope, 1.0)).normalized()
            half = thickness * 0.5 * (LINE_TIP + (1.0 - LINE_TIP) * math.sqrt(max(0.0, 1.0 - s * s)))
            top.append((x + normal.x * half, z + normal.y * half))
            bottom.append((x - normal.x * half, z - normal.y * half))
        else:
            width, height = values
            x = s * width * 0.5
            half = max(0.15, math.sqrt(max(0.0, 1.0 - s * s))) * height * 0.5
            top.append((x, half))
            bottom.append((x, -half))
    return top, bottom


def face_landmarks(eye, head_tree):
    """The lowest point of the eyes and the chin, at rest (z, metres)."""
    eye_bottom = min((eye.matrix_world @ v.co).z for v in eye.data.vertices)
    previous = None
    chin = None
    z = eye_bottom
    while z > eye_bottom - 0.08:
        location, _normal = hit_front([head_tree], 0.0, z)
        if location is None or (previous is not None and location.y - previous > 0.004):
            chin = z
            break
        previous = location.y
        z -= 0.0005
    if chin is None:
        raise SystemExit("FACE: no chin found under the eyes")
    return eye_bottom, chin


def build_mouth(letter, shapes, centre_z, trees, collection, rig, weights_of):
    rows = {}
    for name in EXPRESSIONS:
        kind, values = shapes[name]
        top, bottom = mouth_outline(kind, values)
        points = [(x, z + centre_z) for x, z in top] + [(x, z + centre_z) for x, z in bottom]
        rows[name] = on_surface(trees, points)
    count = MOUTH_COLUMNS
    faces = [(i, i + 1, count + i + 1, count + i) for i in range(count - 1)]
    mesh = bpy.data.meshes.new("MouthOption" + letter)
    mesh.from_pydata([tuple(p) for p in rows["neutral"]], [], faces)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    mesh.update()
    # The faces must look towards the camera.
    if mesh.polygons[0].normal.y > 0.0:
        mesh.flip_normals()
    item = bpy.data.objects.new("MouthOption" + letter, mesh)
    collection.objects.link(item)
    material = bpy.data.materials.new("MouthOption" + letter)
    material.diffuse_color = MOUTH_COLOR
    material.use_nodes = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = MOUTH_COLOR
    shader.inputs["Roughness"].default_value = 0.6
    mesh.materials.append(material)
    basis = item.shape_key_add(name="neutral", from_mix=False)
    basis.name = "neutral"
    for name in EXPRESSIONS[1:]:
        key = item.shape_key_add(name=name, from_mix=False)
        for index, point in enumerate(rows[name]):
            key.data[index].co = point
    weights = {index: weights_of(point) for index, point in enumerate(rows["neutral"])}
    parent_to_rig(item, rig, weights)
    return item


# --------------------------------------------------------------------- lid
def upper_hull(points):
    """The upper convex outline of points sorted by x."""
    hull = []
    for point in sorted(points, key=lambda p: p.x):
        while len(hull) >= 2:
            a, b = hull[-2], hull[-1]
            if (b.x - a.x) * (point.y - a.y) - (b.y - a.y) * (point.x - a.x) >= 0.0:
                hull.pop()
            else:
                break
        hull.append(point)
    return hull


def along(polyline, share):
    lengths = [0.0]
    for a, b in zip(polyline, polyline[1:]):
        lengths.append(lengths[-1] + (b - a).length)
    target = share * lengths[-1]
    for index in range(len(polyline) - 1):
        if lengths[index + 1] >= target:
            t = (target - lengths[index]) / max(lengths[index + 1] - lengths[index], 1e-12)
            a, b = polyline[index], polyline[index + 1]
            direction = (b - a).normalized()
            return a.lerp(b, t), Vector((-direction.y, direction.x))
    direction = (polyline[-1] - polyline[-2]).normalized()
    return polyline[-1], Vector((-direction.y, direction.x))


def build_lids(letter, eyes, trees, collection, rig, weights_of):
    vertices, faces, colours = [], [], []
    for info in eyes:
        hull = upper_hull(visible_top_edge(info))
        # From the inner corner (nearest the middle of the face) outwards.
        if abs(hull[0].x) > abs(hull[-1].x):
            hull.reverse()
        start = len(vertices)
        for sample in range(LID_SAMPLES):
            share = LID_START + (1.0 - LID_START) * sample / (LID_SAMPLES - 1)
            point, normal = along(hull, share)
            if normal.y < 0.0:
                normal = -normal
            taper = math.sin(math.pi * (sample / (LID_SAMPLES - 1)) * 0.98 + 0.01) ** LID_TAPER
            rows = [point + normal * (offset * taper) for offset, _colour in LID_ROWS]
            located = on_surface(trees, [(p.x, p.y) for p in rows])
            vertices.extend(located)
            colours.extend(colour for _offset, colour in LID_ROWS)
        count = len(LID_ROWS)
        for sample in range(LID_SAMPLES - 1):
            for row in range(count - 1):
                a = start + sample * count + row
                b = a + count
                faces.append((a, b, b + 1, a + 1))
    mesh = bpy.data.meshes.new("LidOption" + letter)
    mesh.from_pydata([tuple(p) for p in vertices], [], faces)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
        if polygon.normal.y > 0.0:
            polygon.flip()
    mesh.update()
    attribute = mesh.color_attributes.new("LidShade", "FLOAT_COLOR", "POINT")
    for index, colour in enumerate(colours):
        attribute.data[index].color = colour
    item = bpy.data.objects.new("LidOption" + letter, mesh)
    collection.objects.link(item)
    material = bpy.data.materials.new("LidOption" + letter)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    shader = nodes.get("Principled BSDF")
    shade = nodes.new("ShaderNodeAttribute")
    shade.attribute_name = "LidShade"
    material.node_tree.links.new(shade.outputs["Color"], shader.inputs["Base Color"])
    material.node_tree.links.new(shade.outputs["Alpha"], shader.inputs["Alpha"])
    shader.inputs["Roughness"].default_value = 0.5
    mesh.materials.append(material)
    weights = {index: weights_of(point) for index, point in enumerate(vertices)}
    parent_to_rig(item, rig, weights)
    return item


# -------------------------------------------------------------- triangles
def triangles(item):
    evaluated = item.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = evaluated.to_mesh()
    mesh.calc_loop_triangles()
    count = len(mesh.loop_triangles)
    evaluated.to_mesh_clear()
    return count


def model_triangles():
    """The exported model's triangles (what check_model.py counts)."""
    total = 0
    for item in bpy.data.collections["Echo"].all_objects:
        if item.type in {"MESH", "CURVE"}:
            total += triangles(item)
    return total


# ---------------------------------------------------------------- pictures
class Studio:
    """The review studio (make_echo_idle.studio) and the game's darkness."""

    def __init__(self):
        before = set(bpy.data.objects)
        self.camera = idle.studio()
        scene = bpy.context.scene
        self.lights = [item for item in set(bpy.data.objects) - before if item.type == "LIGHT"]
        self.studio_world = scene.world
        self.game_world = bpy.data.worlds.new("FaceGame")
        self.game_world.color = GAME_WORLD
        light = bpy.data.lights.new("FaceLightGame", "POINT")
        light.energy = GAME_FACE_LIGHT[2]
        light.shadow_soft_size = 0.05
        self.face_light = bpy.data.objects.new("FaceLightGame", light)
        scene.collection.objects.link(self.face_light)
        try:
            scene.view_settings.view_transform = STUDIO_TRANSFORM
        except TypeError:
            pass
        scene.render.image_settings.quality = PICTURE_QUALITY

    def mode(self, game, head_matrix):
        scene = bpy.context.scene
        scene.world = self.game_world if game else self.studio_world
        scene.view_settings.exposure = GAME_EXPOSURE if game else STUDIO_EXPOSURE
        try:
            scene.view_settings.look = STUDIO_LOOK
        except TypeError:
            pass
        for light in self.lights:
            light.hide_render = game
        self.face_light.hide_render = not game
        forward = head_matrix.to_3x3() @ Vector((0.0, -1.0, 0.0))
        forward.z = 0.0
        forward.normalize()
        self.face_light.location = Vector((0.0, 0.0, GAME_FACE_LIGHT[1])) + forward * GAME_FACE_LIGHT[0]

    def shoot(self, path, target, direction, scale, size, file_format="JPEG"):
        scene = bpy.context.scene
        scene.render.resolution_x, scene.render.resolution_y = size
        scene.render.image_settings.file_format = file_format
        self.camera.data.ortho_scale = scale
        self.camera.matrix_world = idle.look_at(target + direction.normalized() * idle.CAMERA_DISTANCE, target)
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)


def read_image(path):
    image = bpy.data.images.load(path)
    width, height = image.size
    pixels = numpy.empty(width * height * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    return pixels.reshape(height, width, 4)[::-1]  # top row first


def write_image(path, pixels):
    height, width = pixels.shape[:2]
    image = bpy.data.images.new("out", width, height, alpha=False)
    image.pixels.foreach_set(numpy.ascontiguousarray(pixels[::-1]).ravel())
    image.file_format = "JPEG"
    image.filepath_raw = path
    image.save(quality=PICTURE_QUALITY)
    bpy.data.images.remove(image)


def enlarge(pixels, factor):
    return numpy.repeat(numpy.repeat(pixels, factor, axis=0), factor, axis=1)


def fit(pixels, height):
    """Nearest-neighbour to a height (keeps the shape; pictures only)."""
    rows = (numpy.arange(height) * pixels.shape[0] / height).astype(int)
    width = int(round(pixels.shape[1] * height / pixels.shape[0]))
    columns = (numpy.arange(width) * pixels.shape[1] / width).astype(int)
    return pixels[rows][:, columns]


def render_option(studio, letter, folder, rig, parts):
    scene = bpy.context.scene
    head = rig.matrix_world @ rig.pose.bones["Head"].matrix @ rig.pose.bones["Head"].bone.matrix_local.inverted()
    face_centre = head @ FACE_CENTRE
    turn = head.to_3x3()
    files = {}
    mouth = parts["mouth"]
    keys = mouth.data.shape_keys.key_blocks

    def expression(name):
        for key in keys[1:]:
            key.value = 1.0 if key.name == name else 0.0

    expression("neutral")
    studio.mode(False, head)
    for name, direction in FACE_VIEWS.items():
        path = os.path.join(folder, "%s_%s.jpg" % (letter, name))
        studio.shoot(path, face_centre, turn @ direction, FACE_SCALE, (FACE_SIZE, FACE_SIZE))
        files[name] = path
    path = os.path.join(folder, "%s_body_front.jpg" % letter)
    studio.shoot(path, Vector((rig.matrix_world.translation.x, 0.0, BODY_HEIGHT)), Vector((0.0, -1.0, 0.0)),
                 BODY_SCALE, BODY_SIZE)
    files["body_front"] = path
    for name in EXPRESSIONS:
        expression(name)
        path = os.path.join(folder, "%s_expr_%s.jpg" % (letter, name))
        studio.shoot(path, face_centre, turn @ FACE_VIEWS["face_front"], FACE_SCALE, (FACE_SIZE, FACE_SIZE))
        files["expr_" + name] = path
    expression("neutral")
    studio.mode(True, head)
    path = os.path.join(folder, "%s_game_close.jpg" % letter)
    studio.shoot(path, face_centre + Vector((0.0, 0.0, GAME_CLOSE_RAISE)), GAME_DIRECTION, GAME_CLOSE_SCALE, (GAME_CLOSE_SIZE, GAME_CLOSE_SIZE))
    files["game_close"] = path
    real = os.path.join(bpy.app.tempdir or folder, "echo_face_%s_game_real.png" % letter)
    centre = Vector((rig.matrix_world.translation.x + GAME_CENTRE.x, GAME_CENTRE.y, GAME_CENTRE.z))
    studio.shoot(real, centre, GAME_DIRECTION, GAME_REAL_SIZE / GAME_PIXELS_PER_METRE,
                 (GAME_REAL_SIZE, GAME_REAL_SIZE), "PNG")
    pixels = read_image(real)
    os.remove(real)
    path = os.path.join(folder, "%s_game_real_x%d.jpg" % (letter, GAME_REAL_ENLARGE))
    write_image(path, enlarge(pixels, GAME_REAL_ENLARGE))
    files["game_real_x4"] = path
    return files


# ------------------------------------------------------------------ labels
def label_pixels(text, width, height, size, studio, align="CENTER"):
    """A white label on the sheet's dark grey, rendered with a text object."""
    scene = bpy.context.scene
    hidden = [item for item in scene.objects if not item.hide_render and item.type != "CAMERA"]
    for item in hidden:
        item.hide_render = True
    curve = bpy.data.curves.new("Label", "FONT")
    curve.body = text
    curve.size = size
    curve.align_x = align
    curve.align_y = "CENTER"
    if os.path.exists(FONT):
        curve.font = bpy.data.fonts.load(FONT, check_existing=True)
    label = bpy.data.objects.new("Label", curve)
    label.location = Vector((0.0 if align == "CENTER" else -width / 2.0 + 0.3 * size, 0.0, -50.0))
    material = bpy.data.materials.new("Label")
    material.use_nodes = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (0.0, 0.0, 0.0, 1.0)
    shader.inputs["Emission Color"].default_value = (1.0, 1.0, 1.0, 1.0)
    shader.inputs["Emission Strength"].default_value = 1.0
    curve.materials.append(material)
    scene.collection.objects.link(label)
    world = scene.world
    plain = bpy.data.worlds.new("LabelWorld")
    plain.color = (0.035, 0.038, 0.045)
    scene.world = plain
    path = os.path.join(bpy.app.tempdir, "echo_face_label.png")
    studio.shoot(path, Vector((0.0, 0.0, -50.0)), Vector((0.0, 0.0, 1.0)), float(width), (width, height), "PNG")
    pixels = read_image(path)
    os.remove(path)
    scene.world = world
    scene.collection.objects.unlink(label)
    bpy.data.objects.remove(label)
    for item in hidden:
        item.hide_render = False
    return pixels


def contact_sheet(studio, folder, files, letters):
    rows = []
    header = [label_pixels("", LABEL_WIDTH, HEADER, 1.0, studio)]
    for _key, title in SHEET_COLUMNS:
        width = TILE if _key != "body_front" else int(TILE * BODY_SIZE[0] / BODY_SIZE[1])
        header.append(label_pixels(title, width, HEADER, 28.0, studio))
    rows.append(numpy.concatenate(header, axis=1))
    for letter in letters:
        title = "%s\n%s" % (letter, OPTIONS[letter]["title"])
        tiles = [label_pixels(title, LABEL_WIDTH, TILE, 34.0, studio)]
        for key, _title in SHEET_COLUMNS:
            tiles.append(fit(read_image(files[letter][key]), TILE)[..., :4])
        rows.append(numpy.concatenate(tiles, axis=1))
    width = max(row.shape[1] for row in rows)
    padded = []
    for row in rows:
        if row.shape[1] < width:
            pad = numpy.zeros((row.shape[0], width - row.shape[1], 4), dtype=numpy.float32)
            row = numpy.concatenate([row, pad], axis=1)
        padded.append(row)
    sheet = numpy.concatenate(padded, axis=0)
    sheet[..., 3] = 1.0
    path = os.path.join(folder, "echo_face_options_sheet.jpg")
    write_image(path, sheet)
    print("  sheet: %s" % path)


# -------------------------------------------------------------------- main
def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    folder = os.path.join(ROOT, OUT)
    save_blend = ""
    letters = list(OPTIONS)
    if "--out" in arguments:
        folder = os.path.abspath(os.path.join(ROOT, arguments[arguments.index("--out") + 1]))
    if "--save-blend" in arguments:
        save_blend = os.path.abspath(os.path.join(ROOT, arguments[arguments.index("--save-blend") + 1]))
    if "--only" in arguments:
        letters = arguments[arguments.index("--only") + 1].split(",")
    os.makedirs(folder, exist_ok=True)
    rig = bpy.data.objects.get("EchoRig")
    eye = bpy.data.objects.get("Eye")
    cube = bpy.data.objects.get("Cube")
    if rig is None or eye is None or cube is None:
        raise SystemExit("FACE: EchoRig, Eye and Cube are needed in %s" % bpy.data.filepath)
    print("FACE OPTIONS %s" % bpy.data.filepath)
    base_triangles = model_triangles()
    eye_triangles = triangles(eye)

    action = rig_to_rest(rig)
    head_tree = surface_tree(cube)
    weights_of = skin_weights(cube)
    eye_bottom, chin = face_landmarks(eye, head_tree)
    mouth_z = eye_bottom - MOUTH_SHARE * (eye_bottom - chin)
    print("  face (rest): eyes down to z %.4f, chin z %.4f, mouth at z %.4f" % (eye_bottom, chin, mouth_z))

    collection = bpy.data.collections.new("Face options (not exported)")
    bpy.context.scene.collection.children.link(collection)
    built = {}
    for letter in letters:
        option = OPTIONS[letter]
        eye_item = eye_copy(eye, letter, collection)
        bpy.context.view_layer.update()
        scale_eyes(eye_item, option["eye_scale"], option["eye_push"], head_tree)
        eyes = [visible_eye(info, head_tree) for info in eye_uvs(eye_item)]
        material, image, pixels = eye_material(letter, eyes)
        eye_item.data.materials.clear()
        eye_item.data.materials.append(material)
        preview = pixels[::-1].copy()
        preview[..., 3] = 1.0
        write_image(os.path.join(folder, "%s_eye_paint.jpg" % letter), preview)
        bpy.context.view_layer.update()
        eye_tree = surface_tree(eye_item)
        trees = [head_tree, eye_tree] if option["lid"] else [head_tree]
        mouth = build_mouth(letter, option["mouth"], mouth_z, [head_tree], collection, rig, weights_of)
        parts = {"eye": eye_item, "mouth": mouth}
        if option["lid"]:
            parts["lid"] = build_lids(letter, eyes, trees, collection, rig, weights_of)
        built[letter] = parts
        bpy.context.view_layer.update()
        added = sum(triangles(item) for item in parts.values()) - eye_triangles
        print("  %s %s: eyes %d tris, mouth %d, lid %d -> the model would have %d triangles (budget %d)%s"
              % (letter, option["title"], triangles(eye_item), triangles(mouth),
                 triangles(parts["lid"]) if "lid" in parts else 0, base_triangles + added, TRIANGLE_BUDGET,
                 "" if base_triangles + added <= TRIANGLE_BUDGET else "  OVER BUDGET"))

    rig.animation_data.action = action
    bpy.context.scene.frame_set(FRAME)
    bpy.context.view_layer.update()

    studio = Studio()
    files = {}
    eye.hide_render = True
    for letter in letters:
        for other, parts in built.items():
            for item in parts.values():
                item.hide_render = other != letter
        files[letter] = render_option(studio, letter, folder, rig, built[letter])
        print("  %s: %d picture(s)" % (letter, len(files[letter])))
    for parts in built.values():
        for item in parts.values():
            item.hide_render = True
    contact_sheet(studio, folder, files, letters)
    eye.hide_render = False
    if save_blend:
        for letter, parts in built.items():
            for item in parts.values():
                item.hide_render = letter != letters[0]
                item.hide_set(letter != letters[0])
        eye.hide_render = True
        bpy.ops.wm.save_as_mainfile(filepath=save_blend, copy=True)
        print("  saved a copy with the options (Face options collection): %s" % save_blend)
    print("FACE OPTIONS: %s done, echo_model.blend not changed" % ", ".join(letters))


if __name__ == "__main__":
    main()
