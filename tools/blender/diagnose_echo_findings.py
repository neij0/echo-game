"""Diagnoses two earlier review findings on the final Echo. READ ONLY: the
model is never saved, no shape, weight or animation is changed.

A. The raised foot and the tails in the Idle (docs/anim/idle/idle_side_f40.jpg):
   on every Idle frame the deformed body round both feet and the deformed
   tails are measured (closest distance, and whether any triangles of the two
   cross), then frame 40 and the closest frame are rendered from several
   sides, close on the feet.
B. The horizontal line above the thighs (docs/echo_face/final/final_body_front.jpg):
   the same view (Idle frame 1, the review studio of make_echo_idle /
   make_echo_face_options, front, ortho 1.5 m) rendered as it is, without
   shadows, without the skirt, without both, as flat material colours and as
   plain geometry (workbench matcap: no lights, no shadows, no materials);
   the darkness of the line is measured in each (a dip in brightness down
   the thighs), and the body mesh is checked there for sharp edges and for
   skirt parts crossing it.

blender -b art/echo/echo_model.blend --python tools/blender/diagnose_echo_findings.py -- <folder>
Writes <folder>/A_*, <folder>/B_* and <folder>/report.txt.
"""
import math
import os
import sys

import bpy
import numpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_echo_idle as idle  # noqa: E402  (studio, look_at; nothing runs)
import make_echo_face_options as face  # noqa: E402  (Studio, image helpers; nothing runs)

TAILS = ("Tail", "Tail.001", "Tail.002")
SKIRT = ("SkirtSide", "SkirtFront", "SkirtBack")
BODY = "Cube"
# Body vertices this close to a foot / toe bone count as the foot.
FOOT_REACH = 0.07
# The body view of final_body_front.jpg.
BODY_SIZE = (600, 900)
BODY_SCALE = 1.5
BODY_HEIGHT = 0.62
# The band searched for the line (metres above the floor) and the thigh
# columns measured (metres from the middle, both legs).
BAND = (0.44, 0.62)
THIGH_X = (-0.050, -0.035, 0.035, 0.050)
# A sharp edge: faces meeting at more than this (degrees).
SHARP_DEGREES = 25.0

report = []


def note(line):
    report.append(line)
    print(line)


def evaluated(name, depsgraph):
    """World-space vertices and triangles of an object as drawn now."""
    item = bpy.data.objects[name]
    mesh = item.evaluated_get(depsgraph).to_mesh()
    matrix = item.matrix_world
    points = [matrix @ v.co for v in mesh.vertices]
    mesh.calc_loop_triangles()
    triangles = [tuple(t.vertices) for t in mesh.loop_triangles]
    normals = [(matrix.to_3x3() @ p.normal).normalized() for p in mesh.polygons]
    polygons = [tuple(p.vertices) for p in mesh.polygons]
    edges = {}
    for index, polygon in enumerate(polygons):
        for i in range(len(polygon)):
            key = tuple(sorted((polygon[i], polygon[(i + 1) % len(polygon)])))
            edges.setdefault(key, []).append(index)
    item.evaluated_get(depsgraph).to_mesh_clear()
    return points, triangles, normals, polygons, edges


def foot_segments(rig):
    segments = []
    for bone in rig.pose.bones:
        lower = bone.name.lower()
        if "foot" in lower or "toe" in lower:
            segments.append((rig.matrix_world @ bone.head, rig.matrix_world @ bone.tail, bone.name))
    return segments


def distance_to_segment(p, a, b):
    ab = b - a
    t = 0.0 if ab.length_squared < 1e-12 else max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


