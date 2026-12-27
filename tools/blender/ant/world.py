"""blender -b --python tools/blender/ant/world.py -- [land] [green] [far] [render=<folder>] [spp=200]
The ant's world (stage 1): a yard seen from the height of a grain of sugar. The light is worked out here
(Cycles) and stays in the pictures, so a phone draws it without lights or shadows.
  land   the earth with its path, the rut of a wheel, the ants' house and pebbles -> one mesh, T_Land
  green  blades of grass, clover, a fallen leaf, flowers, a mushroom -> light kept in the corners' colours
  far    the meadow behind, out of focus -> T_Far
  valley the second place: the valley of the ants (Quran 27:18, stage 1.4): sand and stones between hills, three
         ants' houses, no trace of people -> valley_land, valley_green, T_ValleyLand, T_ValleyFar, valley.json
Blender: x right, y back, z up, metres of the small world (an ant is 1 long, so 1 m = half a centimetre)."""
import json, math, os, random, sys
import bpy, bmesh
import numpy as np
from mathutils import Vector as V, Matrix as M, noise
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); OUT = os.path.join(ROOT, "assets", "premium", "ant"); WORK = os.path.join(ROOT, "art_source", "ant", "work")
VALLEY = "valley" in sys.argv; SUN = V((.60, -.40, -.70)); HOMES = [V(h) for h in (((4.6, 5.4), (-6.4, 6.6), (11.2, 2.4)) if VALLEY else ((6.6, 5.2),))]; HOME = HOMES[0]; W, NEAR, DEEP = 19.0, -9.0, 21.0
smooth = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(max(0.0, min(1.0, (x - a) / (b - a))))
mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))
#: the ants' way, from the front left to their house (Godot reads it from ant_world.json)
WAY = [V(p) for p in ((-14, 1.6), (-9, .6), (-4, 1.6), (0, .8), (2.6, 2.0), (3.75, 3.4))] if VALLEY else [V(p) for p in ((-15, -1.2), (-10, -.2), (-6, 1.0), (-2.4, .9), (.8, .3), (3.4, 1.0), (4.8, 2.4), (5.75, 3.35))]


def spline(pts, per=14):
    out = []
    for i in range(len(pts) - 1):
        a, b, c, d = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, len(pts) - 1)]
        for k in range(per): t = k / per; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [pts[-1]]


LINE = spline(WAY)
#: the rut of the cart's wheel runs from the eye into the distance, right across the ants' way
rut_x = lambda y: 1.7 + .07 * y + .25 * math.sin(y * .30); rut = lambda x, y: 99.0 if VALLEY else abs(x - rut_x(y))


def path_far(x, y): p = V((x, y)); return min((p - q).length for q in LINE)


def ground(x, y):
    """How high the earth is."""
    h = .34 * noise.noise(V((x * .16, y * .16, 3))) + .10 * noise.noise(V((x * .6, y * .6, 9))); d = path_far(x, y); w = smooth(.9, 2.2, d); h = h * (.25 + .75 * w) - .13 * (1 - w)
    r = rut(x, y); k = 1 - .35 * (1 - w); h = h * smooth(.6, 2.4, r) - .46 * k * (1 - smooth(.72, 1.22, r)); h += .24 * k * math.exp(-((r - 1.48) / .27) ** 2) * (1 + .5 * noise.noise(V((x * 1.7, y * 1.7, 2))))
    if r < .85: h += .13 * smooth(.25, .65, math.sin((y + r * .7) * 5.2) * .5 + .5)   # the tyre's pattern
    for n, home in enumerate(HOMES): a = (V((x, y)) - home).length; k = (1, .82, .70)[n]; h += 2.35 * k * math.exp(-(a / (1.75 * k)) ** 2) * (1 + .10 * noise.noise(V((x, y, 5)))) - 1.10 * k * math.exp(-(a / (.52 * k)) ** 2)
    if VALLEY: h += 4.6 * smooth(9.5, 19, abs(x)) * (1 + .3 * noise.noise(V((x * .2, y * .2, 1)))) + 1.6 * smooth(10, 20, y)
    return h + (0 if VALLEY else 1.2 * smooth(13.5, 21, y))


DOORS = []
for n_, h_ in enumerate(HOMES): k_ = (1, .82, .70)[n_]; d_ = V((h_.x - (.72 if h_.x > -3 and h_.x < 9 else (-.72 if h_.x < 0 else 1.0)) * k_, h_.y - 1.62 * k_, 0)); d_.z = ground(d_.x, d_.y) + .20 * k_; DOORS.append((d_, k_))
DOOR = DOORS[0][0]


def material(name, build):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = .85; b.inputs['Specular IOR Level'].default_value = .15; build(t, b); return m


