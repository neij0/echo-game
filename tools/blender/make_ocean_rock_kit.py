"""Builds the Ocean rock kit from the real scanned rocks of Poly Haven (CC0)
and exports it as one .glb.

Run headless, after tools/fetch_rock_sources.py has filled the cache:
  blender --background --python tools/blender/make_ocean_rock_kit.py -- <out.glb> [cache folder] [manifest]

Nothing here invents or sculpts a shape: every piece is one scanned rock,
only reduced and placed for the game (technical steps alone):
- the loose parts of a scan that holds several rocks are separated and sorted
  by size, so each rock becomes its own piece (tools/blender/ocean_rock_sources.json
  says which parts are kept);
- the scan (20 thousand to 1.4 million triangles) is reduced to a few hundred
  by a Decimate (collapse) modifier, which keeps the silhouette and the big
  dents of the real rock;
- UVs, colours and materials are dropped (the ocean rock shader paints every
  piece in world space), normals are kept with an auto-smooth angle;
- the piece is scaled uniformly (shape unchanged) to the height the game's
  rock needs, centred on the middle of its base and sunk SINK below the floor
  so it stands in the sand. +Z is up here (+Y in Godot); 1 unit = 1 world unit.

The RockDresser reads the pieces by name (rock_<kind>_<letter>).
"""

import json
import math
import os
import sys

import bmesh
import bpy

SINK = 0.06  # how far a piece's lowest point lies under the floor
SMOOTH_DEGREES = 34.0
BASE_SHARE = 0.3  # the lowest part of a piece, used to find the middle of its base
DEFAULT_CACHE = os.path.join(".cache", "rock_sources")
DEFAULT_MANIFEST = os.path.join("tools", "blender", "ocean_rock_sources.json")


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def import_asset(folder: str, asset: str) -> list:
    """Imports the asset's .gltf and returns its mesh objects."""
    files = [f for f in sorted(os.listdir(folder)) if f.endswith(".gltf")]
    if not files:
        raise SystemExit("KIT: no .gltf in %s" % folder)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(folder, files[0]))
    return [o for o in bpy.data.objects if o not in before and o.type == "MESH"]


def select_only(objects: list) -> None:
    for obj in bpy.data.objects:
        obj.select_set(False)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0] if objects else None


def join(objects: list, name: str):
    """Joins the objects into one mesh object with its transforms applied."""
    select_only(objects)
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    select_only(objects)
    if len(objects) > 1:
        bpy.ops.object.join()
    merged = bpy.context.view_layer.objects.active
    merged.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    merged.data.materials.clear()
    return merged


def weld(obj) -> None:
    """Welds the split vertices a glTF carries (one per normal / UV seam), so
    the mesh is one closed surface again and can be reduced properly."""
    mesh = obj.data
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()


def loose_parts(obj) -> list:
    """Separates the object's loose parts, biggest first."""
    select_only([obj])
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    parts = [o for o in bpy.context.selected_objects if o.type == "MESH"]

    def size(part) -> float:
        box = part.bound_box
        xs = [c[0] for c in box]
        ys = [c[1] for c in box]
        zs = [c[2] for c in box]
        return (max(xs) - min(xs)) * (max(ys) - min(ys)) * (max(zs) - min(zs))

    parts.sort(key=size, reverse=True)
    return parts


def triangle_count(obj) -> int:
    mesh = obj.data
    return sum(len(p.vertices) - 2 for p in mesh.polygons)


def reduce_to(obj, triangles: int) -> None:
    """Triangulates and collapses the mesh down to about `triangles`."""
    select_only([obj])
    obj.modifiers.new("Triangulate", "TRIANGULATE")
    bpy.ops.object.modifier_apply(modifier="Triangulate")
    now = triangle_count(obj)
    if now > triangles:
        decimate = obj.modifiers.new("Decimate", "DECIMATE")
        decimate.decimate_type = "COLLAPSE"
        decimate.ratio = float(triangles) / float(now)
        decimate.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier="Decimate")