# ------------------------------------------------------------------ A
def diagnose_feet(rig, studio, folder):
    note("A. RAISED FOOT AND TAILS (Idle, every frame, deformed meshes)")
    scene = bpy.context.scene
    idle_action = bpy.data.actions["Idle"]
    rig.animation_data.action = idle_action
    start, end = int(idle_action.frame_range[0]), int(idle_action.frame_range[1])
    closest = (1e9, 0, "", "")
    crossings = 0
    for frame in range(start, end + 1):
        scene.frame_set(frame)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        body, body_tris, _n, _p, _e = evaluated(BODY, depsgraph)
        segments = foot_segments(rig)
        near = set()
        foot_of = {}
        for index, point in enumerate(body):
            for a, b, bone_name in segments:
                if distance_to_segment(point, a, b) < FOOT_REACH:
                    near.add(index)
                    foot_of[index] = bone_name
                    break
        foot_tris = [t for t in body_tris if all(v in near for v in t)]
        foot_tree = BVHTree.FromPolygons(body, foot_tris) if foot_tris else None
        line = []
        for tail in TAILS:
            points, tris, _n2, _p2, _e2 = evaluated(tail, depsgraph)
            tree = BVHTree.FromPolygons(points, tris)
            best = 1e9
            best_bone = ""
            for index in near:
                hit = tree.find_nearest(body[index])
                if hit[0] is not None and hit[3] < best:
                    best = hit[3]
                    best_bone = foot_of[index]
            overlaps = len(foot_tree.overlap(tree)) if foot_tree else 0
            crossings += overlaps
            line.append("%s %.1f mm%s" % (tail, best * 1000.0, " CROSSING %d" % overlaps if overlaps else ""))
            if best < closest[0]:
                closest = (best, frame, tail, best_bone)
        if frame in (1, 20, 40, 60) or frame % 10 == 0:
            note("  frame %2d: %s" % (frame, "; ".join(line)))
    note("  closest over the Idle: %.1f mm, frame %d, %s against %s" % (
        closest[0] * 1000.0, closest[1], closest[2], closest[3]))
    note("  triangles of a foot crossing a tail, all frames: %d" % crossings)
    # Pictures: frame 40 and the closest frame, the side of the review first.
    frames = sorted({40, closest[1]})
    studio.mode(False, rig.matrix_world)
    for frame in frames:
        scene.frame_set(frame)
        segments = foot_segments(rig)
        centre = Vector((0.0, 0.0, 0.0))
        for a, b, _name in segments:
            centre += (a + b) * 0.5
        centre /= max(len(segments), 1)
        views = {
            "side_review": (Vector((1.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.58)), 1.55, (600, 900)),
            "side_close": (Vector((1.0, 0.0, 0.0)), centre, 0.42, (700, 700)),
            "other_side_close": (Vector((-1.0, 0.0, 0.0)), centre, 0.42, (700, 700)),
            "back_close": (Vector((0.0, 1.0, 0.15)), centre, 0.42, (700, 700)),
            "below_close": (Vector((0.35, 0.2, -1.0)), centre, 0.42, (700, 700)),
            "three_quarter_close": (Vector((0.7, -0.7, 0.25)), centre, 0.42, (700, 700)),
        }
        for name, (direction, target, scale, size) in views.items():
            studio.shoot(os.path.join(folder, "A_f%02d_%s.jpg" % (frame, name)), target, direction, scale, size)
    return closest


# ------------------------------------------------------------------ B
def line_profile(path, middle_x):
    """Brightness down each thigh column through the band: the deepest dip
    (against the mean of the rows 8-14 pixels above and below) and its
    height."""
    pixels = face.read_image(path)
    height, width = pixels.shape[:2]
    metres = BODY_SCALE / height
    luma = pixels[..., 0] * 0.2126 + pixels[..., 1] * 0.7152 + pixels[..., 2] * 0.0722
    rows = []
    for z in numpy.arange(BAND[0], BAND[1], metres):
        rows.append(int(round(height * 0.5 - (z - BODY_HEIGHT) / metres)))
    best = (0.0, 0.0)
    for x in THIGH_X:
        column = int(round(width * 0.5 + x / metres))
        strip = luma[:, max(column - 2, 0):column + 3].mean(axis=1)
        for row in rows:
            if row - 14 < 0 or row + 14 >= height:
                continue
            around = (strip[row - 14:row - 7].mean() + strip[row + 8:row + 15].mean()) * 0.5
            dip = around - strip[row]
            if dip > best[0]:
                best = (dip, BODY_HEIGHT + (height * 0.5 - row) * metres)
    return best