def earth(t, b):
    N = lambda kind, **k: (lambda n: ([setattr(n, a, v) for a, v in k.items()], n)[1])(t.nodes.new(kind)); L = t.links.new; pos = N('ShaderNodeNewGeometry').outputs['Position']; at = N('ShaderNodeVertexColor', layer_name='Col').outputs[0]

    def noisy(scale, detail): n = N('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = scale; n.inputs['Detail'].default_value = detail; L(pos, n.inputs['Vector']); return n.outputs['Fac']

    def crumbs(scale): n = N('ShaderNodeTexVoronoi', feature='SMOOTH_F1'); n.inputs['Scale'].default_value = scale; n.inputs['Smoothness'].default_value = .35; L(pos, n.inputs['Vector']); return n
    ramp = N('ShaderNodeValToRGB'); ramp.color_ramp.elements[0].position = .32; ramp.color_ramp.elements[0].color = (.50, .50, .50, 1); ramp.color_ramp.elements[1].position = .70; ramp.color_ramp.elements[1].color = (1.18, 1.14, 1.08, 1); L(noisy(1.3, 6), ramp.inputs[0])
    c = crumbs(8.5); tone = N('ShaderNodeMapRange'); L(c.outputs['Color'], tone.inputs[0]); tone.inputs[3].default_value = .90; tone.inputs[4].default_value = 1.10
    m1 = N('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); m1.inputs[0].default_value = 1; L(at, m1.inputs[6]); L(ramp.outputs[0], m1.inputs[7]); m2 = N('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); m2.inputs[0].default_value = 1; L(m1.outputs[2], m2.inputs[6]); L(tone.outputs[0], m2.inputs[7]); L(m2.outputs[2], b.inputs['Base Color'])
    inv = N('ShaderNodeMath', operation='MULTIPLY'); L(c.outputs['Distance'], inv.inputs[0]); inv.inputs[1].default_value = -.42; add = N('ShaderNodeMath', operation='ADD'); L(inv.outputs[0], add.inputs[0]); f = N('ShaderNodeMath', operation='MULTIPLY'); L(noisy(5, 8), f.inputs[0]); f.inputs[1].default_value = 1.5; L(f.outputs[0], add.inputs[1]); bump = N('ShaderNodeBump'); bump.inputs['Strength'].default_value = .75; bump.inputs['Distance'].default_value = .15; L(add.outputs[0], bump.inputs['Height']); L(bump.outputs[0], b.inputs['Normal'])


def plant(t, b):
    """Leaves let the light through."""
    at = t.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Paint'; L = t.links.new; L(at.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .5; tr = t.nodes.new('ShaderNodeBsdfTranslucent'); g = t.nodes.new('ShaderNodeMix'); g.data_type = 'RGBA'; g.blend_type = 'MULTIPLY'; g.inputs[0].default_value = 1; L(at.outputs[0], g.inputs[6]); g.inputs[7].default_value = (1.45, 1.5, .62, 1); L(g.outputs[2], tr.inputs[0]); x = t.nodes.new('ShaderNodeMixShader'); L(at.outputs[1], x.inputs[0]); out = next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL'); L(b.outputs[0], x.inputs[1]); L(tr.outputs[0], x.inputs[2]); L(x.outputs[0], out.inputs[0])


class Mesh:
    """Corners with a paint (its 4th number: how much light goes through) and how far the wind moves them."""
    def __init__(self): self.v, self.f, self.c, self.w = [], [], [], []

    def grid(self, rows, paint, sway, close=False):
        n = len(self.v); k = len(rows[0])
        for r, p, s in zip(rows, paint, sway): self.v += [tuple(q) for q in r]; self.c += p; self.w += [s] * k
        for i in range(len(rows) - 1):
            for j in range(k if close else k - 1): a, b = n + i * k + j, n + i * k + (j + 1) % k; self.f.append((a, b, b + k, a + k))

    def object(self, name, mat):
        me = bpy.data.meshes.new(name); me.from_pydata(self.v, [], self.f); c = me.color_attributes.new('Paint', 'FLOAT_COLOR', 'POINT'); c.data.foreach_set('color', np.array(self.c, np.float32).ravel()); a = me.attributes.new('sway', 'FLOAT', 'POINT'); a.data.foreach_set('value', self.w); me.shade_smooth(); me.materials.append(mat); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def blade(g, at, tall, wide, turn, lean, curl, tint, rows=11, rd=random):
    """One blade of grass: a bent, folded ribbon that grows narrow at its tip."""
    side = V((math.cos(turn), math.sin(turn), 0)); fwd = V((-math.sin(turn), math.cos(turn), 0)); p = V(at); a = lean; out, paint, sway = [], [], []; step = tall / rows; root, tip = mix(tint, (.05, .13, .03), .55), mix(tint, (.74, .82, .22), .42)
    for i in range(rows + 1):
        t = i / rows; w = wide * (.62 + .38 * smooth(0, .25, t)) * (1 - smooth(.35, 1.02, t) ** 1.25) + .004; up = V((0, 0, 1)) * math.cos(a) + fwd * math.sin(a); n = side.cross(up); fold = .34 * w
        out.append([p - side * w, p - side * w * .5 - n * fold * .55, p - n * fold, p + side * w * .5 - n * fold * .55, p + side * w]); base = mix(root, tint, smooth(0, .4, t)) if t < .4 else mix(tint, tip, smooth(.4, 1, t)); edge, rib = mix(base, (1, 1, .5), .10), mix(base, (.86, .93, .46), .34); paint.append([(*edge, .5), (*mix(base, (0, 0, 0), .10), .5), (*rib, .34), (*mix(base, (0, 0, 0), .10), .5), (*edge, .5)]); sway.append(t * t); p = p + up * step; a += curl / rows * (.4 + 1.3 * t)
    g.grid(out, paint, sway)
    return out


def stem(g, pts, r0, r1, a, b, s0=0.0, s1=1.0, seg=7):
    pts = [V(p) for p in pts]; rows, paint, sway = [], [], []
    for i, p in enumerate(pts): t = i / (len(pts) - 1); d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); x = d.cross(V((.2, 1, .1))).normalized(); y = d.cross(x); r = r0 + (r1 - r0) * t; rows.append([p + (x * math.cos(math.tau * k / seg) + y * math.sin(math.tau * k / seg)) * r for k in range(seg)]); paint.append([(*mix(a, b, t), .15)] * seg); sway.append(s0 + (s1 - s0) * t * t)
    g.grid(rows, paint, sway, True)


