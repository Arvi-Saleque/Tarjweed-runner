"""Five fish of the village pond - rui, katla, koi, tilapia, shing - from downloaded models: rounder,
bigger eyes, painted anew. One metre long, head to -y (Godot +z), middle of the body at 0.
The game bends them in a shader (scripts/learning/activities/pond_stage.gd): vertex alpha 1 = body, less = fin
(the smaller, the looser), so no skeleton is needed.

  blender -b --python tools/blender/fishing/fish.py -- [export] [render=<png>]
"""
import math, os, sys
import bpy, bmesh
from mathutils import Vector as V, Matrix as M
from mathutils.bvhtree import BVHTree

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); SRC = os.path.join(ROOT, "art_source", "fishing", "downloads", "poly_pizza"); OUT = os.path.join(ROOT, "assets", "premium", "fishing"); WORK = os.path.join(ROOT, "art_source", "fishing", "work")
rgb = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
def mix(a, b, t): t = max(0, min(1, t)); return tuple(x + (y - x) * t for x, y in zip(a, b))
def sm(a, b, x): x = max(0, min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x)


# colours of the body: f(y along: -.5 nose .. .5 tail, z: -1 belly .. 1 back) ; fins: (at the root, at the edge)
def layers(back, side, belly, y, z, a=.25, b=-.45): return mix(mix(belly, side, sm(b - .25, b + .20, z)), back, sm(a, a + .45, z))
def rui(y, z): c = layers(rgb("7A5B3A"), rgb("F0A98C"), rgb("FFF1DE"), y, z); return mix(c, rgb("E8705A"), .55 * sm(-.30, -.42, y))
def katla(y, z): c = layers(rgb("2F5C74"), rgb("8FC3D6"), rgb("F4FAF6"), y, z); return mix(c, rgb("3F7C94"), .5 * sm(-.26, -.40, y))
def koi(y, z): c = layers(rgb("8A4A12"), rgb("F59A2C"), rgb("FFE2A0"), y, z); bar = max(0, math.sin(y * 34)) ** 3 * sm(-.2, .1, z) * sm(-.24, -.16, y); c = mix(c, rgb("7A3C10"), .55 * bar); return mix(c, rgb("3A2010"), .9 * sm(.045, .02, math.hypot(y - .285, z * .10)))
def tilapia(y, z): c = layers(rgb("4F8F6A"), rgb("A9DDA0"), rgb("FFF6D2"), y, z); bar = max(0, math.sin(y * 30 + .6)) ** 4 * sm(-.5, .0, z) * sm(-.22, -.12, y); return mix(c, rgb("2F6B58"), .60 * bar)
def shing(y, z): c = layers(rgb("5A2A48"), rgb("A8527A"), rgb("F6C6C8"), y, z, .15, -.35); return mix(c, rgb("7E3A60"), .4 * sm(-.30, -.42, y))


FISH = {
    # wide, high: the body made rounder; deeper: more belly/back in the middle; eye: (y, z), size
    "rui": dict(src="3GPUntjwqCa", paint=rui, fins=(rgb("F07A4E"), rgb("FFC08A")), wide=1.55, high=1.05, eye=(-.405, .025), r=.042),
    "katla": dict(src="3GPUntjwqCa", paint=katla, fins=(rgb("2E5E78"), rgb("8CC4D4")), wide=1.75, high=1.28, head=1.32, eye=(-.385, .040), r=.047),
    "koi": dict(src="XWl86YFtpF", paint=koi, fins=(rgb("D8452A"), rgb("FFC24A")), wide=1.75, high=1.05, comb=True, eye=(-.400, .030), r=.045),
    "tilapia": dict(src="c307K4BlGr2", paint=tilapia, fins=(rgb("3F8A72"), rgb("F2B0A0")), wide=1.45, high=.86, comb=True, eye=(-.375, .035), r=.044),
    "shing": dict(src="2W2sKWYvk8k", paint=shing, fins=(rgb("6A2C50"), rgb("D08AA8")), wide=1.75, high=.86, flat=True, eye=(-.425, .030), r=.030),
}


def load(name):
    b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, name + ".glb")); new = [o for o in bpy.data.objects if o not in b4]; bm = bmesh.new()
    for o in new:
        if o.type == 'MESH' and len(o.data.vertices) > 45 and not o.name.startswith("Icosphere"): me = o.data.copy(); me.transform(o.matrix_world); bm.from_mesh(me)
    for o in new: bpy.data.objects.remove(o, do_unlink=True)
    co = [v.co for v in bm.verts]; lo = V(map(min, zip(*co))); hi = V(map(max, zip(*co))); k = 1 / (hi.y - lo.y); c = (lo + hi) / 2
    for v in bm.verts: v.co = (v.co - c) * k
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=.002); bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS'); return bm


