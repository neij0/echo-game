"""Sculpt pass on the hand-made Echo's lower face (asked for by the user on
2026-12-20): runs BEFORE apply_echo_face.py, which cuts the eye / brow / blush
decals and lays the mouth from the skin, so they are rebuilt on this shape.

What the user asked for (moderate changes; she stays Echo; the ears,
antennae, crown, cheek tufts, the eye placement and the head size do not
change):
- the profile: a smooth curve from the forehead down to a tiny soft nose bump
  (small and cute, not human), a gentle dip under it, the mouth, a small
  rounded chin (reference: docs/ref/echo_profile_ref.png, proportions only);
- soft, slightly puffy cheeks, a round lower face, no boxy jaw corners;
- a clean, smooth chin-to-neck transition: no crease, no dark seam, no pinch,
  in the rest pose and in the Idle / Swim / Stop with the head moving;
- clean topology with enough loops.

How (technical steps on the user's own cage; nothing else of the body moves):
1. Topology. The head is a subdivided box (21 faces per half). The column of
   the neck at x ~ 18 mm ended at the chin in a triangle; it is carried on
   (from 6 mm beside the centre at the nose) up the face to the top of the head (LOOP_EDGES: over the mouth ring, the
   eye ring, the forehead) and ends there in a five-sided face under the
   crown (the back of the head keeps its own topology: the triangle budget
   allows no loop round it), which makes the chin's triangle two
   faces quads and gives the nose and the chin their own column. The tiny
   nose is the old skin's most forward point (on the mouth ring, about a
   third of the way from the eyes' bottom to the chin, as in the reference);
   two short rows under it, between the centre line and that column
   (NOSE_ROWS), give the dip where the mouth sits and the chin their own
   vertices: a surface cannot dip between two vertices (the rows end in one
   six-sided face on the jaw: with the one under the crown, the only n-gons
   it makes). +4 faces per half.
2. Shape. The target skin is the old skin pushed along its normals by soft
   brushes (BRUSHES: the nose narrowed and lifted, the dip, the chin, the jaw's underside, the neck flaring into the head, the
   cheeks), then relaxed where the neck meets the head and under the jaw
   (RELAX: an offset of a hollow folds; relaxing it makes one soft fillet and
   one even slope). The cage of the lower head is solved in one least-squares
   step so that the render-level skin (the subdivision is linear in the cage)
   matches that target at every point it moves; wherever no brush reaches,
   the target is the old skin, so the forehead, the eyes, the top, the back
   and the sides keep their shape.
3. Weights. In the throat and the front of the neck the Head / Neck share
   follows the height (NECK_BLEND: all Neck below, all Head above), so the
   neck bends over the whole throat instead of folding at one ring; the other
   bones' shares stay. New vertices take the weights of the edge they split.

Second review (2026-12-21, from the profiles): (a) the neck rose straight into
a flat plate under the head round the sides and the nape, a ~70 degree corner
that read as a dark groove: brushes push that corner out and RELAX turns it
into a fillet, the jaw's outer edge (the cheek turning under the head) is
relaxed from below, and the fillet where the underside meets the side of the
neck is widened (the face seen from the front keeps its width above the chin).
The underside of the head is one even slope down into the neck (a frontal
slice at the side: the neck at x 16 mm rises into it at about 51 degrees with
no hollow); seen from the side the key light of the review studio still leaves
that downward slope dark (it faces away from a light above), but there is no
groove in it. (b) facets on the top and the back: the close-ups render one
level finer (RENDER_LEVELS 3) and the game mesh takes the normals of that finer
surface at export (export_to_godot.py SMOOTH_NORMALS); a ring across the head
was tried and left off (HEAD_RING_TRIED: it narrowed the head). The parts
seated on the head (SEATED) weigh more in the fit, so they stay on the skin
(the report gives how far the skin moved under each).

Gameplay polish (2026-12-21, the gameplay face locked after it): the mouth sat
in a dent (the dip under the nose, spread ~13 mm a side by the cage, put the
mouth's area 1.3 mm behind the face beside it: left off, DIP_TRIED; a soft
fullness makes it convex across), and the nose read as a band across the face
(its cage vertex had neighbours 6 mm below but 13 mm beside it; the column
beside it now starts 6 mm from the centre, LOOP_EDGES, and the face's turn under
the nose is relaxed). No faces added.

Files: SOURCE (the model before this pass; made once from BASE, never written
again) -> BASE (art/echo/backup/echo_model_before_eyes.blend, the file
apply_echo_face.py builds the face on). Re-runnable: it always starts from
SOURCE. Guard: it refuses to overwrite BASE when BASE has changes that this
pass did not make (the whole-file fingerprint stored at the last run, or on
the first run any difference from SOURCE); --force overwrites after the
warning. After it: apply_echo_face.py (once with --force: its guard sees the
new skin in BASE), export_to_godot.py.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/sculpt_echo_face.py
  ... -- --force               (overwrite BASE even with changes not made here)
  ... -- --output <blend>      (save there instead of BASE: to try a change)
  ... -- --report              (the profile before / after; saves nothing)

Axes as in make_echo_idle.py: metres, +x her left, -y the way she faces, +z up.
"""