def clover(g, at, tall, size, tint, rd):
    top = V(at) + V((rd.uniform(-.5, .5), rd.uniform(-.4, .4), tall)); mid = V(at).lerp(top, .5) + V((rd.uniform(-.3, .3), 0, .1)); stem(g, [V(at) - V((0, 0, .2)), mid, top], .075, .05, (.20, .30, .09), tint); turn = rd.uniform(0, 6); tilt = V((rd.uniform(-.25, .25), -.72, 1)).normalized()
    for k in range(3):   # three hearts round a point, with a pale bow on each
        a = turn + math.tau * k / 3; d = V((math.cos(a), math.sin(a), 0)); s = V((-math.sin(a), math.cos(a), 0)); Q = V((0, 0, 1)).rotation_difference(tilt).to_matrix(); rows, paint = [], []
        for i in range(8):
            t = i / 7; r = size * t; wide = size * .62 * math.sin(math.pi * min(1, t * .60 + .03)) ** .8; notch = size * .17 * smooth(.65, 1, t); row, pr = [], []
            for j in range(7): u = j / 3 - 1; q = d * (r - notch * (1 - abs(u)) ** 1.5 - size * .16 * abs(u) ** 2.4 * smooth(.4, 1, t)) + s * wide * u; q.z = .10 * size * abs(u) - .16 * size * t * t + .04; row.append(top + Q @ q); bow = math.exp(-((t - .52 - .14 * abs(u)) / .13) ** 2) * .62; pr.append((*mix(mix(tint, (0, 0, 0), .16 * (1 - t)), (.80, .90, .62), bow), .5))
            rows.append(row); paint.append(pr)
        g.grid(rows, paint, [1.0] * 8)
    return top


def ball(g, at, r, paint, sway=1.0, seg=18, rings=12, shape=None):
    rows, col = [], []
    for i in range(rings + 1):
        a = math.pi * i / rings; row = []; pc = []
        for j in range(seg): b = math.tau * j / seg; d = V((math.sin(a) * math.cos(b), math.sin(a) * math.sin(b), math.cos(a))); k = shape(d) if shape else 1; row.append(V(at) + V((d.x * r[0], d.y * r[1], d.z * r[2])) * k); pc.append(paint(d))
        rows.append(row); col.append(pc)
    g.grid(rows[::-1], col[::-1], [sway] * len(rows), True)   # (from below upwards: the faces look out, else the light is baked inside)


def pom(g, at, tall, rd):
    """The pink ball of the touch-me-not (লজ্জাবতী), which grows beside every village path."""
    top = V(at) + V((.3, -.1, tall)); stem(g, [V(at) - V((0, 0, .2)), V(at).lerp(top, .5) + V((-.25, 0, 0)), top], .07, .05, (.24, .20, .10), (.36, .40, .16)); ball(g, top, (.34, .34, .34), lambda d: (.62, .22, .42, .3), seg=12, rings=8)
    for i in range(190): z = 1 - 2 * (i + .5) / 190; t = i * 2.39996; s = math.sqrt(1 - z * z); d = V((s * math.cos(t), s * math.sin(t), z)); e = top + d * rd.uniform(.72, .86); x = d.orthogonal().normalized() * .016; g.grid([[top + d * .3 - x, top + d * .3 + x], [e - x * 2.4, e + x * 2.4]], [[(.74, .30, .52, .3)] * 2, [(1.0, .74, .88, .4)] * 2], [1, 1])


def mushroom(g, at, tall, r, lean=.1):
    at = V(at); top = at + V((lean, 0, tall)); stem(g, [at - V((0, 0, .2)), at.lerp(top, .5) + V((-.05, 0, 0)), top], .30 * r, .20 * r, (.80, .72, .58), (.96, .92, .82), 0, .04, 14)
    cap = lambda d: (*mix((.50, .27, .12), (.86, .62, .36), smooth(-.1, 1, d.z) * (.9 + .1 * math.sin(math.atan2(d.y, d.x) * 9))), .12) if d.z > -.05 else (.93, .86, .74, .2)
    ball(g, top, (r, r, r * .72), cap, .04, 26, 16, lambda d: 1 if d.z > 0 else 1 - .72 * smooth(0, -.5, d.z))


def dry_leaf(g, pts, wide, tint, rd):
    """A fallen mango leaf: a bridge for ants."""
    line = spline([V(p) for p in pts], 9); n = len(line); rows, paint = [], []
    for i, p in enumerate(line):
        t = i / (n - 1); d = (line[min(i + 1, n - 1)] - line[max(i - 1, 0)]).normalized(); s = d.cross(V((0, 0, 1))).normalized(); up = s.cross(d); w = wide * math.sin(math.pi * min(1, max(0, .03 + .94 * t))) ** .75; row, pr = [], []
        for j in range(17): u = j / 8 - 1; vein = max(0, 1 - abs((t * 11 - abs(u) * 1.5) % 1 - .5) * 7) * (1 - abs(u)) ** .3; row.append(p + s * w * u + up * (.42 * w * abs(u) ** 1.7 + .05 * math.sin(t * 25 + u * 3) * abs(u))); pr.append((*mix(mix(tint, (.34, .13, .05), .5 * abs(u) ** 3 + .25 * (rd.random() < .2)), (.93, .74, .38), max(.75 * math.exp(-(u / .06) ** 2), .45 * vein)), .42))
        rows.append(row); paint.append(pr)
    g.grid(rows, paint, [0] * n); stem(g, [line[-2], line[-1] + V((.2, .2, .1)), line[-1] + V((.9, .5, .5))], .10, .07, (.5, .32, .14), (.36, .2, .1), 0, 0)


