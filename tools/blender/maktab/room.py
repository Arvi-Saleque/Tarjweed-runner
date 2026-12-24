"""The maktab: one room, one mesh, one picture (T_Maktab.png) and one light map, drawn at once.

  blender -b --python tools/blender/maktab/room.py -- [lesson] [export] [light] [spp=600] [render=<folder>]

Built with the village workshop (village/kit.py). The furniture comes from downloaded models (PROPS,
credited in CREDITS.md); Cycles then works out how the morning sun falls through the windows and
bakes it; light.py makes L_Maktab.png of that (light: half value = 1.0). Blender: x right, y back, z up; the children's
camera looks towards +y. Units are those of the learning stages (a grown-up is about 2.6 high).

Vertex alpha: 1 = still and lit by the light map; .30 to .95 = cloth that sways (less = looser);
0 = shines by itself (glass, sky light)."""
import json, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "village"))
import bpy, bmesh
from mathutils import Matrix, Vector as V
import kit as K
from kit import mul, mix, rect, arch

ROOT = K.ROOT; OUT = os.path.join(ROOT, "assets", "premium", "maktab"); WORK = os.path.join(ROOT, "art_source", "maktab", "work"); SRC = os.path.join(ROOT, "art_source", "maktab", "downloads", "poly_pizza")
K.ATLAS = json.load(open(os.path.join(HERE, "atlas.json")))
PX = {"wood": 64, "white": 16, "field": 256, "cborder": 64, "saf": 192, "dado": 128, "frieze": 64, "glass": 96, "carve": 48, "plaster": 48, "books": 48}
um = lambda strip, h: h * 1024.0 / PX[strip]      # no stretching when the strip is h high

WALL = (1.0, .965, .885); WHITE = (1, .985, .95); WALNUT = (.62, .38, .22); OAK = (.86, .62, .38); FLOOR = (.80, .56, .35); BOARD = (.075, .27, .20); EMERALD = (.10, .46, .36); TEAL = (.20, .60, .58); GOLD = (.95, .74, .32); BRASS = (.90, .66, .28); CORAL = (.86, .40, .32)
W, BACK, FRONT, H = 9.6, 7.0, -11.0, 7.7
WINDOWS = dict(back=(-6.0, 6.0), side=(4.7, 1.3, -2.1, -5.5)); SILL, WIN_W, WIN_H = 2.15, 2.2, 3.95

# Who sits where: (x, y, turn in degrees: 0 looks at the camera, size). The same places stand in scripts/learning/stage/maktab_stage.gd.
SIZE = 1.7
SEATS = {"imam": (5.5, 4.4, -24, 1.36), "left_a": (-6.7, 4.5, 72, 1), "left_b": (-6.9, 2.4, 80, 1), "right_a": (7.9, 2.5, -78, 1), "right_b": (3.9, 1.9, -58, 1), "hero": (6.5, -.2, -36, 1)}
LESSON = "lesson" in sys.argv   # the hall as a mission begins: only the imam and the child, near, on both sides of the letter cards
if LESSON: SEATS = {"imam": (-3.85, -2.7, 40, 1.36), "hero": (4.15, -2.8, -40, 1.22)}
NAME = "maktab_lesson" if LESSON else "maktab_room"
AHEAD, HIGH = .335, .165       # the open book: in front of the hips, over the carpet (times SIZE)


