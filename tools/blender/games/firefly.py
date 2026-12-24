"""The firefly that carries a letter (its lamp is where the letter's medallion lies): it looks at the child, head up.
Vertex alpha: 1 = body, less = wing, the looser the smaller (PlaceStage's WING_SHADER).
  blender -b --python tools/blender/games/firefly.py [-- low]   (low: the small ones along the road)"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing")]
import bpy
from mathutils import Vector as V, Quaternion as Q
import fish as F

F.OUT = os.path.join(F.ROOT, "assets", "premium", "games"); bpy.ops.wm.read_factory_settings(use_empty=True); rgb, mix = F.rgb, F.mix
vs, fs, cs = [], [], []; LOW = "low" in sys.argv; NAME = "firefly" + ("_road" if LOW else "")


def ball(c, r, col, n=16, m=10, squash=(1, 1, 1), low=None):
    if LOW: n, m = max(5, n // 2), max(4, m // 2)
    b = len(vs)
    for i in range(m + 1):
        for j in range(n):
            t, p = math.pi * i / m, 2 * math.pi * j / n; w = V((math.sin(t) * math.cos(p) * squash[0], math.sin(t) * math.sin(p) * squash[1], math.cos(t) * squash[2])); vs.append(tuple(V(c) + w * r)); cs.append((*(mix(low, col, .5 + .5 * w.z) if low else col), 1.0))
    for i in range(m):
        for j in range(n): a, k = b + i * n + j, b + i * n + (j + 1) % n; fs.append((a, a + n, k + n, k))


def tube(pts, r, col, n=6):
    if LOW: n = 3
    b = len(vs)
    for i, p in enumerate(pts):
        d = (V(pts[min(i + 1, len(pts) - 1)]) - V(pts[max(i - 1, 0)])).normalized(); s = d.cross(V((0, 1, 0))).normalized(); u = s.cross(d)
        for j in range(n): a = 2 * math.pi * j / n; vs.append(tuple(V(p) + (s * math.cos(a) + u * math.sin(a)) * r * (1 - .45 * i / (len(pts) - 1)))); cs.append((*col, 1.0))
    for i in range(len(pts) - 1):
        for j in range(n): a, k = b + i * n + j, b + i * n + (j + 1) % n; fs.append((a, k, k + n, a + n))


def wing(side, root, tip, wide, lift):
    """A leaf-shaped glassy wing with a golden edge."""
    b = len(vs); n = 5 if LOW else 10; r, t = V(root), V(tip); up = V((0, 0, 1))
    for i in range(n + 1):
        k = i / n; w = wide * math.sin(math.pi * min(1, k * .92 + .06)) ** .75; c = r.lerp(t, k) + up * lift * math.sin(math.pi * k)
        for j, s in enumerate((-1, 0, 1)): p = c + V((-(t - r).normalized().z * side, 0, abs((t - r).normalized().x))) * w * s; vs.append((p.x * 1, p.y + .03 * (1 - s * s), p.z)); cs.append((*(mix(rgb("E8F6FF"), rgb("FFD98A"), abs(s) ** 2 * .85)), 1 - .9 * k))
    for i in range(n):
        for j in range(2): a = b + i * 3 + j; fs.append((a, a + 1, a + 4, a + 3))


for s in (1, -1):
    wing(s, (s * .16, .10, .52), (s * 1.18, .16, .98), .23, .08); wing(s, (s * .18, .14, .40), (s * 1.02, .18, .30), .17, .02)
ball((0, .04, 0), .50, rgb("FFE45C"), 22, 14, (1, .8, 1.02), rgb("FFC21E"))            # the lamp
ball((0, .02, .50), .27, rgb("E8502E"), 18, 10, (1.08, .9, .86), rgb("A8301C"))          # the back
ball((0, -.04, .80), .205, rgb("5A3524"), 18, 12, (1.08, .95, .96), rgb("3E2418"))       # the head
for s in (1, -1):
    ball((s * .095, -.205, .835), .078, (1, 1, 1), 12, 8, (1, .7, 1.12)); ball((s * .088, -.262, .832), .046, (.08, .07, .10), 10, 6, (1, .5, 1.1)); ball((s * .074, -.284, .852), .016, (1, 1, 1), 6, 4)
    ball((s * .150, -.175, .755), .040, rgb("F08A6A"), 8, 6, (1, .5, .7))
    tube([(s * .07, -.06, .96), (s * .13, -.08, 1.10), (s * .24, -.10, 1.18)], .020, rgb("3E2418")); ball((s * .25, -.10, 1.19), .040, rgb("FFC21E"), 8, 6)
tube([(-.055, -.232, .745), (-.02, -.246, .725), (.02, -.246, .725), (.055, -.232, .745)], .012, (.12, .05, .04))
me = bpy.data.meshes.new(NAME); me.from_pydata(vs, [], fs); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'POINT')
for i, c in enumerate(cs): ca.data[i].color = c
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new(NAME, me); bpy.context.scene.collection.objects.link(o)
bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
F.export(o, F.OUT); print("THING firefly", sum(len(p.vertices) - 2 for p in me.polygons), "tris")