LAND, GREEN = ("valley_land", "valley_green") if VALLEY else ("ant_land", "ant_green")
GREENS = [(.20, .46, .08), (.27, .53, .10), (.15, .39, .08), (.33, .57, .13), (.18, .42, .14)]


def box(g, at, size, turn=0.0, c=(.40, .24, .12), tip=0.0):
    R = M.Rotation(turn, 3, 'Z') @ M.Rotation(tip, 3, 'X'); x, y, z = (q / 2 for q in size); n = len(g.v)
    for i in range(8): g.v.append(tuple(V(at) + R @ V((x * (1 if i & 1 else -1), y * (1 if i & 2 else -1), z * (1 if i & 4 else -1))))); g.c.append((*c, 0)); g.w.append(0)
    g.f += [tuple(n + i for i in f) for f in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5))]


def fair(g):
    """What waits at the end of the rut: a cart full of hay, a tent, a hut and little flags (all of it out of focus)."""
    X, Y, W, L = 11.5, 78, (.42, .25, .12), (.58, .37, .19)
    for s in (-1, 1):
        for k in range(20): a = math.tau * k / 20; box(g, (X + 9.5 * s + 7.2 * math.cos(a), Y - 6, 7.2 + 7.2 * math.sin(a)), (2.6, 1.2, 1.3), 0, W, 0); g.v[-8:] = [tuple(M.Translation((X + 9.5 * s, Y - 6, 7.2)) @ M.Rotation(-a + math.pi / 2, 4, 'Y') @ M.Translation((0, 0, 7.2)) @ V((1.3 * (1 if i & 1 else -1), .6 * (1 if i & 2 else -1), .65 * (1 if i & 4 else -1)))) for i in range(8)]
        for k in range(5): a = math.pi * k / 5; n = len(g.v); box(g, (0, 0, 0), (1, 1, 1), 0, L); g.v[n:] = [tuple(M.Translation((X + 9.5 * s, Y - 6, 7.2)) @ M.Rotation(a, 4, 'Y') @ V((.45 * (1 if i & 1 else -1), .5 * (1 if i & 2 else -1), 7.0 * (1 if i & 4 else -1)))) for i in range(8)]
    box(g, (X, Y, 10.5), (32, 10, 1.8), 0, L); [box(g, (X + x, Y - 5, 14), (1.2, 1, 7), 0, W) for x in (-15.4, -9, -3, 3, 9, 15.4)]; box(g, (X, Y - 5, 17.4), (32, 1.1, 1.2), 0, L); ball(g, (X, Y, 16), (15.5, 6, 9.5), lambda d: (.86, .66, .24, 0), 0, 24, 14, lambda d: 1 + .10 * noise.noise(d * 5))
    for k in range(12): a = math.tau * k / 12; b = math.tau * (k + 1) / 12; n = len(g.v); g.v += [(-34 + 13 * math.cos(a), 100 + 9 * math.sin(a), 14), (-34 + 13 * math.cos(b), 100 + 9 * math.sin(b), 14), (-34, 100, 25), (-34 + 13 * math.cos(a), 100 + 9 * math.sin(a), 0), (-34 + 13 * math.cos(b), 100 + 9 * math.sin(b), 0)]; c = (.86, .22, .16, 0) if k % 2 else (.97, .88, .68, 0); g.c += [c] * 5; g.w += [0] * 5; g.f += [(n, n + 1, n + 2), (n + 3, n + 4, n + 1, n)]
    box(g, (44, 104, 8), (26, 14, 16), .2, (.66, .46, .28)); [box(g, (44, 104 + s * 4.6, 19.4), (31, 12, .9), .2, (.60, .62, .62), -s * .55) for s in (-1, 1)]
    for k in range(17): t = k / 16; x = -22 + 62 * t; z = 30 - 5.5 * math.sin(math.pi * t); n = len(g.v); g.v += [(x - 1.5, 88, z), (x + 1.5, 88, z), (x, 88, z - 3.6)]; g.c += [(*((.88, .20, .15), (.98, .75, .15), (.16, .55, .32), (.20, .45, .75))[k % 4], .4)] * 3; g.w += [0] * 3; g.f.append((n, n + 1, n + 2))
    for k in range(34): x = -110 + 220 * k / 33; ball(g, (x + 3 * math.sin(k * 7), 132 + 8 * math.sin(k * 3), 10 + 5 * math.sin(k * 5)), (9, 8, 15 + 6 * math.sin(k * 11)), lambda d: (.16, .34, .12, .2), 0, 12, 8, lambda d: 1 + .16 * noise.noise(d * 3))


