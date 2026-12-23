"""Plants of a Bangladeshi village (run by build_nature.py inside Blender).

Light on purpose: a crown is a few dark leafy balls with ragged leaf cards
round them (all cut from T_Nature), not thousands of leaves. The normals of
a crown point away from its middle, so it shades like one soft shape.
Vertex colour: paint and soft shade; its alpha says how far the wind may
move that point (0 = root, 1 = the tip of a leaf).
Blender axes: z up, metres."""
import json, math, os, random
import bpy, bmesh
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "premium", "nature"); WORK = os.path.join(ROOT, "art_source", "nature", "work"); GL = os.path.join(ROOT, "art_source", "nature", "downloads", "stylized_megakit", "glTF")
ATLAS = json.load(open(os.path.join(HERE, "atlas.json"))); V = Vector; UP = V((0, 0, 1))
mul = lambda c, k: tuple(max(0.0, min(1.0, x * k)) for x in c); mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))
BARK = (0.92, 0.84, 0.78); W1 = (1.0, 1.0, 1.0)


class Plant:
    def __init__(self, name, low=False): self.name, self.low = name + ("_low" if low else ""), low; self.v, self.f, self.uv, self.col, self.nor = [], [], [], [], []; self.rd = random.Random(sum(map(ord, name)))

    def face(self, pts, uvs, rect, tints, winds, normals):
        """uvs: 0..1 inside the picture, v = 0 at its bottom."""
        b = len(self.v); x0, y0, x1, y1 = ATLAS[rect]; e = 0.0015; n = len(pts); self.v += [V(p) for p in pts]; self.f.append(tuple(range(b, b + n))); one = lambda q: isinstance(q, (list, tuple)) and isinstance(q[0], (list, tuple, Vector))
        self.uv.append([(x0 + e + (x1 - x0 - 2 * e) * u, 1 - (y1 - e - (y1 - y0 - 2 * e) * v)) for u, v in uvs]); t = tints if one(tints) else [tints] * n; w = winds if isinstance(winds, (list, tuple)) else [winds] * n; self.col.append([(*c[:3], a) for c, a in zip(t, w)]); self.nor.append([V(q).normalized() for q in normals] if one(normals) else [V(normals).normalized()] * n)

    def tris(self): return sum(len(f) - 2 for f in self.f)

    # -- stems ---------------------------------------------------------------
    def tube(self, pts, radii, rect="bark", tint=BARK, n=6, w0=0.0, w1=0.15, cap=False):
        n = max(4, n - 2) if self.low else n; pts = [V(p) for p in pts]; rings = []
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); a = d.cross(V((0.3, 1, 0.1))).normalized(); b = d.cross(a); rings.append([(p + (a * math.cos(6.2832 * k / n) + b * math.sin(6.2832 * k / n)) * radii[i], a * math.cos(6.2832 * k / n) + b * math.sin(6.2832 * k / n)) for k in range(n + 1)])
        m = len(pts) - 1
        for i in range(m):
            f0, f1 = i / m, (i + 1) / m; k0, k1 = 0.66 + 0.34 * min(1, f0 * 3), 0.66 + 0.34 * min(1, f1 * 3); va, vb = (0, 1) if i % 2 == 0 else (1, 0)
            for k in range(n):
                q = [rings[i][k], rings[i][k + 1], rings[i + 1][k + 1], rings[i + 1][k]]; self.face([x[0] for x in q], [(k / n, va), ((k + 1) / n, va), ((k + 1) / n, vb), (k / n, vb)], rect, [mul(tint, k0), mul(tint, k0), mul(tint, k1), mul(tint, k1)], [w0 + (w1 - w0) * f for f in (f0, f0, f1, f1)], [x[1] for x in q])

    # -- crowns --------------------------------------------------------------
    def ball(self, c, r, rect, tint, mid, wind, sub=1, dark=0.62):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0); c = V(c); r = V(r)
        for f in bm.faces:
            ps = [v.co.copy() for v in f.verts]; w = [c + V((p.x * r.x, p.y * r.y, p.z * r.z)) for p in ps]; ax = max(range(3), key=lambda i: abs(f.normal[i])); o = [i for i in range(3) if i != ax]; uv = [((p[o[0]] + 1) / 2, (p[o[1]] + 1) / 2) for p in ps]
            self.face(w, uv, rect, [mul(tint, dark + (1 - dark) * (0.5 + 0.5 * p.z)) for p in ps], wind, [(q - mid) + V((0, 0, 0.4)) for q in w] if mid is not None else ps)
        bm.free()

    def card(self, c, facing, size, rect, tint, wind, normal, roll=None, ratio=1.0, low_tint=None):
        n = V(facing).normalized(); a = n.cross(UP if abs(n.z) < 0.95 else V((1, 0, 0))).normalized(); b = n.cross(a); roll = self.rd.uniform(0, 6.28) if roll is None else roll; x = (a * math.cos(roll) + b * math.sin(roll)) * size / 2; y = n.cross(x).normalized() * size / 2 * ratio; q = [c - x - y, c + x - y, c + x + y, c - x + y]
        self.face(q, [(0, 0), (1, 0), (1, 1), (0, 1)], rect, tint if low_tint is None else [mix(low_tint, tint, min(1, max(0, 0.5 + (p.z - c.z) / size))) for p in q], wind, normal if isinstance(normal, list) else [V(normal).normalized() * 0.8 + (p - c).normalized() * 0.35 for p in q])

    def crown(self, blobs, rect, dark, light, cards=16, size=1.5, wind=0.35, top=None, core=0.80, core_tint=None):
        """blobs: [(centre, radius xyz)]. top: another picture for the cards that look up (blossoms)."""
        cs = [(V(c), V(r) if isinstance(r, (tuple, list)) else V((r, r, r))) for c, r in blobs]; mid = sum((c for c, _ in cs), V()) / len(cs); lo = min(c.z - r.z for c, r in cs); hi = max(c.z + r.z for c, r in cs); mid.z = lo + (hi - lo) * 0.35; k = int(cards * (0.55 if self.low else 1)); size *= 1.18 if self.low else 1
        for c, r in cs: self.ball(c, r * core, "core", core_tint or mul(mix(dark, light, 0.35), 0.80), mid, wind * 0.6, 1, 0.55)
        for c, r in cs:
            for i in range(k):
                z = 1 - 1.72 * (i + 0.5) / k; t = i * 2.39996 + self.rd.uniform(-.2, .2); s = math.sqrt(max(0, 1 - z * z)); d = V((s * math.cos(t), s * math.sin(t), z)); p = c + V((d.x * r.x, d.y * r.y, d.z * r.z)) * 0.90
                if any(o is not c and V(((p - o).x / q.x, (p - o).y / q.y, (p - o).z / q.z)).length < 0.80 for o, q in cs): continue
                h = (p.z - lo) / (hi - lo); f = d + V((self.rd.uniform(-.75, .75), self.rd.uniform(-.75, .75), self.rd.uniform(-.55, .55))); up = top and d.z > -0.05; g = mix(dark, light, min(1, max(0, h * 0.85 + self.rd.uniform(-.12, .18)))); g = mul(W1, 0.78 + 0.22 * h) if up else g
                self.card(p, f, size * self.rd.uniform(.85, 1.15) * (sum(r) / 3) ** 0.35, top if up else rect, g, wind * (0.7 + 0.5 * h), (p - mid).normalized() + V((0, 0, .35)), low_tint=mul(g, 0.74))

    def strip(self, base, yaw, rise, length, width, rect, tint, segs=5, droop=1.6, fold=0.25, wind=0.8, stalk=0.0, tip=None):
        """A long leaf that leaves its base along yaw/rise and bends down; two halves with a fold."""
        segs = max(3, segs - 2) if self.low else segs; p = V(base); a = rise; h = V((math.cos(yaw), math.sin(yaw), 0)); side = V((-math.sin(yaw), math.cos(yaw), 0)); rows = []
        for i in range(segs + 1):
            t = i / segs; d = h * math.cos(a) + UP * math.sin(a); n = (UP * math.cos(a) - h * math.sin(a)); rows.append((p.copy(), n, t)); p += d * length / segs; a -= droop / segs
        for (p0, n0, t0), (p1, n1, t1) in zip(rows, rows[1:]):
            for s in (-1, 1):
                q = [p0, p1, p1 + side * s * width / 2 - n1 * width * fold, p0 + side * s * width / 2 - n0 * width * fold]; uv = [(t0, .5), (t1, .5), (t1, .5 + .5 * s), (t0, .5 + .5 * s)]; no = [n0 + side * s * .4, n1 + side * s * .4, n1 + side * s * .8, n0 + side * s * .8]; c = [mul(tint, .72 + .28 * t0), mul(tip or tint, .72 + .28 * t1), mul(tip or tint, .66 + .28 * t1), mul(tint, .66 + .28 * t0)]; w = [wind * t0, wind * t1, wind * t1, wind * t0]
                if s < 0: q, uv, no, c, w = q[::-1], uv[::-1], no[::-1], c[::-1], w[::-1]
                self.face(q, uv, rect, c, w, no)

    # -- out -----------------------------------------------------------------
    def build(self):
        me = bpy.data.meshes.new(self.name); me.from_pydata([tuple(p) for p in self.v], [], self.f); uv = me.uv_layers.new(name="UVMap"); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER'); i = 0; nor = []
        for us, cs, ns in zip(self.uv, self.col, self.nor):
            for u, c, n in zip(us, cs, ns): uv.data[i].uv = u; ca.data[i].color = c; nor.append(tuple(n)); i += 1
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); me.normals_split_custom_set(nor); ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob); me.materials.append(material()); return ob


