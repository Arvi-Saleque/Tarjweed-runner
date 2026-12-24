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
                h = (p.z - lo) / (hi - lo); f = d + V((self.rd.uniform(-.55, .55), self.rd.uniform(-.55, .55), self.rd.uniform(-.40, .40))); up = top and d.z > -0.05; g = mix(dark, light, min(1, max(0, h * 0.85 + self.rd.uniform(-.12, .18)))); g = mul(W1, 0.78 + 0.22 * h) if up else g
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
    p = Plant("taal", low); p.tube([(0, 0, -.1), (.02, 0, 1.6), (0, 0, 3.4), (0, 0, 5.2)], [.26, .19, .17, .19], "palmbark", (0.70, 0.70, 0.70), 7, 0, .15); c = V((0, 0, 5.35)); n = 14 if low else 22; p.ball(c, (.34, .34, .40), "core", (0.86, 0.96, 0.62), None, .15, 1, .85)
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
    if flower:                                                          # blossoms sit on the leaf balls, half sunk in
        cs = [(V((0, 0, .48 * big)), V((.62, .62, .50)) * big), (V((.42 * big, -.12, .34 * big)), V((.42, .42, .36)) * big), (V((-.40 * big, .10, .36 * big)), V((.44, .44, .38)) * big)]; got = i = 0
        while got < (n if not low else n - 3) and i < 60:
            i += 1; c, r = cs[i % 3]; z = -.05 + .95 * ((i * .618) % 1); t = i * 2.39996; q = math.sqrt(1 - z * z); d = V((math.cos(t) * q, math.sin(t) * q, z)); w = c + V((d.x * r.x, d.y * r.y, d.z * r.z)) * .98
            if any(o is not c and V(((w - o).x / k.x, (w - o).y / k.y, (w - o).z / k.z)).length < 1.02 for o, k in cs): continue
            p.card(w, d, .30 * big, flower, W1, .18, d + UP * .3); got += 1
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


def vine(low=False):
    """Hangs from 0 down to -1.7 m, 2.2 m wide, against a wall at its back (+y); little pink flowers."""
    p = Plant("vine", low); n = 6 if low else 11
    for i in range(n):
        x = -1.05 + 2.1 * (i + .5) / n; long = (.55 + 1.15 * abs(math.sin(i * 2.3 + .8))); k = 3 if low else 5
        for j in range(k):
            t = (j + .3) / k; s = (.46 if low else .36) * (1.15 - .5 * t); c = V((x + .10 * math.sin(i + j * 1.7), -.06 - .05 * (j % 2), -long * t + .06)); p.card(c, V((.2 * math.sin(i * 3 + j), -1, .25)), s * 2, "bush", mix((.62, .86, .42), (.92, 1.0, .58), .5 + .5 * math.sin(i * 1.9 + j * 2.7)), .10 + .5 * t, V((0, -1, .5)))
        if i % 2 == 0 and not low: p.card(V((x + .1, -.16, -long * .55)), V((0, -1, .3)), .20, "pink", (1, 1, 1), .3, V((0, -1, .5)))
    return p