def valley_garden(rd):
    g = Mesh(); free = lambda x, y: path_far(x, y) > 1.3 and all((V((x, y)) - o).length > 2.2 for o in HOMES)
    DRY = [(.40, .47, .14), (.50, .50, .18), (.30, .43, .12), (.56, .50, .22)]
    for _ in range(150):
        x, y = rd.uniform(-18, 18), rd.uniform(-5, 16)
        if not free(x, y) or (abs(x) < 6.5 and y < 0): continue
        t = rd.uniform(.8, 2.6) if y < 6 else rd.uniform(1.6, 4.2)
        for _ in range(rd.choice((4, 6, 8))): a = rd.uniform(0, math.tau); p = (x + .3 * math.cos(a), y + .3 * math.sin(a)); blade(g, (*p, ground(*p) - .12), t * rd.uniform(.6, 1.1), rd.uniform(.08, .16), a + math.pi / 2, rd.uniform(.1, .5), rd.uniform(.3, 1.2), rd.choice(DRY), 8)
    for _ in range(26):   # little daisies
        x, y = rd.uniform(-13, 13), rd.uniform(-2.5, 9)
        if not free(x, y): continue
        z = ground(x, y); h = rd.uniform(.9, 2.0); top = V((x + .1, y - .1, z + h)); stem(g, [(x, y, z - .1), (x, y, z + h * .5), top], .035, .03, (.30, .42, .12), (.36, .50, .16)); c = rd.choice(((1, .98, .92), (1, .86, .30), (.86, .72, .95)))
        for k in range(9): a = math.tau * k / 9; d = V((math.cos(a), math.sin(a) * .75, .25 + .5 * math.sin(a) * .6)); s_ = V((-math.sin(a), math.cos(a), 0)) * .09; g.grid([[top - s_ * .4, top + s_ * .4], [top + d * .22 - s_, top + d * .22 + s_], [top + d * .36 - s_ * .5, top + d * .36 + s_ * .5]], [[(*c, .3)] * 2] * 3, [1, 1, 1])
        ball(g, top + V((0, -.03, .03)), (.11, .11, .07), lambda d: (.98, .70, .12, .1), 1.0, 9, 6)
    return g, []


def garden(rd):
    if VALLEY: return valley_garden(rd)
    g = Mesh(); drops = []; free = lambda x, y, r: path_far(x, y) > r and all((V((x, y)) - o).length > 2.6 for o in HOMES) and rut(x, y) > 2.0

    def tuft(x, y, n, tall, wide):
        for _ in range(n):
            a = rd.uniform(0, math.tau); p = (x + .5 * math.cos(a) * rd.random(), y + .4 * math.sin(a) * rd.random()); h = tall * rd.uniform(.62, 1.1); rows = blade(g, (*p, ground(*p) - .15), h, wide * rd.uniform(.8, 1.2), a + math.pi / 2, rd.uniform(.05, .30), rd.uniform(.35, 1.25), rd.choice(GREENS))
            if rd.random() < .34 and y < 9: q = rows[rd.choice((4, 5, 6, 7))]; drops.append((*(q[2] + V((0, -.05, .06))), rd.uniform(.09, .19)))
    for x, y, n, h, w in ((-9.5, 3.4, 7, 6.6, .30), (-6.4, 4.8, 6, 7.6, .32), (-3.4, 5.4, 5, 6.2, .28), (-1.0, 5.9, 6, 8.0, .33), (10.2, 4.0, 7, 7.4, .33), (12.8, 1.2, 6, 6.4, .30), (9.4, 7.6, 6, 8.2, .33), (-12.6, 1.6, 6, 7.0, .32), (5.4, 8.6, 5, 8.6, .33), (-2.0, 8.2, 5, 8.0, .33), (-13.5, 6.0, 6, 8.4, .33), (14.4, 5.6, 6, 8.0, .33), (-9.6, -2.8, 4, 4.4, .24), (9.6, -1.8, 5, 4.6, .25), (-7.8, 7.4, 5, 8.4, .33)): tuft(x, y, n, h, w)
    for x, y, h, a, l, c in ((-5.6, -2.9, 8.2, -1.42, .30, 1.62), (-6.0, -2.4, 6.4, -1.8, .22, 1.35), (6.6, -3.4, 6.2, 1.5, .25, 1.45)):   # long blades that hang over the eye, with dew on them
        rows = blade(g, (x, y, ground(x, y) - .15), h, .30, a, l, c, GREENS[0], 16); drops += [(*(rows[k][2] + V((0, -.06, -.10))), r) for k, r in ((8, .13), (10, .17), (12, .21), (14, .13))]
    for _ in range(46):   # short young grass at the feet of the tall
        x, y = rd.uniform(-15, 15), rd.uniform(-4, 8)
        if free(x, y, 1.9) and not (abs(x) < 7 and y < -.5): tuft(x, y, rd.choice((2, 3, 4)), rd.uniform(.9, 2.3), .13)
    for _ in range(40):
        x, y = rd.uniform(-19, 19), rd.uniform(13.2, 17)
        if rut(x, y) > 2.0: tuft(x, y, 4, rd.uniform(6, 9.5), .32)
    for x, y, h, s in ((-8.2, 2.7, 2.3, .95), (-7.0, 3.3, 3.0, 1.15), (-5.0, 3.0, 1.8, .85), (-.7, 3.3, 2.0, .90), (-.2, 4.6, 2.9, 1.05), (-1.9, 3.7, 2.5, 1.0), (9.0, 2.0, 2.4, 1.0), (10.6, 1.4, 1.7, .85), (8.7, .6, 1.5, .75), (-11, .9, 2.6, 1.05), (7.7, -2.2, 1.3, .7), (-8.4, -2.4, 1.5, .8)): top = clover(g, (x, y, ground(x, y)), h, s, rd.choice(((.16, .42, .12), (.20, .48, .13))), rd); drops += [(*(top + V((.05, -.2, .10))), .15)] if rd.random() < .6 else []
    for x, y, h in ((-4.2, 4.2, 4.6), (4.0, 6.6, 5.4), (11.8, 3.0, 4.4), (-10.6, 4.4, 5.0)): pom(g, (x, y, ground(x, y)), h, rd)
    for x, y, h, r, l in ((-3.1, 2.9, 1.25, .92, -.12), (-4.0, 2.7, .70, .52, -.2), (9.7, 3.0, 1.5, .95, .15)): mushroom(g, (x, y, ground(x, y)), h, r, l)
    dry_leaf(g, ((-13.0, -3.6, .15), (-11.6, -3.0, .95), (-9.6, -2.3, 1.05), (-7.5, -1.9, .12)), 1.25, (.66, .36, .10), rd); drops += [(-4.6, .0 - 1.2, ground(-4.6, -1.2) + .13, .17), (6.9, -.6, ground(6.9, -.6) + .15, .20), (2.9, 2.6, ground(2.9, 2.6) + .15, .19)]; return g, drops