import math
import os
import sys

import bmesh
import bpy
import numpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apply_echo_face as face_pass  # noqa: E402  (the fingerprint helpers)

face = face_pass.face
ROOT = face.ROOT
SOURCE = os.path.join("art", "echo", "backup", "echo_model_before_face_sculpt.blend")
BASE = face_pass.BACKUP
PASS_PROPERTY = "echo_sculpt_pass"
FINGERPRINT_PROPERTY = "echo_sculpt_fingerprint"
SKIN = "Cube"

# ------------------------------------------------------------- the vertices
# The cage vertices this pass uses, by role: (index in SOURCE, where it is
# there: x from the mirror plane, y, z). The positions are checked, so a
# changed SOURCE stops the pass instead of moving the wrong points.
VERTICES = {
    "forehead_top": (89, (0.0, -0.1080, 0.9220)),
    "top_corner": (88, (0.0575, -0.1080, 0.9210)),
    "top_back": (86, (0.0, -0.0167, 0.9220)),
    "top_back_corner": (87, (0.0575, -0.0167, 0.9220)),
    "eye_ring": (85, (0.0, -0.1067, 0.8382)),
    "eye_ring_corner": (84, (0.0806, -0.1067, 0.8378)),
    "eye_ring_back_corner": (83, (0.0806, 0.0123, 0.8388)),
    "eye_ring_back": (82, (0.0, 0.0123, 0.8382)),
    "mouth_ring": (92, (0.0, -0.1235, 0.8137)),
    "mouth_ring_corner": (91, (0.0532, -0.1235, 0.8127)),
    "mouth_ring_back_corner": (90, (0.0532, -0.0015, 0.8154)),
    "mouth_ring_back": (93, (0.0, -0.0015, 0.8154)),
    "chin_ring": (79, (0.0, -0.0997, 0.7926)),
    "chin_ring_column": (78, (0.0176, -0.0997, 0.7916)),
    "chin_ring_corner": (81, (0.0371, -0.0997, 0.7917)),
    "chin_ring_back_corner": (80, (0.0371, -0.0154, 0.7926)),
    "chin_ring_back_column": (77, (0.0177, -0.0154, 0.7925)),
    "chin_ring_back": (76, (0.0, -0.0154, 0.7926)),
    "under_front": (193, (0.0, -0.0890, 0.7836)),
    "under_front_column": (191, (0.0176, -0.0891, 0.7826)),
    "under_back_column": (192, (0.0176, -0.0154, 0.7874)),
    "under_back": (190, (0.0, -0.0154, 0.7874)),
    "throat": (189, (0.0, -0.0543, 0.7833)),
    "throat_column": (186, (0.0175, -0.0544, 0.7822)),
    "nape_column": (188, (0.0176, -0.0154, 0.7822)),
    "nape": (187, (0.0, -0.0154, 0.7822)),
    "neck_top": (75, (0.0, -0.0489, 0.7723)),
    "neck_top_column": (74, (0.0176, -0.0491, 0.7712)),
    "neck_top_back_column": (73, (0.0175, -0.0155, 0.7724)),
    "neck_top_back": (72, (0.0, -0.0155, 0.7722)),
    "neck": (184, (0.0, -0.0588, 0.7590)),
    "neck_column": (183, (0.0196, -0.0573, 0.7580)),
    "neck_low": (7, (0.0, -0.0682, 0.7473)),
}
POSITION_TOLERANCE = 0.0005