def hedge(low=False):
    """A clipped hedge, 2 m along x, .9 high: leaves on a dark core, a few flowers."""
    p = Plant("hedge", low); d, l = (.20, .46, .16), (.62, .88, .36); c = [(-1.02, -.17, 0), (1.02, -.17, 0), (1.02, .17, 0), (-1.02, .17, 0), (-1.02, -.14, .78), (1.02, -.14, .78), (1.02, .14, .78), (-1.02, .14, .78)]
    for f, n in (((0, 1, 5, 4), (0, -1, .3)), ((2, 3, 7, 6), (0, 1, .3)), ((4, 5, 6, 7), (0, 0, 1)), ((3, 0, 4, 7), (-1, 0, .3)), ((1, 2, 6, 5), (1, 0, .3))): p.face([c[i] for i in f], [(0, 0), (1, 0), (1, 1), (0, 1)], "core", [mul(d, .55 if c[i][2] < .1 else .9) for i in f], 0, V(n))
    nx = 5 if low else 8
    for i in range(nx):
        x = -1.0 + 2.0 * (i + .5) / nx; s = 2.0 / nx * 1.55
        for y, z, n in ((-.20, .22, V((0, -1, .2))), (-.20, .56, V((0, -1, .5))), (.20, .30, V((0, 1, .3))), (0, .80, V((0, -.25, 1)))): t = z / .85; p.card(V((x + p.rd.uniform(-.04, .04), y, z + p.rd.uniform(-.03, .03))), n, s * 1.05, "bush", mix(d, l, .25 + .75 * t), .05 + .06 * t, n + UP * .5)
        if not low and i % 3 == 1: p.card(V((x, -.29, .48 + .12 * (i % 2))), V((0, -1, .3)), .20, "pink", (1, 1, 1), .05, V((0, -1, .5)))
    for e in (-1, 1): [p.card(V((e * 1.03, 0, z)), V((e, 0, .3)), .42, "bush", mix(d, l, .3 + .6 * z), .05, V((e, 0, .5))) for z in (.25, .62)]
    return p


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


# -- Sylhet -------------------------------------------------------------
TEA_D, TEA_L, SOIL = (0.52, 0.70, 0.44), (0.98, 1.0, 0.70), (0.66, 0.46, 0.32)


def _hedge(p, x, y0, y1, z, w, h, seed, segs, cards):
    """A clipped row of tea along y: round on top, leaves all over."""
    prof = [(-.5, 0), (-.46, .62), (-.24, .96), (.24, 1.0), (.46, .60), (.5, 0)] if not p.low else [(-.5, 0), (-.40, .80), (.32, 1.0), (.5, 0)]; rd = random.Random(seed); wob = [(rd.uniform(.88, 1.10), rd.uniform(.90, 1.08), rd.uniform(-.06, .06)) for _ in range(segs + 1)]; wob[-1] = wob[0]
    for i in range(segs):
        ya, yb = y0 + (y1 - y0) * i / segs, y0 + (y1 - y0) * (i + 1) / segs; g = rd.uniform(.90, 1.08)
        for (a0, b0), (a1, b1) in zip(prof, prof[1:]):
            q = []; n = []; c = []
            for (a, b), y, k in (((a0, b0), ya, wob[i]), ((a0, b0), yb, wob[i + 1]), ((a1, b1), yb, wob[i + 1]), ((a1, b1), ya, wob[i])): q.append((x + a * w * k[0] + k[2], y, z + b * h * k[1])); n.append(V((a * 1.4, 0, .25 + b))); c.append(mul(mix(TEA_D, TEA_L, b ** 1.5), g * (.62 + .38 * b)))
            u = (yb - ya) / 2.2; p.face(q[::-1], [((i * u) % 1 * 0, b1 * .9), (min(1, u), b1 * .9), (min(1, u), b0 * .9), (0, b0 * .9)][::1], "core", c[::-1], [.08 * v for v in (b1, b1, b0, b0)], n[::-1])
        if cards:
            for j in range(cards): t = rd.uniform(ya, yb) if y0 < y1 else ya; p.card(V((x + rd.uniform(-.36, .30) * w, t, z + h * .86)), V((rd.uniform(-.9, -.2), rd.uniform(-.4, .4), 1)), .78, "bush", mul(TEA_L, g), .14, UP + V((-.3, 0, 0)), low_tint=mul(TEA_L, .86 * g))