def material():
    m = bpy.data.materials.get("Nature")
    if m: return m
    m = bpy.data.materials.new("Nature"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = 0.95; im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(OUT, "T_Nature.png"), check_existing=True); c = t.nodes.new("ShaderNodeVertexColor"); c.layer_name = "Color"; g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2
    x = t.nodes.new("ShaderNodeMix"); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; q = t.nodes.new("ShaderNodeMath"); q.operation = 'GREATER_THAN'; q.inputs[1].default_value = .4
    t.links.new(c.outputs[0], g.inputs[0]); t.links.new(im.outputs[0], x.inputs[6]); t.links.new(g.outputs[0], x.inputs[7]); t.links.new(x.outputs[2], b.inputs["Base Color"]); t.links.new(im.outputs[1], q.inputs[0]); t.links.new(q.outputs[0], b.inputs["Alpha"]); return m


# =====================================================================
def fruit(p, c, r, tint, stretch=1.3): p.ball(c, (r, r, r * stretch), "white", tint, None, 0.3, 1, 0.70)


def mango(low=False):
    """A wide low dome of long drooping leaves, with fruit."""
    p = Plant("mango", low); p.tube([(0, 0, -.1), (.06, 0, .7), (.02, .05, 1.5), (0, 0, 2.3)], [.36, .25, .22, .16], n=8)
    for a, l in ((.4, 1.3), (2.4, 1.4), (4.3, 1.2)): p.tube([(0, 0, 1.35), (math.cos(a) * l * .6, math.sin(a) * l * .6, 2.0), (math.cos(a) * l, math.sin(a) * l, 2.6)], [.15, .11, .07], n=5, w0=.02)
    p.crown([((0, 0, 3.35), (1.45, 1.45, 1.15)), ((1.35, .25, 2.75), (1.05, 1.05, .85)), ((-1.25, .60, 2.80), (1.10, 1.10, .88)), ((-.45, -1.30, 2.70), (1.10, 1.10, .85)), ((.65, 1.25, 2.75), (1.0, 1.0, .85))], "mango", (0.58, 0.70, 0.60), (1.0, 1.0, 0.86), 19, 1.55)
    for x, y, z in ((1.7, -.9, 2.25), (.5, -2.25, 2.2), (-1.2, -1.9, 2.15), (2.3, .3, 2.2), (-2.1, -.2, 2.2), (.0, -2.1, 2.55)): fruit(p, (x, y, z), .13, (0.98, 0.80, 0.26))
    return p