def flat_materials():
    """Each material shown as one flat colour (its boundaries only)."""
    colours = {"Body": (0.55, 0.55, 0.55), "Petal": (0.1, 0.7, 0.2), "Glow": (0.1, 0.3, 1.0)}
    swapped = []
    made = {}
    for item in bpy.data.collections["Echo"].all_objects:
        if item.type != "MESH":
            continue
        for slot in item.material_slots:
            if slot.material is None:
                continue
            name = slot.material.name
            if name not in made:
                material = bpy.data.materials.new("Flat" + name)
                material.use_nodes = True
                nodes = material.node_tree.nodes
                nodes.clear()
                emit = nodes.new("ShaderNodeEmission")
                emit.inputs["Color"].default_value = colours.get(name, (1.0, 1.0, 1.0)) + (1.0,)
                out = nodes.new("ShaderNodeOutputMaterial")
                material.node_tree.links.new(emit.outputs[0], out.inputs[0])
                made[name] = material
            swapped.append((slot, slot.material))
            slot.link = "OBJECT"
            slot.material = made[name]
    return swapped


def set_hidden(names, hidden):
    for name in names:
        bpy.data.objects[name].hide_render = hidden


def set_shadows(studio, on):
    for light in studio.lights:
        light.data.use_shadow = on


def geometry_view(on):
    scene = bpy.context.scene
    if on:
        geometry_view.before = scene.render.engine
        scene.render.engine = "BLENDER_WORKBENCH"
        shading = scene.display.shading
        shading.light = "MATCAP"
        shading.color_type = "SINGLE"
        shading.single_color = (0.8, 0.8, 0.8)
        shading.show_shadows = False
        shading.show_cavity = False
        shading.show_object_outline = False
    else:
        scene.render.engine = geometry_view.before