def _terrace(name, low, seed):
    """Ten steps of tea rising from the road (PlaceMeshes TERRACE_*): 2.3 m deep, 0.5 m high, 10 m long."""
    p = Plant(name, low); rd = random.Random(seed)
    for i in range(10):
        x0, z = i * 2.3, i * .5; near = i < 4; segs = (6 if near else 4) if not low else 4
        for k in range(segs):
            ya, yb = 10 * k / segs, 10 * (k + 1) / segs; va, vb = k / segs, (k + 1) / segs
            if i: p.face([(x0, ya, z - .5), (x0, yb, z - .5), (x0, yb, z), (x0, ya, z)][::-1], [(va, 0), (vb, 0), (vb, .4), (va, .4)], "bark", [mul(SOIL, 1.35)] * 2 + [mul(SOIL, 1.0)] * 2, 0, V((-1, 0, .6)))
            p.face([(x0, ya, z), (x0 + 2.3, ya, z), (x0 + 2.3, yb, z), (x0, yb, z)], [(0, va), (.3, va), (.3, vb), (0, vb)], "core", [(.62, .56, .36), (.44, .42, .26), (.44, .42, .26), (.62, .56, .36)], 0, UP)
        _hedge(p, x0 + 1.08, 0, 10, z, 1.62, .86, seed * 31 + i, segs, (2 if not low else 1) if near else 0)
    # The rows follow the hill: they swing in and out, the same at both ends so any two pieces join.
    for v in p.v: t = 6.2832 * v.y / 10; f = min(1, max(0, v.x) / 3.5); v.x += f * (.85 * math.sin(t) + (.6 * (1 - math.cos(t)) if seed == 8 else 0))
    return p


def tea_terrace_a(low=False): return _terrace("tea_terrace_a", low, 3)
def tea_terrace_b(low=False): return _terrace("tea_terrace_b", low, 8)


def _dome(p, rx, ry, h, rows, cols, tint, rect="core"):
    """A soft hill; tint(ring 0..1, angle) paints it."""
    P = lambda i, j: V((rx * math.cos(6.2832 * j / cols) * (1 - i / rows) ** .8 * (1 + .10 * math.sin(3 * 6.2832 * j / cols + 1)), ry * math.sin(6.2832 * j / cols) * (1 - i / rows) ** .8 * (1 + .10 * math.sin(2 * 6.2832 * j / cols)), h * (1 - (1 - i / rows) ** 2.1)))
    for i in range(rows):
        for j in range(cols):
            q = [P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)]; n = [V((v.x / rx ** 1.0, v.y / ry, .35 + v.z / h * .9)) for v in q]; m = 3 if i < rows - 1 else 3; p.face(q, [(0, 0), (1, 0), (1, 1), (0, 1)], rect, [tint(i / rows, j), tint(i / rows, j + 1), tint((i + 1) / rows, j + 1), tint((i + 1) / rows, j)], 0, n)


def tea_hill(low=False):
    """A far hill with rows of tea round it, 43 x 31 x 14 m."""
    p = Plant("tea_hill", low); R, C = (9, 14) if not low else (6, 10)
    for i in range(R):                                                      # each ring: a dark gap below, a light row above
        for j in range(C):
            f = lambda t, k: V((21.5 * math.cos(6.2832 * k / C) * (1 - t) ** .75 * (1 + .08 * math.sin(3 * 6.2832 * k / C)), 15.5 * math.sin(6.2832 * k / C) * (1 - t) ** .75, 14 * (1 - (1 - t) ** 2)))
            for t0, t1, c0, c1 in (((i) / R, (i + .28) / R, .52, .66), ((i + .28) / R, (i + 1) / R, 1.0, .84)): q = [f(t0, j), f(t0, j + 1), f(t1, j + 1), f(t1, j)]; g = .92 + .12 * math.sin(j * 1.7 + i); p.face(q, [(0, 0), (1, 0), (1, 1), (0, 1)], "core", [mul((.86, .96, .62), c0 * g)] * 2 + [mul((.86, .96, .62), c1 * g)] * 2, 0, [V((v.x / 21, v.y / 15, .5 + v.z / 14)) for v in q])
    return p