def jackfruit(low=False):
    """Taller and darker, big fruit on the trunk."""
    p = Plant("jackfruit", low); p.tube([(0, 0, -.1), (-.05, .03, 1.0), (.05, 0, 2.2), (0, 0, 3.2)], [.34, .24, .20, .14], n=8); p.tube([(.02, 0, 1.6), (.7, .2, 2.4)], [.13, .08], n=5); p.tube([(0, 0, 1.8), (-.7, -.2, 2.6)], [.12, .08], n=5)
    p.crown([((0, 0, 4.25), (1.15, 1.15, 1.15)), ((.85, .15, 3.35), (1.05, 1.05, .95)), ((-.80, .35, 3.45), (1.05, 1.05, .95)), ((-.10, -.85, 3.20), (1.05, 1.05, .90))], "jack", (0.52, 0.66, 0.54), (0.92, 0.98, 0.78), 19, 1.40)
    for x, y, z, r in ((.26, -.24, 1.35, .20), (-.28, -.16, 1.75, .17), (.10, -.30, .95, .23)): fruit(p, (x, y, z), r, (0.70, 0.76, 0.30), 1.45)
    return p


def krishnachura(low=False):
    """The flame tree: a flat umbrella, red on top."""
    p = Plant("krishnachura", low); p.tube([(0, 0, -.1), (.10, 0, .9), (-.05, .05, 1.9), (0, 0, 2.7)], [.30, .21, .18, .12], n=7, tint=(.98, .92, .86))
    for a in (.2, 1.7, 3.2, 4.7): p.tube([(0, 0, 1.9), (math.cos(a) * .9, math.sin(a) * .9, 2.7), (math.cos(a) * 1.6, math.sin(a) * 1.6, 3.0)], [.12, .08, .05], n=5, tint=(.98, .92, .86))
    p.crown([((0, 0, 3.55), (1.45, 1.45, .70)), ((1.55, .30, 3.20), (1.10, 1.10, .55)), ((-1.45, .55, 3.25), (1.15, 1.15, .55)), ((-.30, -1.50, 3.15), (1.15, 1.15, .55)), ((.45, 1.55, 3.20), (1.05, 1.05, .55))], "bush", (0.60, 0.72, 0.54), (0.96, 1.0, 0.80), 17, 1.30, .4, "flame", core_tint=(0.72, 0.52, 0.34)); return p


