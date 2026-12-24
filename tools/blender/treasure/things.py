"""The treasure games' chest, key, spade, jewels and golden star, from downloaded CC0 models, painted anew.
  blender -b --python tools/blender/treasure/things.py -- [render=<png>]"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy, bmesh
from mathutils import Vector as V, Matrix as M
import fish as F, things as T

F.SRC = os.path.join(F.ROOT, "art_source", "treasure", "downloads", "poly_pizza"); F.OUT = OUT = os.path.join(F.ROOT, "assets", "premium", "treasure"); rgb, mix, sm = F.rgb, F.mix, F.sm
WOOD, DARK, GOLD, GLOW = rgb("C07A3E"), rgb("7A4320"), rgb("FFC93C"), rgb("FFE9A0")


def split(name, keep, place, tint, out, extra=None):
    """Some objects of a downloaded model (keep(name of the object)), painted by material."""
    b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(F.SRC, name + ".glb")); new = [o for o in bpy.data.objects if o not in b4]; vs, fs, cs = [], [], []
    for o in new:
        if o.type != 'MESH' or not keep(o.name): continue
        for p in o.data.polygons: b = len(vs); q = [place(o.matrix_world @ o.data.vertices[i].co) for i in p.vertices]; vs += [tuple(v) for v in q]; fs.append(tuple(range(b, b + len(q)))); cs += [(*tint(o.data.materials[p.material_index].name.split(".")[0], sum(q, V()) / len(q)), 1)] * len(q)
    for o in new: bpy.data.objects.remove(o, do_unlink=True)
    if extra: extra(vs, fs, cs)
    me = bpy.data.meshes.new(out); me.from_pydata(vs, [], fs); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER')
    for i, c in enumerate(cs): ca.data[i].color = c
    o = bpy.data.objects.new(out, me); bpy.context.scene.collection.objects.link(o); return o


def box(vs, fs, cs, c, s, col):
    b = len(vs); vs += [(c[0] + s[0] * x / 2, c[1] + s[1] * y / 2, c[2] + s[2] * z / 2) for z in (-1, 1) for y in (-1, 1) for x in (-1, 1)]
    for f in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)): fs.append(tuple(b + i for i in f)); cs += [(*col, 1)] * 4


K = 1.35   # the chest is 1.55 m wide; its hinge lies at the back edge


def paint(m, c): return GOLD if m == "Metal" else DARK if m == "DarkWood" else mix(WOOD, rgb("D9964F"), .5 + .5 * math.sin(c.z * 40))


def base():
    def inside(vs, fs, cs): box(vs, fs, cs, (0, 0, .40 * K), (1.00 * K, .64 * K, .03), GLOW)
    return split("O72u4Drp8k", lambda n: "Base" in n, lambda v: v * K, paint, "chest_base", inside)


def lid():
    """Seen from its hinge: (0, back, up) of the closed chest."""
    h = V((0, .34, .55)) * K; return split("O72u4Drp8k", lambda n: "Top" in n, lambda v: v * K - h, lambda m, c: paint(m, c + h), "chest_lid")


def key(): return T.painted("bg6e1lfNsO", 700, lambda v, lo, hi: V((v.x - (lo.x + hi.x) / 2, v.z, v.y - (lo.y + hi.y) / 2)) * .75, lambda c, v: mix(GOLD, rgb("FFE88A"), .5 + v.z), out="key")
def spade(): return T.painted("oNBQSf87ZJ", 400, lambda v, lo, hi: V((v.x - (lo.x + hi.x) / 2, v.y - (lo.y + hi.y) / 2, v.z - lo.z)) * (1.35 / (hi.z - lo.z)), lambda c, v: mix(rgb("93A3AE"), rgb("DCE6EA"), sm(0, .40, v.z + v.x)) if v.z < .37 and (v.z < .30 or abs(v.x) > .035) else rgb("E2452F") if v.z > 1.10 else rgb("B9803F"), out="spade")


def jewel(name, src):
    """White facets, darker below: the game gives each its colour."""
    a, b = (.55,) * 3, (1,) * 3; return lambda: T.painted(src, 200, lambda v, lo, hi: (v - (lo + hi) / 2) * (.62 / max(hi - lo)), lambda c, v: mix(a, b, sm(-.30, .30, v.z + .3 * v.x)), out=name)


def star():
    """A round five-pointed star, .7 m."""
    bm = bmesh.new(); n = 10; P = [(math.sin(math.pi * i / 5) * (.36 if i % 2 == 0 else .17), math.cos(math.pi * i / 5) * (.36 if i % 2 == 0 else .17)) for i in range(n)]; f, b = bm.verts.new((0, -.13, 0)), bm.verts.new((0, .13, 0)); r = [bm.verts.new((x, 0, z)) for x, z in P]
    for i in range(n): bm.faces.new((f, r[i], r[(i + 1) % n])); bm.faces.new((b, r[(i + 1) % n], r[i]))
    return T.coloured("star", bm, lambda v, c: mix(rgb("FFB300"), rgb("FFF0A0"), sm(-.02, .13, abs(v.y))), smooth=False)


def light():
    """The glow out of an open chest: a cone, its vertex alpha gone at the top."""
    bm = bmesh.new(); n = 20; rows = [[bm.verts.new((math.cos(6.2832 * i / n) * r, math.sin(6.2832 * i / n) * r * .7, z)) for i in range(n)] for r, z in ((.62, .55), (.95, 1.5), (1.35, 2.9))]
    for a, b in zip(rows, rows[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    return T.coloured("glow", bm, lambda v, c: rgb("FFE27A"), lambda v: max(0, 1 - (v.z - .55) / 2.35))


bpy.ops.wm.read_factory_settings(use_empty=True); args = sys.argv[sys.argv.index("--") + 1:]
objs = [T.send(f()) for f in (base, lid, key, spade, jewel("jewel_a", "kbgiCMzdxg"), jewel("jewel_b", "fvsPsdeT7T"), jewel("jewel_c", "fOScYcI2Oh"), light)]
F.OUT = os.path.join(F.ROOT, "assets", "premium", "places"); objs.insert(-1, T.send(star()))   # the golden stars of every place
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(F.ROOT, "art_source", "treasure", "work", "treasure_things.blend"), compress=True)
r = next((a[7:] for a in args if a.startswith("render=")), None)
if r: bpy.data.objects.remove(objs[-1]); F.look(objs[:-1], r, 1.25)