class Room(K.Model):
    def __init__(self, name): super().__init__(name); self.alpha = {}; self.finer = {}

    def mark(self, start, fn):
        for i in range(start, len(self.f)): self.alpha[i] = [fn(self.v[k]) for k in self.f[i]]

    def fine(self, start, k):
        """How much of the light map these faces get, against the others."""
        for i in range(start, len(self.f)): self.finer[i] = k

    def prop(self, name, loc, size, rot=0.0, paint=None, ratio=1.0, axis=2, rx=0.0):
        """A downloaded model in its own colours (flat faces, from its picture or its materials). size: its extent along `axis`; paint(colour, place 0..1): another colour."""
        before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, name + ".glb")); new = [o for o in bpy.data.objects if o not in before]; bm = bmesh.new(); lay = bm.faces.layers.float_vector.new("c")
        for o in new:
            if o.type != 'MESH': continue
            me = o.data; me.calc_loop_triangles(); uv = me.uv_layers.active; vs = [bm.verts.new(o.matrix_world @ v.co) for v in me.vertices]
            pics = [picture(m) for m in me.materials] or [((.8,) * 3, None)]
            for p in me.polygons:
                base, img = pics[min(p.material_index, len(pics) - 1)]; col = base
                if img and uv: u = sum((uv.data[i].uv for i in p.loop_indices), V((0, 0))) / len(p.loop_indices); w, h, px = img; j = (int(u.y % 1 * h) * w + int(u.x % 1 * w)) * 4; col = tuple(px[j:j + 3])
                try: f = bm.faces.new([vs[i] for i in p.vertices]); f[lay] = col
                except ValueError: pass
        for o in new: bpy.data.objects.remove(o, do_unlink=True)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5 * max(1, max(abs(c) for v in bm.verts for c in v.co)))
        if ratio < 1:
            me = bpy.data.meshes.new("d"); bm.to_mesh(me); ob = bpy.data.objects.new("d", me); bpy.context.scene.collection.objects.link(ob); md = ob.modifiers.new("d", 'DECIMATE'); md.ratio = ratio
            ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); bm.free(); bm = bmesh.new(); bm.from_mesh(ev.to_mesh()); lay = bm.faces.layers.float_vector.get("c"); bpy.data.objects.remove(ob, do_unlink=True)
        co = [v.co for v in bm.verts]; lo = V(map(min, zip(*co))); hi = V(map(max, zip(*co))); k = size / (hi - lo)[axis]; base = V(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)); M = Matrix.Translation(loc) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Rotation(rx, 4, 'X')
        for f in bm.faces:
            c = f.calc_center_median(); q = tuple((c[i] - lo[i]) / max(1e-6, (hi - lo)[i]) for i in range(3)); col = tuple(f[lay]) if lay else (.8,) * 3; col = paint(col, q) if paint else col
            self.face([M @ ((v.co - base) * k) for v in f.verts], [(.5, .5)] * len(f.verts), "white", col, f.smooth)
        bm.free()

    def object(self, sharp=40):
        me = bpy.data.meshes.new(self.name); me.from_pydata([tuple(v) for v in self.v], [], self.f); uv = me.uv_layers.new(name="UVMap"); ca = me.color_attributes.new("Color", 'FLOAT_COLOR', 'CORNER'); fine = me.attributes.new("fine", 'FLOAT', 'FACE'); i = 0
        for k, (p, us, cs, sm) in enumerate(zip(me.polygons, self.uv, self.col, self.smooth)):
            p.use_smooth = sm; al = self.alpha.get(k); fine.data[k].value = self.finer.get(k, 1.0)
            for n, (u, c) in enumerate(zip(us, cs)): uv.data[i].uv = u; ca.data[i].color = (*c, al[n] if al else 1.0); i += 1
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-4); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-5); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free(); me.set_sharp_from_angle(angle=math.radians(sharp))
        ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob); me.materials.append(material()); return ob


PICS = {}


def picture(m):
    """(colour, (w, h, pixels) or None) of a downloaded material."""
    if m.name in PICS and PICS[m.name][2] == m.name_full: return PICS[m.name][:2]
    b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None) if m.use_nodes else None; col = tuple(b.inputs[0].default_value[:3]) if b else (.8,) * 3; col = tuple(max(0, c) ** (1 / 2.2) for c in col); im = next((n.image for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image), None) if m.use_nodes else None
    return col, ((im.size[0], im.size[1], im.pixels[:]) if im and im.size[0] else None)


def material():
    """The look in Blender: the picture times the vertex colour (what shines by itself is brighter)."""
    m = bpy.data.materials.get("Maktab")
    if m: return m
    m = bpy.data.materials.new("Maktab"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .8; b.inputs["Specular IOR Level"].default_value = .15
    im = t.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(OUT, "T_Maktab.png"), check_existing=True); col = t.nodes.new("ShaderNodeVertexColor"); col.layer_name = "Color"; g = t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value = 2.2
    mx = t.nodes.new("ShaderNodeMix"); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1.0; t.links.new(col.outputs[0], g.inputs[0]); t.links.new(im.outputs[0], mx.inputs[6]); t.links.new(g.outputs[0], mx.inputs[7]); t.links.new(mx.outputs[2], b.inputs["Base Color"])
    lt = t.nodes.new("ShaderNodeMath"); lt.operation = 'LESS_THAN'; lt.inputs[1].default_value = .15; t.links.new(col.outputs[1], lt.inputs[0]); em = t.nodes.new("ShaderNodeMath"); em.operation = 'MULTIPLY'; em.inputs[1].default_value = 1.6; t.links.new(lt.outputs[0], em.inputs[0]); t.links.new(mx.outputs[2], b.inputs["Emission Color"]); t.links.new(em.outputs[0], b.inputs["Emission Strength"]); return m


# -- the room ----------------------------------------------------------------

SIDES = {"back": ((-W, BACK), (W, BACK)), "left": ((-W, FRONT), (-W, BACK)), "right": ((W, BACK), (W, FRONT))}   # their inner side is on the right of a -> b


def place(side):
    a, b = SIDES[side]; o = V((*a, 0)); d = (V((*b, 0)) - o); L = d.length; d.normalize(); return a, b, o, d, V((0, 0, 1)), d.cross(V((0, 0, 1))), L


def loops(side):
    """Middles of its windows, measured along the wall."""
    if side == "back": return [x + W for x in WINDOWS["back"]]
    return [y - FRONT for y in WINDOWS["side"]] if side == "left" else [BACK - y for y in WINDOWS["side"]]


def ogee(x, w, z0, h, n=9): return arch(x, w, z0, h, n, .035)