def tree_round(low=False):
    p = Plant("tree_round", low); p.tube([(0, 0, -.1), (.04, 0, .9), (0, 0, 1.9)], [.26, .18, .13], n=7); p.crown([((0, 0, 3.0), (1.20, 1.20, 1.10)), ((.75, -.30, 2.45), (.90, .90, .80)), ((-.70, .10, 2.50), (.92, .92, .82)), ((.05, .75, 2.55), (.85, .85, .80))], "bush", (0.56, 0.72, 0.50), (0.96, 1.0, 0.82), 18, 1.30); return p


def tree_tall(low=False):
    p = Plant("tree_tall", low); p.tube([(0, 0, -.1), (-.05, .02, 1.5), (.06, 0, 3.0), (0, 0, 4.2)], [.30, .20, .16, .10], n=7); p.crown([((.1, 0, 5.1), (1.05, 1.05, 1.05)), ((.70, .2, 4.05), (.95, .95, .80)), ((-.75, -.1, 4.25), (.95, .95, .85)), ((0, -.55, 3.45), (.80, .80, .65))], "bush", (0.48, 0.66, 0.50), (0.86, 0.96, 0.72), 18, 1.30); return p


def coconut(low=False):
    p = Plant("coconut", low); T = [(0, 0, -.1), (.16, 0, 1.2), (.46, .02, 2.6), (.92, .04, 4.0), (1.30, .05, 5.3)]; p.tube(T, [.24, .16, .14, .125, .11], "palmbark", (1, 1, 1), 7, 0, .30); c = V(T[-1]); n = 11 if low else 16
    for i in range(n):
        yaw = i * 2.39996; r = i / n; p.strip(c, yaw, 1.15 - 1.15 * r, 2.65 - .35 * abs(r - .5), .82, "coconut", mix((0.98, 1.0, 0.80), (0.72, 0.86, 0.60), r), 6, 1.75 + .3 * r, .20, .9)
    for i in range(6): a = i * 1.05; fruit(p, c + V((math.cos(a) * .20, math.sin(a) * .20, -.20 - .06 * (i % 2))), .125, (0.62, 0.74, 0.28) if i % 3 else (0.86, 0.66, 0.30), 1.15)
    return p


def coconut_b(low=False):
    """A shorter one that leans over the water."""
    p = Plant("coconut_b", low); T = [(0, 0, -.1), (.42, 0, .8), (1.10, 0, 1.75), (1.75, 0, 2.9), (2.10, 0, 3.9)]; p.tube(T, [.25, .17, .145, .125, .11], "palmbark", (1, 1, 1), 7, 0, .28); c = V(T[-1]); n = 11 if low else 15
    for i in range(n): r = i / n; p.strip(c, i * 2.39996 + .4, 1.1 - 1.1 * r, 2.35, .78, "coconut", mix((1.0, 1.0, 0.82), (0.76, 0.90, 0.62), r), 6, 1.7 + .3 * r, .20, .9)
    for i in range(5): a = i * 1.26; fruit(p, c + V((math.cos(a) * .19, math.sin(a) * .19, -.20)), .12, (0.66, 0.76, 0.30), 1.15)
    return p


