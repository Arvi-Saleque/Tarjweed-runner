"""Turns a model (.glb, .gltf or .blend) into a game-ready .glb for Tajweed Runner.

Run with Blender as a Python module (pip install bpy) or with Blender itself:

    python bake_kit.py --in tree.blend --out assets/Kit/nature/tree.glb --mode prop --foliage 5FA845
    blender -b -P bake_kit.py -- --in suv.glb --out car_suv.glb --mode vehicle

What it does, so every model shares one art direction:
- reads each face's colour (material colour, or the texture under the face)
  and writes it as a vertex colour, so the game paints every model with the
  same soft-toon material and wind shader;
- prop mode: joins everything into one mesh with its base at y = 0, so the
  game can draw many copies in one draw call (MultiMesh);
- vehicle mode: keeps body and wheels apart (the wheels spin) and moves the
  body's main paint colour to its own "Paint" surface, so the garage can
  repaint it;
- optional palette moves: --foliage recolours leaves, --hue-shift turns all
  colours, --saturate scales saturation.
"""
import argparse
import colorsys
import math
import os
import sys

import bpy
import bmesh
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
ap = argparse.ArgumentParser()
ap.add_argument("--in", dest="src", required=True)
ap.add_argument("--out", required=True)
ap.add_argument("--mode", choices=["prop", "vehicle", "keep"], default="prop")
ap.add_argument("--foliage", default="", help="hex colour for leaves (greens, pinks, blues…)")
ap.add_argument("--hue-shift", type=float, default=0.0)
ap.add_argument("--saturate", type=float, default=1.0)
ap.add_argument("--scale", type=float, default=1.0)
ap.add_argument("--height", type=float, default=0.0, help="scale so the model is this tall")
ap.add_argument("--bevel", type=float, default=0.0, help="round sharp edges a little")
ap.add_argument("--smooth", action="store_true")
ap.add_argument("--open-top", type=float, default=0.0,
                help="vehicle: cut the roof off at this height (m) so the rider shows")
ap.add_argument("--drop", default="", help="vehicle: comma list of object names to leave out")
ap.add_argument("--canopy", type=float, default=0.0,
                help="faces above this fraction of the height are all leaves")
ap.add_argument("--bark", default="", help="hex colour for bark and wood (brown parts)")
ap.add_argument("--leaf-hues-only", action="store_true",
                help="recolour only green/teal parts (keeps petals of small flowers)")
args = ap.parse_args(argv)


def hex_rgb(h):
    h = h.strip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def load():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if args.src.endswith(".blend"):
        bpy.ops.wm.open_mainfile(filepath=args.src)
    else:
        bpy.ops.import_scene.gltf(filepath=args.src)
    for ob in list(bpy.data.objects):
        if ob.type not in ("MESH", "EMPTY", "ARMATURE"):
            bpy.data.objects.remove(ob, do_unlink=True)


def _find_image_file(img):
    """Old packs point at textures that moved; look beside the source file."""
    base = os.path.basename(bpy.path.abspath(img.filepath) or img.name)
    here = os.path.dirname(os.path.abspath(args.src))
    for d in (here, os.path.join(here, "Textures"), os.path.join(here, "textures"),
              os.path.join(here, "Texture"), os.path.dirname(here)):
        path = os.path.join(d, base)
        if os.path.isfile(path):
            return path
    return ""


def _image_pixels(img):
    if img.name not in _image_pixels.cache:
        if not img.has_data or img.size[0] == 0:
            path = _find_image_file(img)
            if path:
                img.filepath = path
                img.reload()
        _image_pixels.cache[img.name] = (img.size[0], img.size[1], list(img.pixels[:]))
    return _image_pixels.cache[img.name]


_image_pixels.cache = {}


def _sample(img, uv):
    w, h, px = _image_pixels(img)
    if w == 0 or h == 0 or not px:
        return None
    x = min(w - 1, max(0, int((uv[0] % 1.0) * w)))
    y = min(h - 1, max(0, int((uv[1] % 1.0) * h)))
    i = (y * w + x) * 4
    # Image pixels are stored values; colour images hold sRGB.
    return to_linear((px[i], px[i + 1], px[i + 2]))


def material_color(mat, uv):
    """Linear RGB of a material at a UV (texture or flat colour).

    Handles Principled and the old Diffuse BSDF (Quaternius 2016-17 packs),
    and a lone image node when nothing is linked."""
    if mat is None:
        return (0.8, 0.8, 0.8)
    if mat.node_tree:
        for node in mat.node_tree.nodes:
            if node.type in ("BSDF_PRINCIPLED", "BSDF_DIFFUSE"):
                inp = node.inputs["Base Color"] if "Base Color" in node.inputs else node.inputs["Color"]
                if inp.is_linked:
                    src = inp.links[0].from_node
                    if src.type == "TEX_IMAGE" and src.image is not None and uv is not None:
                        c = _sample(src.image, uv)
                        if c is not None:
                            return c
                v = inp.default_value
                return (v[0], v[1], v[2])
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image is not None and uv is not None:
                c = _sample(node.image, uv)
                if c is not None:
                    return c
    c = mat.diffuse_color
    return (c[0], c[1], c[2])