def wall(m, side):
    a, b, o, d, up, out, L = place(side); mids = loops(side); holes = [ogee(x, WIN_W, SILL, WIN_H) for x in mids]; low = 1.42
    m.panel(o, d, up, [(0, low), (L, low), (L, H), (0, H)], holes, "white", WALL, 6.0, None, (WALL, WHITE))
    m.panel(o + out * .03, d, up, [(0, .30), (L, .30), (L, low), (0, low)], [], "dado", WHITE, um("dado", 1.12))
    rail(m, side, .16, .32, .09, "wood", WALNUT); rail(m, side, low + .05, .14, .10, "carve", (1.05, 1, .95)); rail(m, side, H - .42, .62, .05, "frieze", WHITE); rail(m, side, H - .06, .12, .14, "wood", WALNUT)
    for x in mids: window(m, side, x)


def rail(m, side, z, high, deep, strip, tint):
    """A band along the wall, its middle at height z."""
    a, b, o, d, up, out, L = place(side); u = um(strip, high); z0, z1 = z - high / 2, z + high / 2; s = len(m.f)
    m.face([o + out * deep + up * z0, o + d * L + out * deep + up * z0, o + d * L + out * deep + up * z1, o + out * deep + up * z1], [(0, 0), (L / u, 0), (L / u, 1), (0, 1)], strip, tint)
    for zz, flip in ((z1, False), (z0, True)):
        q = [o + out * deep + up * zz, o + d * L + out * deep + up * zz, o + d * L + up * zz, o + up * zz]; m.face(q[::-1] if flip else q, [(0, .4), (1, .4), (1, .6), (0, .6)], "wood" if strip in ("wood", "carve") else "white", mul(WALNUT, .9) if strip in ("wood", "carve") else GOLD)
    m.fine(s, .45)


def window(m, side, x):
    a, b, o, d, up, out, L = place(side); lp = ogee(x, WIN_W, SILL, WIN_H); deep = .55; P = lambda p, k: o + d * p[0] + up * p[1] + out * k
    m.frame(a, b, lp, .20, .10, WHITE, "white"); m.frame(a, b, ogee(x, WIN_W + .40, SILL, WIN_H + .24), .07, .13, mix(GOLD, WHITE, .15), "white")
    h = lp if K.area(lp) < 0 else lp[::-1]
    for p, q in zip(h, h[1:] + h[:1]):   # the thickness of the wall
        f = [P(q, 0), P(p, 0), P(p, -deep), P(q, -deep)]; m.face(f, [(0, 0), (.1, 0), (.1, 1), (0, 1)], "white", WHITE)
    # below the spring two lights with a wooden bar, above it the coloured glass
    r = WIN_W / 2; spring = SILL + WIN_H - r * 1.18; top = [p for p in lp if p[1] >= spring - 1e-3]; bar = lambda p, q, w=.10, k=-.36: beam(m, P(p, k), P(q, k), w, out)
    s = len(m.f); u = um("glass", 1.30); m.panel(o - out * .38, d, up, top, [], "glass", (1, 1, 1), u, None); m.mark(s, lambda v: 0.0)
    bar((x - r, spring), (x + r, spring), .15); bar((x, SILL), (x, spring), .10); bar((x - r, SILL + 1.05), (x + r, SILL + 1.05), .06); bar((x, spring), (x, SILL + WIN_H - .05), .07)
    for t in (-1, 1): bar((x, spring), (x + t * r * .70, spring + r * .74), .06); bar((x + t * (r - .05), SILL), (x + t * (r - .05), spring), .10)
    c = P((x, SILL - .03), .07); m.box(c, (WIN_W + .60, .36, .11), "wood", OAK, .02, math.atan2(d.y, d.x))


def beam(m, p, q, w, out, tint=OAK):
    """A flat bar between two points, seen from the room and from its edges."""
    t = (q - p).normalized(); s = t.cross(out) * w / 2; L = (q - p).length; n = out * w * .5
    m.face([p - s + n, p + s + n, q + s + n, q - s + n] if (2 * s).cross(q - p).dot(out) > 0 else [p + s + n, p - s + n, q - s + n, q + s + n], [(0, 0), (0, 1), (L / 2, 1), (L / 2, 0)], "wood", tint)
    for k in (-1, 1): e = [p + s * k + n, q + s * k + n, q + s * k - n, p + s * k - n]; nn = (e[1] - e[0]).cross(e[3] - e[0]); m.face(e if nn.dot(s * k) > 0 else e[::-1], [(0, 0), (L / 2, 0), (L / 2, 1), (0, 1)], "wood", mul(tint, .82))


def pilaster(m, side, x):
    a, b, o, d, up, out, L = place(side); rot = math.atan2(d.y, d.x); c = lambda z: o + d * x + out * .06 + up * z
    m.box(c(H / 2 + .35), (.42, .22, H - 1.5), "white", WHITE, .03, rot, along='z'); m.box(c(H - .92), (.60, .34, .20), "white", WHITE, .04, rot); m.box(c(H - .76), (.70, .42, .12), "white", GOLD, .02, rot); m.box(c(.85), (.56, .32, 1.25), "carve", (1.05, 1, .95), .03, rot, um("carve", .56), along='z'); m.box(c(1.52), (.62, .38, .14), "white", GOLD, .02, rot)