def taal(low=False):
    """Palmyra: straight dark trunk, a round head of stiff fans."""
    p = Plant("taal", low); p.tube([(0, 0, -.1), (.02, 0, 1.6), (0, 0, 3.4), (0, 0, 5.2)], [.26, .19, .17, .19], "palmbark", (0.70, 0.70, 0.70), 7, 0, .15); c = V((0, 0, 5.35)); n = 14 if low else 22; p.ball(c, (.42, .42, .42), "core", (0.42, 0.50, 0.34), None, .15)
    for i in range(n):
        z = 1 - 1.55 * (i + .5) / n; a = i * 2.39996; s = math.sqrt(max(0, 1 - z * z)); d = V((s * math.cos(a), s * math.sin(a), z)); m = c + d * .98; t = d.cross(UP).normalized() if abs(d.z) < .97 else V((1, 0, 0)); nn = (t.cross(d)).normalized(); nn = nn if nn.z >= 0 else -nn; x = t * .72; y = d * .72; g = mul(mix((0.62, 0.74, 0.60), (1, 1, .86), .5 + .5 * z), 1)
        for sgn in (-1, 1): q = [m - y, m - y + x * sgn - nn * .16, m + y + x * sgn - nn * .16, m + y]; uv = [(.5, 0), (.5 + .5 * sgn, 0), (.5 + .5 * sgn, 1), (.5, 1)]; w = [.15, .4, .7, .6]; no = [d + nn] * 4; q, uv, w = (q, uv, w) if sgn > 0 else (q[::-1], uv[::-1], w[::-1]); p.face(q, uv, "fan", g, w, no)
    return p


def banana(low=False):
    p = Plant("banana", low)
    for k, (x, y, h, s) in enumerate(((0, 0, 1.9, 1.0), (.62, .30, 1.35, .78), (-.50, .42, 1.05, .66))[:2 if low else 3]):
        c = V((x, y, h)); p.tube([(x, y, -.05), (x + .03, y, h * .55), c], [.17 * s, .13 * s, .08 * s], "culm", (0.96, 0.94, 0.80), 6, 0, .15); n = (8 if k == 0 else 6) - (2 if low else 0)
        for i in range(n): r = i / n; p.strip(c - UP * .10, i * 2.39996 + k, 1.32 - .75 * r, 2.05 * s, .68 * s, "banana", mix((1, 1, .82), (0.78, 0.92, 0.66), r), 6, 1.65 + .5 * r, .16, .8)
        if k == 0:
            for j in range(3):
                for i in range(6): a = i * 1.047 + j; fruit(p, c + V((.26 + math.cos(a) * .10, -.16 + math.sin(a) * .10, -.30 - .15 * j)), .045, (0.88, 0.86, 0.32), 1.9)
            fruit(p, c + V((.27, -.17, -.86)), .09, (0.62, 0.24, 0.34), 1.6)
    return p


def bamboo(low=False):
    """A clump: arching canes, light sprays on top."""
    p = Plant("bamboo", low); n = 9 if low else 14
    for i in range(n):
        a = i * 2.39996; r = .10 + .42 * math.sqrt(i / n); b = V((math.cos(a) * r, math.sin(a) * r, -.05)); h = p.rd.uniform(3.9, 5.3); o = V((math.cos(a), math.sin(a), 0)) * p.rd.uniform(.5, 1.25); T = [b, b + o * .12 + UP * h * .4, b + o * .45 + UP * h * .75, b + o * 1.1 + UP * h]; p.tube(T, [.055, .050, .038, .018], "culm", mix((0.86, 0.92, 0.72), (1, 1, .86), p.rd.random()), 5, 0, .55)
        for j in range(2 if low else 3): q = T[3] - (T[3] - T[1]) * (.02 + .26 * j); d = (o.normalized() + V((p.rd.uniform(-.7, .7), p.rd.uniform(-.7, .7), p.rd.uniform(-.1, .5)))).normalized(); p.card(q + d * .30, d + V((p.rd.uniform(-.4, .4), p.rd.uniform(-.4, .4), .3)), 1.55, "bamboo", mix((0.78, 0.88, 0.62), (1, 1, .88), p.rd.random()), .75, o.normalized() + UP * .8, p.rd.uniform(0, 6.28))
    return p