def diagnose_line(rig, studio, folder):
    note("B. LINE ABOVE THE THIGHS (Idle frame 1, the view of final_body_front.jpg)")
    scene = bpy.context.scene
    rig.animation_data.action = bpy.data.actions["Idle"]
    scene.frame_set(1)
    hips = rig.pose.bones.get("Hips") or rig.pose.bones[0]
    middle_x = (rig.matrix_world @ hips.head).x
    target = Vector((middle_x, 0.0, BODY_HEIGHT))
    front = Vector((0.0, -1.0, 0.0))
    studio.mode(False, rig.matrix_world)
    shots = []

    def shoot(tag):
        path = os.path.join(folder, "B_%s.jpg" % tag)
        studio.shoot(path, target, front, BODY_SCALE, BODY_SIZE)
        dip, height = line_profile(path, middle_x)
        shots.append((tag, path, dip, height))
        note("  %-28s darkest dip down the thighs %.3f (0-1 brightness) at %.3f m" % (tag, dip, height))

    shoot("1_as_is")
    set_shadows(studio, False)
    shoot("2_no_shadows")
    set_shadows(studio, True)
    set_hidden(SKIRT, True)
    shoot("3_no_skirt")
    set_shadows(studio, False)
    shoot("4_no_skirt_no_shadows")
    set_shadows(studio, True)
    set_hidden(SKIRT, False)
    swapped = flat_materials()
    shoot("5_flat_material_colours")
    for slot, material in swapped:
        slot.material = material
        slot.link = "DATA"
    geometry_view(True)
    shoot("6_geometry_matcap")
    set_hidden(SKIRT, True)
    shoot("7_geometry_matcap_no_skirt")
    set_hidden(SKIRT, False)
    geometry_view(False)

    # The mesh there: sharp edges on the front of the body in the band, and
    # skirt triangles crossing the body.
    depsgraph = bpy.context.evaluated_depsgraph_get()
    points, tris, normals, polygons, edges = evaluated(BODY, depsgraph)
    sharpest = 0.0
    sharp = 0
    for (a, b), faces in edges.items():
        if len(faces) != 2:
            continue
        mid = (points[a] + points[b]) * 0.5
        if not (BAND[0] <= mid.z <= BAND[1] and mid.y < 0.0 and abs(mid.x - middle_x) < 0.09):
            continue
        angle = math.degrees(normals[faces[0]].angle(normals[faces[1]]))
        sharpest = max(sharpest, angle)
        if angle > SHARP_DEGREES:
            sharp += 1
    open_edges = sum(1 for (a, b), faces in edges.items() if len(faces) == 1
                     and BAND[0] <= ((points[a] + points[b]) * 0.5).z <= BAND[1])
    note("  body mesh in the band (as drawn, front, |x| < 9 cm): sharpest fold %.1f deg, %d edges over %.0f deg, %d open edges"
         % (sharpest, sharp, SHARP_DEGREES, open_edges))
    body_tree = BVHTree.FromPolygons(points, tris)
    for name in SKIRT:
        skirt_points, skirt_tris, _n, _p, _e = evaluated(name, depsgraph)
        pairs = body_tree.overlap(BVHTree.FromPolygons(skirt_points, skirt_tris))
        heights = [((skirt_points[skirt_tris[j][0]] + skirt_points[skirt_tris[j][1]] + skirt_points[skirt_tris[j][2]]) / 3.0).z
                   for _i, j in pairs]
        note("  %s crossing the body: %d triangle pairs%s" % (
            name, len(pairs), (" at %.3f-%.3f m" % (min(heights), max(heights))) if heights else ""))

    # One sheet: the band of every picture, enlarged x2, side by side.
    tiles = []
    for tag, path, _dip, _height in shots:
        pixels = face.read_image(path)
        height = pixels.shape[0]
        metres = BODY_SCALE / height
        top = int(height * 0.5 - (BAND[1] + 0.06 - BODY_HEIGHT) / metres)
        bottom = int(height * 0.5 - (BAND[0] - 0.04 - BODY_HEIGHT) / metres)
        width = pixels.shape[1]
        tiles.append(face.enlarge(pixels[top:bottom, width // 2 - 110:width // 2 + 110, :3], 2))
    gap = numpy.full((tiles[0].shape[0], 6, 3), 0.5, dtype=numpy.float32)
    row = []
    for tile in tiles:
        row.extend([tile, gap])
    sheet = numpy.concatenate(row[:-1], axis=1)
    sheet = numpy.concatenate([sheet, numpy.ones(sheet.shape[:2] + (1,), dtype=numpy.float32)], axis=2)
    face.write_image(os.path.join(folder, "B_sheet_band_x2.jpg"), sheet)
    note("  B_sheet_band_x2.jpg: the band of pictures 1-7 left to right (x2)")
    return shots


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    folder = os.path.abspath(arguments[0]) if arguments else os.path.join(idle.ROOT, "docs", "echo_in_game", "06_diagnostics")
    os.makedirs(folder, exist_ok=True)
    rig = bpy.data.objects.get("EchoRig")
    if rig is None or rig.animation_data is None:
        raise SystemExit("DIAGNOSE: no animated EchoRig in %s" % bpy.data.filepath)
    note("DIAGNOSE %s (read only)" % bpy.data.filepath)
    studio = face.Studio()
    diagnose_feet(rig, studio, folder)
    diagnose_line(rig, studio, folder)
    with open(os.path.join(folder, "report.txt"), "w", encoding="utf-8") as handle:
        handle.write("\n".join(report) + "\n")
    print("DIAGNOSE: done, nothing saved")


if __name__ == "__main__":
    main()