def flat(m, x0, y0, x1, y1, z, strip, tint, u_m, v_m=None, turn=False):
    """A level piece of floor or cloth; turn: the strip runs along y."""
    o = V((0, 0, z)); ux, uy = (V((0, 1, 0)), V((-1, 0, 0))) if turn else (V((1, 0, 0)), V((0, 1, 0))); r = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    if turn: r = [(y, -x) for x, y in r]
    if v_m:   # rows counted from the edge
        v0 = min(p[1] for p in r); o = o + uy * v0; r = [(p[0], p[1] - v0) for p in r]
    m.panel(o, ux, uy, r, [], strip, tint, u_m, v_m)


def carpet(m, x0, y0, x1, y1, z, strip, row, edge=.42, turn=False, tint=WHITE):
    """Pattern with a border all round (mitred), a little thick."""
    e = edge; flat(m, x0 + e, y0 + e, x1 - e, y1 - e, z, strip, tint, um(strip, row), row, turn); u = um("cborder", e); c = [V((x0, y0, z)), V((x1, y0, z)), V((x1, y1, z)), V((x0, y1, z))]; i = [V((x0 + e, y0 + e, z)), V((x1 - e, y0 + e, z)), V((x1 - e, y1 - e, z)), V((x0 + e, y1 - e, z))]
    for k in range(4):
        h = V((0, 0, .0006 * (k % 2))); p, q, s, t = c[k] + h, c[(k + 1) % 4] + h, i[(k + 1) % 4] + h, i[k] + h; L = (q - p).length; m.face([p, q, s, t], [(0, 0), (L / u, 0), ((L - e) / u, 1), (e / u, 1)], "cborder", tint); dn = V((0, 0, -z)); m.face([p + dn, q + dn, q, p], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", (.30, .16, .14))


def rehal(m, x, y, z, rot, s):
    """The folding stand of two crossed boards, cut in arches, with an open book. s: size of its reader."""
    m.push((x, y, z), rot, s); w, L = .165, .192; foot = [(w, 0), (w, L - .03), (w - .035, L), (.045, L - .012), (0, L + .012), (-.045, L - .012), (-w + .035, L), (-w, L - .03), (-w, 0), (-w + .045, 0), (-w + .055, .050), (-.06, .078), (0, .090), (.06, .078), (w - .055, .050), (w - .045, 0)]
    for t in (1, -1):
        lean = math.radians(50); uy = V((0, t * math.cos(lean), math.sin(lean))); o = V((0, -t * .088, 0)); n = V((1, 0, 0)).cross(uy); th = n * .007
        m.panel(o + th, V((1, 0, 0)), uy, foot, [], "carve", (1.12, 1.02, .92), um("carve", .10), .10); m.panel(o - th, V((-1, 0, 0)), uy, [(-p[0], p[1]) for p in foot][::-1], [], "wood", OAK, 1.0, None)
        for p, q in zip(foot, foot[1:] + foot[:1]): a, b = o + V((1, 0, 0)) * p[0] + uy * p[1], o + V((1, 0, 0)) * q[0] + uy * q[1]; m.face([a + th, a - th, b - th, b + th], [(0, .4), (0, .6), (.1, .6), (.1, .4)], "wood", mul(OAK, .85))
    m.piece(os.path.join(SRC, "JO0bV6osMQ.glb"), {"Beige": ("white", (1, .985, .92)), "Gold": ("white", GOLD), "": ("white", (.10, .42, .33))}, (0, 0, HIGH - .012), .335); m.pop()


def seat_front(name, k=1.0):
    x, y, turn, size = SEATS[name]; a = math.radians(turn); s = SIZE * size; return x + math.sin(a) * AHEAD * s * k, y - math.cos(a) * AHEAD * s * k, a, s


def bookcase(m, x, y, rot=0.0):
    looks = {"DarkWood": ("wood", WALNUT), "Wood1": ("wood", mul(OAK, .9)), "Wood2": ("wood", mul(OAK, .8)), "Metal": ("white", BRASS), "Pages": ("white", (.97, .94, .84)), "Cover1": ("white", (.16, .52, .42)), "Cover2": ("white", (.84, .36, .28)), "Cover3": ("white", (.22, .46, .70)), "Cover4": ("white", (.93, .70, .28)), "Cover5": ("white", (.52, .34, .60)), "Cover6": ("white", (.20, .62, .60)), "": ("wood", WALNUT)}
    m.piece(os.path.join(SRC, "tACDGJ4CGW.glb"), looks, (x, y, 0), 4.35, rot, .22)


def curtains(m, side, x):
    """Two light curtains on a brass rod, tied back so that the window stays free."""
    a, b, o, d, up, out, L = place(side); s, v0 = len(m.f), len(m.v); c = o + d * x + out * .27; wide = WIN_W + 1.10; top, foot = SILL + WIN_H + .12, SILL - .55
    m.piece(os.path.join(SRC, "kkeII96j9N.glb"), {"Metal": ("white", BRASS), "": ("white", (1.0, .97, .90))}, (c.x, c.y, foot), (wide, .24, top - foot), math.atan2(d.y, d.x))
    for f in range(s, len(m.f)):
        if m.col[f][0][2] < .5: continue          # the rod stays
        for i in m.f[f]:
            v = m.v[i]; t = (v - c).dot(d); g = 1 if t > 0 else -1; z = (v.z - foot) / (top - foot); full = .40 if z > .97 else .40 - .23 * math.sin(math.pi * min(1, (1 - z) / 1.16)) ** 1.5
            edge = wide / 2; near = (edge - abs(t)) / (edge * .74); m.v[i] = v + d * (g * (edge - near * full * 1.35) - t)
    m.mark(s, lambda v: 1.0 if v.z > top - .5 else .95 - .55 * min(1, (top - v.z) / 4.4)); m.fine(s, .7)


def room():
    m = Room(NAME)
    # floor, carpets
    for k, (x0, y0, x1, y1) in enumerate(((-W, 5.5, W, BACK), (-W, FRONT, -8.7, 5.5), (-5.4, FRONT, -5.0, 5.5), (5.0, FRONT, 5.4, 5.5), (8.7, FRONT, W, 5.5))): flat(m, x0, y0, x1, y1, .0006 * (k > 0), "wood", FLOOR, 5.0, .80)   # only where no carpet lies
    m.fine(0, 1.2); s = len(m.f)
    carpet(m, -5.05, -10.2, 5.05, 5.6, .045, "field", 2.5, .55); carpet(m, -8.75, -10.2, -5.35, 5.9, .045, "saf", 2.5, .45, True); carpet(m, 5.35, -10.2, 8.75, 5.9, .045, "saf", 2.5, .45, True); m.fine(s, 1.7)
    for side in SIDES: wall(m, side)
    for x in (-4.15, 4.15): pilaster(m, "back", x + W)
    for y in (3.0, -.4, -3.8): pilaster(m, "left", y - FRONT); pilaster(m, "right", BACK - y)
    # ceiling: cream between walnut beams
    m.panel((-W, BACK, H), (1, 0, 0), (0, -1, 0), [(0, 0), (2 * W, 0), (2 * W, BACK - FRONT), (0, BACK - FRONT)], [], "white", WHITE, 6.0); m.fine(len(m.f) - 1, .6); s = len(m.f)
    for k in range(7): m.box((0, BACK - 1.3 - 2.6 * k, H - .13), (2 * W, .30, .30), "wood", mul(WALNUT, 1.08), .03, u_m=4.0)
    for x in (-4.8, 4.8): m.box((x, (BACK + FRONT) / 2, H - .10), (.26, BACK - FRONT, .22), "wood", mul(WALNUT, 1.0), .02, u_m=4.0)
    m.fine(s, .4)
    # the green board under a big arch, chalk ledge, frame of carved wood
    a, b, o, d, up, out, L = place("back"); low_arch = lambda w, rise: [(x, z if z <= 4.95 else 4.95 + (z - 4.95) * rise / (w / 2 * 1.18)) for x, z in ogee(W, w, 1.42, 3.53 + w / 2 * 1.18, 14)]; big = low_arch(7.1, 1.75); m.panel(o + out * .06, d, up, big, [rect(W, 6.1, 2.35, 3.5)], "white", WHITE, 6.0, None, ((.62, .84, .76), (.80, .93, .86))); m.frame(a, b, big, .24, .16, WHITE, "white"); m.frame(a, b, low_arch(7.56, 1.95), .09, .20, GOLD, "white")
    s = len(m.f); m.panel(o + out * .08, d, up, rect(W, 6.1, 2.35, 3.5), [], "white", BOARD, 3.0); m.fine(s, 1.2); m.frame(a, b, rect(W, 6.1, 2.35, 3.5), .20, .17, (1.1, 1, .92), "carve", True); m.box((0, BACK - .24, 2.12), (6.5, .30, .10), "wood", OAK, .02)
    for x, c in ((-2.4, WHITE), (-2.1, (1, .86, .5)), (-1.85, (.72, .90, .98))): m.pole((x, BACK - .28, 2.20), (x + .20, BACK - .27, 2.20), .028, strip="white", tint=c, n=6)
    m.box((2.2, BACK - .26, 2.24), (.42, .16, .12), "wood", OAK, .02); m.box((2.2, BACK - .26, 2.18), (.42, .16, .05), "white", (.93, .90, .84))
    # furniture
    s = len(m.f)
    bookcase(m, -8.42, BACK - .46); bookcase(m, 8.42, BACK - .46)
    for x in (-6.0, 6.0):   # a low chest under each window
        z = .92; m.box((x, BACK - .42, z / 2), (2.7, .66, z), "wood", OAK, .03, u_m=3.0); m.box((x, BACK - .42, z + .04), (2.86, .78, .09), "wood", WALNUT, .02)
        for t in (-.67, .67): m.box((x + t, BACK - .765, z / 2 + .02), (1.16, .03, .62), "carve", (1.1, 1, .92), 0, u_m=um("carve", .62), along='x')
    m.prop("Y4Dof9b2p5", (-6.6, BACK - .42, .97), .95, .5); m.prop("1WggoIFq8tx", (-5.35, BACK - .42, .97), .42, .3, pretty)
    m.prop("dxt7dETAy9", (5.5, BACK - .42, .97), .62, 0, pretty); m.prop("4jSgnM5WWk", (6.75, BACK - .45, .97), .58, .4, None, .5)
    m.prop("FfvhIuFaLu", (-4.55, BACK - .55, .02), 1.25, .7, lambda c, q: (.80, .47, .31) if q[2] < .78 else (.70, .38, .25), .8)
    for x, y, s_ in ((4.60, BACK - .62, 1.65), (-9.0, 2.95, 1.75), (9.0, 3.0, 1.75)): m.prop("GJ3Bm5FDE4", (x, y, .04), s_, x, lambda c, q: (.82, .45, .30) if q[2] < .42 and c[1] < c[0] else (.30 + .16 * q[2], .60 + .10 * q[2], .30))
    m.fine(s, .7)
    # the imam's cushion, his desk with pencils
    x, y, turn, k = SEATS["imam"]; cushion(m, x, y + .05, .03, 1.75, math.radians(turn), EMERALD, GOLD)
    for n in SEATS:
        x, y, a, s_ = seat_front(n); rehal(m, x, y, .05, a, s_)
        if n not in ("imam",): px, py, _, _ = SEATS[n]; cushion(m, px, py, .035, 1.22, a, {"l": TEAL, "r": CORAL, "h": GOLD}[n[0]], WHITE, .10)
    for side in SIDES:
        for x in loops(side)[:2 if side == "left" else 9]: curtains(m, side, x)
    if not LESSON: perch(m, -6.55, -1.2, .05)   # Doel's place: never on a book (a lesson has her on the carpet)
    else:
        for x in (-7.1, 7.1): m.prop("GJ3Bm5FDE4", (x, -.2, .04), 1.9, x, lambda c, q: (.82, .45, .30) if q[2] < .42 and c[1] < c[0] else (.30 + .16 * q[2], .60 + .10 * q[2], .30))
    # brass lanterns between the beams
    for x in (-4.15, 4.15): lantern(m, x, BACK - .75, H - 1.25, 1.0)
    return m


def pretty(c, q):
    """Downloaded books in the room's colours."""
    r, g, b = c
    if min(c) > .62: return (.98, .95, .86)
    return (.84, .36, .28) if r > max(g, b) * 1.15 else (.16, .52, .42) if g > b else (.22, .46, .70) if b > r * 1.1 else (.93, .70, .28)


def cushion(m, x, y, z, wide, rot, tint, edge, high=.15):
    """A round seat with a piped edge."""
    m.push((x, y, z), rot, 1)
    m.lathe((0, 0, 0), [(wide * .47, 0), (wide * .52, high * .30), (wide * .52, high * .62), (wide * .46, high * .92), (wide * .25, high), (0, high * 1.02)], 18, "white", [mul(tint, .8), edge, tint, mix(tint, (1, 1, 1), .10), mix(tint, (1, 1, 1), .16), tint]); m.pop()


def perch(m, x, y, z):
    """A turned wooden stand with a round bar on top, .74 high."""
    m.lathe((x, y, z), [(.34, 0), (.36, .04), (.33, .09), (.14, .13), (.07, .20), (.055, .34), (.085, .40), (.055, .46), (.050, .64), (.09, .68), (.07, .72), (0, .73)], 14, "wood", OAK); m.pole((x - .42, y - .10, z + .70), (x + .42, y + .10, z + .70), .055, tint=WALNUT, n=9)
    for t in (-1, 1): m.lathe((x + .43 * t, y + .10 * t, z + .615), [(0, 0), (.06, .025), (.085, .085), (.06, .145), (0, .17)], 9, "white", GOLD)


def lantern(m, x, y, z, s):
    m.pole((x, y, z + .62 * s), (x, y, H - .25), .018, strip="white", tint=BRASS, n=5, caps=False); st = len(m.f)
    m.lathe((x, y, z), [(.10 * s, .10 * s), (.20 * s, .30 * s), (.12 * s, .50 * s)], 8, "glass", WHITE, u_rep=.25); m.mark(st, lambda v: 0.0)
    m.lathe((x, y, z), [(0, 0), (.05 * s, .03 * s), (.13 * s, .07 * s), (.11 * s, .11 * s)], 8, "white", BRASS); m.lathe((x, y, z), [(.14 * s, .48 * s), (.13 * s, .53 * s), (.05 * s, .62 * s), (0, .68 * s)], 8, "white", BRASS)


def fan():
    """The ceiling fan: turned by the game, so a model of its own, lit from below."""
    m = Room("maktab_fan"); m.prop("evjKlG1pgr-", (0, 0, 0), 1.0, 0, lambda c, q: BRASS if math.hypot(q[0] - .5, q[1] - .55) < .13 else mix(WALNUT, OAK, .55), .8); return m


def page():
    """One leaf of the open book, bent a little; it hangs on its left edge (x = 0) and is turned by the game."""
    m = Room("maktab_page"); n = 5; w, h = .150, .235; p = [(w * i / n, .022 * math.sin(math.pi * i / n * .9)) for i in range(n + 1)]
    for (x0, z0), (x1, z1) in zip(p, p[1:]):
        f = [(x0, -h / 2, z0), (x1, -h / 2, z1), (x1, h / 2, z1), (x0, h / 2, z0)]; m.face(f, [(.5, .5)] * 4, "white", (1, .985, .92), True); m.face([(a, b, c - .001) for a, b, c in f[::-1]], [(.5, .5)] * 4, "white", (.96, .94, .87), True)
    return m


SUN = V((1, -.42, -.62))


def beams():
    """Sunlight in the air behind the left windows: thin sheets, bright at the window and gone at the carpet (vertex alpha)."""
    m = Room("maktab_beams"); r = WIN_W / 2 - .15
    for y in WINDOWS["side"][:3]:
        for k in range(5):
            o = -r + 2 * r * k / 4; top = SILL + WIN_H - .35 - 1.1 * (o / r) ** 2; a, b = V((-W + .1, y + o, SILL + .1)), V((-W + .1, y + o, top)); q = [a, b, b + SUN * (top / -SUN.z) * .92, a + SUN * (SILL / -SUN.z) * .92]; s = len(m.f)
            m.face(q, [(0, 0), (0, 1), (1, 1), (1, 0)], "white", (1, .88, .62)); m.alpha[s] = [.9, .9, 0, 0]
    return m


# -- light ---------------------------------------------------------------------

def unwrap(ob):
    """A second UV set for the light map: no overlaps, floors and board larger, small things smaller."""
    me = ob.data; me.uv_layers.new(name="Light"); me.uv_layers.active = me.uv_layers["Light"]; bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(72), island_margin=0, area_weight=0, correct_aspect=False, scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    bm = bmesh.new(); bm.from_mesh(me); uv = bm.loops.layers.uv["Light"]; fine = bm.faces.layers.float["fine"]
    for f in bm.faces:   # scaled about 0: islands stay whole, they are packed afterwards
        for l in f.loops: l[uv].uv *= f[fine]
    bm.to_mesh(me); bm.free(); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True, margin_method='FRACTION', margin=.0022, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')


def sunlight():
    """Morning sun from the left, blue sky, and what the open front of the hall lets in. Sitting people throw their shadow."""
    sc = bpy.context.scene; w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.72, .85, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 3.0
    l = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); l.data.energy = 36.0; l.data.color = (1, .84, .60); l.data.angle = math.radians(1.6); l.rotation_euler = SUN.to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(l)
    a = bpy.data.objects.new("fill", bpy.data.lights.new("fill", 'AREA')); a.data.energy = 420; a.data.color = (1, .95, .87); a.data.shape = 'RECTANGLE'; a.data.size, a.data.size_y = 15, 5; a.location = (0, FRONT + .5, 4.6); a.rotation_euler = (math.radians(82), 0, 0); sc.collection.objects.link(a)
    for s in (-1, 1):   # daylight in the windows (the sky is far too small a target)
        for y in WINDOWS["side"]: portal(sc, (s * (W + .75), y, SILL + 1.7), (0, -s * math.pi / 2, 0), 210 if s < 0 else 150)
    for x in WINDOWS["back"]: portal(sc, (x, BACK + .75, SILL + 1.7), (-math.pi / 2, 0, 0), 130)
    q = [(-W - .01, FRONT, 0), (W + .01, FRONT, 0), (W + .01, FRONT, H), (-W - .01, FRONT, H)]; me = bpy.data.meshes.new("front"); me.from_pydata(q, [], [(0, 1, 2, 3)]); sc.collection.objects.link(bpy.data.objects.new("front", me))
    roof = bpy.data.meshes.new("roof"); roof.from_pydata([(-W - 1, FRONT, H + .02), (W + 1, FRONT, H + .02), (W + 1, BACK + 1, H + .02), (-W - 1, BACK + 1, H + .02)], [], [(0, 1, 2, 3)]); sc.collection.objects.link(bpy.data.objects.new("roof", roof))
    for n, (x, y, turn, k) in SEATS.items():
        s = SIZE * k
        for at, r in (((0, 0, .10), (.27, .27, .10)), ((0, .02, .30), (.12, .10, .20)), ((0, -.06, .56), (.17, .17, .17))):
            a = math.radians(turn); bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, location=(x + math.sin(a) * -at[1] * s, y - math.cos(a) * -at[1] * s, at[2] * s + .10), scale=[c * s for c in r]); bpy.context.object.visible_camera = False   # only their shadow


