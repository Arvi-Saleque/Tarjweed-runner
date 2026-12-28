"""Pictures of everything that can be won (scripts/learning/reward_art.gd), taken of small models in Blender:
some are the game's own models, the rest is shaped here.

    blender -b --python-exit-code 1 --python tools/ui/rewards.py -- [names|all]

Writes assets/premium/ui/rewards/R_<name>.png, 384 x 384, transparent."""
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


def kite():
    a = T(0, 0, .25, 0, .30, 0); model("village/kite_c", None, a); model("village/gold_star", None, a @ T(0, -.06, 0)); model("village/kite_ribbon_b", None, a @ T(0, 0, -.72, 0, -.25, 0, (.8, .8, .62)))


def sweets(): a = T(0, 0, 0, 0, 0, -.45); model("village/sweet_box", None, a); model("village/sweet_lid", None, a @ T(.02, .72, .42, -1.05, 0, 0))


def letter_book():
    a = T(0, 0, 0, -.12, 0, -.28); model("village/gold_book", None, a); model("village/gold_star", None, a @ T(1.78, -.36, 0, 0, 0, -.10, 2.6)); model("village/gold_star", None, a @ T(-1.78, -.36, 0, 0, 0, .10, 2.6))


def dot_box():
    a = T(0, 0, 0, 0, 0, -.40); model("village/letter_crate", None, a)
    for x, y, z in ((-.42, 0, .55), (0, -.10, .62), (.42, .05, .55), (-.2, .2, .74), (.22, .2, .74)): model("village/dot_gem", None, a @ T(x, y, z, -.5, 0, x, 1.35))


def glow_lamp(): model("village/lamp_glass", None, T(0, 0, 0, 0, 0, .4)); ball((0, 0, .36), .13, paint("glow", (1, .86, .30), .4, 0, 2.2)); [ball((x, -.42, z), .035, paint("spark", (1, .92, .46), .4, 0, 3)) for x, z in ((-.46, .74), (.50, .30), (.36, .92))]


def compass():
    g = paint("gold", GOLD, .16, .55, .10, 1); a = T(0, 0, 0, .95, 0, .15); lathe([(.001, -.10), (.86, -.10), (.96, -.02), (.96, .10), (.88, .16), (.82, .10)], g, 72, True, a, False); lathe([(.001, .02), (.84, .02)], paint("dial", (.99, .95, .84), .5), 60, True, a, False)
    for k in range(8): b = TAU * k / 8; o = ball((0, 0, 0), (.055, .055, .03) if k % 2 else (.085, .085, .03), paint("mark", GREEN if k % 2 == 0 else (.80, .62, .30), .4)); o.matrix_world = a @ T(.68 * cos(b), .68 * sin(b), .04)
    for s, c in ((1, RED), (-1, (.92, .94, .98))): mesh([(-.11, 0, .10), (.11, 0, .10), (0, s * .60, .10), (0, 0, .17)], [(0, 1, 3), (1, 2, 3), (2, 0, 3), (0, 2, 1)], paint("needle%d" % s, c, .3), False, a @ T(rz=-.6))
    ball((0, 0, 0), .07, g).matrix_world = a @ T(0, 0, .15); tube([(.17 * cos(TAU * k / 24), 0, 1.10 + .17 * sin(TAU * k / 24)) for k in range(24)], .045, g, closed=True).matrix_world = a @ T(rx=-math.pi / 2, y=.02)


def library():
    a = T(0, 0, 0, 0, 0, -.42); model("village/lib_room", None, a, True); model("village/lib_roof", None, a, True); model("village/hall_rug", None, a @ T(0, -.3, .02), True)
    for x in (-3.4, 0, 3.4): model("village/lib_window", None, a @ T(x, 2.60, 1.90), True)
    for i, x in enumerate((-1.7, 1.7)):
        model("village/lib_rack", None, a @ T(x, 2.26, 0), True)
        for j, z in enumerate((.33, .98, 1.63)):
            for k in range(8): model("village/lib_book", ((.86, .20, .18), (.12, .50, .74), (.20, .58, .30), (.94, .60, .12), (.52, .30, .72))[(i + j * 2 + k) % 5], a @ T(x - .58 + .165 * k, 2.2, z, 0, 0, math.pi / 2, .84))