def shade_tree(low=False):
    """Koroi over the tea: tall pale trunk, a thin flat crown."""
    p = Plant("shade_tree", low); T = (1.0, 1.0, .98); p.tube([(0, 0, -.1), (.08, 0, 2.6), (-.05, 0, 5.2), (0, 0, 7.2)], [.21, .16, .13, .09], n=6, tint=T); p.tube([(0, 0, 5.6), (.9, .2, 6.8), (1.9, .4, 7.5)], [.09, .07, .04], n=5, tint=T); p.tube([(0, 0, 5.3), (-.9, -.3, 6.6), (-1.7, -.6, 7.3)], [.09, .07, .04], n=5, tint=T)
    p.crown([((0, 0, 8.0), (1.9, 1.7, .55)), ((2.0, .5, 7.7), (1.35, 1.2, .42)), ((-1.8, -.6, 7.6), (1.4, 1.25, .42)), ((.3, 1.6, 7.6), (1.2, 1.1, .40))], "bush", (.62, .78, .52), (1, 1, .80), 13, 1.45, .4, core=.72); return p


# -- Barishal ------------------------------------------------------------

def guava_tree(low=False):
    """Low and spreading, pale guavas all over."""
    p = Plant("guava_tree", low); T = (1.0, .92, .82)
    for a, l in ((.3, 1.0), (2.3, 1.1), (4.2, .95)): p.tube([(0, 0, -.05), (math.cos(a) * .18, math.sin(a) * .18, .8), (math.cos(a) * l, math.sin(a) * l, 1.9)], [.13, .10, .05], n=5, tint=T)
    B = [((0, 0, 2.9), (1.25, 1.2, .95)), ((1.15, .25, 2.3), (.95, .95, .70)), ((-1.05, .45, 2.35), (.95, .95, .72)), ((-.2, -1.05, 2.25), (1.0, .95, .70))]; p.crown(B, "jack", (.62, .78, .52), (1, 1, .74), 15, 1.15)
    for i in range(8 if low else 15): c, r = B[i % 4]; z = .5 - .95 * ((i * .618) % 1); t = i * 2.39996; q = math.sqrt(1 - z * z); w = V(c) + V((math.cos(t) * q * r[0], math.sin(t) * q * r[1], z * r[2])) * 1.04; fruit(p, w, .105, (.86, .92, .42) if i % 3 else (.96, .86, .40), 1.15)
    return p