def to_srgb(c):
    return tuple((x * 12.92 if x <= 0.0031308 else 1.055 * (x ** (1 / 2.4)) - 0.055) for x in c)


def to_linear(c):
    return tuple((x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4) for x in c)


def grade(rgb, canopy=False):
    """Palette moves in sRGB, returns sRGB."""
    r, g, b = to_srgb(rgb)
    h, s, v = colorsys.rgb_to_hsv(max(0, r), max(0, g), max(0, b))
    if args.foliage and canopy:
        # Everything in the crown is leaf: one colour, gentle light and shade.
        th, ts, tv = colorsys.rgb_to_hsv(*hex_rgb(args.foliage))
        h, s, v = th, ts, max(0.0, min(1.0, tv * (0.82 + 0.25 * v)))
    elif args.foliage:
        # Leaves: greens and teals take the foliage hue; petals, bark and
        # stone keep theirs.
        brown = 0.02 < h < 0.14
        leafy = (0.17 < h < 0.56) if args.leaf_hues_only else not brown
        if s > 0.25 and leafy:
            th, ts, tv = colorsys.rgb_to_hsv(*hex_rgb(args.foliage))
            # Keep the model's own light and shade, around the target value.
            v = max(0.0, min(1.0, tv * (0.55 + 0.6 * v)))
            h, s = th + (h - 0.33) * 0.08, ts
        elif args.bark and 0.02 < h < 0.14 and s > 0.15:
            bh, bs, bv = colorsys.rgb_to_hsv(*hex_rgb(args.bark))
            h, s, v = bh, bs, max(0.0, min(1.0, bv * (0.6 + 0.5 * v)))
    h = (h + args.hue_shift) % 1.0
    s = max(0.0, min(1.0, s * args.saturate))
    return colorsys.hsv_to_rgb(h, s, v)


def bake_colors(ob):
    me = ob.data
    uv_layer = me.uv_layers.active.data if me.uv_layers.active else None
    attr = me.color_attributes.get("Col") or me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    me.color_attributes.active_color = attr
    face_rgb = []
    zs = [(ob.matrix_world @ v.co).z for v in me.vertices] or [0.0]
    z_cut = min(zs) + args.canopy * (max(zs) - min(zs))
    for poly in me.polygons:
        canopy = args.canopy > 0.0 and (ob.matrix_world @ poly.center).z > z_cut
        uv = None
        if uv_layer is not None:
            us = [uv_layer[li].uv for li in poly.loop_indices]
            uv = (sum(u[0] for u in us) / len(us), sum(u[1] for u in us) / len(us))
        mat = me.materials[poly.material_index] if poly.material_index < len(me.materials) else None
        srgb = grade(material_color(mat, uv), canopy)
        face_rgb.append(srgb)
        for li in poly.loop_indices:
            # BYTE_COLOR stores sRGB; Blender converts from the linear value we set.
            attr.data[li].color = (*to_linear(srgb), 1.0)
    return face_rgb