def strip(obj) -> None:
    """Drops UVs, colours, materials and loose geometry; smooths the shading."""
    mesh = obj.data
    while mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    while mesh.color_attributes:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    mesh.materials.clear()
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bm.to_mesh(mesh)
    bm.free()
    select_only([obj])
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(SMOOTH_DEGREES))


def stand(obj, reach: float) -> None:
    """Puts the middle of the piece's base at the origin and scales it
    uniformly (the real shape and its proportions stay) until it reaches
    `reach` units sideways. Its height is whatever the real rock has. The
    piece ends SINK under the floor, so it stands in the sand."""
    points = [v.co.copy() for v in obj.data.vertices]
    low = min(p.z for p in points)
    high = max(p.z for p in points)
    base = [p for p in points if p.z < low + (high - low) * BASE_SHARE]
    middle_x = (max(p.x for p in base) + min(p.x for p in base)) * 0.5
    middle_y = (max(p.y for p in base) + min(p.y for p in base)) * 0.5
    widest = max(max(abs(p.x - middle_x), abs(p.y - middle_y)) for p in points)
    scale = reach / max(widest, 1e-6)
    for vertex in obj.data.vertices:
        vertex.co.x = (vertex.co.x - middle_x) * scale
        vertex.co.y = (vertex.co.y - middle_y) * scale
        vertex.co.z = (vertex.co.z - low) * scale - SINK
    obj.data.update()
    obj.location = (0.0, 0.0, 0.0)


def main() -> None:
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = arguments[0] if arguments else os.path.join("assets", "models", "rocks", "ocean", "ocean_rock_kit.glb")
    cache = arguments[1] if len(arguments) > 1 else DEFAULT_CACHE
    manifest_path = arguments[2] if len(arguments) > 2 else DEFAULT_MANIFEST
    with open(manifest_path, "r", encoding="utf-8") as handle:
        manifest = json.load(handle)

    clear_scene()
    kept = []
    total = 0
    for asset, entry in manifest["assets"].items():
        folder = os.path.join(cache, asset)
        if not os.path.isdir(folder):
            raise SystemExit("KIT: %s is missing; run tools/fetch_rock_sources.py first" % folder)
        imported = import_asset(folder, asset)
        if not imported:
            raise SystemExit("KIT: %s holds no mesh" % asset)
        merged = join(imported, "source_" + asset)
        weld(merged)
        parts = loose_parts(merged) if entry.get("split") else [merged]
        for piece in entry["pieces"]:
            index = int(piece["part"])
            if index >= len(parts):
                raise SystemExit("KIT: %s has only %d part(s), %s asked for %d" % (asset, len(parts), piece["name"], index))
            obj = parts[index]
            obj.name = piece["name"]
            scan = triangle_count(obj)
            reduce_to(obj, int(piece["triangles"]))
            strip(obj)
            stand(obj, float(piece["reach"]))
            points = [v.co for v in obj.data.vertices]
            size = [max(p[axis] for p in points) - min(p[axis] for p in points) for axis in range(3)]
            total += triangle_count(obj)
            kept.append(obj)
            print("KIT %-18s from %-24s %7d -> %4d triangles, %.2f x %.2f x %.2f units" % (
                piece["name"], asset, scan, triangle_count(obj), size[0], size[1], size[2]))
        for index, part in enumerate(parts):
            if part not in kept:
                bpy.data.objects.remove(part, do_unlink=True)

    select_only(kept)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=out,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="NONE",
        export_texcoords=False,
        export_normals=True,
        export_tangents=False,
        export_skins=False,
        export_animations=False,
        export_extras=False,
    )
    print("KIT %d pieces, %d triangles -> %s (%.0f KB)" % (len(kept), total, out, os.path.getsize(out) / 1024.0))


main()