def magnifier(): a = T(0, 0, 0, 0, -.62, .16); model("village/magnifier", None, a, rough=.25); ball((0, 0, 0), (.150, .012, .150), paint("glass", (.62, .86, 1), .05, 0, .12, 1, .55), 36).matrix_world = a; star(.05, paint("st", (1, .90, .45), .2, 0, .8), a @ T(-.06, -.03, .06), .28, .52)
def invite(): model("village/invite_card", None, T(0, 0, 0, -.10, -.10, .30), rough=.4)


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


NAMES = {"stick": stick, "oar": oar, "letter": letter, "page": page, "ticket": ticket, "grain": grain, "fish": fish, "rope": rope, "thread": thread, "ribbon": ribbon, "sail": sail, "kite": kite, "dot_box": dot_box, "compass": compass, "library": library, "magnifier": magnifier, "invite": invite, "glow_lamp": glow_lamp, "sweets": sweets, "letter_book": letter_book, "feather": feather, "leaf": leaf, "flower": flower, "firefly": firefly, "sprout": sprout, "shell": shell, "paw": paw,
         "crown": crown, "star": star_, "stars2": stars2, "gem_red": gem_red, "gem_green": gem_green, "gem_blue": gem_blue, "gems3": gems3, "key": key, "drop": drop, "cloud": cloud, "wheel": wheel, "train": train, "paint": paint_}