def _bush(name, low, flower, dark, light, n=5, big=1.0):
    p = Plant(name, low); p.crown([((0, 0, .48 * big), (.62 * big, .62 * big, .50 * big)), ((.42 * big, -.12, .34 * big), (.42 * big, .42 * big, .36 * big)), ((-.40 * big, .10, .36 * big), (.44 * big, .44 * big, .38 * big))], "bush", dark, light, 13, .92 * big, .18)
    if flower:
        for i in range(n if not low else n - 2): a = i * 2.39996; z = .35 + .55 * ((i * .618) % 1); d = V((math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z)); p.card(V((0, 0, .40 * big)) + V((d.x * .86, d.y * .80, d.z * .68)) * big, d, .34 * big, flower, W1, .18, d + UP * .3)
    return p


def bush(low=False): return _bush("bush", low, None, (0.56, 0.72, 0.50), (0.96, 1.0, 0.82))
def bush_hibiscus(low=False): return _bush("bush_hibiscus", low, "hibiscus", (0.46, 0.64, 0.46), (0.80, 0.94, 0.70), 11)
def bush_pink(low=False): return _bush("bush_pink", low, "pink", (0.56, 0.70, 0.50), (0.92, 1.0, 0.80), 13)


def taro(low=False):
    """Wild taro (kochu) at the water's edge: heart leaves on long stalks."""
    p = Plant("taro", low)
    for i in range(5 if low else 8):
        a = i * 2.39996; r = i / 8; h = .85 - .45 * r; o = V((math.cos(a), math.sin(a), 0)); tip = o * (.12 + .50 * r) + UP * h; g = mix((0.98, 1.0, 0.82), (0.66, 0.82, 0.60), r); b = o * .04; s = o.cross(UP); p.face([b - s * .018, b + s * .018, tip + s * .010, tip - s * .010], [(0, 0), (1, 0), (1, .3), (0, .3)], "culm", mul(g, .8), [0, 0, .25, .25], o + UP * .3)
        d = (o * .75 - UP * .55).normalized(); up = (o * .55 + UP * .75).normalized(); L, w = .56 - .10 * r, .27; q0 = tip - d * L * .22
        for sg in (-1, 1): q = [q0, q0 + d * L, q0 + d * L + s * sg * w + up * .06, q0 + s * sg * w + up * .10]; uv = [(.5, 1), (.5, 0), (.5 + .5 * sg, 0), (.5 + .5 * sg, 1)]; c = [mul(g, .8), g, g, mul(g, .9)]; q, uv, c = (q, uv, c) if sg < 0 else (q[::-1], uv[::-1], c[::-1]); p.face(q, uv, "taro", c, .35, up)
    return p


def fern(low=False):
    p = Plant("fern", low)
    for i in range(6 if low else 9):
        a = i * 2.39996; o = V((math.cos(a), math.sin(a), 0)); s = o.cross(UP); P = [V((0, 0, .02)), o * .30 + UP * .34, o * .66 + UP * .34, o * .92 + UP * .12]; g = mix((1, 1, .8), (.7, .85, .6), (i % 3) / 2); wd = .17
        for j in range(3): t0, t1 = j / 3, (j + 1) / 3; n = (P[j + 1] - P[j]).cross(s); n = n if n.z > 0 else -n; p.face([P[j] - s * wd, P[j] + s * wd, P[j + 1] + s * wd, P[j + 1] - s * wd], [(0, t0), (1, t0), (1, t1), (0, t1)], "fern", [mul(g, .6 + .4 * t0)] * 2 + [mul(g, .6 + .4 * t1)] * 2, [.4 * t0, .4 * t0, .4 * t1, .4 * t1], n + UP * .4)
    return p


