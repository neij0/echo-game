"""Exports the hand-made Echo (the "Echo" collection of the .blend) to Godot.
It changes nothing in the .blend and never saves it.

Run headless (from the project folder):
  blender --background art/echo/echo_model.blend --python tools/blender/export_to_godot.py
  ... --python tools/blender/export_to_godot.py -- <out.glb> <collection>

Default out: assets/models/characters/final/echo.glb. Exported: every object
in the collection (meshes, an armature, its actions if there are any), with
modifiers applied, materials, normals and UVs; glTF turns Blender's Z-up into
Godot's Y-up, and 1 Blender metre is 1 Godot unit. Every action is exported
(Idle, Swim, Dart, Stop...), each slid to start at 0 s: its frame 1 is the
animation's time 0, so a loop whose last frame repeats its first has no
held frame at the seam. Smooth shading without more triangles (SMOOTH_NORMALS):
the game mesh is the skin at its viewport subdivision (level 1, the triangle
budget), whose own normals show the coarse cage as facets on the head; each
listed object gets the normals of the skin's finer render subdivision instead
(custom normals, nearest face interpolated, on a temporary copy that is
deleted again), the decals lying on the skin too, so they shade exactly like
the skin under them. The silhouette stays the level-1 one. The reference pictures
and the blockout guide (collection "Reference") are never exported.
Run check_model.py first. Godot imports the file the next time the editor
opens (or: godot --headless --path . --import).
"""

import os
import sys

import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
DEFAULT_OUT = os.path.join(ROOT, "assets", "models", "characters", "final", "echo.glb")
DEFAULT_COLLECTION = "Echo"
# skin object -> the objects that take the normals of its render subdivision
SMOOTH_NORMALS = {"Cube": ("Cube", "Eyes", "Brows", "Mouth")}
SMOOTH_MODIFIER = "ExportSmoothNormals"


def find_layer_collection(layer, name):
    if layer.name == name:
        return layer
    for child in layer.children:
        found = find_layer_collection(child, name)
        if found:
            return found
    return None


def smooth_normals(objects):
    """Temporary: a copy of each skin at its render subdivision (rest pose),
    and a Data Transfer modifier (custom normals) on every listed object.
    Returns what undo_smooth_normals takes away again."""
    made = []
    names = {item.name: item for item in objects}
    for skin_name, receivers in SMOOTH_NORMALS.items():
        skin = names.get(skin_name)
        if skin is None or skin.type != "MESH":
            continue
        subdivision = next((m for m in skin.modifiers if m.type == "SUBSURF"), None)
        if subdivision is None:
            continue
        copy = skin.copy()
        copy.data = skin.data.copy()
        copy.name = skin_name + "SmoothNormalsSource"
        bpy.context.scene.collection.objects.link(copy)
        for modifier in list(copy.modifiers):
            if modifier.type == "ARMATURE":
                copy.modifiers.remove(modifier)
            elif modifier.type == "SUBSURF":
                modifier.levels = modifier.render_levels
        copy.hide_render = True
        made.append(("object", copy))
        for name in receivers:
            target = names.get(name)
            if target is None or target.type != "MESH":
                continue
            transfer = target.modifiers.new(SMOOTH_MODIFIER, "DATA_TRANSFER")
            transfer.object = copy
            transfer.use_loop_data = True
            transfer.data_types_loops = {"CUSTOM_NORMAL"}
            transfer.loop_mapping = "POLYINTERP_NEAREST"
            made.append(("modifier", (target, transfer)))
        print("  smooth normals: %s (render level %d) -> %s" % (skin_name, subdivision.render_levels,
            ", ".join(name for name in receivers if name in names)))
    return made


def undo_smooth_normals(made):
    for kind, thing in reversed(made):
        if kind == "modifier":
            target, transfer = thing
            target.modifiers.remove(transfer)
        else:
            data = thing.data
            bpy.data.objects.remove(thing)
            bpy.data.meshes.remove(data)


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = os.path.abspath(arguments[0]) if arguments else DEFAULT_OUT
    name = arguments[1] if len(arguments) > 1 else DEFAULT_COLLECTION
    layer = find_layer_collection(bpy.context.view_layer.layer_collection, name)
    if layer is None:
        raise SystemExit("EXPORT: no collection named \"%s\" in %s" % (name, bpy.data.filepath))
    objects = list(layer.collection.all_objects)
    if not any(item.type == "MESH" for item in objects):
        raise SystemExit("EXPORT: the collection \"%s\" has no mesh yet: nothing exported" % name)
    bpy.context.view_layer.active_layer_collection = layer
    os.makedirs(os.path.dirname(out), exist_ok=True)
    has_actions = len(bpy.data.actions) > 0
    made = smooth_normals(objects)
    bpy.context.view_layer.update()
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_active_collection=True,
        use_active_collection_with_nested=True, export_yup=True, export_apply=True,
        export_texcoords=True, export_normals=True, export_materials="EXPORT", export_skins=True,
        export_animations=has_actions, export_anim_slide_to_zero=True)
    undo_smooth_normals(made)
    triangles = 0
    depsgraph = bpy.context.evaluated_depsgraph_get()
    for item in objects:
        if item.type == "MESH":
            evaluated = item.evaluated_get(depsgraph)
            mesh = evaluated.to_mesh()
            triangles += sum(len(polygon.vertices) - 2 for polygon in mesh.polygons)
            evaluated.to_mesh_clear()
    print("EXPORT: %d object(s), %d triangles%s -> %s" % (len(objects), triangles,
        ", with animations" if has_actions else "", out))


main()