def parts(bm):
    seen, out = set(), []
    for f0 in bm.faces:
        if f0 in seen: continue
        p, todo = [], [f0]; seen.add(f0)
        while todo:
            f = todo.pop(); p.append(f)
            for e in f.edges:
                for g in e.link_faces:
                    if g not in seen: seen.add(g); todo.append(g)
        out.append(p)
    return sorted(out, key=lambda p: -sum(f.calc_area() for f in p))


def make(name, low=False):
    s = FISH[name]; bm = load(s["src"]); lay = bm.verts.layers.float.new("fin"); ps = parts(bm); print("  parts", name, [len(p) for p in ps])
    body = ps[0]; bv = {v for f in body for v in f.verts}; fat = [v for v in bv if abs(v.co.x) > .02]; zc = sum(v.co.z for v in fat) / len(fat)
    prof = lambda y: [v.co for v in fat if abs(v.co.y - y) < .055]
    fin = {}   # vertex -> 0 at the root .. 1 at the edge
    for v in bm.verts:
        near = prof(v.co.y); top = max((q.z for q in near), default=zc); bot = min((q.z for q in near), default=zc); half = max((abs(q.x) for q in near), default=0)
        if v not in bv: fin[v] = 0
        out = max(v.co.z - top, bot - v.co.z, 0) if abs(v.co.x) < .02 else 0
        if v.co.y > .30 and abs(v.co.x) < .022: fin[v] = sm(.30, .48, v.co.y)
        elif out > .012: fin[v] = min(1, out / .10)
        elif v not in bv: fin[v] = min(1, max(0, (abs(v.co.x) - half * .55) / .05))
    for v in bm.verts:   # the new shape
        x, y, z = v.co; z -= zc; mid = 1 - sm(.0, .42, abs(y + .05)); wide = 1 + (s["wide"] - 1) * (1 - sm(.18, .40, y)); high = s["high"]
        if s.get("head"): high *= 1 + (s["head"] - 1) * sm(.05, -.25, y) * (1 - .55 * sm(-.36, -.5, y))
        if s.get("flat"):
            f = sm(-.22, -.44, y); wide *= 1 + .35 * f; high *= 1 - .22 * f
            if v in fin and z > .045 and y < .28: z = .045 + (z - .045) * .35            # a very small back fin
            if v in fin and z < -.05 and .02 < y < .36: z = -.05 + (z + .05) * 1.0
        if s.get("comb") and v in fin and z > 0 and y < .30: y = y - .10 * fin[v] * (1 if y < .05 else 0); z = z * .96
        v.co = V((x * wide, y, z * high))
    for v in bm.verts: v[lay] = fin.get(v, -1)
    if not low: bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if not all(v[lay] > .02 for v in e.verts)], cuts=1, smooth=.75, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); tree = BVHTree.FromBMesh(bm); half = max(abs(v.co.z) for v in bm.verts if v[lay] < 0)
    me = bpy.data.meshes.new(name); verts, faces, cols, smooth = [], [], [], []; idx = {}
    for v in bm.verts:
        idx[v] = len(verts); verts.append(tuple(v.co)); f = v[lay]; y, z = v.co.y, v.co.z
        if f > .02: a, b = s["fins"]; ray = .10 * math.sin(math.atan2(z, y - .25) * 26); c = mix(a, b, f + ray); cols.append((*c, 1 - .75 * f))
        else: cols.append((*s["paint"](y, max(-1, min(1, z / half))), 1.0))
    faces = [tuple(idx[v] for v in f.verts) for f in bm.faces]; smooth = [True] * len(faces)

    def ball(c, r, col, n=10, m=6, squash=1.0, d=V((1, 0, 0))):
        b0 = len(verts); q = d.to_track_quat('X', 'Z')
        for i in range(m + 1):
            for j in range(n): t, p = math.pi * i / m, 2 * math.pi * j / n; w = V((math.cos(t) * squash, math.sin(t) * math.cos(p), math.sin(t) * math.sin(p))) * r; verts.append(tuple(c + q @ w)); cols.append((*col, 1.0))
        for i in range(m):
            for j in range(n): a, b = b0 + i * n + j, b0 + i * n + (j + 1) % n; faces.append((a, a + n, b + n, b)); smooth.append(True)
    ey, ez = s["eye"]; r = s["r"]; n, m = (7, 4) if low else (12, 7)
    for x in (1, -1):
        hit = tree.ray_cast(V((x, ey, ez)), V((-x, 0, 0)), 2)[0] or V((x * .05, ey, ez)); d = V((x, -.34, .10)).normalized(); c = hit - d * r * .30
        ball(c, r, (1, 1, 1), n, m, .80, d); ball(c + d * r * .36, r * .66, (.06, .07, .10), n, m, .74, d); ball(c + d * r * .80 + V((0, -r * .10, r * .26)), r * .20, (1, 1, 1), 6, 4, .6, d)
    if s.get("flat"):   # whiskers
        for x in (1, -1):
            for k, (up, out, back) in enumerate(((.020, .13, .13), (-.012, .16, .05), (-.040, .09, .12))):
                p = [V((x * .035, -.478, up * .35)), V((x * (.05 + out * .45), -.50 + back * .10, up)), V((x * (.05 + out), -.47 + back, up - .035))]; w = .0095; b0 = len(verts)
                for q, ww in zip(p, (w, w * .8, w * .25)): verts.extend([tuple(q + V((0, 0, ww))), tuple(q + V((0, ww, -ww))), tuple(q + V((0, -ww, -ww)))]); cols.extend([(*rgb("7A3A5C"), .55)] * 3)
                for i in (0, 1):
                    for j in range(3): a, b = b0 + i * 3 + j, b0 + i * 3 + (j + 1) % 3; faces.append((a, b, b + 3, a + 3) if x > 0 else (a, a + 3, b + 3, b)); smooth.append(True)
    me.from_pydata(verts, [], faces); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'POINT')
    for i, c in enumerate(cols): ca.data[i].color = c
    for p, k in zip(me.polygons, smooth): p.use_smooth = k
    bm.free(); me.update(); o = bpy.data.objects.new(name + ("_low" if low else ""), me); bpy.context.scene.collection.objects.link(o); print("FISH", o.name, sum(len(p.vertices) - 2 for p in me.polygons), "tris"); return o