def _blades(p, n, h, spread, dark, light, w=.030, x=0, y=0):
    for i in range(n):
        a = i * 2.39996 + p.rd.uniform(-.3, .3); r = spread * math.sqrt((i + .3) / n); b = V((x + math.cos(a) * r * .5, y + math.sin(a) * r * .5, -.02)); o = V((math.cos(a), math.sin(a), 0)); s = V((-math.sin(a + .9), math.cos(a + .9), 0)) * w; hh = h * p.rd.uniform(.65, 1.1); m = b + o * r * .30 + UP * hh * .62; t = b + o * r * 1.0 + UP * hh; c = mix(dark, light, p.rd.uniform(.55, 1))
        p.face([b - s, b + s, m + s * .75, m - s * .75], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [dark, dark, mix(dark, c, .7), mix(dark, c, .7)], [0, 0, .10, .10], UP + o * .25); p.face([m - s * .75, m + s * .75, t], [(.2, .2), (.8, .2), (.5, .8)], "white", [mix(dark, c, .7)] * 2 + [c], [.10, .10, .22], UP + o * .25)


def grass_a(low=False): p = Plant("grass_a", low); _blades(p, 7 if low else 11, .36, .24, (0.36, 0.55, 0.18), (0.76, 0.92, 0.38), .022); return p
def grass_b(low=False): p = Plant("grass_b", low); _blades(p, 6 if low else 9, .62, .26, (0.34, 0.52, 0.17), (0.80, 0.92, 0.40), .020); return p


def _flowers(name, low, rect, h=.42, size=.20):
    p = Plant(name, low); _blades(p, 4 if low else 6, .26, .20, (0.36, 0.55, 0.18), (0.72, 0.90, 0.36), .026)
    for i in range(3 if low else 5): a = i * 2.39996 + 1; r = .06 + .17 * math.sqrt(i / 5); t = V((math.cos(a) * r, math.sin(a) * r, h * (.75 + .3 * ((i * .618) % 1)))); s = V((.009, 0, 0)); p.face([V((t.x * .4, t.y * .4, 0)) - s, V((t.x * .4, t.y * .4, 0)) + s, t + s, t - s], [(.3, .3), (.7, .3), (.7, .7), (.3, .7)], "white", (0.42, 0.62, 0.22), [0, 0, .2, .2], UP - V((0, 1, 0))); p.card(t, V((math.cos(a) * .5, math.sin(a) * .5 - .55, 1)), size, rect, W1, .2, UP - V((0, .3, 0)))
    return p


def flower_red(low=False): return _flowers("flower_red", low, "hibiscus")
def flower_yellow(low=False): return _flowers("flower_yellow", low, "yellow", .36, .17)
def flower_purple(low=False): return _flowers("flower_purple", low, "purple", .34, .17)
def flower_pink(low=False): return _flowers("flower_pink", low, "pink", .40, .18)


def _stand(name, low, rect, w, h, n):
    p = Plant(name, low)
    for i in range(n - (1 if low else 0)): a = math.pi * i / n + .2; s = V((math.cos(a), math.sin(a), 0)) * w / 2; o = V((-math.sin(a), math.cos(a), 0)) * w * .10 * (i - 1); p.face([o - s, o + s, o + s + UP * h, o - s + UP * h], [(0, 0), (1, 0), (1, 1), (0, 1)], rect, [(.70, .76, .62)] * 2 + [W1] * 2, [0, 0, .5, .5], UP + V((0, -.4, 0)))
    return p


def reed(low=False): return _stand("reed", low, "reed", .85, 1.65, 3)
def kash(low=False): return _stand("kash", low, "kash", 1.0, 1.95, 3)


def lily(low=False):
    """Shapla: pads on the water and two open flowers."""
    p = Plant("lily", low)
    for i, (x, y, s) in enumerate(((0, 0, .80), (.70, .25, .62), (-.62, .30, .66), (.25, -.62, .58), (-.45, -.45, .50), (.85, -.40, .44))[:4 if low else 6]): a = i * 1.9; d = V((math.cos(a), math.sin(a), 0)) * s / 2 * 1.4; e = V((-d.y, d.x, 0)); c = V((x, y, .012 + .004 * i)); p.face([c - d, c - e, c + d, c + e][::-1], [(0, 0), (1, 0), (1, 1), (0, 1)], "lily", mix((.80, .92, .74), W1, (i % 3) / 2), .02, UP)
    for x, y, s in ((.30, .05, 1.0), (-.25, -.18, .80))[:1 if low else 2]:
        for ring, (n, tilt, l) in enumerate(((7, .35, .30), (6, .80, .26), (4, 1.20, .20))):
            for i in range(n): a = 6.2832 * (i + .5 * ring) / n; o = V((math.cos(a), math.sin(a), 0)); b = V((x, y, .05)) + o * .03; t = b + (o * math.cos(tilt) + UP * math.sin(tilt)) * l * s; d = o.cross(UP) * .075 * s; m = (b + t) / 2; p.face([b, m + d, t, m - d], [(.5, 0), (1, .45), (.5, 1), (0, .45)], "petal", mix((1, .88, .94), W1, ring / 2), .05, UP + o * .5)
        p.ball((x, y, .12 * s), (.05 * s, .05 * s, .05 * s), "white", (1, .84, .30), None, .05)
    return p