def guava_bed(low=False):
    """The raised orchard bed: soft earth sides, grass on top (3 x 10 m)."""
    p = Plant("guava_bed", low); prof = [(-1.62, -.08), (-1.28, .26), (-.6, .36), (.6, .36), (1.28, .26), (1.62, -.08)]; E, G = (.52, .38, .26), (.50, .68, .26)
    for (x0, z0), (x1, z1) in zip(prof, prof[1:]):
        for k in range(2): y0, y1 = -5 + 5 * k, 5 * k; c0, c1 = (E if z0 < 0 else G), (E if z1 < 0 else G); p.face([(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [c0, c1, mul(c1, .94), mul(c0, .94)], 0, V(((x0 + x1) * .3, 0, 1)))
    for i in range(3 if low else 7): _blades(p, 4, .34, .24, (.36, .55, .18), (.76, .92, .38), .026, (-1.2 if i % 2 else 1.2) + p.rd.uniform(-.1, .1), -4.4 + 8.8 * i / 6)
    return p


def hyacinth(low=False):
    """Kochuripana: a raft of round shining leaves with lilac flowers."""
    p = Plant("hyacinth", low)
    for i in range(9 if low else 16):
        a = i * 2.39996; r = .70 * math.sqrt((i + .4) / 16); c = V((math.cos(a) * r, math.sin(a) * r, .13 + .10 * (1 - r))); o = V((math.cos(a), math.sin(a), 0)); f = (UP * .9 + o * .7); p.card(c, f, .34, "lily", mix((.72, .90, .60), (1, 1, .82), p.rd.random()), .06, UP + o * .4, p.rd.uniform(0, 6))
    for x, y in ((.10, .05), (-.34, .22), (.30, -.34))[:2 if low else 3]:
        for k in range(3): p.card(V((x, y, .30 + .10 * k)), V((.3 * math.cos(k * 2), -.8, .55)), .22 - .03 * k, "purple", (1, .94, 1), .12, UP - V((0, .5, 0)), k)
    return p


# -- Tanguar Haor ----------------------------------------------------------

def hijol(low=False):
    """Standing in the water: short twisted trunks, a broad low crown, strings of red flowers."""
    p = Plant("hijol", low); T = (.62, .60, .56)
    for a, l in ((.2, 1.3), (1.9, 1.15), (3.7, 1.35), (5.1, 1.0)): p.tube([(math.cos(a) * .22, math.sin(a) * .22, -.7), (math.cos(a + .5) * .34, math.sin(a + .5) * .34, .9), (math.cos(a) * l, math.sin(a) * l, 2.5)], [.20, .15, .07], n=5, tint=T)
    B = [((0, 0, 3.9), (1.7, 1.6, 1.15)), ((1.65, .3, 3.2), (1.30, 1.25, .85)), ((-1.55, .6, 3.25), (1.30, 1.25, .88)), ((-.2, -1.5, 3.1), (1.35, 1.25, .85)), ((.5, 1.5, 3.2), (1.2, 1.15, .8))]; p.crown(B, "bush", (.50, .68, .46), (.92, 1, .70), 15, 1.45)
    for i in range(6 if low else 12): c, r = B[1 + i % 4]; t = i * 2.39996; w = V(c) + V((math.cos(t) * r[0] * .75, math.sin(t) * r[1] * .75, -r[2] * .75)); s = V((math.cos(t), math.sin(t), 0)) * .045; p.face([w - s, w + s, w + s - UP * .85, w - s - UP * .85], [(0, 1), (1, 1), (1, 0), (0, 0)], "petal", (1, .42, .46), [.2, .2, .7, .7], UP + V((0, -.6, 0)))
    return p


def kanda(low=False):
    """A raised homestead island, 14.5 x 11 m."""
    p = Plant("kanda", low); n = 16; E, G = (.60, .47, .32), (.52, .70, .28); rings = [(1.0, -.30), (.90, .30), (.74, .72), (.40, .80)]; rad = lambda j: 1 + .07 * math.sin(j * 1.9) + .05 * math.sin(j * 3.1)
    at = lambda k, j: V((7.0 * rings[k][0] * rad(j % n) * math.cos(6.2832 * j / n), 5.2 * rings[k][0] * rad(j % n) * math.sin(6.2832 * j / n), rings[k][1]))
    for j in range(n):
        for k in range(3): q = [at(k, j), at(k, j + 1), at(k + 1, j + 1), at(k + 1, j)]; c = [E, mix(E, G, .6), G, mul(G, 1.12)]; p.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [c[k], c[k], c[k + 1], c[k + 1]], 0, [V((v.x * .12, v.y * .15, 1)) for v in q])
        p.face([at(3, j), at(3, j + 1), V((0, 0, .82))], [(.2, .2), (.8, .2), (.5, .8)], "white", mul(G, 1.12), 0, UP)
        if j % (2 if low else 1) == 0: q = at(0, j) * .93; b = len(p.v); _blades(p, 4, .75, .30, (.36, .52, .18), (.80, .90, .44), .035, q.x, q.y); [setattr(p.v[i], 'z', p.v[i].z + .18) for i in range(b, len(p.v))]
    return p


def blue_hill(low=False):
    """The Meghalaya hills: three ridges, each paler, 24 m that repeat (z from -12 to 12, x from -22 to 0)."""
    p = Plant("blue_hill", low); n = 5 if low else 8
    for L, (x, h, c) in enumerate(((-2, 11, (.42, .58, .62)), (-11, 18, (.54, .69, .77)), (-20, 25, (.69, .81, .89)))):
        f = lambda t: h * (.72 + .16 * math.sin(6.2832 * t + L * 1.7) + .10 * math.sin(6.2832 * 2 * t + L) + (.05 * math.sin(6.2832 * 3 * t + 2 * L)))
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n; y0, y1 = -12 + 24 * t0, -12 + 24 * t1; q = [(x + 2, y0, 0), (x + 2, y1, 0), (x, y1, f(t1)), (x, y0, f(t0))]; p.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [mix(c, (.86, .93, .96), .45)] * 2 + [c] * 2, 0, V((1, 0, .8)))
    return p