def portal(sc, at, turn, power):
    o = bpy.data.objects.new("sky", bpy.data.lights.new("sky", 'AREA')); o.data.energy = power; o.data.color = (.86, .94, 1); o.data.shape = 'RECTANGLE'; o.data.size, o.data.size_y = WIN_H * .9, WIN_W * .9; o.location = at; o.rotation_euler = turn
    if abs(turn[0]) > .1: o.data.size, o.data.size_y = WIN_W * .9, WIN_H * .9
    sc.collection.objects.link(o)


def gpu(sc, spp):
    sc.render.engine = 'CYCLES'; sc.cycles.samples = spp; sc.cycles.max_bounces = 6; sc.cycles.diffuse_bounces = 5; sc.cycles.caustics_reflective = sc.cycles.caustics_refractive = False; sc.cycles.sample_clamp_indirect = 6
    p = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA"):
        try:
            p.compute_device_type = kind; p.get_devices(); on = [d for d in p.devices if d.type == kind]
            if on:
                for d in p.devices: d.use = d.type == kind
                sc.cycles.device = 'GPU'; print("GPU", kind, [d.name for d in on]); return
        except TypeError: pass


def bake(ob, spp, size=2048):
    import numpy as np
    sc = bpy.context.scene; gpu(sc, spp); m = material(); t = m.node_tree; im = bpy.data.images.new("L", size, size, float_buffer=True); n = t.nodes.new("ShaderNodeTexImage"); n.image = im; uv = t.nodes.new("ShaderNodeUVMap"); uv.uv_map = "Light"; t.links.new(uv.outputs[0], n.inputs[0]); t.nodes.active = n
    old = t.nodes["Image Texture"]; u0 = t.nodes.new("ShaderNodeUVMap"); u0.uv_map = "UVMap"; t.links.new(u0.outputs[0], old.inputs[0])
    for o in bpy.context.scene.objects: o.select_set(o == ob)
    bpy.context.view_layer.objects.active = ob; ob.data.uv_layers.active = ob.data.uv_layers["Light"]; ob.data.uv_layers["Light"].active_render = False; sc.render.bake.use_pass_direct = sc.render.bake.use_pass_indirect = True; sc.render.bake.use_pass_color = False; sc.render.bake.margin = 3; bpy.ops.object.bake(type='DIFFUSE', uv_layer="Light")
    a = np.array(im.pixels[:], np.float32).reshape(size, size, 4)[..., :3]; np.save(os.path.join(WORK, "light_lesson.npy" if LESSON else "light.npy"), a); t.nodes.remove(n)   # light.py makes the picture of it