def rice_field(low=False, rect="rice", name="rice_a"):
    """Rows of rice, 2.4 x 1.8 m."""
    p = Plant(name, low); W, D = 2.4, 1.8; n = 5 if low else 8
    for i in range(n):
        y = -D / 2 + D * (i + .5) / n; h = .50 * p.rd.uniform(.92, 1.08); o = p.rd.uniform(0, 1)
        for s in range(3): x0, x1 = -W / 2 + W * s / 3, -W / 2 + W * (s + 1) / 3; fl = (s + i) % 2; p.face([(x0, y, -.02), (x1, y, -.02), (x1, y - .10, h), (x0, y - .10, h)], [(fl, 0), (1 - fl, 0), (1 - fl, 1), (fl, 1)], rect, [(.55, .64, .46)] * 2 + [W1] * 2, [0, 0, .35, .35], UP * 1.0 + V((0, -.25, 0)))
    return p


def rice_a(low=False): return rice_field(low)
def rice_b(low=False): return rice_field(low, "rice_gold", "rice_b")


def treeline(low=False):
    """Eight metres of far trees: one card, a little bent."""
    p = Plant("treeline", low)
    for s in range(2): x0, x1 = -4 + 4 * s, 4 * s; y0, y1 = (0, -.4) if s == 0 else (-.4, 0); p.face([(x0, y0, -.2), (x1, y1, -.2), (x1, y1, 3.8), (x0, y0, 3.8)], [(s / 2, 0), (s / 2 + .5, 0), (s / 2 + .5, 1), (s / 2, 1)], "treeline", W1, 0, UP + V((0, -.8, 0)))
    return p


def _rock(name, file, size, low, ratio=.55):
    p = Plant(name, low); bpy.ops.import_scene.gltf(filepath=os.path.join(GL, file + ".gltf")); ob = [o for o in bpy.context.selected_objects if o.type == 'MESH'][0]; me = ob.data; me.transform(ob.matrix_world); bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free(); ob.matrix_world = Matrix.Identity(4)
    d = ob.modifiers.new("d", 'DECIMATE'); d.ratio = ratio * (.6 if low else 1); ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); uv = ev.uv_layers.active.data; xs = [v.co for v in ev.vertices]; lo = V(map(min, zip(*xs))); hi = V(map(max, zip(*xs))); k = size / max(hi.x - lo.x, hi.y - lo.y); c = V(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)); H = hi.z - lo.z; nor = ev.corner_normals
    for f in ev.polygons: ps = [ev.vertices[i].co for i in f.vertices]; p.face([(q - c) * k - UP * .08 * size for q in ps], [(uv[l].uv.x % 1, uv[l].uv.y % 1) for l in f.loop_indices], "rock", [mul((1, .98, .95), .72 + .28 * min(1, (q.z - lo.z) / H * 1.6)) for q in ps], 0, [nor[l].vector for l in f.loop_indices])
    bpy.data.objects.remove(ob); return p


def rock_a(low=False): return _rock("rock_a", "Rock_Medium_1", 1.3, low)
def rock_b(low=False): return _rock("rock_b", "Rock_Medium_2", 1.0, low)
def rock_c(low=False): return _rock("rock_c", "Rock_Medium_3", .8, low)


ALL = [mango, jackfruit, krishnachura, tree_round, tree_tall, coconut, coconut_b, taal, banana, bamboo, bush, bush_hibiscus, bush_pink, taro, fern, grass_a, grass_b, flower_red, flower_yellow, flower_purple, flower_pink, reed, kash, lily, rice_a, rice_b, treeline, rock_a, rock_b, rock_c]