W = "village/"; N = "nature/"; NAT = ("nature", "T_Nature.png")
# What the child sets in the village: its own models.
OWN = {"flower_garden": [(W + "flower_bed", T(rz=.30), True), (N + "bush_hibiscus", T(-.95, .75, 0, s=.55), NAT), (N + "bush_pink", T(.95, .75, 0, s=.55), NAT)], "jackfruit_tree": [(N + "jackfruit", T(), NAT)], "lotus_pond": [(N + "lily", T(s=1), NAT), (N + "lily", T(.55, .75, 0, 0, 0, 2.0, .8), NAT)], "swing": [(W + "swing_frame", T(rz=.45), True), (W + "swing_seat", T(rz=.45) @ T(0, 0, 2.36), True)], "palm_tree": [(N + "taal", T(), NAT)],
       "bamboo_bridge": [(W + "bridge_bamboo", T(rz=.40), True)], "town_door": [(W + "word_bab", T(0, 0, 0, 0, 0, -.35), True)], "town_seal": [(W + "town_seal", T(0, 0, 0, 0, 0, .5), True)], "isle_part8": [(W + "inv_key", T(0, 0, 0, 0, 0, .15), True), (W + "inv_gems", T(0, 0, 0, 0, 0, .15), True)], "isle_part7": [(W + "isle_rudder", T(0, 0, 0, 0, 0, .15), True)], "isle_part6": [(W + "isle_prism", T(0, 0, 0, 0, 0, .25), True)], "isle_part5": [(W + "isle_wing", T(0, 0, 0, 0, 0, .15), True)], "isle_part4": [(W + "isle_gear4", T(0, 0, 0, 0, 0, .30), True)], "isle_part3": [(W + "isle_wheel3", T(0, 0, 0, 0, 0, .35), True)], "isle_part2": [(W + "isle_pulley", T(0, 0, 0, 0, 0, .35), True)], "isle_part1": [(W + "isle_gear", T(0, 0, 0, 0, 0, .35), True)], "isle_book": [(W + "town_bluebook", T(0, 0, 0, 0, .10, .35), True)], "town_wheel": [(W + "town_wheel", T(0, 0, 0, 0, 0, .35, .3), True)], "town_fountain": [(W + "town_fountain", T(), True)], "town_starlamp": [(W + "town_starlamp", T(), True)], "town_skytube": [(W + "town_skytube", T(0, 0, 0, 0, 0, .6), True)], "town_rover": [(W + "town_rover", T(0, 0, 0, 0, 0, .7), True)], "town_orrery": [(W + "town_orrery", T(), True)], "town_bluelamp": [(W + "town_bluelamp", T(), True)], "town_cupboard": [(W + "town_cupboard", T(0, 0, 0, 0, 0, .4), True)], "town_bluebook": [(W + "town_bluebook", T(0, 0, 0, 0, 0, .5), True)], "town_library": [(W + "town_library", T(), True)], "town_boat": [(W + "town_boat", T(0, 0, 0, 0, 0, .30, .3), True)], "town_qalam": [(W + "word_qalam", T(0, 0, 0, 0, 0, -.2), True)], "town_kitab": [(W + "word_kitab", T(0, 0, 0, 0, 0, -.35), True)], "village_house": [(W + "house_tin_b", T(rz=.42), True)], "bunting": [(W + "kite_red", T(-.5, 0, .1, 0, -.25, 0), True), (W + "kite_gold", T(.45, .1, .2, 0, .2, 0), True)], "lantern_post": [(W + "lantern_post", T(rz=.2), True), (W + "lamp_glass", T(rz=.2) @ T(.53, 0, 1.79, s=.8), True)],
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


# -- the cards of "আমার ঝুলি" (P3 scene 13A), larger: 512 x 400 --------------------------

def bird(at, clip=None):
    """Doel, as she stands in the game."""
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(P, "characters", "doel.glb")); new = [o for o in bpy.data.objects if o not in old]
    m = bpy.data.materials.new("doel"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .45; b.inputs["Coat Weight"].default_value = .3; i = t.nodes.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(os.path.join(P, "characters", "doel_T_Doel.png"), check_existing=True); t.links.new(i.outputs[0], b.inputs["Base Color"])
    for o in new:
        if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(m)
        if o.type == 'ARMATURE': o.animation_data_clear() if o.animation_data else None
        if o.parent is None: o.matrix_world = at @ o.matrix_world
        if o.type == 'MESH' and "Icosphere" in o.name: bpy.data.objects.remove(o)


def bag_album():
    m = T(0, 0, 0, -.55, 0, 0) @ T(ry=-.10); blue = paint("cover", (.10, .36, .66), .45); deep = paint("back", (.07, .26, .50), .5); g = paint("gold", GOLD, .2, .3, .1, 1)
    plate([(-1.25, -.92), (1.25, -.92), (1.25, .92), (-1.25, .92)], .10, deep, m @ T(.03, .30, -.03), .05); plate([(-1.18, -.86), (1.20, -.86), (1.20, .86), (-1.18, .86)], .26, paint("leaves", (1, .96, .86), .7), m @ T(0, .13, 0), .02); plate([(-1.25, -.92), (1.25, -.92), (1.25, .92), (-1.25, .92)], .10, blue, m, .06)
    for sx, sz in ((1, 1), (1, -1)): plate([(sx * 1.27, sz * .94), (sx * .92, sz * .94), (sx * 1.27, sz * .59)], .14, g, m, .03)
    for k in range(5): z = -.68 + .34 * k; tube([(-1.16 + .17 * cos(a), .12 + .24 * sin(a), z) for a in [TAU * q / 24 for q in range(24)]], .038, g, 10, True); bpy.context.scene.collection.objects[-1].matrix_world = m
    # The photograph: a field, a tree, a river and the sun, in a white frame.
    f = m @ T(.14, -.07, 0); plate([(-.86, -.62), (.86, -.62), (.86, .62), (-.86, .62)], .05, paint("frame", (1, .99, .95), .5), f, .03); q = f @ T(0, -.035, 0); plate([(-.76, -.52), (.76, -.52), (.76, .52), (-.76, .52)], .03, paint("sky", (.40, .78, 1), .4), q, 0)
    plate([(-.76, -.52), (.76, -.52), (.76, -.06)] + [(.76 - 1.52 * k / 14, -.08 + .10 * sin(1 + 3.4 * k / 14)) for k in range(15)], .04, paint("hill", (.42, .78, .26), .6), q, 0); plate([(-.76, -.52), (.76, -.52), (.76, -.30)] + [(.76 - 1.52 * k / 14, -.28 + .06 * sin(4 * k / 14)) for k in range(15)], .05, paint("water", (.16, .60, .86), .15, 0, .1, 1), q, 0)
    lathe([(.001, -.03), (.12, -.03), (.12, .03), (.001, .03)], paint("sun", (1, .78, .16), .3, 0, .3), 28, True, q @ T(.46, -.02, .30, math.pi / 2)); tr = paint("tree", (.10, .52, .20), .7); [ball(q @ V((x, -.04, z)), (r, .05, r), tr, 20) for x, z, r in ((-.42, .10, .20), (-.56, -.02, .15), (-.28, -.02, .15), (.12, .02, .10))]; plate([(-.45, -.22), (-.39, -.22), (-.39, .0), (-.45, .0)], .05, paint("trunk", (.45, .27, .14)), q, 0)


def bag_garden():
    model("village/flower_bed", None, T(rz=.10), True); [model("nature/" + n, None, T(x, y, 0, rz=r, s=s), NAT, leaves=True) for n, x, y, r, s in (("bush_hibiscus", -.62, .62, .4, .62), ("bush_pink", .66, .60, 1.2, .62), ("flower_yellow", -.35, -.15, 0, 1.7), ("flower_pink", .10, -.25, 1, 1.8), ("flower_red", .52, -.12, 2, 1.7), ("flower_purple", -.75, -.22, 1.4, 1.6), ("flower_yellow", .85, -.28, .6, 1.5))]
    b = paint("bamboo", (.95, .76, .36), .45); d = paint("node", (.80, .56, .22), .5)
    for k in range(9): x = -1.30 + .325 * k; lathe([(.055, 0), (.055, .52), (.03, .56)], b, 14, True, T(x, -.78, 0)); lathe([(.062, .30), (.066, .32), (.062, .34)], d, 14, True, T(x, -.78, 0))
    for z in (.16, .40): tube([(-1.38, -.78, z), (1.38, -.78, z)], .036, b, 10)


def bag_nest():
    w = paint("branch", (.46, .29, .16), .7); tube([(-1.75 + .35 * k, .10 * sin(k), -.42 + .10 * sin(.9 * k + .4)) for k in range(11)], lambda f: .16 - .07 * f, w, 14); tube([(.35, 0, -.40), (.85, -.05, -.05), (1.25, 0, .38)], lambda f: .10 - .06 * f, w, 12); tube([(-1.0, 0, -.42), (-1.35, 0, -.05), (-1.55, 0, .45)], lambda f: .09 - .06 * f, w, 12)
    import random; r = random.Random(3); cs = [paint("straw%d" % k, c, .7) for k, c in enumerate(((.78, .55, .28), (.62, .41, .20), (.90, .68, .36), (.70, .48, .24)))]
    for k in range(150): a0 = r.uniform(0, TAU); h = r.uniform(0, 1); R = .62 + .30 * h + r.uniform(-.04, .04); L = r.uniform(.7, 1.7); tube([(R * cos(a0 + L * q / 9), R * .86 * sin(a0 + L * q / 9), -.34 + .52 * h + .05 * sin(5 * q / 9 + k)) for q in range(10)], .020, cs[k % 4], 6)
    lathe([(.001, -.28), (.55, -.22), (.72, .08)], cs[1], 32, True, T(s=(1, .86, 1)), False); bird(T(-.05, .0, .02, 0, 0, .80, 4.4)); g = paint("leaf", (.28, .66, .22), .4)
    for x, z, a, l in ((-1.55, .50, -.5, .50), (-1.62, .30, -1.3, .42), (-1.30, .10, .3, .44), (1.28, .42, .5, .50), (1.18, .28, 1.4, .44), (1.02, .12, -.2, .40), (1.60, -.30, 1.9, .42), (-1.72, -.36, -1.9, .40)): sheet(lambda u, v, x=x, z=z, a=a, l=l: (x + sin(a) * l * u + cos(a) * .32 * l * sin(math.pi * u) * (v - .5) * 2, -.10 - .10 * sin(math.pi * u) + .10 * abs(v - .5), z + cos(a) * l * u - sin(a) * .32 * l * sin(math.pi * u) * (v - .5) * 2), 14, 6, g, None, .02)


def bag_village():
    g = paint("grass", (.46, .74, .24), .8); lathe([(.001, -.34), (3.4, -.34), (3.9, -.16), (3.95, 0), (.001, .02)], g, 56, True, T(.35, .2, 0, s=(1.12, .78, 1))); model("village/house_tin_b", None, T(-.9, .3, 0, rz=.38, s=.88), True); model("nature/coconut", None, T(2.55, .9, 0, s=.82), NAT, leaves=True); model("village/haystack", None, T(2.75, -.75, 0, s=.72), True); model("nature/bush_hibiscus", None, T(-3.2, -.5, 0, s=.6), NAT, leaves=True); [model("village/fence", None, T(x, y, 0, rz=r, s=.62), True) for x, y, r in ((.9, -2.35, .02), (-1.2, -2.3, -.08))]; model("animals/hen", None, T(1.45, -1.5, 0, rz=2.4, s=1.1), None)


def bag_book():
    m = T(0, 0, 0, -.95, 0, 0); c = paint("cover", (.82, .12, .36), .4); p = paint("paper", (1, .97, .88), .7)
    plate([(-1.62, -1.02), (1.62, -1.02), (1.62, 1.02), (-1.62, 1.02)], .08, c, m @ T(0, .12, 0), .05)
    for s in (-1, 1):
        for k in range(3): sheet(lambda u, v, s=s, k=k: (s * 1.50 * u, .05 - (.20 - .035 * k) * sin(math.pi * min(1, u * 1.05)) ** .8 * (1 - .35 * u), -.93 + 1.86 * v), 24, 6, p, m, .02)
    page_ = lambda s, u, z: m @ V((s * 1.50 * u, .02 - .20 * sin(math.pi * min(1, u * 1.05)) ** .8 * (1 - .35 * u), z))
    def spread(s, z0, z1, mat, lift, wavy=0.0): sheet(lambda u, v: (s * 1.50 * (.09 + .82 * u), -lift + .02 - .20 * sin(math.pi * min(1, (.09 + .82 * u) * 1.05)) ** .8 * (1 - .35 * (.09 + .82 * u)), z0 + (z1 + wavy * sin(9 * u + s) - z0) * v), 24, 4, mat, m, .008)
    for s in (-1, 1): spread(s, -.78, .80, paint("sky", (.52, .84, 1), .6), .012); spread(s, -.78, -.02 if s < 0 else .02, paint("grass", (.46, .78, .26), .7) if s < 0 else paint("sea", (.18, .62, .88), .2, 0, .1, .8), .024, .05)
    # What the story tells stands up from the pages: the little tiger under a palm, a boat on the river.
    a = page_(-1, .52, -.30); model("village/tiger_cub", None, M.Translation(a + V((0, 0, .02))) @ T(rz=.35, s=.86), True); b = page_(-1, .84, .20); model("nature/banana", None, M.Translation(b) @ T(s=.34), NAT, leaves=True)
    d = page_(1, .52, -.18); model("village/sail_boat", None, M.Translation(d + V((0, 0, .05))) @ T(rz=.45, s=.27), True); e = page_(1, .84, .42); ball(e + V((0, -.02, .10)), (.16, .10, .16), paint("sun", (1, .78, .18), .3, 0, .35), 28)
    plate([(-.09, -1.0), (.09, -1.0), (.09, -1.42), (0, -1.32), (-.09, -1.42)], .03, paint("mark", (1, .62, .10), .4), m @ T(.32, .10, 0), .01)


def bag_certificate():
    m = T(0, 0, 0, -.16, .06, 0); c = paint("parchment", (1, .90, .66), .6); g = paint("gold", (.93, .66, .16), .3, .2, .1, .8); line = paint("line", (.72, .54, .26), .6)
    sheet(lambda u, v: (-1.02 + 2.04 * u, -.10 * sin(math.pi * v), -.92 + 1.84 * v), 12, 30, c, m, .03)
    for z in (.98, -.98): tube([(-1.22 + 2.44 * k / 12, .05, z) for k in range(13)], .17, paint("roll", (.98, .84, .56), .6), 28); bpy.context.scene.collection.objects[-1].matrix_world = m; [lathe([(.10, -.03), (.125, 0), (.10, .03)], g, 24, True, m @ T(s * 1.23, .05, z, 0, math.pi / 2, 0)) for s in (-1, 1)]
    q = m @ T(0, -.115, 0)
    for z, w in ((.40, .52), (.12, .74), (-.12, .74), (-.36, .60)): plate([(-w, z - .028), (w, z - .028), (w, z + .028), (-w, z + .028)], .02, line, q @ T(0, .10 - .10 * sin(math.pi * (z + .92) / 1.84), 0), .006)
    for sx in (-1, 1):
        for sz in (-1, 1): plate([(sx * .92, sz * .74), (sx * .62, sz * .74), (sx * .62, sz * .70), (sx * .88, sz * .70), (sx * .88, sz * .46), (sx * .92, sz * .46)], .02, g, q @ T(0, .04, 0), .004)
    star(.17, g, q @ T(0, .0, .60)); r = paint("wax", (.86, .10, .14), .25); s = q @ T(.60, -.05, -.62)
    for a in (-.28, .28): plate([(-.12, 0), (.12, 0), (.12, -.62), (0, -.50), (-.12, -.62)], .03, paint("band", (.74, .06, .12), .4), s @ T(0, .02, -.06, 0, a, 0), .01)
    lathe([(.30 + .025 * (k % 2), 0) for k in range(1)] + [(.33, .05), (.30, .10), (.20, .11), (.18, .08), (.001, .08)], r, 28, True, s @ T(0, 0, 0, math.pi / 2)); star(.14, g, s @ T(0, -.12, 0))


def bag_jhuli():
    """The woven bag itself, with a flower."""
    a, b = paint("cane", (.93, .72, .38), .6), paint("cane2", (.80, .56, .26), .6); N_ = 28
    for k in range(13): z = -.80 + .115 * k; R = .82 + .16 * sin(math.pi * k / 13); tube([((R + .025 * (-1) ** (j + k)) * cos(TAU * j / N_), (R * .52 + .025 * (-1) ** (j + k)) * sin(TAU * j / N_), z) for j in range(N_)], .066, a if k % 2 else b, 8, True)
    lathe([(.001, -.86), (.78, -.86), (.84, -.80)], b, 32, True, T(s=(1, .52, 1)), False); lathe([(.80, .66), (.88, .70), (.88, .80), (.80, .84)], paint("rim", (.72, .24, .20), .5), 40, True, T(s=(1.02, .56, 1)), False); lathe([(.001, .60), (.80, .62)], paint("dark", (.35, .22, .12), .8), 32, True, T(s=(1, .54, 1)), False)
    for y in (-.36, .36): tube([(-.50 * cos(math.pi * t) * (1 + .1 * sin(math.pi * t)), y * (1 - .25 * sin(math.pi * t)), .72 + .78 * sin(math.pi * t)) for t in [k / 18 for k in range(19)]], .062, paint("strap", (.72, .24, .20), .5), 12)
    p = paint("petal", (.96, .30, .52), .4)
    for k in range(6): t = TAU * k / 6; ball((.30 + .17 * cos(t), -.57, .05 + .17 * sin(t)), (.13, .05, .13), p, 18)
    ball((.30, -.61, .05), (.10, .06, .10), paint("mid", (1, .80, .20)), 18)


def bag_diploma():
    """The certificate with its bird, for পরিবারের সাথে."""
    bag_certificate(); w = paint("table", (.62, .36, .18), .6); plate([(-1.55, -1.75), (1.55, -1.75), (1.55, -1.22), (-1.55, -1.22)], 1.7, w, T(0, .1, 0), .04); bird(T(.72, -.66, -1.20, 0, 0, .35, 3.4))


BAG = {"bag_diploma": bag_diploma, "bag_album": bag_album, "bag_garden": bag_garden, "bag_nest": bag_nest, "bag_village": bag_village, "bag_book": bag_book, "bag_certificate": bag_certificate, "bag_jhuli": bag_jhuli}
NAMES.update(BAG)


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
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); sc.camera = c; c.data.type = 'ORTHO'; big = max(max(xs) - min(xs), max(ys) - min(ys)); wide = (400, 520) if name == "bag_diploma" else (512, 400) if name in BAG and name != "bag_jhuli" else (384, 384); big = big if wide[0] == wide[1] else max(max(xs) - min(xs), (max(ys) - min(ys)) * wide[0] / wide[1]); c.data.ortho_scale = big * (1.10 if wide[0] == wide[1] else 1.04); mid = V(((max(xs) + min(xs)) / 2, 0, 0)) + up * (max(ys) + min(ys)) / 2; c.location = mid - fwd * 40; c.data.clip_end = 100; c.rotation_euler = (math.pi / 2 - tilt, 0, 0)
    for e, r, col in ((3.4, (.75, -.40, -.35), (1, .97, .90)), (1.1, (1.0, .75, .5), (.75, .87, 1)), (1.6, (-1.0, .2, 0), (1, 1, 1))): l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = e; l.data.color = col; l.data.angle = .3; l.rotation_euler = r; sc.collection.objects.link(l)
    wo = bpy.data.worlds.new('w'); sc.world = wo; wo.use_nodes = True; bg = wo.node_tree.nodes['Background']; bg.inputs[0].default_value = (.80, .88, 1, 1); bg.inputs[1].default_value = .62
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True; sc.render.image_settings.color_mode = 'RGBA'; sc.render.resolution_x, sc.render.resolution_y = wide; sc.eevee.taa_render_samples = 32; sc.render.filepath = os.path.join(OUT, "R_%s.png" % name); bpy.ops.render.render(write_still=True)


want = [a for a in sys.argv[sys.argv.index("--") + 1:]]; os.makedirs(OUT, exist_ok=True)
for n in list(NAMES) + list(OWN):
    if n not in want and "all" not in want: continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if n == "bunting": flags()
    elif n in NAMES: NAMES[n]()
    else: [model(f, None, at, atlas, leaves=atlas is NAT) for f, at, atlas in OWN[n]]
    shoot(n, {"crown": .30, "paint": .42, "sprout": .22, "lotus_pond": .60, "flower_garden": .34, "ticket": .1, "firefly": .15, "wheel": .02, "bag_garden": .42, "bag_village": .36, "bag_nest": .20, "bag_jhuli": .25, "bag_book": .10, "bag_album": .10}.get(n, .20)); print("SHOT", n, flush=True)
