"""The butterfly that carries a letter (the letter's medallion lies on its body): four round wings, soft colours, a small
smiling head. The wings are painted pale: the game gives each one its colour. Vertex alpha: 1 = body, less = wing.
  blender -b --python tools/blender/games/butterfly.py [-- low]   (low: the small ones along the road)"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fishing")]
import bpy
from mathutils import Vector as V
import fish as F

F.OUT = os.path.join(F.ROOT, "assets", "premium", "games"); bpy.ops.wm.read_factory_settings(use_empty=True); rgb, mix = F.rgb, F.mix
vs, fs, cs = [], [], []; LOW = "low" in sys.argv; NAME = "butterfly" + ("_road" if LOW else "")
RINGS = [(0, "FFFDF6"), (.30, "FFF6EA"), (.58, "FFFFFF"), (.84, "B79CC0"), (.89, "6B4A78"), (.97, "5A3C68"), (1, "7A5A88")]
if LOW: RINGS = [r for r in RINGS if r[0] in (0, .58, .84, .89, 1)]


def ball(c, r, col, n=14, m=9, squash=(1, 1, 1), low=None):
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


def loose(x): return 1 - .9 * min(1, abs(x) / 1.4)


def wing(side, centre, a, b, turn, back, dots, n=28):
    """A round petal: an ellipse that narrows to the body, a little hollow like a real wing."""
    if LOW: n, dots = 14, []
    c, s = math.cos(turn), math.sin(turn)
    def edge(p, k=1.0):
        u = math.cos(p); v = math.sin(p) * (1 - .62 * max(0, -u) ** 1.5) * (1 + .025 * math.cos(9 * p) * max(0, u)); x, z = a * u, b * v
        x, z = x * k, z * k; return (centre[0] + x * c - z * s, centre[1] + x * s + z * c)
    base = len(vs)
    for k, col in RINGS:
        for j in range(n):
            x, z = edge(2 * math.pi * j / n, k); vs.append((side * x, back - .10 * (1 - k * k) + .10 * abs(x), z)); cs.append((*rgb(col), loose(x)))
    for i in range(len(RINGS) - 1):
        for j in range(n): q, r = base + i * n + j, base + i * n + (j + 1) % n; fs.append((q, q + n, r + n, r))
    def disc(p, k, r, col, lift):
        x, z = edge(p, k); b0 = len(vs); y = back - .10 * (1 - k * k) + .10 * abs(x) - lift
        k0 = 7 if LOW else 12
        for j in range(k0): t = 2 * math.pi * j / k0; vs.append((side * (x + r * math.cos(t)), y, z + r * math.sin(t))); cs.append((*rgb(col), loose(x)))
        fs.append(tuple(range(b0, b0 + k0)))
    for p in dots: disc(p, .925, .030, "FFF8E8", .012)
    disc(.15, .55, a * .24, "FFFFFF", .016); disc(.15, .55, a * .15, "9A78A8", .024); disc(.22, .60, a * .055, "FFFFFF", .032)


for s in (1, -1):
    wing(s, (.60, -.42), .54, .43, -.72, .10, [-1.1, -.55, 0, .55, 1.1])
    wing(s, (.74, .47), .70, .50, .56, .05, [-1.0, -.5, 0, .5, 1.0])
ball((0, 0, -.12), .15, rgb("7A5238"), 14, 12, (.9, .8, 3.1), rgb("54341F"))              # the body, mostly behind the medallion
ball((0, -.05, .66), .20, rgb("8A5E40"), 18, 12, (1.08, .95, .98), rgb("6A4329"))         # the head
for s in (1, -1):
    ball((s * .090, -.205, .69), .072, (1, 1, 1), 12, 8, (1, .7, 1.12)); ball((s * .084, -.258, .688), .043, (.08, .07, .10), 10, 6, (1, .5, 1.1)); ball((s * .070, -.280, .706), .015, (1, 1, 1), 6, 4)
    ball((s * .145, -.175, .615), .038, rgb("F29A86"), 8, 6, (1, .5, .7))
    tube([(s * .06, -.06, .82), (s * .11, -.08, .98), (s * .23, -.10, 1.09)], .018, rgb("54341F")); ball((s * .24, -.10, 1.10), .038, rgb("F2A93B"), 8, 6)
tube([(-.05, -.228, .605), (-.018, -.240, .586), (.018, -.240, .586), (.05, -.228, .605)], .011, (.12, .05, .04))
me = bpy.data.meshes.new(NAME); me.from_pydata(vs, [], fs); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'POINT')
for i, c in enumerate(cs): ca.data[i].color = c
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new(NAME, me); bpy.context.scene.collection.objects.link(o)
bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
F.export(o, F.OUT); print("THING butterfly", sum(len(p.vertices) - 2 for p in me.polygons), "tris")