def export(ob):
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob; ob.data.uv_layers["UVMap"].active_render = True
    if "fine" in ob.data.attributes: ob.data.attributes.remove(ob.data.attributes["fine"])
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, ob.name + ".glb"), export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)


def look(folder, name, at, to, lens_deg, spp=96, wide=(1600, 900)):
    sc = bpy.context.scene; gpu(sc, spp); sc.cycles.use_denoising = True; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y = wide
    c = bpy.data.objects.get("cam") or bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); c.name = "cam"
    if c.name not in sc.collection.objects: sc.collection.objects.link(c)
    sc.camera = c; c.location = at; c.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler(); c.data.sensor_fit = 'VERTICAL'; c.data.angle_y = math.radians(lens_deg); os.makedirs(folder, exist_ok=True); sc.render.filepath = os.path.join(folder, name + ".png"); bpy.ops.render.render(write_still=True)


def main():
    args = sys.argv[sys.argv.index("--") + 1:]; spp = int(next((a[4:] for a in args if a.startswith("spp=")), 600)); folder = next((a[7:] for a in args if a.startswith("render=")), None); os.makedirs(WORK, exist_ok=True); K.reset()
    if "export" in args and not LESSON:
        for part in (fan, page, beams): f = part().object(); print("PART", f.name, len(f.data.polygons)); f.data.uv_layers.new(name="Light"); export(f); bpy.data.objects.remove(f, do_unlink=True)
    r = room(); ob = r.object(); print("ROOM", len(ob.data.polygons), "tris", len(ob.data.vertices), "verts", flush=True); unwrap(ob); sunlight()
    if "light" in args: bake(ob, spp)
    if folder:
        for name, at, to, lens in (("front", (0, -9.6, 4.4), (0, 3.0, 3.6), 52), ("window_side", (5.6, -5.2, 3.6), (-7.5, 3.6, 2.6), 50), ("reading_corner", (1.2, -1.6, 2.6), (7.6, 5.0, 1.5), 48), ("board", (-4.6, -1.0, 3.4), (1.6, 7.0, 3.1), 50)): look(folder, name, at, to, lens, 160)
    if "export" in args: export(ob); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, NAME + ".blend"), compress=True)


main()