def export(o, folder=OUT):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; o.data.materials.clear()
    bpy.ops.export_scene.gltf(filepath=os.path.join(folder, o.name + ".glb"), export_format='GLB', use_selection=True, export_yup=True, export_apply=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=False, export_animations=False)


def look(objs, png, gap=.62):
    sc = bpy.context.scene; m = bpy.data.materials.new("m"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .45; vc = m.node_tree.nodes.new("ShaderNodeVertexColor"); vc.layer_name = "Color"; g = m.node_tree.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2; m.node_tree.links.new(vc.outputs[0], g.inputs[0]); m.node_tree.links.new(g.outputs[0], b.inputs["Base Color"]); m.use_backface_culling = False
    turns = (M.Rotation(math.pi / 2, 4, 'Z'), M.Rotation(math.radians(38), 4, 'Z'), M.Rotation(math.radians(90), 4, 'X') @ M.Rotation(math.pi / 2, 4, 'Z'), M.Rotation(math.radians(-140), 4, 'Z'))
    for k, o in enumerate(objs):
        o.data.materials.clear(); o.data.materials.append(m); o.hide_render = True
        for j, t in enumerate(turns): c = bpy.data.objects.new("c", o.data); c.matrix_world = M.Translation((j * 1.15, 0, -k * gap)) @ t; sc.collection.objects.link(c)
    l = bpy.data.objects.new("l", bpy.data.lights.new("l", 'SUN')); l.data.energy = 3.2; l.rotation_euler = (.75, .2, -.5); sc.collection.objects.link(l); w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.55, .80, .84, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .9
    c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); c.data.type = 'ORTHO'; c.data.ortho_scale = 4.7; c.location = (1.72, -9, -(len(objs) - 1) * gap / 2 + .55); c.rotation_euler = (math.radians(87), 0, 0); c.location.z = -(len(objs) - 1) * gap / 2 + 9 * math.tan(math.radians(3)); sc.collection.objects.link(c); sc.camera = c
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x = 1500; sc.render.resolution_y = int(1500 * (len(objs) * gap + .1) / 4.7); sc.render.filepath = png; bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]; bpy.ops.wm.read_factory_settings(use_empty=True); objs = [make(n) for n in FISH]
    if "export" in args:
        for o in objs: export(o)
        for n in FISH: export(make(n, True))
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, "fish.blend"), compress=True)
    r = next((a[7:] for a in args if a.startswith("render=")), None)
    if r: look(objs, r)