# ------------------------------------------------------------ the new loop
# The loop up the face: (role, edge split from vertex A towards B at this
# share). Each new vertex is named; consecutive ones are joined across the
# face between them.
# (gameplay polish: loop_mouth at 0.12 = 6 mm from the centre, was 0.25 =
# 13 mm: the nose's cage vertex had its neighbours 6 mm below it and 13 mm
# beside it, so any nose bump spread sideways into a ridge across the face.)
LOOP_EDGES = (
    ("loop_mouth", ("mouth_ring", "mouth_ring_corner", 0.12)),
    ("loop_eye", ("eye_ring", "eye_ring_corner", 0.16)),
    ("loop_top", ("forehead_top", "top_corner", 0.30)),
)
# The dip row: a new vertex on the centre line between the mouth ring (where
# the tiny nose is: the old skin's most forward point) and the chin ring, one
# on the loop beside it, joined: the dip under the nose needs its own vertex
# (a surface cannot dip between two vertices).
NOSE_ROWS = (
    (("dip", ("mouth_ring", "chin_ring", 0.30)), ("dip_column", ("loop_mouth", "chin_ring_column", 0.30))),
    (("lip", ("dip", "chin_ring", 0.45)), ("lip_column", ("dip_column", "chin_ring_column", 0.45))),
)