def land(low=False):
    """The ground, finer where the eye is; its picture too (u and v are stretched the same way)."""
    nx, ny = 210, 170; warp = lambda t: .60 * t + .40 * t ** 3; me = bpy.data.meshes.new(LAND); v, uv = [], []
    for j in range(ny + 1):
        t = j / ny; y = NEAR + (DEEP - NEAR) * (t * .52 + .48 * t ** 2.2)
        for i in range(nx + 1): s = 2 * i / nx - 1; x = W * warp(s); v.append((x, y, ground(x, y))); uv.append((i / nx, t))
    f = [(a, a + 1, a + nx + 2, a + nx + 1) for j in range(ny) for i in range(nx) for a in (j * (nx + 1) + i,)]; me.from_pydata(v, [], f); u = me.uv_layers.new(name="UVMap"); c = me.color_attributes.new("Col", 'FLOAT_COLOR', 'POINT')
    for l in me.loops: u.data[l.index].uv = uv[l.vertex_index]
    for i, (x, y, z) in enumerate(v):
        p = 1 - smooth(.7, 1.9, path_far(x, y) + .5 * noise.noise(V((x, y, 1)))); q = max(math.exp(-((V((x, y)) - o).length / 2.3) ** 4) for o in HOMES); r = 1 - smooth(1.0, 2.1, rut(x, y)); moss = smooth(-.05, .35, noise.noise(V((x * .33, y * .33, 7)))) * (1 - max(p, q, r)); base = mix((.36, .205, .105), (.20, .255, .055), .85 * moss); base = mix((.62, .44, .26), (.50, .44, .18), .7 * moss) if VALLEY else base; base = mix(base, (.74, .54, .33) if VALLEY else (.60, .385, .205), p); base = mix(base, (.56, .325, .16), q); tread = (1 - smooth(.7, .95, rut(x, y))) * smooth(.3, .6, math.sin((y + rut(x, y) * .7) * 5.2) * .5 + .5); c.data[i].color = (*mix(mix(base, (.33, .19, .10), r * .85), (.55, .36, .20), tread * .7), 1)
    me.shade_smooth(); me.materials.append(material("earth", earth)); o = bpy.data.objects.new(LAND, me); bpy.context.scene.collection.objects.link(o); return o


def stones(rd):
    g = Mesh(); fine = lambda r: (16, 10) if r > .2 else ((8, 5) if r > .07 else (6, 4)); put = lambda x, y, r, c, f=.62: ball(g, (x, y, ground(x, y) + r * f * .35), (r, r * rd.uniform(.75, 1), r * f), lambda d: (*mix(c, (0, 0, 0), .25 * (1 - max(0, d.z))), 0), 0, *fine(r), (lambda k: lambda d: 1 + .16 * noise.noise(d * 1.4 + V((k, 0, 0))) + .05 * noise.noise(d * 4 + V((k, 0, 0))))(rd.uniform(0, 99)))
    for x, y, r in ((-5.9, 2.7, .55), (-1.4, 2.6, .38), (3.6, 3.0, .42), (8.9, 3.6, .62), (5.0, -.9, .30), (-3.4, -1.5, .26), (-7.2, -.9, .36), (7.4, 1.6, .30), (-.3, 2.3, .22), (10.6, -.6, .55), (-10.4, 2.2, .7), (-.6, 7.2, .8), (-5.6, 6.4, .9), (7.9, 7.2, .7)): put(x, y, r, rd.choice(((.52, .48, .43), (.60, .52, .42), (.43, .43, .44), (.64, .50, .38))))
    for _ in range(230):
        x, y = rd.uniform(-13, 13), rd.uniform(-5.5, 7.5)
        if path_far(x, y) > .75: put(x, y, rd.uniform(.035, .12), rd.choice(((.50, .44, .38), (.42, .26, .14), (.62, .48, .32), (.34, .2, .11))), .8)
    for (door, k), home in zip(DOORS, HOMES):
        c = door + V((0, 0, .02)); ball(g, c, (.50 * k, .34 * k, .50 * k), lambda d: (.045, .022, .012, 0), 0, 20, 14)
        for i in range(17): a = math.pi * (-.12 + 1.24 * i / 16); q = c + V((.56 * math.cos(a), -.24 - .05 * math.sin(a), .54 * math.sin(a))) * k; r = rd.uniform(.10, .15) * k; ball(g, q, (r, r, r), lambda d: (*mix((.62, .38, .20), (.40, .22, .11), .5 - .5 * d.z), 0), 0, 8, 6)
        for _ in range(int(170 * k)): a, d = rd.uniform(0, math.tau), rd.uniform(.62, 2.7) * k; x, y = home.x + d * math.cos(a), home.y + d * math.sin(a); (V((x, y)) - door.xy).length > .75 * k and put(x, y, rd.uniform(.06, .14), rd.choice(((.62, .38, .20), (.52, .30, .15), (.70, .46, .26))), .9)
    if VALLEY:
        for x, y, r in ((-2.2, 5.0, 1.5), (-1.0, 7.4, 1.1), (9.0, 7.6, 1.9), (-11.0, 4.0, 1.7), (-10.2, -1.6, 1.0), (8.6, -1.8, .8), (1.0, 9.6, 2.2), (-6.0, 11.0, 2.4), (13.0, 7.0, 2.6), (-14.0, 9.0, 2.8), (-3.4, 3.4, .62)): put(x, y, r, rd.choice(((.66, .52, .38), (.58, .47, .37), (.72, .58, .42))), .72)
    return g


