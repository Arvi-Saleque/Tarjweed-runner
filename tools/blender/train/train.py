"""The engine of the alphabet train with separate wheels and rods, from Quaternius' "Locomotive Front" (CC0):
shorter and higher, painted green, red and brass.  Runs toward +x, 0 = top of the rails.
  blender -b --python tools/blender/train/train.py -- [render=<png>]"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy, bmesh
from mathutils import Vector as V
import fish as F, things as T

F.OUT = os.path.join(F.ROOT, "assets", "premium", "train"); SRC = os.path.join(F.ROOT, "art_source", "train", "downloads", "poly_pizza", "WY84FHug9s.glb"); rgb, mix, sm = F.rgb, F.mix, F.sm
SX, SY, SZ, SW, OUTWARD = .33, .42, .46, .40, .30   # body; wheels stay round and stand on the rails (y .55)
GREEN, GREEN_D, RED, BRASS, IRON, CREAM = rgb("1F8A58"), rgb("146B45"), rgb("DB3D2C"), rgb("F6BE45"), rgb("343A44"), rgb("FFF0CE")
X = lambda x: -(x + .47) * SX


def take(names, tris, place, tint, out, smooth=True):
    b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=SRC); new = [o for o in bpy.data.objects if o not in b4]; bm = bmesh.new()
    for o in new:
        if o.type != 'MESH' or o.name.split(".")[0] not in names: continue
        n0 = len(bm.faces); me = o.data.copy(); me.transform(o.matrix_world); bm.from_mesh(me); bm.faces.ensure_lookup_table(); grey = [m.name.startswith("Grey") for m in o.data.materials]
        for f in bm.faces[n0:]: f.material_index = int(grey[f.material_index])
    for o in new: bpy.data.objects.remove(o, do_unlink=True)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4); bmesh.ops.triangulate(bm, faces=bm.faces[:]); have = len(bm.faces); me = bpy.data.meshes.new(out); bm.to_mesh(me); bm.free(); me.materials.append(bpy.data.materials.new("a")); me.materials.append(bpy.data.materials.new("b")); o = bpy.data.objects.new(out, me); bpy.context.scene.collection.objects.link(o)
    if tris < have: d = o.modifiers.new("d", 'DECIMATE'); d.ratio = tris / have; bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="d")
    me = o.data; ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER')
    for p in me.polygons:
        c = (*tint(p.material_index, p.center, p.normal), 1); p.use_smooth = False
        for l in p.loop_indices: ca.data[l].color = c
    for v in me.vertices: v.co = place(v.co.copy())
    me.update(); return o


def body(grey, c, n):
    x, y, z = c
    if x < -3.35 or (x < -3.0 and z < 1.35): return RED if z > .16 else IRON                          # cowcatcher
    if x > 1.0 and (z > 2.80 or z > 2.5 and abs(n.z) > .5): return RED if n.z > -.3 else IRON                                         # cab roof
    if x < -1.45 and z > 2.42: return BRASS if z > 3.36 else IRON                                     # chimney
    if z > 2.50 and -1.75 < x < .95: return BRASS if z > 2.62 or grey else RED                        # domes, bell
    if x > 1.30 and z > 1.10: return CREAM if grey and abs(y) > 1.0 else GREEN if abs(y) > .9 else GREEN_D   # cab
    if x > 2.9: return GREEN_D
    if z < 1.10: return RED if .62 < z and abs(y) > .85 else IRON                                      # frame
    if grey: return BRASS                                                                              # bands, rails, pipes
    if x < -2.93: return IRON if abs(y) < .55 and .9 < z < 2.2 else BRASS                              # smokebox door
    return mix(GREEN_D, GREEN, sm(1.0, 2.2, z))


def wheel(name, src, cx, r, tris):
    """A pair on its axle, round, its middle at 0."""
    def place(v): return V((-(v.x - cx) * SW, v.y * SW + math.copysign(OUTWARD, v.y), (v.z - r - .02) * SW))
    def tint(grey, c, n): d = math.hypot(c.x - cx, c.z - r - .02); return IRON if d > r * .86 else BRASS if d < r * .24 else RED
    return take([src], tris, place, tint, name)


def bar(name, L, h, knobs):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1, matrix=__import__("mathutils").Matrix.Diagonal((L, .035, h, 1)))
    for k in knobs: g = bmesh.ops.create_cone(bm, cap_ends=True, segments=10, radius1=h * .95, radius2=h * .95, depth=.06); [setattr(v, "co", V((v.co.x + k, v.co.z, v.co.y))) for v in g["verts"]]
    return T.coloured(name, bm, lambda v, c: rgb("D9E0E6") if min(abs(c.x - k) for k in knobs) > h else BRASS, smooth=False)


bpy.ops.wm.read_factory_settings(use_empty=True); args = sys.argv[sys.argv.index("--") + 1:]
place = lambda v: V((X(v.x), -v.y * SY, v.z * SZ)); gap = 1.26 * SX
objs = [T.send(o) for o in (take(["Locomotive"], 6800, place, body, "engine"), take(["Locomotive"], 2600, place, body, "engine_low"), wheel("wheel_big", "BigWheels2", .945, .485, 620), wheel("wheel_big_low", "BigWheels2", .945, .485, 280), wheel("wheel_small", "SmallWheels1", -2.64, .335, 420), wheel("wheel_small_low", "SmallWheels1", -2.64, .335, 180), bar("rod_side", gap * 2 + .10, .045, (-gap, 0, gap)), bar("rod_main", .62, .035, (-.29, .29)))]
print("AXLES big", [round(X(x), 3) for x in (-.315, .945, 2.205)], "small", [round(X(x), 3) for x in (-2.64, -1.36)], "r", .485 * SW, .335 * SW, "ends", X(-4.52), X(3.57), "chimney", X(-2.03), 3.6 * SZ)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(F.ROOT, "art_source", "train", "work", "train.blend"), compress=True)
r = next((a[7:] for a in args if a.startswith("render=")), None)
if r:
    sc = bpy.context.scene
    for i, (x, k) in enumerate([(-.315, 2), (.945, 2), (2.205, 2), (-2.64, 4), (-1.36, 4)]): o = objs[k].copy(); sc.collection.objects.link(o); o.location = (X(x), 0, (.485 if k == 2 else .335) * SW)
    for s in (-1, 1): o = objs[6].copy(); sc.collection.objects.link(o); o.location = (X(.945), s * .555, .485 * SW - .08)
    for o in objs[1:]: o.hide_render = True
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.7, .8, .9, 1); mt = bpy.data.materials.new("vc"); mt.use_nodes = True; a = mt.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Color"; g = mt.node_tree.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2; mt.node_tree.links.new(a.outputs[0], g.inputs[0]); mt.node_tree.links.new(g.outputs[0], mt.node_tree.nodes["Principled BSDF"].inputs[0])
    for o in sc.objects:
        if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(mt)
    l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 3; l.rotation_euler = (.7, .1, .5); sc.collection.objects.link(l); c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; c.data.ortho_scale = 3.3; c.location = (6, -10, 5); c.rotation_euler = (V((0, 0, .75)) - V(c.location)).to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x = 1100; sc.render.resolution_y = 760; sc.render.filepath = r; bpy.ops.render.render(write_still=True)