# ------------------------------------------------------------- the shape
# The target skin = the old skin (the nearest point to each new point) pushed
# along its normal by soft brushes: (centre: x from the mirror plane, y, z;
# radius (the Gaussian's sigma); how far (+ = out)), metres. Mirrored (|x|).
# Then the cage of the lower head (FREE: every role above and the new
# vertices) is solved in one least-squares step so that the render-level skin
# matches the target at every point it moves (the subdivision is linear in
# the cage); everything else keeps its place. The old skin is the target
# wherever no brush reaches: the forehead, the eyes, the top, the back.
BRUSHES = (
    # the tiny soft nose: the old skin's most forward point, a small round
    # tip (gameplay polish: on the column beside it, now 6 mm from the
    # centre, it stays local instead of a ridge across the face), its sides
    # drawn back a little
    ((0.0, -0.117, 0.8150), 0.0030, 0.0024),
    ((0.007, -0.114, 0.8135), 0.0030, -0.0008),
    # the mouth area gently full, convex across from the cheeks (the dip
    # brushes that were here made a trough the mouth sat in: DIP_TRIED)
    ((0.0, -0.110, 0.8015), 0.0055, 0.0006),
    # a small rounded chin
    ((0.0, -0.104, 0.7945), 0.0045, 0.0036),
    # the flat plate under the jaw lowered into a slope, in the middle and
    # at the sides
    ((0.0, -0.080, 0.7820), 0.0090, 0.0026),
    ((0.026, -0.072, 0.7840), 0.0100, 0.0024),
    # the neck flaring into the head round its front and sides (the hollow
    # filled: no crease, no dark seam under the head)
    ((0.0, -0.053, 0.7748), 0.0080, 0.0060),
    ((0.0, -0.064, 0.7780), 0.0090, 0.0030),
    ((0.015, -0.049, 0.7755), 0.0070, 0.0048),
    ((0.016, -0.060, 0.7785), 0.0085, 0.0025),
    ((0.020, -0.035, 0.7770), 0.0070, 0.0038),
    ((0.018, -0.022, 0.7780), 0.0060, 0.0022),
    # soft, slightly puffy cheeks
    ((0.042, -0.100, 0.8140), 0.0110, 0.0016),
    # (second review) the same fillet round the sides and towards the nape:
    # there the neck rose straight into a flat plate under the head, a corner
    # of about 70 degrees, the dark groove of the profile; the corner pushed
    # out along its normal (out and down), then relaxed (RELAX)
    ((0.017, -0.046, 0.7880), 0.0060, 0.0040),
    ((0.0175, -0.035, 0.7895), 0.0060, 0.0060),
    ((0.0150, -0.022, 0.7905), 0.0060, 0.0055),
    ((0.0100, -0.014, 0.7900), 0.0055, 0.0035),
)
# (gameplay polish, 2026-12-21) the first pass's dip under the nose, left
# off: the cage spread it ~13 mm to each side, the mouth's area came out
# 1.3 mm behind the face beside it, a trough the mouth sat in.
DIP_TRIED = (
    ((0.0, -0.114, 0.8060), 0.0035, -0.0020),
    ((0.0, -0.111, 0.8010), 0.0035, -0.0010),
)
BRUSH_REACH = 3.0     # brushes act within this many sigmas
# Then the target is relaxed where the neck meets the head (a smoothing brush:
# centre, radius (sigma), strength 0-1, mirrored): pushing a hollow out along
# its normals folds the offset where the normals converge; relaxing the target
# turns that corner into one soft fillet.
RELAX = (
    # the face's turn from the upright upper face into the sloping lower face,
    # beside the nose (gameplay polish: the first pass had tightened it into
    # one line across the face, read as a wide shadow band under the nose)
    ((0.018, -0.114, 0.8110), 0.0060, 0.6),
    ((0.0, -0.060, 0.7760), 0.0100, 1.0),
    ((0.018, -0.052, 0.7770), 0.0100, 1.0),
    ((0.026, -0.034, 0.7790), 0.0090, 0.8),
    # the underside of the jaw: one even slope, no ridges between the brushes
    ((0.0, -0.074, 0.7810), 0.0110, 0.8),
    ((0.024, -0.066, 0.7820), 0.0120, 0.8),
    # round the sides (second review: in profile the flat plate under the
    # jaw met the neck in a tight corner, a dark groove): the corner where the
    # plate meets the side of the neck relaxed into a fillet, all the way round
    # to the nape (only near the neck: the jaw's outer edge, and so the face
    # seen from the front, keeps its width)
    ((0.020, -0.036, 0.7900), 0.0080, 0.7),
    ((0.017, -0.020, 0.7910), 0.0080, 0.7),
    # the jaw's outer edge, where the cheek turns under the head: in profile
    # its tight turn was the dark band along the jaw; relaxed from below (the
    # underside of the edge more than the cheek: the face seen from the front
    # keeps its width above the chin)
    ((0.036, -0.060, 0.7900), 0.0120, 1.0),
    ((0.038, -0.032, 0.7900), 0.0110, 1.0),
    ((0.042, -0.084, 0.7950), 0.0100, 0.7),
    ((0.018, -0.034, 0.7870), 0.0110, 1.0),
    ((0.016, -0.052, 0.7850), 0.0110, 1.0),
)
RELAX_STEPS = 40
RELAX_RATE = 0.5
# Every cage vertex of the head is free (above this height; the neck below it
# keeps its place), the roles above too.
HEAD_FREE_Z = 0.774
# A ring across the head (second review: the cranium is a box of 7 faces a
# half, one cage edge spanning the whole top, 91 mm: facets at the top and the
# back). Tried and left off: the ring changes the subdivided surface and the
# fit could not give it back exactly (the head came out 2.2 mm narrower a side
# at the temples, the top up to 1.9 mm higher). The facets are answered
# without changing the shape instead: the close-ups render one level finer
# (RENDER_LEVELS) and export_to_godot.py gives the game mesh the normals of
# that finer surface. To try it again: HEAD_RING = HEAD_RING_TRIED (role, edge
# from A to B, share; one ring from the top of the centre line over the top
# and down the side to the mouth ring, ending in a five-sided face; +3 faces a
# half, 52 triangles).
HEAD_RING_TRIED = (
    ("ring_top", ("forehead_top", "top_back", 0.50)),
    ("ring_corner", ("top_corner", "top_back_corner", 0.50)),
    ("ring_side", ("eye_ring_corner", "eye_ring_back_corner", 0.38)),
    ("ring_low", ("mouth_ring_corner", "mouth_ring_back_corner", 0.50)),
)
HEAD_RING = ()
# The skin renders one level finer than before (close-ups: 11 mm segments).
RENDER_LEVELS = 3
# The report measures the head above this height (z, metres).
HEAD_SIZE_FROM = 0.812
# The parts that sit on the head (the report says how far the skin moved
# under them; they are not moved).
SEATED = ("Antenna", "Crown", "CrownSide", "Ear", "CheekTuft")
SEAT_DISTANCE = 0.004
# ... and the skin round them weighs this much more in the fit (within
# SEAT_REACH of a seat point), so the ring's small misfit goes elsewhere and
# they stay seated.
SEAT_WEIGHT = 6.0
SEAT_REACH = 0.010
CENTRE_ROLES = ("forehead_top", "top_back", "eye_ring", "eye_ring_back", "mouth_ring", "mouth_ring_back",
                "chin_ring", "chin_ring_back", "under_front", "under_back", "throat", "nape", "neck_top",
                "neck_top_back", "neck", "neck_low", "dip", "lip")
FIT_LEVELS = 2        # the render level: what the close-ups show
FIT_STEP = 0.001      # the probe step for the cage -> skin weights (m)
FIT_REGULARISE = 1e-5  # keeps the cage from wandering where the skin does not care