def gpu(sc, spp):
    sc.render.engine = 'CYCLES'; sc.cycles.samples = spp; sc.cycles.use_denoising = True; p = bpy.context.preferences.addons['cycles'].preferences
    for kind in ("OPTIX", "CUDA"):
        try: p.compute_device_type = kind; p.get_devices(); on = [d for d in p.devices if d.type == kind]
        except TypeError: continue
        if on:
            for d in p.devices: d.use = d.type == kind
            sc.cycles.device = 'GPU'; return


def light(sc):
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (.62, .80, 1.0, 1); b.inputs[1].default_value = .95; l = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); l.data.energy = 4.6; l.data.angle = .035; l.data.color = (1.0, .87, .66); l.rotation_euler = SUN.to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(l); sc.view_settings.view_transform = 'Standard'


def camera(sc, at, to, lens, size, fstop=None, focus=8):
    c = bpy.data.objects.get("cam") or bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    if c.name not in sc.collection.objects: sc.collection.objects.link(c)
    sc.camera = c; c.location = at; c.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler(); c.data.sensor_fit = 'VERTICAL'; c.data.angle_y = math.radians(lens); sc.render.resolution_x, sc.render.resolution_y = size; c.data.dof.use_dof = fstop is not None
    if fstop: c.data.dof.aperture_fstop = fstop; c.data.dof.focus_distance = focus


def shot(sc, path): sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGB'; sc.render.filepath = path; bpy.ops.render.render(write_still=True); print("SHOT", path, flush=True)


def one(objs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]; bpy.ops.object.join(); o = objs[0]; o.name = o.data.name = name; return o


def export(o):
    o.data.materials.clear()
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; os.makedirs(OUT, exist_ok=True); bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, o.name + ".glb"), export_format='GLB', use_selection=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=False, export_texcoords=True, export_animations=False); print("OUT", o.name, sum(len(q.vertices) - 2 for q in o.data.polygons), "tris", flush=True)


def srgb(a): a = np.clip(a, 0, 1); return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)


