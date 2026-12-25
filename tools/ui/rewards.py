"""Pictures of everything that can be won (scripts/learning/reward_art.gd), taken of small models in Blender:
some are the game's own models, the rest is shaped here.

    blender -b --python-exit-code 1 --python tools/ui/rewards.py -- [names|all]

Writes assets/premium/ui/rewards/R_<name>.png, 256 x 256, transparent."""
import math, os, sys
import bpy, bmesh
from mathutils import Vector as V, Matrix as M

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); P = os.path.join(ROOT, "assets", "premium"); OUT = os.path.join(P, "ui", "rewards"); TAU = 2 * math.pi
GOLD, RED, GREEN, BLUE = (1.0, .66, .10), (.90, .07, .10), (.03, .62, .30), (.05, .38, .95)
sin, cos = math.sin, math.cos


# -- shapes ------------------------------------------------------------------

def paint(name, c, rough=.35, metal=0, glow=0, coat=.4, alpha=1):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; lin = [x ** 2.2 for x in c]; b.inputs["Base Color"].default_value = (*lin, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal; b.inputs["Coat Weight"].default_value = coat
    if glow: b.inputs["Emission Color"].default_value = (*lin, 1); b.inputs["Emission Strength"].default_value = glow
    if alpha < 1: b.inputs["Alpha"].default_value = alpha; m.surface_render_method = 'BLENDED'
    return m


def mesh(verts, faces, mat, smooth=True, at=None, sub=0, thick=0, bevel=0):
    d = bpy.data.meshes.new("m"); d.from_pydata([tuple(v) for v in verts], [], faces); o = bpy.data.objects.new("o", d); bpy.context.scene.collection.objects.link(o); d.materials.append(mat)
    b = bmesh.new(); b.from_mesh(d); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(d); b.free()
    for p in d.polygons: p.use_smooth = smooth
    if thick: k = o.modifiers.new("t", 'SOLIDIFY'); k.thickness = thick; k.offset = 0
    if bevel: k = o.modifiers.new("b", 'BEVEL'); k.width = bevel; k.segments = 4; k.limit_method = 'ANGLE'
    if sub: k = o.modifiers.new("s", 'SUBSURF'); k.levels = k.render_levels = sub
    if at: o.matrix_world = at
    return o


def T(x=0, y=0, z=0, rx=0, ry=0, rz=0, s=1): return M.Translation((x, y, z)) @ M.Rotation(rz, 4, 'Z') @ M.Rotation(ry, 4, 'Y') @ M.Rotation(rx, 4, 'X') @ M.Diagonal((*(s if isinstance(s, tuple) else (s,) * 3), 1))


def ball(at, r, mat, n=24):
    r = r if isinstance(r, tuple) else (r,) * 3; v, f = [], []
    for i in range(n // 2 + 1):
        a = math.pi * i / (n // 2); v += [(at[0] + r[0] * sin(a) * cos(TAU * j / n), at[1] + r[1] * sin(a) * sin(TAU * j / n), at[2] + r[2] * cos(a)) for j in range(n)]
    for i in range(n // 2): f += [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for j in range(n)]
    return mesh(v, f, mat)


def lathe(rows, mat, n=40, smooth=True, at=None, cap=True):
    """rows: (radius, height) from below."""
    v = [(r * cos(TAU * j / n), r * sin(TAU * j / n), z) for r, z in rows for j in range(n)]; f = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(rows) - 1) for j in range(n)]
    if cap: f += [tuple(range(n)), tuple((len(rows) - 1) * n + j for j in range(n))]
    return mesh(v, f, mat, smooth, at)


def tube(pts, r, mat, n=12, closed=False):
    """r: a number or a function of 0..1."""
    pts = [V(p) for p in pts]; m = len(pts); v, f = [], []; up = V((0, 0, 1)); side = None
    for i, p in enumerate(pts):
        a, b = pts[(i - 1) % m if closed else max(0, i - 1)], pts[(i + 1) % m if closed else min(m - 1, i + 1)]; d = (b - a).normalized()
        side = (side - d * side.dot(d)) if side else d.cross(up if abs(d.z) < .9 else V((1, 0, 0))); side.normalize(); w = d.cross(side); q = r(i / (m - 1)) if callable(r) else r
        v += [p + (side * cos(TAU * j / n) + w * sin(TAU * j / n)) * q for j in range(n)]
    for i in range(m if closed else m - 1): f += [(i * n + j, i * n + (j + 1) % n, ((i + 1) % m) * n + (j + 1) % n, ((i + 1) % m) * n + j) for j in range(n)]
    if not closed: f += [tuple(range(n)), tuple((m - 1) * n + j for j in range(n))]
    return mesh(v, f, mat)


def plate(outline, thick, mat, at=None, bevel=.02, smooth=False):
    """A flat shape in x and z, so thick."""
    n = len(outline); v = [(x, -thick / 2, z) for x, z in outline] + [(x, thick / 2, z) for x, z in outline]; f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    return mesh(v, f, mat, smooth, at, bevel=bevel)


def sheet(fn, nu, nv, mat, at=None, thick=.02):
    """fn(u 0..1, v 0..1) -> place."""
    v = [fn(i / nu, j / nv) for i in range(nu + 1) for j in range(nv + 1)]; w = nv + 1; f = [(i * w + j, i * w + j + 1, (i + 1) * w + j + 1, (i + 1) * w + j) for i in range(nu) for j in range(nv)]
    return mesh(v, f, mat, True, at, thick=thick)


def star(r, mat, at=None, puff=.24, inner=.50):
    rim = [(V((sin(TAU * k / 10), 0, cos(TAU * k / 10))) * (r if k % 2 == 0 else r * inner)) for k in range(10)]; v = rim + [V((0, -puff * r, 0)), V((0, puff * r, 0))]; f = [(k, (k + 1) % 10, 10) for k in range(10)] + [((k + 1) % 10, k, 11) for k in range(10)]
    o = mesh(v, f, mat, False, at, bevel=.05 * r); return o


def gem(c, at=None, n=8):
    m = paint("gem", c, .06, 0, .22, 1); o = lathe([(.02, -.62), (.62, .10), (.62, .16), (.40, .36), (.02, .36)], m, n, False, at)
    if at: k = at.to_scale().x; q = at @ V((-.30, -.62, .20)); w = paint("spark", (1, 1, 1), .5, 0, 1.2); mesh([q + V((x * k, 0, z * k)) for x, z in ((0, .20), (.035, .035), (.20, 0), (.035, -.035), (0, -.20), (-.035, -.035), (-.20, 0), (-.035, .035))], [tuple(range(8))], w)
    return o


def model(path, tint=None, at=None, atlas=False, rough=.7, grey=0, leaves=False):
    """One of the game's own models."""
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(P, path + ".glb")); new = [o for o in bpy.data.objects if o not in old]
    m = bpy.data.materials.new("own"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rough; b.inputs["Coat Weight"].default_value = .25 if not atlas else 0
    a = t.nodes.new("ShaderNodeVertexColor"); g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2; t.links.new(a.outputs[0], g.inputs[0]); src = g.outputs[0]
    def times(x, y):
        k = t.nodes.new("ShaderNodeMix"); k.data_type = 'RGBA'; k.blend_type = 'MULTIPLY'; k.inputs[0].default_value = 1; t.links.new(x, k.inputs[6]); (t.links.new(y, k.inputs[7]) if not isinstance(y, tuple) else setattr(k.inputs[7], "default_value", (*[q ** 2.2 for q in y], 1))); return k.outputs[2]
    if atlas: i = t.nodes.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(os.path.join(P, "village" if atlas is True else atlas[0], "T_Village.png" if atlas is True else atlas[1]), check_existing=True); src = times(src, i.outputs[0])
    if grey: h = t.nodes.new("ShaderNodeHueSaturation"); h.inputs["Saturation"].default_value = 1 - grey; h.inputs["Value"].default_value = 1.35; t.links.new(src, h.inputs["Color"]); src = h.outputs[0]
    if leaves: h = t.nodes.new("ShaderNodeHueSaturation"); h.inputs["Saturation"].default_value = 1.25; h.inputs["Value"].default_value = 1.9; t.links.new(src, h.inputs["Color"]); src = h.outputs[0]; b.inputs["Coat Weight"].default_value = 0; b.inputs["Roughness"].default_value = 1; b.inputs["Specular IOR Level"].default_value = 0; t.links.new(i.outputs[1], b.inputs["Alpha"]); m.surface_render_method = 'DITHERED'
    if atlas and not leaves: tint = (1.18, 1.18, 1.18)
    if tint: src = times(src, tint)
    t.links.new(src, b.inputs["Base Color"])
    for o in new:
        if o.parent is None and at: o.matrix_world = at @ o.matrix_world
        if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(m)
    return new


def drops(places, c=(.45, .82, 1.0)):
    m = paint("water", c, .05, 0, .25, 1)
    for x, y, z, r, a in places: lathe([(max(.001, sin(math.pi * k / 24) * (1 if k < 12 else sin(math.pi * k / 24) ** 1.1)), -cos(math.pi * k / 24) * (1 if k < 12 else 1.75)) for k in range(25)], m, 48, True, T(x, y, z, 0, a, 0, r))


# -- the things --------------------------------------------------------------

def stick():
    c = paint("bamboo", (.62, .80, .26)); d = paint("node", (.42, .60, .16)); r = paint("tie", (.86, .28, .16))
    for k, (a, y) in enumerate(((-.34, 0), (0, -.24), (.34, 0))):
        m = T(0, y, 0, 0, a, 0); lathe([(.13, -1), (.13, 1)], c, 28, True, m); lathe([(.09, 1.0), (.09, 1.003)], paint("in", (.93, .92, .66)), 28, True, m)
        for z in (-.62, -.05, .5): lathe([(.13, z - .05), (.158, z - .015), (.158, z + .015), (.13, z + .05)], d, 28, True, m)
    lathe([(.30, -.13), (.36, -.07), (.36, .07), (.30, .13)], r, 36, True, T(0, -.08, 0, 0, 0, 0, (1.05, .8, 1)))


def oar():
    w = paint("wood", (.78, .50, .24)); b = paint("blade", (.90, .22, .16)); m = T(0, 0, 0, 0, .62, 0)
    lathe([(.075, -.5), (.075, 1.15), (.12, 1.18), (.12, 1.32), (.05, 1.36)], w, 24, True, m); o = [(0, -1.45), (.17, -1.40), (.27, -1.15), (.27, -.75), (.12, -.42), (-.12, -.42), (-.27, -.75), (-.27, -1.15), (-.17, -1.40)]; plate(o, .10, b, m, .045, True); plate([(x * .92, z) for x, z in ((.27, -1.0), (.27, -.88), (-.27, -.88), (-.27, -1.0))], .125, paint("band", (1, .86, .3)), m, .01)


def letter():
    m = T(0, 0, 0, -.12, .10, .28); c = paint("paper", (1, .95, .82), .6); plate([(-.95, -.62), (.95, -.62), (.95, .62), (-.95, .62)], .12, c, m, .05); plate([(-.92, .60), (.92, .60), (.06, -.10), (-.06, -.10)], .05, paint("flap", (.98, .84, .56), .6), m @ T(0, -.085, 0), .03)
    s = paint("seal", RED, .25); lathe([(.24, -.04), (.26, 0), (.24, .05), (.001, .05)], s, 40, True, m @ T(0, -.11, -.10, math.pi / 2)); star(.15, paint("g", GOLD, .25), m @ T(0, -.17, -.10))


def page():
    m = T(0, 0, 0, -.10, -.10, -.30); c = paint("page", (1, .96, .86), .6); ink = paint("ink", (.05, .56, .36), .5); lift = lambda x, z: -.42 * max(0, x + z - 1.05) ** 1.4
    sheet(lambda u, v: (-.70 + 1.4 * u, lift(-.70 + 1.4 * u, -.95 + 1.9 * v), -.95 + 1.9 * v), 24, 32, c, m, .04)
    for k, w in enumerate((.95, 1.05, .8, 1.05, .6)): plate([(.52 - w, .50 - .27 * k), (.52, .50 - .27 * k), (.52, .60 - .27 * k), (.52 - w, .60 - .27 * k)], .03, ink, m @ T(0, -.03, 0), .012)
    lathe([(.17, -.02), (.17, .02)], paint("sun", GOLD), 32, True, m @ T(-.38, -.03, .74, math.pi / 2))


def ticket():
    def one(m, c):
        o = []; W, H, r = .95, .52, .15
        for sx, sz in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
            pass
        o = [(-W, -H), (W, -H), (W, -r)] + [(W - r * cos(a), r * sin(a)) for a in [-math.pi / 2 + math.pi * k / 8 for k in range(1, 8)]] + [(W, r), (W, H), (-W, H), (-W, r)] + [(-W + r * cos(a), r * sin(a)) for a in [math.pi / 2 - math.pi * k / 8 for k in range(1, 8)]] + [(-W, -r)]
        plate(o, .07, c, m, .025); star(.30, paint("s", (1, .97, .84), .4), m @ T(-.18, -.06, 0), .16)
        for k in range(5): plate([(.50, -.42 + .19 * k), (.56, -.42 + .19 * k), (.56, -.32 + .19 * k), (.50, -.32 + .19 * k)], .09, paint("d", (1, .97, .84)), m, .005)
    one(T(.10, .25, .20, 0, -.42, .1), paint("b", (.16, .62, .86))); one(T(0, 0, -.05, 0, .16, -.1), paint("a", (1, .58, .08)))


def grain():
    g = paint("grain", (1, .74, .16), .35); s = paint("stalk", (.62, .72, .20)); way = lambda t: V((.10 + .62 * t ** 2.2, 0, -1.1 + 2.0 * t - .55 * t ** 4)); tube([way(k / 30) for k in range(31)], lambda f: .045 * (1 - .6 * f), s)
    for k in range(26):
        t = .40 + .60 * k / 25; p = way(t); d = (way(min(1, t + .02)) - way(t - .02)).normalized(); a = math.atan2(d.x, d.z); side = 1 if k % 2 else -1; o = ball((0, 0, 0), (.085, .075, .175), g, 16); o.matrix_world = M.Translation(p) @ M.Rotation(a, 4, 'Y') @ T(.115 * side, -.06 * (k % 3 - 1), .05, 0, side * .55, 0)
    for a, l in ((-.75, 1.2), (.55, .85)): sheet(lambda u, v, a=a, l=l: (.10 + sin(a) * l * u + .10 * (v - .5) * math.sin(math.pi * min(1, u * 1.02 + .08)), -.12 * sin(3 * u) * 1, -1.0 + cos(a) * l * u - .45 * u * u), 20, 4, paint("blade", (.36, .68, .20)), None, .02)


def fish():
    new = model("fishing/katla", (.86, .95, 1.06), T(0, 0, 0, 0, -.62, 0) @ T(rz=math.pi / 2), rough=.12, grey=.88); c, R = framed(new)
    drops([(c.x + x * R, c.y - R * .3, c.z + z * R, r * R, a) for x, z, r, a in ((-.78, -.62, .11, -.9), (-.50, -.86, .09, -.35), (-.08, -.94, .12, .1), (.34, -.80, .09, .5), (.62, -.50, .10, .9))])


def rope():
    c1, c2 = paint("r1", (.93, .70, .36), .6), paint("r2", (.80, .52, .22), .6); n = 260
    knot = lambda t: V((sin(t) + 2 * sin(2 * t), 1.0 * -sin(3 * t), cos(t) - 2 * cos(2 * t))) * .36
    for s, c in ((0, c1), (TAU / 3, c2), (2 * TAU / 3, c1)):
        pts = []
        for k in range(n):
            t = TAU * k / n; p = knot(t); d = (knot(t + .01) - p).normalized(); a = d.cross(V((0, 1, 0))).normalized(); b = d.cross(a); w = 26 * t + s; pts.append(p + (a * cos(w) + b * sin(w)) * .085)
        tube(pts, .098, c, 10, True)


def thread():
    w = paint("wood", (.86, .60, .32)); r = paint("thread", (.92, .16, .34), .45)
    for z in (-.72, .62): lathe([(.50, z), (.56, z + .03), (.56, z + .10), (.50, z + .13)], w, 48)
    lathe([(.36, -.62)] + [(.40 + .035 * (k % 2), -.60 + 1.2 * k / 34) for k in range(35)] + [(.36, .62)], r, 48); tube([(.40 + .5 * t, -.25 - .3 * sin(5 * t), -.1 - .75 * t + .28 * sin(7 * t)) for t in [k / 40 for k in range(41)]], .035, r); lathe([(.12, .752), (.12, .756)], paint("hole", (.35, .20, .10)), 24)


def ribbon():
    m = paint("silk", (.95, .22, .44), .3); d = paint("deep", (.75, .10, .30), .3)
    for s in (1, -1):
        sheet(lambda u, v, s=s: (s * .92 * sin(math.pi * u) ** .8 * 1.0, .20 * cos(TAU * u) + .10 * (v - .5), (v - .5) * (.28 + .58 * sin(math.pi * u)) + .16 * sin(math.pi * u)), 40, 8, m, None, .05)
        sheet(lambda u, v, s=s: (s * (.08 + .62 * u) + (v - .5) * .30, .06 + .05 * sin(5 * u), -.08 - .92 * u + (.13 * abs(v - .5) * 2 if u > .97 else 0) * -1), 24, 8, d, None, .05)
    ball((0, -.10, 0), (.21, .24, .24), m)


def sail(): model("village/sail_boat", None, T(0, 0, 0, 0, 0, .5), True); drops([(-.9, -1.6, -.2, .16, -.4), (1.5, -1.6, -.2, .15, .4)])


def feather():
    c = paint("vane", (.88, .95, 1), .5); b = paint("vane2", (.42, .72, .96), .5); q = paint("quill", (1, .98, .92)); bend = lambda t: V((.55 * t * t - .1, 0, -1.15 + 2.3 * t)); W = lambda t: .50 * max(0, sin(math.pi * min(1, max(0, (t - .16) / .84)) ** .75)) ** .8
    for s in (1, -1):
        for k in range(30):
            t = .20 + .79 * k / 29; p = bend(t); w = W(t) * (1 if k % 9 != 4 or s < 0 else .62); a = .75; e = p + V((s * w * sin(a) * 1.25, -.03, w * cos(a) * 1.0)); tube([p.lerp(e, f) + V((0, -.05 * sin(math.pi * f), .05 * f * f)) for f in (0, .25, .5, .75, 1)], lambda f: .044 * (1 - .75 * f ** 3), b if (t > .72) else c, 8)
    tube([bend(k / 24) for k in range(25)], lambda f: .040 * (1 - .8 * f) + .006, q)


def blade(m, at, long, wide, curl=.18):
    prof = lambda u: wide * sin(math.pi * u ** .72) ** .9; sheet(lambda u, v: ((v - .5) * 2 * prof(u), -curl * sin(math.pi * u) + .16 * abs(v - .5) * 2 * prof(u) * -1, long * u), 28, 10, m, at, .03)


def leaf():
    g, l, v = paint("leaf", (.12, .66, .24), .3), paint("light", (.55, .86, .26), .3), paint("vein", (.80, .95, .48)); s = T(0, 0, -.95); tube([(0, 0, -1.2), (.03, 0, -.5), (0, 0, .1)], .045, paint("stem", (.40, .62, .20)))
    for a, L, W, m, y in ((-.72, 1.5, .36, g, .05), (.72, 1.5, .36, g, .05), (0, 1.35, .26, l, -.12)):
        at = T(0, y, -.55 if a else -.25, 0, a, 0); blade(m, at, L, W); tube([at @ V((0, -.20 * sin(math.pi * k / 16) - .03, L * k / 16)) for k in range(16)], lambda f: .022 * (1 - .7 * f), v)


def flower():
    p, d = paint("petal", (.98, .30, .50), .35), paint("heart", (.72, .04, .22), .4); g = paint("g", (.16, .62, .24))
    for k in range(5):
        a = TAU * k / 5; at = M.Rotation(a, 4, 'Y') @ T(0, 0, .06, -.28); sheet(lambda u, v: ((v - .5) * 2 * .52 * sin(math.pi * (.10 + .80 * u) ** .9) ** .7, -.16 * u * u + .05 * cos(9 * (v - .5)) * u, .98 * u - .10 * abs(v - .5) ** 2 * u * 3), 20, 14, p, at, .035); blade(d, M.Rotation(a, 4, 'Y') @ T(0, -.04, .04, -.28), .42, .10, .02)
        blade(g, M.Rotation(a + .63, 4, 'Y') @ T(0, .50, .3), .84, .17)
    tube([(0, -.05 - .52 * t, .30 * t * t) for t in [k / 10 for k in range(11)]], .045, paint("st", (1, .82, .5)))
    for k in range(9): ball((.09 * cos(k * 2.4), -.38 - .025 * k, .16 + .02 * k + .07 * sin(k * 2.4)), .042, paint("po", GOLD), 10)


def firefly():
    new = model("games/firefly", None, T(0, 0, 0, 0, 0, .55)); R = framed(new)[1]; c = framed(new)[0]
    for k in range(3): ball((c.x, c.y + R * 1.6, c.z - R * .30), R * (.52 + .16 * k), paint("halo%d" % k, (1, .93, .35), 1, 0, 1.1, 0, (.45, .30, .18)[k]), 40)


def sprout():
    lathe([(.36, -.95), (.40, -.92), (.50, -.30), (.60, -.30), (.62, -.24), (.62, -.10), (.58, -.06), (.50, -.06), (.48, -.16)], paint("clay", (.86, .40, .20), .5), 48, True, None, False); lathe([(.001, -.14), (.49, -.16)], paint("soil", (.30, .17, .09), .9), 40, True, None, False); lathe([(.532, -.62), (.558, -.56), (.560, -.50), (.522, -.46)], paint("belt", (1, .86, .62), .5), 48, True, T(0, 0, -.04, s=(.93, .93, 1)), False)
    g = paint("g", (.30, .78, .22), .3); tube([(.03 * sin(4 * t), 0, -.16 + .72 * t) for t in [k / 14 for k in range(15)]], lambda f: .055 * (1 - .3 * f), g)
    for a, L in ((-1.0, .86), (.95, .92), (.08, .55)): blade(g if a < .5 and a > -.5 else paint("g2", (.14, .66, .22), .3), T(.02, 0, .50, 0, a, 0), L, .24, .16)


def shell():
    c = paint("shell", (1, .80, .70), .22, 0, 0, .9); d = paint("lip", (.98, .56, .46), .25); n = 11
    def fan(u, v): a = -1.15 + 2.3 * u; r = v; rib = .055 * abs(sin(n * math.pi * u)) * v; edge = 1 + .05 * abs(sin(n * math.pi * u)); return (sin(a) * r * edge * 1.08, -.42 * sin(math.pi * v ** .8) * (.75 + .25 * cos(a)) - rib, cos(a) * r * edge * 1.02 - .62)
    sheet(fan, 132, 30, c, None, .05); tube([V(fan(k / 60, .995)) for k in range(61)], .05, d); tube([V(fan(k / 60, .66)) + V((0, -.015, 0)) for k in range(61)], .028, d)
    for s in (1, -1): plate([(0, -.70), (s * .34, -.66), (s * .28, -.40), (0, -.48)], .16, c, None, .04, True)
    ball((.02, -.42, -.42), .17, paint("pearl", (1, .98, .95), .08, 0, .15, 1))


def paw():
    c = paint("clay", (.98, .66, .26), .5); d = paint("print", (.52, .22, .08), .55); lathe([(.94, -.10), (1.02, -.04), (1.02, .06), (.94, .12), (.001, .12)], c, 64, True, T(rx=math.pi / 2)); lathe([(.84, .118), (.88, .150), (.92, .118)], paint("rim", (1, .82, .40)), 64, True, T(rx=math.pi / 2), False)
    o = ball((0, 0, 0), (.36, .06, .29), d); o.matrix_world = T(0, -.13, -.24); [setattr(ball((0, 0, 0), (.17, .06, .15), d), "matrix_world", T(s * .19, -.13, -.34)) for s in (1, -1)]
    for x, z, a in ((-.46, .12, -.4), (-.17, .38, -.12), (.17, .38, .12), (.46, .12, .4)): o = ball((0, 0, 0), (.125, .06, .17), d); o.matrix_world = T(x, -.13, z, 0, a, 0)


def crown():
    g = paint("gold", GOLD, .16, .55, .10, 1); n = 90; r = .82; top = lambda j: .10 + .62 * abs(((j / n * 5) % 1) - .5) * 2
    v = []
    for j in range(n): a = TAU * j / n; f = 1 + .12 * (top(j) + .45); v += [(r * cos(a), r * sin(a), -.45), (r * f * cos(a), r * f * sin(a), top(j))]
    mesh(v, [(2 * j, 2 * ((j + 1) % n), 2 * ((j + 1) % n) + 1, 2 * j + 1) for j in range(n)], g, True, None, thick=.09); lathe([(.83, -.52), (.92, -.48), (.92, -.24), (.86, -.20)], g, 90, True, None, False); lathe([(.70, -.46), (.72, .0)], paint("velvet", (.72, .06, .16), .7), 60, True, None)
    for k in range(5): a = TAU * k / 5; ball((r * 1.14 * cos(a), r * 1.14 * sin(a), .78), .115, g)
    for k in range(10): a = TAU * (k + .5) / 10; o = gem((RED, BLUE, GREEN)[k % 3], None); o.matrix_world = M.Rotation(a, 4, 'Z') @ T(.90, 0, -.36, 0, math.pi / 2, 0, .20)


def star_(): star(1.0, paint("gold", (1, .72, .08), .16, .30, .22, 1), None, .30, .52); star(.52, paint("hi", (1, .90, .45), .2, 0, .3), T(-.05, -.185, .06), .28, .52)


def stars2():
    g = paint("gold", (1, .72, .08), .16, .30, .22, 1); h = paint("hi", (1, .90, .45), .2, 0, .3)
    for x, z, r, a in ((-.52, .22, .72, -.2), (.55, -.22, .72, .18)): star(r, g, T(x, 0, z, 0, a, 0), .30, .52); star(r * .5, h, T(x - .03, -.14, z + .04, 0, a, 0), .28, .52)
    tube([(-.35 + .7 * t, .1, .02 - .05 * sin(math.pi * t)) for t in [k / 10 for k in range(11)]], .07, paint("tie", RED))


def gem_red(): gem(RED, T(0, 0, 0, .34, 0, .2))
def gem_green(): gem(GREEN, T(0, 0, 0, .34, 0, .2))
def gem_blue(): gem(BLUE, T(0, 0, 0, .34, 0, .2))
def gems3(): [gem(c, T(x, y, z, .34, 0, .2, s)) for c, x, y, z, s in ((GREEN, -.62, .1, -.12, .78), (BLUE, .62, .1, -.12, .78), (RED, 0, -.3, .24, .92))]
def key(): model("treasure/key", (1, .72, .28), T(0, 0, 0, 0, .7, 0), rough=.15)
def drop(): drops([(0, 0, 0, .62, 0)], (.22, .66, 1)); ball((-.24, -.50, .02), (.09, .05, .17), paint("shine", (1, 1, 1), .1, 0, .8)); drops([(.62, 0, -.5, .17, .3), (-.60, 0, -.42, .13, -.3)], (.40, .78, 1))


def cloud(c=(.96, .98, 1)):
    c = paint("cloud", c, .8, 0, .12, 0)
    for x, y, z, r in ((-.72, 0, -.16, .40), (-.28, -.05, .16, .54), (.32, 0, .22, .60), (.78, .02, -.14, .42), (0, -.12, -.20, .50), (.38, -.14, -.22, .44), (-.42, -.10, -.24, .40)): ball((x, y, z), (r, r * .9, r * .86), c, 36)


def wheel(): model("train/wheel_big", None, T(0, 0, 0, 0, 0, .12), rough=.35)
def train(): new = model("train/engine", None, T(0, 0, 0, 0, 0, -.45)); [model("train/wheel_big", None, T(rz=-.45) @ T(x, 0, .194)) for x in (-.051, -.467, -.883)]; [model("train/wheel_small", None, T(rz=-.45) @ T(x, 0, .134)) for x in (.716, .294)]


def paint_():
    t = paint("tin", (.80, .84, .88), .25, .6); g = paint("gold", GOLD, .12, .35, .2, 1); lathe([(.55, -.80), (.60, -.78), (.66, .32), (.70, .34), (.70, .42), (.64, .42), (.62, .30)], t, 56, True, None, False); lathe([(.001, .30), (.63, .30)], g, 48, True, None, False); lathe([(.633, -.45), (.652, -.02)], paint("label", GREEN), 56, True, T(s=1.012), False)
    for a, l in ((-1.9, .62), (-1.5, .95), (-1.15, .50)): tube([(.69 * cos(a), .69 * sin(a), .40 - l * k / 10) for k in range(11)], lambda f: .085 + .03 * f, g)
    m = T(.28, .05, .55, 0, .55, 0); lathe([(.05, .15), (.07, .5), (.05, .95), (.02, 1.0)], paint("handle", (.86, .28, .16)), 20, True, m); lathe([(.13, -.10), (.13, .15)], t, 24, True, m); lathe([(.05, -.42), (.15, -.25), (.13, -.08)], g, 24, True, m)


NAMES = {"stick": stick, "oar": oar, "letter": letter, "page": page, "ticket": ticket, "grain": grain, "fish": fish, "rope": rope, "thread": thread, "ribbon": ribbon, "sail": sail, "feather": feather, "leaf": leaf, "flower": flower, "firefly": firefly, "sprout": sprout, "shell": shell, "paw": paw,
         "crown": crown, "star": star_, "stars2": stars2, "gem_red": gem_red, "gem_green": gem_green, "gem_blue": gem_blue, "gems3": gems3, "key": key, "drop": drop, "cloud": cloud, "wheel": wheel, "train": train, "paint": paint_}
W = "village/"; N = "nature/"; NAT = ("nature", "T_Nature.png")
# What the child sets in the village: its own models.
OWN = {"flower_garden": [(W + "flower_bed", T(rz=.30), True), (N + "bush_hibiscus", T(-.95, .75, 0, s=.55), NAT), (N + "bush_pink", T(.95, .75, 0, s=.55), NAT)], "jackfruit_tree": [(N + "jackfruit", T(), NAT)], "lotus_pond": [(N + "lily", T(s=1), NAT), (N + "lily", T(.55, .75, 0, 0, 0, 2.0, .8), NAT)], "swing": [(W + "swing_frame", T(rz=.45), True), (W + "swing_seat", T(rz=.45) @ T(0, 0, 2.36), True)], "palm_tree": [(N + "taal", T(), NAT)],
       "bamboo_bridge": [(W + "bridge_bamboo", T(rz=.40), True)], "village_house": [(W + "house_tin_b", T(rz=.42), True)], "bunting": [(W + "kite_red", T(-.5, 0, .1, 0, -.25, 0), True), (W + "kite_gold", T(.45, .1, .2, 0, .2, 0), True)], "lantern_post": [(W + "lantern_post", T(rz=.2), True), (W + "lamp_glass", T(rz=.2) @ T(.53, 0, 1.79, s=.8), True)],
       "bird_house": [(W + "bird_house", T(rz=.35), True)], "firefly_jar": [(W + "firefly_jar", T(rz=.2), True)],
       "hut": [(W + "house_mud_a", T(rz=.42), True)], "mango_tree": [(N + "mango", T(), NAT)], "pot": [(W + "clay_pots", T(rz=.2), True)], "haystack": [(W + "haystack", T(), True)], "banana": [(N + "banana", T(), NAT)], "flower_bush": [(N + "bush_hibiscus", T(), NAT)],
       "tubewell": [(W + "tubewell", T(rz=.5), True)], "fence": [(W + "fence", T(rz=.3), True)], "boat": [(W + "nouka", T(rz=.35), True)], "tea_bush": [(W + "tea_row", T(rz=.3), True)], "tiger_cub": [(W + "tiger_cub", T(rz=.3), True)], "coconut": [(N + "coconut", T(), NAT)],
       "nagordola": [(W + "ferris_stand", T(rz=.25), True), (W + "ferris_wheel", T(rz=.25) @ T(0, 0, 7.2), True)], "duck": [("animals/duck", T(rz=.9), None)], "hen": [("animals/hen", T(rz=.9), None)], "cow": [("animals/cow", T(rz=.95), None)]}


# -- signs of the village page: the sky's faces, a basket, a camera -----------------

def sky_sun(at=(0, 0, 0), r=.62, c=(1, .72, .08)):
    g = paint("sun", c, .3, 0, .35, 1); ball(at, r, g, 40)
    for k in range(12): a = TAU * k / 12; lathe([(.13, 0), (.001, .34)], g, 4, False, T(*at) @ M.Rotation(a, 4, 'Y') @ T(0, 0, r + .10))


def sky_day(): sky_sun()
def sky_morning(): sky_sun((0, .4, .1), .58, (1, .60, .25)); h = paint("hill", (.20, .62, .30), .6); ball((-.55, 0, -1.0), (.95, .5, .62), h, 32); ball((.60, -.1, -1.05), (.90, .5, .55), paint("hill2", (.30, .74, .34), .6), 32)
def sky_evening(): sky_sun((0, .4, .05), .58, (1, .38, .12)); w = paint("sea", (.10, .42, .66), .2, 0, .1, 1); [ball((x, 0, -.62 - .26 * k), (.95 - .12 * k, .3, .10), w, 24) for k, x in enumerate((0, .12, -.10))]
def sky_night():
    m = paint("moon", (.36, .42, .95), .3, 0, .25, 1); o = []; n = 28
    o = [(.95 * cos(a), .95 * sin(a)) for a in [.814 + (TAU - 1.628) * k / n for k in range(n + 1)]] + [(.45 + .72 * cos(a), .72 * sin(a)) for a in [-1.286 - (TAU - 2.572) * k / n for k in range(1, n)]]
    V2 = lambda x, z, y: T(ry=.35) @ V((x, y, z)); k = n + 1; q = len(o); inner = lambda i: o[0] if i == 0 else o[n] if i == n else o[q - i]
    vs = [V2(*p, y) for i in range(k) for y in (-.16, .16) for p in (o[i], inner(i))]; mesh(vs, [f for i in range(n) for b in [4 * i] for f in ((b, b + 1, b + 5, b + 4), (b + 2, b + 6, b + 7, b + 3), (b, b + 4, b + 6, b + 2), (b + 1, b + 3, b + 7, b + 5))], m, True, bevel=.05)
    for x, z, r in ((.55, .35, .22), (.85, -.25, .15), (.35, -.12, .12)): star(r, paint("st", (1, .82, .25), .2, 0, .4), T(x, -.1, z))
def sky_cloudy(): sky_sun((.45, .7, .42), .42); cloud((.56, .72, .92))
def sky_rain(): cloud((.34, .48, .70)); drops([(x, -.2, z, .11, .25) for x, z in ((-.55, -.92), (0, -1.02), (.55, -.92), (-.28, -1.34), (.30, -1.38))], (.20, .60, 1))
def basket(): model("village/fruit_basket", None, T(rz=.2), True)
def camera():
    b = paint("body", (.12, .20, .22), .3); plate([(-.9, -.55), (.9, -.55), (.9, .45), (.45, .45), (.32, .68), (-.32, .68), (-.45, .45), (-.9, .45)], .5, b, None, .10, True); lathe([(.44, 0), (.46, .10), (.42, .22), (.36, .22)], paint("rim", (.85, .88, .92), .2, .4), 48, True, T(0, -.24, -.05, math.pi / 2)); ball((0, -.40, -.05), (.33, .10, .33), paint("lens", (.10, .45, .85), .05, 0, .2, 1), 36); ball((-.12, -.50, .08), (.08, .03, .08), paint("w", (1, 1, 1), .1, 0, .8)); plate([(.58, .18), (.78, .18), (.78, .32), (.58, .32)], .54, paint("fl", GOLD), None, .03)


SIGNS = {"sky_day": sky_day, "sky_morning": sky_morning, "sky_evening": sky_evening, "sky_night": sky_night, "sky_cloudy": sky_cloudy, "sky_rain": sky_rain, "basket": basket, "camera": camera}
NAMES.update(SIGNS)


def flags():
    """Little flags on a string, in the colours of the village's own."""
    tube([(-1.1 + 2.2 * t, 0, .42 - .30 * sin(math.pi * t)) for t in [k / 24 for k in range(25)]], .03, paint("line", (.55, .36, .18)))
    for k, c in enumerate((RED, GOLD, GREEN, BLUE, (.62, .20, .82))): x = -.86 + .43 * k; z = .42 - .30 * sin(math.pi * (x + 1.1) / 2.2); plate([(x - .19, z), (x + .19, z), (x, z - .62)], .05, paint("f%d" % k, c, .5), T(0, 0, 0, .10 * (-1) ** k), .02)


# -- the camera ----------------------------------------------------------------

def framed(objs):
    dg = bpy.context.evaluated_depsgraph_get(); q = []
    for o in objs:
        if o.type == 'MESH': e = o.evaluated_get(dg); q += [o.matrix_world @ V(c) for c in e.bound_box]
    lo = V([min(p[i] for p in q) for i in range(3)]); hi = V([max(p[i] for p in q) for i in range(3)]); return (lo + hi) / 2, max(hi - lo) / 2


def shoot(name, tilt):
    sc = bpy.context.scene; bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); up = V((0, sin(tilt), cos(tilt))); fwd = V((0, cos(tilt), -sin(tilt))); xs, ys = [], []
    for o in sc.objects:
        if o.type != 'MESH' or "halo" in (o.data.materials[0].name if o.data.materials else ""): continue
        e = o.evaluated_get(dg); d = e.to_mesh(); w = o.matrix_world
        for v in d.vertices: q = w @ v.co; xs.append(q.x); ys.append(q.dot(up))
        e.to_mesh_clear()
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; big = max(max(xs) - min(xs), max(ys) - min(ys)); c.data.ortho_scale = big * 1.10; mid = V(((max(xs) + min(xs)) / 2, 0, 0)) + up * (max(ys) + min(ys)) / 2; c.location = mid - fwd * 40; c.data.clip_end = 100; c.rotation_euler = (math.pi / 2 - tilt, 0, 0)
    for e, r, col in ((3.4, (.75, -.40, -.35), (1, .97, .90)), (1.1, (1.0, .75, .5), (.75, .87, 1)), (1.6, (-1.0, .2, 0), (1, 1, 1))): l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = e; l.data.color = col; l.data.angle = .3; l.rotation_euler = r; sc.collection.objects.link(l)
    wo = bpy.data.worlds.new('w'); sc.world = wo; wo.use_nodes = True; bg = wo.node_tree.nodes['Background']; bg.inputs[0].default_value = (.80, .88, 1, 1); bg.inputs[1].default_value = .62
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True; sc.render.image_settings.color_mode = 'RGBA'; sc.render.resolution_x = sc.render.resolution_y = 256; sc.eevee.taa_render_samples = 32; sc.render.filepath = os.path.join(OUT, "R_%s.png" % name); bpy.ops.render.render(write_still=True)


want = [a for a in sys.argv[sys.argv.index("--") + 1:]]; os.makedirs(OUT, exist_ok=True)
for n in list(NAMES) + list(OWN):
    if n not in want and "all" not in want: continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if n == "bunting": flags()
    elif n in NAMES: NAMES[n]()
    else: [model(f, None, at, atlas, leaves=atlas is NAT) for f, at, atlas in OWN[n]]
    shoot(n, {"crown": .30, "paint": .42, "sprout": .22, "lotus_pond": .60, "flower_garden": .34, "ticket": .1, "firefly": .15, "wheel": .02}.get(n, .20)); print("SHOT", n, flush=True)