# -- Sundarbans --------------------------------------------------------------

def sundari(low=False):
    """Straight and dark, narrow crown, plank roots."""
    p = Plant("sundari", low); T = (.66, .60, .58); p.tube([(0, 0, -.1), (.05, 0, 2.6), (-.04, 0, 5.2), (0, 0, 7.6)], [.22, .16, .13, .08], n=6, tint=T)
    for i in range(4 if low else 5): a = i * 1.2566; o = V((math.cos(a), math.sin(a), 0)); p.face([o * .10, o * .75, o * .12 + UP * .95], [(0, 0), (.4, 0), (0, .5)], "bark", T, 0, V((-o.y, o.x, .3)))
    p.crown([((0, 0, 8.6), (1.05, 1.05, 1.35)), ((.55, .2, 7.1), (1.0, 1.0, .95)), ((-.5, -.25, 6.3), (.95, .95, .85))], "bush", (.40, .56, .42), (.76, .90, .58), 14, 1.40); return p


def keora(low=False):
    """Leans over the creek (+x), pale airy crown."""
    p = Plant("keora", low); T = (.92, .86, .78); p.tube([(0, 0, -.1), (.35, 0, 1.4), (1.0, 0, 2.8), (1.6, 0, 3.9)], [.24, .18, .14, .09], n=6, tint=T)
    p.crown([((1.8, 0, 4.7), (1.35, 1.3, .85)), ((2.9, .5, 4.1), (1.15, 1.1, .68)), ((.7, -.7, 4.2), (1.15, 1.1, .68)), ((1.6, 1.1, 4.0), (1.0, 1.0, .62))], "jack", (.62, .76, .56), (1, 1, .84), 14, 1.25, .45, core=.74); return p


def golpata(low=False):
    """Nipa palm: great leaves straight out of the mud."""
    p = Plant("golpata", low); n = 7 if low else 10
    for i in range(n): r = i / n; p.strip((0, 0, -.05), i * 2.39996, 1.42 - .50 * r, 3.3 - .7 * r, .95, "coconut", mix((.86, 1, .72), (.62, .80, .54), r), 5, 1.15 + .4 * r, .22, .8)
    return p


def garan(low=False): return _bush("garan", low, None, (.44, .60, .42), (.84, .96, .62), big=1.7)


def roots(low=False):
    """Breathing roots, a handful of pegs in the mud."""
    p = Plant("roots", low)
    for i in range(9 if low else 16): a = i * 2.39996; r = .95 * math.sqrt((i + .3) / 16); h = .16 + .16 * ((i * .618) % 1); p.tube([(math.cos(a) * r, math.sin(a) * r, -.03), (math.cos(a) * r + .02, math.sin(a) * r, h)], [.040, .012], "bark", (.62, .52, .44), 4 if low else 4, 0, 0)
    return p


# -- Cox's Bazar -------------------------------------------------------------