def main():
    args = sys.argv[sys.argv.index("--") + 1:]; spp = int(next((a[4:] for a in args if a.startswith("spp=")), 200)); folder = next((a[7:] for a in args if a.startswith("render=")), None); os.makedirs(WORK, exist_ok=True); os.makedirs(OUT, exist_ok=True); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.preferences.addon_enable(module='cycles'); sc = bpy.context.scene; gpu(sc, spp); light(sc); leaf = material("leaf", plant); rd = random.Random(5)
    if "far" in args and VALLEY:
        g = Mesh()
        for _ in range(420): y = 6 + 40 * rd.random(); x = rd.uniform(-1, 1) * (12 + y * .9); blade(g, (x, y, -.3), rd.uniform(1.4, 4.6), rd.uniform(.12, .26), rd.uniform(0, 6.28), rd.uniform(0, .4), rd.uniform(.2, 1.2), rd.choice(((.46, .49, .16), (.36, .45, .13), (.56, .50, .22))))
        for x, y, r, h, c in ((-70, 120, 52, 34, (.74, .56, .36)), (64, 126, 58, 40, (.70, .53, .35)), (-8, 170, 70, 25, (.78, .64, .46)), (-120, 150, 60, 46, (.66, .52, .38)), (128, 160, 64, 50, (.68, .55, .41)), (24, 96, 26, 10, (.58, .50, .24)), (-34, 90, 30, 12, (.60, .50, .26))): ball(g, (x, y, -2), (r, r * .8, h), (lambda c: lambda d: (*mix(c, (.46, .46, .22), .35 * max(0, d.z)), 0))(c), 0, 40, 24, lambda d: 1 + .14 * noise.noise(d * 2.3) + .05 * noise.noise(d * 7))
        for _ in range(60): x, y = rd.uniform(-46, 46), rd.uniform(20, 74); r = rd.uniform(1, 4.2); ball(g, (x, y, 0), (r * 1.3, r, r), lambda d: (.66, .52, .37, 0), 0, 12, 8, lambda d: 1 + .2 * noise.noise(d * 1.7))
        g.grid([[V((x, y, -.3)) for x in (-200, -30, 30, 200)] for y in (-12, 40, 200)], [[(.72, .54, .33, 0)] * 4] * 3, [0] * 3); g.object("far", leaf); sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.60, .82, .97, 1); sc.world.node_tree.nodes['Background'].inputs[1].default_value = 1.1; camera(sc, (0, -9, 2.4), (0, 10, 5.4), 38, (1536, 614), .16, 5.5); shot(sc, os.path.join(OUT, "T_ValleyFar.png")); return
    if "far" in args:
        g = Mesh()
        for _ in range(1500):
            y = 4 + 42 * rd.random() ** .7; x = rd.uniform(-1, 1) * (12 + y * .9)
            if abs(x - .13 * (y + 9)) > 2.2 + .20 * y: blade(g, (x, y, -.3), rd.uniform(5, 10.5) * (.75 + .012 * y), rd.uniform(.22, .40), rd.uniform(0, 6.28), rd.uniform(0, .35), rd.uniform(.2, 1.2), rd.choice(GREENS))
        fair(g); g.grid([[V((x, y, -.3)) for x in (-160, -30, 30, 160)] for y in (-12, 40, 160)], [[(.40, .36, .14, 0), (.46, .33, .17, 0), (.46, .33, .17, 0), (.40, .36, .14, 0)]] * 3, [0] * 3)
        for _ in range(26):
            x, y = rd.uniform(-26, 26), rd.uniform(6, 20)
            if abs(x - .13 * (y + 9)) > 5 + .2 * y: pom(g, (x, y, 0), rd.uniform(4, 8), rd)
        g.object("far", leaf); sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.55, .80, .97, 1); sc.world.node_tree.nodes['Background'].inputs[1].default_value = 1.15; camera(sc, (0, -9, 2.4), (0, 10, 5.4), 38, (1536, 614), .24, 5.5); shot(sc, os.path.join(OUT, "T_Far.png"))
        return
    ground_ = land(); g, drops = garden(rd); green = g.object(GREEN, leaf); peb = stones(rd).object("ant_stones", material("stone", lambda t, b: t.links.new((lambda n: (setattr(n, 'layer_name', 'Paint'), n)[1])(t.nodes.new('ShaderNodeVertexColor')).outputs[0], b.inputs['Base Color']))); print("LAND", len(ground_.data.polygons) * 2, "GREEN", len(green.data.polygons) * 2, "STONES", len(peb.data.polygons) * 2, flush=True)
    if folder:
        os.makedirs(folder, exist_ok=True)
        for name, at, to, lens in (("front", (-.4, -9.2, 2.3), (.2, 2.0, 1.9), 38), ("house", (1.6, -2.6, 1.5), (5.6, 4.2, 1.3), 40), ("low", (-7.5, -4.6, .9), (-2, 2.2, 1.3), 42), ("high", (0, -13, 9), (0, 3, .5), 42)): camera(sc, at, to, lens, (1280, 720)); shot(sc, os.path.join(folder, name + ".png"))
    bake = sc.render.bake; bake.use_pass_direct = bake.use_pass_indirect = bake.use_pass_color = True; bake.margin = 4; sc.cycles.use_denoising = False
    if "land" in args:
        size = (4096, 2048); im = bpy.data.images.new("L", *size, float_buffer=True); m = ground_.data.materials[0]; n = m.node_tree.nodes.new('ShaderNodeTexImage'); n.image = im; m.node_tree.nodes.active = n; bpy.ops.object.select_all(action='DESELECT'); ground_.select_set(True); bpy.context.view_layer.objects.active = ground_; bpy.ops.object.bake(type='DIFFUSE'); a = np.array(im.pixels[:], np.float32).reshape(size[1], size[0], 4); np.save(os.path.join(WORK, "land.npy"), a[..., :3].astype(np.float16)); a[..., :3] = srgb(a[..., :3] * .80); a[..., 3] = 1; im2 = bpy.data.images.new("T", *size); im2.colorspace_settings.name = 'Non-Color'; im2.pixels = a.ravel(); im2.filepath_raw = os.path.join(OUT, "T_ValleyLand.jpg" if VALLEY else "T_Land.jpg"); im2.file_format = 'JPEG'; im2.save(quality=93); print("BAKED land", flush=True)
        ground_.data.color_attributes.remove(ground_.data.color_attributes["Col"]); export(ground_)
    if "green" in args:
        bake.target = 'VERTEX_COLORS'
        for o in (green, peb):   # the light goes into the corners: sharp enough on so many of them, and no picture to load
            c = o.data.color_attributes.new("Col", 'FLOAT_COLOR', 'POINT'); o.data.color_attributes.active_color = c; o.data.attributes.active_color_index = [a.name for a in o.data.color_attributes].index("Col"); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
            bpy.ops.object.bake(type='COMBINED'); n = len(o.data.vertices); a = np.zeros(n * 4, np.float32); c = o.data.color_attributes["Col"]; c.data.foreach_get('color', a); a = a.reshape(-1, 4); a[:, :3] = srgb(a[:, :3] * .80); s = np.zeros(n, np.float32); o.data.attributes["sway"].data.foreach_get('value', s); a[:, 3] = s; c.data.foreach_set('color', a.ravel()); print("BAKED", o.name, a[:, :3].mean(0), flush=True)
        g = one([green, peb], GREEN)
        for a in ("Paint",): g.data.color_attributes.remove(g.data.color_attributes[a])
        g.data.color_attributes.active_color = g.data.color_attributes["Col"]; g.data.color_attributes.render_color_index = 0; export(g)
    q = lambda p: [round(p[0], 3), round(p[2], 3), round(-p[1], 3)]
    json.dump({"way": [q((p.x, p.y, ground(p.x, p.y))) for p in LINE[::2]], "drops": [q(d) + [round(d[3], 3)] for d in drops], "door": q(DOOR), "doors": [q(d) + [k] for d, k in DOORS], "sun": q(SUN), "low": [-W, -DEEP], "step": .5, "wide": int(W * 4) + 1, "heights": [round(ground(-W + .5 * i, DEEP - .5 * j), 2) for j in range(int((DEEP - NEAR) * 2) + 1) for i in range(int(W * 4) + 1)]}, open(os.path.join(OUT, "valley.json" if VALLEY else "ant_world.json"), "w")); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, "valley.blend" if VALLEY else "ant_world.blend"), compress=True)


main()