# ------------------------------------------------------------- the weights
# Head share by height (z, metres) in the throat and the front of the neck:
# all Neck at NECK_BLEND[0], all Head at NECK_BLEND[1] (smooth between).
NECK_BLEND = (0.752, 0.786)
NECK_BLEND_ROLES = ("under_front", "under_front_column", "throat", "throat_column",
                    "neck_top", "neck_top_column", "neck", "neck_column")


# ----------------------------------------------------------------- helpers
def smoothstep(e0, e1, x):
    t = min(max((x - e0) / (e1 - e0), 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


def skin():
    item = bpy.data.objects.get(SKIN)
    if item is None:
        raise SystemExit("SCULPT: the skin object '%s' is missing" % SKIN)
    return item


def local(item, x, y, z):
    """Design (x from the mirror plane, world y, z) -> the skin's own space."""
    return item.matrix_world.inverted() @ Vector((item.matrix_world.translation.x + x, y, z))


def design(item, point):
    world = item.matrix_world @ point
    return Vector((world.x - item.matrix_world.translation.x, world.y, world.z))


def surface(item, levels):
    """The skin at that subdivision level with its Mirror (rest pose), in its
    own space: (mesh, BVH)."""
    subsurf = next(m for m in item.modifiers if m.type == "SUBSURF")
    saved = subsurf.levels
    subsurf.levels = levels
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(item.evaluated_get(depsgraph), depsgraph=depsgraph)
    subsurf.levels = saved
    bpy.context.view_layer.update()
    tree = BVHTree.FromPolygons([v.co.copy() for v in mesh.vertices], [tuple(p.vertices) for p in mesh.polygons])
    return mesh, tree


def check_vertices(item):
    for role, (index, expected) in VERTICES.items():
        here = design(item, item.data.vertices[index].co)
        if (here - Vector(expected)).length > POSITION_TOLERANCE:
            raise SystemExit("SCULPT: vertex %d (%s) is at %s, expected %s: SOURCE changed?"
                             % (index, role, tuple(round(v, 4) for v in here), expected))


# ---------------------------------------------------------------- topology
def rebuild_topology(item):
    """The loop and the nose row (bmesh on the cage). Returns role -> index."""
    bm = bmesh.new()
    bm.from_mesh(item.data)
    bm.verts.ensure_lookup_table()
    verts = {role: bm.verts[index] for role, (index, _p) in VERTICES.items()}

    def split(role, spec):
        a, b, share = spec
        edge = next((e for e in verts[a].link_edges if e.other_vert(verts[a]) is verts[b]), None)
        if edge is None:
            raise SystemExit("SCULPT: no edge %s - %s" % (a, b))
        _edge, vertex = bmesh.utils.edge_split(edge, verts[a], share)
        verts[role] = vertex

    def join(a, b):
        result = bmesh.ops.connect_vert_pair(bm, verts=[verts[a], verts[b]])
        if not result["edges"]:
            raise SystemExit("SCULPT: could not join %s - %s" % (a, b))

    for role, spec in LOOP_EDGES:
        split(role, spec)
    # the triangle and the face above it become one face, then two quads
    chin = next(e for e in verts["chin_ring"].link_edges if e.other_vert(verts["chin_ring"]) is verts["chin_ring_corner"])
    bmesh.ops.dissolve_edges(bm, edges=[chin], use_verts=False)
    join("loop_mouth", "chin_ring_column")
    names = [role for role, _spec in LOOP_EDGES]
    for a, b in zip(names, names[1:]):
        join(a, b)
    for row in NOSE_ROWS:
        for role, spec in row:
            split(role, spec)
        join(*[role for role, _spec in row])
    for role, spec in HEAD_RING:
        split(role, spec)
    ring = [role for role, _spec in HEAD_RING]
    for a, b in zip(ring, ring[1:]):
        join(a, b)
    # (the splits keep each face's winding: no normals to recalculate)
    bm.verts.index_update()
    indices = {role: v.index for role, v in verts.items()}
    bm.to_mesh(item.data)
    bm.free()
    item.data.update()
    return indices


# ------------------------------------------------------------------- shape
def brush(point):
    """How far the brushes push the skin at a design point (m)."""
    total = 0.0
    for (bx, by, bz), sigma, amount in BRUSHES:
        d2 = (abs(point.x) - bx) ** 2 + (point.y - by) ** 2 + (point.z - bz) ** 2
        if d2 < (BRUSH_REACH * sigma) ** 2:
            total += amount * math.exp(-0.5 * d2 / (sigma * sigma))
    return total


def relax_share(point):
    total = 0.0
    for (bx, by, bz), sigma, strength in RELAX:
        d2 = (abs(point.x) - bx) ** 2 + (point.y - by) ** 2 + (point.z - bz) ** 2
        if d2 < (BRUSH_REACH * sigma) ** 2:
            total = max(total, strength * math.exp(-0.5 * d2 / (sigma * sigma)))
    return total


def relax(item, goal, edges, movable):
    """The target smoothed where RELAX reaches (only the points the cage can
    move change; the others hold the edge of the smoothing in place)."""
    share = numpy.zeros(len(goal))
    for p in movable:
        share[p] = relax_share(design(item, Vector(goal[p])))
    if not share.any():
        return goal
    count = numpy.zeros(len(goal))
    numpy.add.at(count, edges[:, 0], 1.0)
    numpy.add.at(count, edges[:, 1], 1.0)
    count = numpy.maximum(count, 1.0)
    for _step in range(RELAX_STEPS):
        total = numpy.zeros_like(goal)
        numpy.add.at(total, edges[:, 0], goal[edges[:, 1]])
        numpy.add.at(total, edges[:, 1], goal[edges[:, 0]])
        goal = goal + (RELAX_RATE * share)[:, None] * (total / count[:, None] - goal)
    return goal


def positions(mesh):
    data = numpy.empty(len(mesh.vertices) * 3)
    mesh.vertices.foreach_get("co", data)
    return data.reshape(-1, 3)


def solve(item, indices, original_tree, seat_points=()):
    """The cage of the lower head solved so that the render-level skin
    matches the target (the old skin + the brushes)."""
    vertices = item.data.vertices
    head = [v.index for v in vertices if design(item, v.co).z > HEAD_FREE_Z]
    free = sorted(set(indices.values()) | set(head))
    # on the mirror plane: y and z only (the mirror keeps x at 0)
    centre = {indices[role] for role in CENTRE_ROLES if role in indices}
    centre |= {i for i in free if abs(vertices[i].co.x) < 1e-6}
    mesh, _tree = surface(item, FIT_LEVELS)
    start = positions(mesh)
    # only the skin points of the head and neck can move (keeps the probe
    # matrix small)
    near = numpy.flatnonzero(numpy.asarray([design(item, Vector(p)).z > HEAD_FREE_Z - 0.04 for p in start]))
    near_rows = (3 * near[:, None] + numpy.arange(3)[None, :]).ravel()
    edges = numpy.empty(len(mesh.edges) * 2, dtype=numpy.int64)
    mesh.edges.foreach_get("vertices", edges)
    edges = edges.reshape(-1, 2)
    bpy.data.meshes.remove(mesh)
    # the cage -> skin weights, one probe per free vertex and axis
    columns = []
    names = []
    for index in free:
        for axis in ((1,) if index in centre else (0, 1, 2)):
            vertices[index].co[axis] += FIT_STEP
            item.data.update()
            mesh, _tree = surface(item, FIT_LEVELS)
            columns.append(((positions(mesh) - start) / FIT_STEP).ravel()[near_rows])
            bpy.data.meshes.remove(mesh)
            vertices[index].co[axis] -= FIT_STEP
            names.append((index, axis))
        if index in centre:  # z too (y done above): the mirror keeps x at 0
            vertices[index].co[2] += FIT_STEP
            item.data.update()
            mesh, _tree = surface(item, FIT_LEVELS)
            columns.append(((positions(mesh) - start) / FIT_STEP).ravel()[near_rows])
            bpy.data.meshes.remove(mesh)
            vertices[index].co[2] -= FIT_STEP
            names.append((index, 2))
    item.data.update()
    weights = numpy.zeros((3 * len(start), len(columns)))
    weights[near_rows] = numpy.stack(columns, axis=1)
    rows = numpy.flatnonzero(numpy.abs(weights).max(axis=1) > 1e-6)
    points = sorted(set(rows // 3))
    # the target of every skin point the free cage moves
    goal = start.copy()
    pushed = 0
    for p in points:
        location, normal, _i, _d = original_tree.find_nearest(Vector(start[p]))
        amount = brush(design(item, location))
        if amount:
            pushed += 1
        goal[p] = numpy.asarray(location + normal.normalized() * amount)
    goal = relax(item, goal, edges, points)
    moved = numpy.linalg.norm(goal - start, axis=1)
    print("  target: %d skin points, moved up to %.2f mm (mean %.3f)" % (len(points), moved.max() * 1000.0,
                                                                         moved[points].mean() * 1000.0))
    rows = numpy.asarray([3 * p + k for p in points for k in range(3)])
    matrix = weights[rows]
    wanted = (goal - start).ravel()[rows]
    if len(seat_points):
        seats_at = numpy.asarray([tuple(q) for q in seat_points])
        near_seat = numpy.asarray([numpy.min(numpy.linalg.norm(seats_at - start[p], axis=1)) < SEAT_REACH
                                   for p in points])
        scale = numpy.repeat(numpy.where(near_seat, SEAT_WEIGHT, 1.0), 3)
    else:
        scale = numpy.ones(len(rows))
    plain_matrix, plain_wanted = matrix, wanted
    matrix, wanted = matrix * scale[:, None], wanted * scale
    regular = math.sqrt(FIT_REGULARISE) * numpy.eye(matrix.shape[1])
    change, *_rest = numpy.linalg.lstsq(numpy.vstack([matrix, regular]),
                                        numpy.concatenate([wanted, numpy.zeros(matrix.shape[1])]), rcond=None)
    for (index, axis), delta in zip(names, change):
        vertices[index].co[axis] += delta
    item.data.update()
    miss = numpy.abs(plain_matrix @ change - plain_wanted).reshape(-1, 3)
    print("  solved %d cage values for %d skin points (%d under a brush): the largest miss %.2f mm, mean %.3f mm"
          % (len(names), len(points), pushed, numpy.linalg.norm(miss, axis=1).max() * 1000.0,
             numpy.linalg.norm(miss, axis=1).mean() * 1000.0))


# ----------------------------------------------------------------- weights
def blend_neck(item, indices):
    head = item.vertex_groups["Head"].index
    neck = item.vertex_groups["Neck"].index
    for role in NECK_BLEND_ROLES:
        vertex = item.data.vertices[indices[role]]
        weights = {g.group: g.weight for g in vertex.groups}
        total = weights.get(head, 0.0) + weights.get(neck, 0.0)
        if total <= 0.0:
            continue
        share = smoothstep(NECK_BLEND[0], NECK_BLEND[1], design(item, vertex.co).z)
        item.vertex_groups["Head"].add([vertex.index], total * share, "REPLACE")
        item.vertex_groups["Neck"].add([vertex.index], total * (1.0 - share), "REPLACE")


# -------------------------------------------------------------- the report
def profile(item, levels=FIT_LEVELS):
    mesh, _tree = surface(item, levels)
    points = sorted((design(item, v.co) for v in mesh.vertices
                     if abs(v.co.x) < 1e-5 and design(item, v.co).y < -0.03 and design(item, v.co).z > 0.74),
                    key=lambda p: -p.z)
    bpy.data.meshes.remove(mesh)
    return points


def print_profile(title, points):
    print("  %s (centre line, z: y, mm):" % title)
    print("    " + "  ".join("%.1f:%.1f" % (p.z * 1000.0, p.y * 1000.0) for p in points if p.z < 0.86))


def head_size(item, mesh):
    points = [design(item, v.co) for v in mesh.vertices if design(item, v.co).z > HEAD_SIZE_FROM]
    return tuple((max(p[k] for p in points) - min(p[k] for p in points)) * 1000.0 for k in range(3))


def seats(item, tree):
    """The points of the seated parts that touch the skin (in the skin's
    space): name -> list of points."""
    depsgraph = bpy.context.evaluated_depsgraph_get()
    inverse = item.matrix_world.inverted()
    found = {}
    for name in SEATED:
        part = bpy.data.objects.get(name)
        if part is None:
            continue
        evaluated = part.evaluated_get(depsgraph)
        mesh = evaluated.to_mesh()
        points = []
        for v in mesh.vertices:
            point = inverse @ (part.matrix_world @ v.co)
            hit = tree.find_nearest(point)
            if hit[0] is not None and hit[3] < SEAT_DISTANCE:
                points.append(point)
        evaluated.to_mesh_clear()
        found[name] = points
    return found


def report_seats(found, before_tree, after_tree):
    for name, points in found.items():
        if not points:
            print("  seat %s: no point within %.0f mm of the skin" % (name, SEAT_DISTANCE * 1000.0))
            continue
        changes = []
        for point in points:
            old = before_tree.find_nearest(point)
            new = after_tree.find_nearest(point)
            # + = the skin came out towards (or past) the part
            sign_old = 1.0 if (point - old[0]).dot(old[1]) > 0.0 else -1.0
            sign_new = 1.0 if (point - new[0]).dot(new[1]) > 0.0 else -1.0
            changes.append(sign_old * old[3] - sign_new * new[3])
        print("  seat %s: %d points, the skin moved %.2f .. %.2f mm under it"
              % (name, len(points), min(changes) * 1000.0, max(changes) * 1000.0))


# ---------------------------------------------------------------- the pass
def guard(force):
    base = os.path.abspath(os.path.join(ROOT, BASE))
    bpy.ops.wm.open_mainfile(filepath=base)
    stored = bpy.context.scene.get(FINGERPRINT_PROPERTY, "")
    problems = []
    if stored:
        if face_pass.whole_digest(face_pass.fingerprint(True)) != stored:
            problems.append("%s changed since the sculpt pass saved it" % BASE)
    else:
        mine = face_pass.fingerprint(True)
        bpy.ops.wm.open_mainfile(filepath=os.path.abspath(os.path.join(ROOT, SOURCE)))
        problems.extend(face_pass.differences(mine, face_pass.fingerprint(True)))
    if problems:
        print("SCULPT WARNING: %s has changes that are not this pass's:" % BASE)
        for line in problems[:30]:
            print("    %s" % line)
        if not force:
            raise SystemExit("SCULPT: refused to overwrite (carry the changes into %s first, or --force)" % SOURCE)
        print("SCULPT WARNING: --force: overwriting anyway")


def make_source_if_missing():
    source = os.path.abspath(os.path.join(ROOT, SOURCE))
    if os.path.exists(source):
        return
    base = os.path.abspath(os.path.join(ROOT, BASE))
    bpy.ops.wm.open_mainfile(filepath=base)
    if bpy.context.scene.get(PASS_PROPERTY) or bpy.context.scene.get(face_pass.PASS_PROPERTY):
        raise SystemExit("SCULPT: %s is missing and %s is not the model before the pass" % (SOURCE, BASE))
    bpy.ops.wm.save_as_mainfile(filepath=source, copy=True)
    print("  backup made: %s" % SOURCE)


def sculpt():
    """In the open SOURCE: topology, shape, weights."""
    item = skin()
    rig = bpy.data.objects.get("EchoRig")
    action = face.rig_to_rest(rig)
    frame = bpy.context.scene.frame_current
    check_vertices(item)
    before_faces = len(item.data.polygons)
    original, original_tree = surface(item, FIT_LEVELS)
    size_before = head_size(item, original)
    seated = seats(item, original_tree)
    print_profile("before", profile(item))
    indices = rebuild_topology(item)
    solve(item, indices, original_tree, [q for points in seated.values() for q in points])
    after, after_tree = surface(item, FIT_LEVELS)
    print("  head size (x, y, z, mm): %.1f %.1f %.1f -> %.1f %.1f %.1f"
          % (size_before + head_size(item, after)))
    report_seats(seated, original_tree, after_tree)
    bpy.data.meshes.remove(after)
    bpy.data.meshes.remove(original)
    blend_neck(item, indices)
    next(m for m in item.modifiers if m.type == "SUBSURF").render_levels = RENDER_LEVELS
    print_profile("after", profile(item))
    print("  skin cage: %d -> %d faces (one half)" % (before_faces, len(item.data.polygons)))
    rig.animation_data.action = action
    bpy.context.scene.frame_set(frame)
    bpy.context.scene[PASS_PROPERTY] = True
    bpy.context.view_layer.update()
    return indices


def run(force, output):
    make_source_if_missing()
    target = os.path.abspath(output) if output else os.path.abspath(os.path.join(ROOT, BASE))
    if not output:
        guard(force)
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(os.path.join(ROOT, SOURCE)))
    print("  starting from %s" % SOURCE)
    sculpt()
    scene = bpy.context.scene
    scene[FINGERPRINT_PROPERTY] = ""
    scene[FINGERPRINT_PROPERTY] = face_pass.whole_digest(face_pass.fingerprint(True))
    bpy.ops.wm.save_as_mainfile(filepath=target)
    print("SCULPT: done, saved %s (%s untouched)" % (os.path.relpath(target, ROOT), SOURCE))


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    print("SCULPT %s" % bpy.data.filepath)
    if "--report" in arguments:
        make_source_if_missing()
        bpy.ops.wm.open_mainfile(filepath=os.path.abspath(os.path.join(ROOT, SOURCE)))
        sculpt()
        print("SCULPT: report only, nothing saved")
        return
    output = arguments[arguments.index("--output") + 1] if "--output" in arguments else ""
    run("--force" in arguments, output)


if __name__ == "__main__":
    main()