def jhau(low=False):
    """Casuarina: a tall feathery cone, soft against the sky."""
    p = Plant("jhau", low); p.tube([(0, 0, -.1), (.08, 0, 3.0), (0, 0, 6.4), (.05, 0, 9.4)], [.20, .14, .09, .03], n=6, tint=(.86, .78, .70))
    p.crown([((0, 0, 3.2), (1.25, 1.25, 1.35)), ((.25, .1, 5.2), (1.10, 1.10, 1.35)), ((-.10, -.1, 7.1), (.85, .85, 1.25)), ((.06, 0, 8.8), (.50, .50, 1.05))], "bamboo", (.46, .60, .50), (.80, .92, .70), 15, 1.55, .5, core=.62, core_tint=(.36, .52, .38)); return p


def pandan(low=False):
    """Keya on the dune: stiff swords in a round head."""
    p = Plant("pandan", low); p.tube([(0, 0, -.05), (.05, 0, .8)], [.10, .08], "palmbark", (.9, .9, .9), 5)
    for i in range(12 if low else 20): z = 1 - 1.35 * (i + .5) / 20; a = i * 2.39996; q = math.sqrt(max(0, 1 - z * z)); d = V((math.cos(a) * q, math.sin(a) * q, z)); s = d.cross(UP).normalized() * .05 if abs(d.z) < .98 else V((.05, 0, 0)); b = V((.05, 0, .85)); m = b + d * .62; t = b + d * 1.15 - UP * .22; g = mix((.60, .76, .50), (.96, 1, .74), .5 + .5 * z); p.face([b - s, b + s, m + s, m - s], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [mul((.34, .52, .24), .8)] * 2 + [mul((.50, .70, .32), 1)] * 2, [0, 0, .2, .2], d + UP * .6); p.face([m - s, m + s, t], [(.2, .2), (.8, .2), (.5, .8)], "white", [(.50, .70, .32)] * 2 + [(.74, .88, .48)], [.2, .2, .5], d + UP * .6)
    return p


def forest_hill(low=False):
    """A wooded hill for the horizon, 40 x 30 x 13 m."""
    p = Plant("forest_hill", low); _dome(p, 20, 15, 11.5, 4 if low else 6, 10 if low else 14, lambda t, j: mul((.62, .82, .52), .78 + .24 * t + .10 * math.sin(j * 2.1)))
    for i in range(16 if low else 34): t = .03 + .90 * ((i * .381966 * 7) % 1); a = i * 1.17 + p.rd.uniform(-.3, .3); k = (1 - t) ** .8; c = V((20 * math.cos(a) * k, 15 * math.sin(a) * k, 11.5 * (1 - (1 - t) ** 2.1) + .6)); o = V((c.x / 20, c.y / 15, .5)); p.card(c, o, 5.4, "bush" if i % 3 else "jack", mul((.72, .90, .60), .78 + .3 * p.rd.random()), .04, o + UP * .5)
    return p


# -- village roads -------------------------------------------------------------

def lily_pad(low=False):
    """One pad."""
    p = Plant("lily_pad", low); p.face([(-.5, -.5, .012), (.5, -.5, .012), (.5, .5, .012), (-.5, .5, .012)], [(0, 0), (1, 0), (1, 1), (0, 1)], "lily", W1, .02, UP); return p


def mustard(low=False):
    """Rows of mustard in flower: a yellow field."""
    p = rice_field(low, "rice_gold", "mustard"); p.col = [[(min(1, c[0] * 1.0), min(1, c[1] * .98), c[2] * .30, c[3]) for c in cs] for cs in p.col]; return p


ALL = [mango, jackfruit, krishnachura, tree_round, tree_tall, coconut, coconut_b, taal, banana, bamboo, bush, bush_hibiscus, bush_pink, taro, fern, grass_a, grass_b, flower_red, flower_yellow, flower_purple, flower_pink, reed, kash, lily, rice_a, rice_b, treeline, rock_a, rock_b, rock_c,
       tea_terrace_a, tea_terrace_b, tea_hill, shade_tree, guava_tree, guava_bed, hyacinth, hijol, kanda, blue_hill, sundari, keora, golpata, garan, roots, jhau, pandan, forest_hill, lily_pad, mustard, vine, hedge]
