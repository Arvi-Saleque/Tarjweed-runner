"""The child's own jar of level 2.8: one lathed jar with three shape keys (tall, wide, neck), so it can be formed on the wheel.
blender -b --python tools/blender/village/pot_clay.py   ->  assets/premium/village/pot_clay.glb"""
import bpy, math, os
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
bpy.ops.wm.read_factory_settings(use_empty=True)
N, R = 40, 26                                      # round, and up the outside
def smooth(a, b, x): t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def out(t, tall=0, wide=0, neck=0):
    """Radius and height of the wall at t (0 the foot .. 1 the lip)."""
    r = .34 + .20 * math.sin(math.pi * min(1, t * 1.15)) ** 1.0 * (1 + 1.05 * wide); r += .05 * smooth(.86, 1, t) ; r -= .24 * neck * math.sin(math.pi * smooth(.45, 1.0, t)) ** 1.2 * (1 + .55 * wide); z = 1.0 * t * (1 + .75 * tall); return max(.12, r), z
def ring(**k):
    v = [(0, 0, 0)]; rows = [out(i / (R - 1), **k) for i in range(R)]; lip = rows[-1]; rows += [(lip[0] - .035, lip[1] + .015), (lip[0] - .075, lip[1] - .01)] + [(max(.05, out(1 - i / 7, **k)[0] - .085), out(1 - i / 7, **k)[1] - .02) for i in range(1, 5)]
    for r, z in rows: v += [(r * math.cos(math.tau * j / N), r * math.sin(math.tau * j / N), z) for j in range(N)]
    return v, len(rows)
v, rows = ring(); f = [(0, 1 + (j + 1) % N, 1 + j) for j in range(N)]
for i in range(rows - 1): f += [(1 + i * N + j, 1 + i * N + (j + 1) % N, 1 + (i + 1) * N + (j + 1) % N, 1 + (i + 1) * N + j) for j in range(N)]
f.append(tuple(1 + (rows - 1) * N + j for j in range(N)))
d = bpy.data.meshes.new("pot_clay"); d.from_pydata(v, [], f); o = bpy.data.objects.new("pot_clay", d); bpy.context.scene.collection.objects.link(o)
for p in d.polygons: p.use_smooth = True
o.shape_key_add(name="Basis")
for name in ("tall", "wide", "neck"):
    k = o.shape_key_add(name=name)
    for i, c in enumerate(ring(**{name: 1})[0]): k.data[i].co = c
m = bpy.data.materials.new("clay"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.60, .24, .11, 1); d.materials.append(m)
bpy.context.view_layer.objects.active = o; o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, "assets", "premium", "village", "pot_clay.glb"), export_format='GLB', export_morph=True, export_morph_normal=True, export_yup=True, use_selection=True)
print("BUILT pot_clay", len(f))