def fresh_material(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    return mat


def split_paint(ob, face_rgb):
    """Moves the body's main colour (largest saturated area) to surface 1."""
    me = ob.data
    buckets = {}
    for poly, c in zip(me.polygons, face_rgb):
        h, s, v = colorsys.rgb_to_hsv(*c)
        if s < 0.3 or v < 0.25:
            continue
        key = (round(c[0], 1), round(c[1], 1), round(c[2], 1))
        buckets[key] = buckets.get(key, 0.0) + poly.area
    if not buckets:
        return
    ref = max(buckets, key=buckets.get)
    ref_h = colorsys.rgb_to_hsv(*ref)[0]
    for poly, c in zip(me.polygons, face_rgb):
        h, s, v = colorsys.rgb_to_hsv(*c)
        # Same hue as the main paint (any shade of it) counts as paint.
        dh = min(abs(h - ref_h), 1.0 - abs(h - ref_h))
        poly.material_index = 1 if (s > 0.3 and v > 0.2 and dh < 0.05) else 0
    # Paint faces are stored white-ish so the game's colour shows true.
    attr = me.color_attributes.active_color
    for poly, c in zip(me.polygons, face_rgb):
        if poly.material_index == 1:
            v = colorsys.rgb_to_hsv(*c)[2] / max(0.01, colorsys.rgb_to_hsv(*ref)[2])
            g = max(0.0, min(1.0, 0.25 + 0.75 * v))
            for li in poly.loop_indices:
                attr.data[li].color = (*to_linear((g, g, g)), 1.0)


def soften_body(ob):
    """Round the sharp body edges a little, for a toy-like look."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    edges = [e for e in bm.edges if e.is_manifold and e.calc_face_angle(0) > 0.7]
    if edges:
        bmesh.ops.bevel(bm, geom=edges, offset=0.035, segments=2, affect="EDGES", clamp_overlap=True)
    bm.to_mesh(ob.data)
    bm.free()
    for p in ob.data.polygons:
        p.use_smooth = False


def open_top(ob, height):
    """Cut everything above `height` (world z) off the body: an open-top car."""
    mw = ob.matrix_world
    local_h = (mw.inverted() @ Vector((0, 0, height))).z
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, local_h), plane_no=(0, 0, 1), clear_outer=True)
    bm.to_mesh(ob.data)
    bm.free()
    # Colours per face again (the cut made new faces).
    attr = ob.data.color_attributes.active_color
    face_rgb = []
    for poly in ob.data.polygons:
        c = attr.data[poly.loop_indices[0]].color
        face_rgb.append(to_srgb((c[0], c[1], c[2])))
    return face_rgb


def main():
    load()
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    for ob in meshes:
        bpy.context.view_layer.objects.active = ob
    if args.mode == "prop":
        # Apply modifiers and transforms, then join everything.
        for ob in meshes:
            ob.hide_set(False)
        bpy.ops.object.select_all(action="DESELECT")
        deps = bpy.context.evaluated_depsgraph_get()
        joined = []
        for ob in meshes:
            new_me = bpy.data.meshes.new_from_object(ob.evaluated_get(deps))
            new_me.transform(ob.matrix_world)
            new_ob = bpy.data.objects.new(ob.name + "_m", new_me)
            bpy.context.scene.collection.objects.link(new_ob)
            joined.append(new_ob)
        for ob in list(bpy.data.objects):
            if ob not in joined:
                bpy.data.objects.remove(ob, do_unlink=True)
        for ob in joined:
            bake_colors(ob)
        bpy.ops.object.select_all(action="DESELECT")
        for ob in joined:
            ob.select_set(True)
        bpy.context.view_layer.objects.active = joined[0]
        if len(joined) > 1:
            bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.name = os.path.splitext(os.path.basename(args.out))[0]
        me = ob.data
        me.materials.clear()
        me.materials.append(fresh_material("Base"))
        for p in me.polygons:
            p.material_index = 0
        # Base at y = 0 (Blender z), centred on x/y.
        xs = [v.co.x for v in me.vertices]
        ys = [v.co.y for v in me.vertices]
        zs = [v.co.z for v in me.vertices]
        off = Vector(((min(xs) + max(xs)) * 0.5, (min(ys) + max(ys)) * 0.5, min(zs)))
        k = args.scale
        if args.height > 0.0:
            k = args.height / max(0.001, max(zs) - min(zs))
        for v in me.vertices:
            v.co = (v.co - off) * k
        if args.bevel > 0.0:
            bm = bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.bevel(bm, geom=[e for e in bm.edges if e.calc_face_angle(0) > 0.6], offset=args.bevel, segments=2, affect="EDGES")
            bm.to_mesh(me)
            bm.free()
        if args.smooth:
            for p in me.polygons:
                p.use_smooth = True
    else:
        drop = [d for d in args.drop.split(",") if d]
        for ob in list(meshes):
            if ob.name in drop:
                meshes.remove(ob)
                bpy.data.objects.remove(ob, do_unlink=True)
        for ob in meshes:
            rgb = bake_colors(ob)
            if args.mode == "vehicle" and not ob.name.startswith("wheel"):
                if args.bevel > 0.0:
                    soften_body(ob)
                if args.open_top > 0.0:
                    rgb = open_top(ob, args.open_top)
                ob.data.materials.clear()
                ob.data.materials.append(fresh_material("Base"))
                ob.data.materials.append(fresh_material("Paint"))
                split_paint(ob, rgb)
            else:
                ob.data.materials.clear()
                ob.data.materials.append(fresh_material("Base"))
                for p in ob.data.polygons:
                    p.material_index = 0
        if args.scale != 1.0:
            for ob in bpy.data.objects:
                if ob.parent is None:
                    ob.scale = ob.scale * args.scale
                    ob.location = ob.location * args.scale
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=args.out, export_format="GLB", export_yup=True, export_apply=True,
        export_vertex_color="ACTIVE", export_animations=(args.mode == "keep"),
        export_texcoords=False, export_image_format="NONE",
    )
    total = sum(len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH")
    print("BAKED", os.path.basename(args.out), "faces", total)


main()
