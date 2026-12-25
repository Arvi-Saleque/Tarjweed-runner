"""The other vehicles of the garage, all of our own shapes (P3 scene 11): lofted bodies, lathes and bent tubes
from shop.py, the same atlas, the same baked soft shadow and the same alpha code as the four flagships.

  blender -b --factory-startup -P tools/blender/vehicles/build_more.py -- mini sports pickup cng scooter motorbike rickshaw painted sail fishing
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from shop import *
from parts import Part
from build_vehicles import cut
from mathutils.bvhtree import BVHTree

UP = Vector((0, 0, 1)); PI = math.pi
BLACK = (0.10, 0.11, 0.13); TEAL = (0.10, 0.55, 0.55); SKY = (0.62, 0.84, 0.95); MAGENTA = (0.86, 0.20, 0.46); ORANGE = (1.0, 0.56, 0.12); MARI = (1.0, 0.76, 0.18); GREEN = (0.16, 0.56, 0.32); BLUE = (0.16, 0.40, 0.72)


# =============================================================================
# shapes
# =============================================================================

def power(t, e): return math.copysign(abs(t) ** e, t)


def section(y, w, z0, z1, e, n):
    """A soft square across the car: half width, bottom, top; e: 1 round, 0.4 boxy."""
    c, h = (z0 + z1) / 2, (z1 - z0) / 2
    return [Vector((w * power(math.cos(a), e), y, c + h * power(math.sin(a), e))) for a in (2 * PI * (k + .5) / n for k in range(n))]


def quads(rows, close=True, caps=True):
    fs = []; n = len(rows[0])
    for a, b in zip(rows, rows[1:]):
        for j in range(n if close else n - 1): fs.append([a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]])
    if caps:
        for r, flip in ((rows[0], True), (rows[-1], False)):
            m = sum(r, Vector()) / n
            fs += [[r[j], r[(j + 1) % n], m][::-1 if flip else 1] for j in range(n)]
    return fs


def outward(fs, mid=None):
    """Turns every face so that it looks away from the middle line."""
    out = []
    for f in fs:
        c = sum(f, Vector()) / len(f); m = mid(c) if mid else Vector((0, c.y, .6)); nn = (f[1] - f[0]).cross(f[-1] - f[0])
        if nn.length < 1e-9 and len(f) > 3: nn = (f[2] - f[1]).cross(f[3] - f[1])
        out.append(f if nn.dot(c - m) >= 0 else f[::-1])
    return out


def smooth_rows(st, per):
    """Stations -> more stations on a smooth curve through them (Catmull-Rom)."""
    out = []
    for i in range(len(st) - 1):
        p = [st[max(0, i - 1)], st[i], st[i + 1], st[min(len(st) - 1, i + 2)]]
        for k in range(per):
            t = k / per; out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(*p)))
    return out + [st[-1]]


def offsets(fs):
    a = 0
    for f in fs: yield a; a += len(f)


def shell(m, st, low, look, planes=(), n=None):
    """A lofted body. look(center) -> (tint, code). planes: cuts, so that stripes and bands have clean edges."""
    n = n or (18 if low else 30); rows = [section(*s, n) for s in (st if low else smooth_rows(st, 2))]
    def heart(c):                                             # the middle of the body beside this point
        for a, d in zip(st, st[1:]):
            if a[0] <= c.y <= d[0]: t = (c.y - a[0]) / (d[0] - a[0]); return Vector((0, c.y * .9, (a[2] + a[3]) / 2 * (1 - t) + (d[2] + d[3]) / 2 * t))
        e = st[0] if c.y < 0 else st[-1]; return Vector((0, c.y * .9, (e[2] + e[3]) / 2))
    p = Part("", outward(quads(rows), heart))
    if planes: p = cut(p, planes)
    groups = {}
    for f in p.faces: groups.setdefault(look(sum(f, Vector()) / len(f)), []).append(f)
    for (tint, code), fs in groups.items(): m.add(Part("", fs), tint, code)
    tree = BVHTree.FromPolygons([q for f in p.faces for q in f], [tuple(range(sum(len(x) for x in p.faces[:0]) + a, a + len(f))) for a, f in zip(offsets(p.faces), p.faces)])
    def at(x, z, front=True, out=0.0):
        """The body's skin straight behind this point, seen from the front (or the back)."""
        k = 1 if front else -1; h = tree.ray_cast(Vector((x, 5 * k, z)), Vector((0, -k, 0))); return Vector((x, (h[0].y if h[0] else 0) + out * k, z))
    return at


def outline(hw, y0, y1, e, th):
    """The cabin seen from above."""
    c, h = (y0 + y1) / 2, (y1 - y0) / 2
    return [Vector((hw * power(math.cos(a), e), c + h * power(math.sin(a), e), 0)) for a in th]


def cabin(b, g, base, top, zs, low, e=.42, pillar=.075, mid=True, roof=IVORY, frame=(WHITE, PAINT), back=True, stripes=None):
    """The house of a car: base and top = (half width, y back, y front); zs = sill, glass from, glass to, roof edge, crown."""
    dense = [2 * PI * k / 720 for k in range(720)]; ring = outline(*base, e, dense); s = [0.0]
    for p, q in zip(ring, ring[1:] + ring[:1]): s.append(s[-1] + (q - p).length)
    total = s[-1]; at = lambda a: s[int(round(a / (2 * PI) * 720)) % 720]; marks = []
    solid = []
    for k in range(4): c = at(PI / 4 + k * PI / 2); solid.append((c - pillar / 2, c + pillar / 2))
    if mid:
        for a in (0.0, PI): c = at(a); solid.append((c - pillar * .4, c + pillar * .4))
    edges = sorted({v % total for p in solid for v in p}); pts = []
    for a, c in zip(edges, edges[1:] + [edges[0] + total]):
        k = max(1, int(round((c - a) / (.26 if low else .13)))); pts += [(a + (c - a) * i / k) % total for i in range(k)]
    pts.sort(); th = []
    for v in pts:
        i = max(k for k in range(720) if s[k] <= v + 1e-9); th.append(2 * PI * (i + (v - s[i]) / max(1e-9, s[i + 1] - s[i])) / 720)
    is_solid = lambda v: any((v - a) % total < (c - a) - 1e-6 for a, c in solid)
    def level(z, grow=0.0):
        t = (z - zs[0]) / (zs[3] - zs[0]); bulge = .018 * math.sin(PI * max(0.0, min(1.0, t))); w, y0, y1 = (a + (c - a) * t for a, c in zip(base, top)); return [p + Vector((0, 0, z)) for p in outline(w + bulge + grow, y0 - bulge - grow, y1 + bulge + grow, e, th)]
    n = len(th); L = [level(z) for z in zs[:4]]; m = lambda c: Vector((0, c.y * .5, c.z - .2))
    def strip(a, c, js, tint, code, to): fs = outward([[a[j], a[(j + 1) % n], c[(j + 1) % n], c[j]] for j in js], m); to.add(Part("", fs), tint, code)
    mids = [(pts[j] + ((pts[(j + 1) % n] - pts[j]) % total) / 2) % total for j in range(n)]; every = range(n); panes = [j for j in every if not is_solid(mids[j])]
    strip(L[0], L[1], every, *frame, b); strip(L[1], L[2], [j for j in every if j not in panes], *frame, b)
    if not back: panes = [j for j in panes if L[1][j].y > base[1] + .12]
    fs = [[a[j], a[(j + 1) % n], c[(j + 1) % n], c[j]] for a, c in ((level(zs[1], -.012), level(zs[2], -.012)),) for j in panes]; g.add(Part("", outward(fs, m)), (0.80, 0.93, 1.0), SHINY)
    # The roof: a small gutter, then a soft dome.
    t0, y0, y1 = top; dome = [L[2], level(zs[3], .022)] + [[Vector((p.x * k, (p.y - (y0 + y1) / 2) * k + (y0 + y1) / 2, zs[3] + (zs[4] - zs[3]) * h)) for p in L[3]] for k, h in (((.93, .52), (.60, .93)) if low else ((.965, .34), (.86, .68), (.66, .90), (.36, .985)))]
    fs = outward(quads(dome, True, False), m); c = sum(dome[-1], Vector()) / n; fs += outward([[dome[-1][j], dome[-1][(j + 1) % n], c + UP * .006] for j in every], m); p = Part("", fs)
    if stripes:                                             # (inner edge, outer edge, colour)
        p = cut(p, [((x * k, 0, 0), (1, 0, 0)) for x in stripes[:2] for k in (-1, 1)]); on = [f for f in p.faces if stripes[0] < abs((sum(f, Vector()) / len(f)).x) < stripes[1] and (sum(f, Vector()) / len(f)).z > zs[3] + .015]; b.add(Part("", on), stripes[2], SHINY); p = Part("", [f for f in p.faces if f not in on])
    b.add(p, roof, SHINY)
    if not low:
        rim = level(zs[0] + .012, .010); b.as_(SHINY)
        for p, q in zip(rim, rim[1:] + rim[:1]): b.pole(p, q, .011, strip="white", tint=CHROME, n=5, caps=False)
    return level


def deck(b, hw, y0, y1, z, e=.42, tint=BLACK):
    """What one sees through the windows: the dark inside, at the height of the sill."""
    r = [p + Vector((0, 0, z)) for p in outline(hw, y0, y1, e, [2 * PI * (k + .5) / 20 for k in range(20)])]; b.as_(MATT).face(r, [(0, .5)] * 20, "white", tint)


def seat_back(b, x, y, z, w=.40, h=.42, tint=SEAT):
    b.as_(MATT)
    for i in (-1, 0, 1): b.pad((x + i * w * .31, y, z + h / 2), (w * .33, .12, h), tint if i else mul(tint, 1.10), .045, (-.14, 0))


def disc_wheel(name, c, R, W, side, low, rim=IVORY, hub=CHROME, wall=IVORY):
    """A classic wheel: fat tyre, pale wall, painted steel disc, chrome cap."""
    c = Vector(c); w = V(name, c, low); w.as_(MATT).ring(c, R - W * .42, W * .42, 'x', 26, 9, RUBBER, flat=1.18)
    for s in ((side,) if low else (side, -side)):
        f = s < 0; x = lambda d: c + Vector((s * d, 0, 0))
        w.as_(MATT).turned(x(W * .30), [(R * .73, 0), (R * .70, W * .14), (R * .60, W * .15)], 'x', 22, wall, flip=f)
        w.as_(SHINY).turned(x(W * .20), [(R * .63, W * .12), (R * .56, W * .16), (R * .50, W * .02), (R * .30, W * .10), (R * .24, W * .10)], 'x', 22, rim, flip=f)
        w.turned(x(W * .24), [(R * .26, 0), (R * .25, W * .16), (R * .15, W * .26), (0, W * .29)], 'x', 14, hub, flip=f)
        if not low:
            for i in range(8): a = 2 * PI * i / 8; w.as_(MATT).turned(x(W * .28) + Vector((0, math.cos(a), math.sin(a))) * R * .43, [(R * .055, 0), (0, .002)], 'x', 6, BLACK, flip=f)
    shade([w], False, .30); return w


def arch(b, s, cy, cz, R, x0, x1, thick, low, tint=WHITE, code=PAINT, a0=.0, a1=1.0, lip=.030):
    """A round mudguard over a wheel, from the body (x0) out to x1."""
    n = 9 if low else 16; rows = []
    for i in range(n + 1):
        a = PI * (a0 + (a1 - a0) * i / n); d = Vector((0, math.cos(a), math.sin(a))); o = Vector((0, cy, cz)); r = R; P = lambda x, q: o + d * q + Vector((s * x, 0, 0))
        rows.append([P(x0, r), P(x1 - lip, r), P(x1, r + lip * .5), P(x1 - lip * .4, r + thick * .75), P(x1 - (x1 - x0) * .45, r + thick), P(x0, r + thick)])
    m = lambda c: Vector((s * (x0 + x1) / 2, cy + (c.y - cy) * .0 + (c - Vector((c.x, cy, cz))).normalized().y * (R + thick * .5), cz + (c - Vector((c.x, cy, cz))).normalized().z * (R + thick * .5)))
    b.add(Part("", outward(quads(rows, True, False), m)), tint, code)
    q = [Vector((s * (x0 + .006), cy + math.cos(a) * (R + .01), max(cz - R * .28, cz + math.sin(a) * (R + .01)))) for a in (2 * PI * k / 24 for k in range(24))]; b.as_(MATT).face(q if s > 0 else q[::-1], [(0, .5)] * 24, "white", BLACK)


def lamp(b, c, r, tint=WARM, rim=CHROME, deep=.06, low=False, axis='y', flip=False):
    c = Vector(c); n = 12 if low else 18
    b.as_(SHINY).turned(c, [(r * .95, -deep), (r * 1.20, -deep * .2), (r * 1.20, .006), (r, .014)], axis, n, rim, flip=flip); d = Vector((0, 1, 0)) if axis == 'y' else Vector((1, 0, 0)); b.as_(LAMP).turned(c + d * (.010 * (-1 if flip else 1)), [(r, 0), (r * .75, r * .20), (0, r * .32)], axis, n, tint, flip=flip)


def plate(b, y, z, w=.34, back=True, x=0.0):
    s = -1 if back else 1; b.as_(MATT).pad((x, y, z), (w, .022, .11), IVORY, .010); b.pad((x, y + s * .013, z + .012), (w * .72, .006, .035), (0.18, 0.42, 0.30), .002); b.pad((x, y + s * .013, z - .028), (w * .50, .006, .018), (0.18, 0.42, 0.30), .002)


def steering(c, lean, low, r=.165):
    st = V("steering", c, low); tilt = Matrix.Translation(c) @ Matrix.Rotation(math.radians(lean), 4, 'X'); st.stack.append(tilt); st.as_(MATT).ring((0, 0, 0), r, .016, 'z', 24, 7, COAL)
    for a in (PI / 2, PI * 1.17, PI * 1.83): st.as_(SHINY).pole((math.cos(a) * .03, math.sin(a) * .03, 0), (math.cos(a) * r, math.sin(a) * r, 0), .010, strip="white", tint=CHROME, n=5, caps=False)
    st.as_(PAINT).turned((0, 0, -.01), [(.046, 0), (.040, .020), (0, .028)], 'z', 12, WHITE); st.stack.pop(); return st


def grille(b, skin, z, w, h, bars, low, out=.018, e=1.0):
    """An open mouth with chrome bars; it follows the nose."""
    n = 16 if low else 28; ring = [skin(w * power(math.cos(a), e), z + h * power(math.sin(a), e), True, out) for a in (2 * PI * k / n for k in range(n))]; c = skin(0, z, True, out)
    for p, q in zip(ring, ring[1:] + ring[:1]): b.as_(MATT).face([c, q, p], [(0, .5)] * 3, "white", BLACK)
    b.as_(SHINY)
    for p, q in zip(ring, ring[1:] + ring[:1]): b.pole(p, q, .020, strip="white", tint=CHROME, n=6, caps=False)
    for i in range(bars):
        d = -1 + 2 * (i + 1) / (bars + 1); k = w * power(max(0.0, 1 - abs(d) ** (2 / e)) ** .5, e) * .97; b.tube([skin(x, z + d * h, True, out + .008) for x in (-k, -k * .5, 0, k * .5, k)], .009, 5, CHROME, caps=False)


def flower(m, c, r, axis, petal, heart, low, flip=False, n=6):
    """A painted flower, flat on a side."""
    c = Vector(c); ax = "xyz".index(axis); i, j = [k for k in range(3) if k != ax]; s = -1 if flip else 1
    for k in range(n):
        a = 2 * PI * k / n; q = [0, 0, 0]; q[i] = math.cos(a) * r * .58; q[j] = math.sin(a) * r * .58; m.as_(MATT).turned(c + Vector(q), [(r * .42, 0), (r * .30, .004), (0, .005)], axis, 6 if low else 9, petal, flip=flip)
    q = [0, 0, 0]; q[ax] = .003 * s; m.turned(c + Vector(q), [(r * .30, 0), (r * .2, .005), (0, .006)], axis, 6 if low else 9, heart, flip=flip)


def bumper(b, y, z, w, front, r=.040, tint=IVORY, wrap=.16):
    s = 1 if front else -1; b.as_(SHINY).tube([(-w, y - s * wrap, z), (-w * .92, y - s * .02, z), (0, y + s * .035, z), (w * .92, y - s * .02, z), (w, y - s * wrap, z)], r, 8, tint)
    for x in (-.24, .24): b.pad((x, y + s * .05, z + .015), (.05, .05, .13), CHROME, .018)


# =============================================================================
# cars
# =============================================================================

def mini(low):
    """The small classic car: round lamps, pale roof, two stripes."""
    b = V("body", low=low); g = V("glass", low=low); R = .315; ys = (.86, -.80)
    st = [(-1.40, .26, .44, .62, .75), (-1.375, .46, .37, .72, .62), (-1.28, .60, .30, .83, .52), (-1.08, .675, .26, .905, .48), (-.70, .70, .24, .935, .46), (0, .705, .24, .945, .46), (.45, .70, .24, .945, .46), (.80, .675, .25, .925, .48), (1.08, .62, .27, .875, .52), (1.28, .53, .31, .80, .56), (1.385, .39, .37, .70, .65), (1.415, .22, .44, .62, .78)]
    def look(c):
        up = c.z > .60
        if up and .055 < abs(c.x) < .150: return ((1.0, 0.90, 0.62), SHINY)
        return (COAL, MATT) if c.z < .285 else (WHITE, PAINT)
    skin = shell(b, st, low, look, [((x, 0, 0), (1, 0, 0)) for x in (-.150, -.055, .055, .150)] + [((0, 0, .285), (0, 0, 1))])
    zs = (.915, .965, 1.61, 1.70, 1.835); cabin(b, g, (.635, -1.02, .56), (.535, -.80, .22), zs, low, stripes=(.055, .150, (1.0, 0.90, 0.62))); deck(b, .60, -.97, .50, .950)
    for s in (-1, 1):
        for cy in ys: arch(b, s, cy, R + .02, R + .035, .64, .845, .070, low)
        b.as_(SHINY).pad((s * .765, .03, .285), (.13, .92, .055), COAL, .025)                                              # the running board
        lamp(b, skin(s * .455, .690, True, .050), .118, deep=.15, low=low); lamp(b, skin(s * .470, .505, True, .012), .040, AMBER, deep=.05, low=low)
        lamp(b, skin(s * .47, .66, False, .014), .060, TAIL, deep=.06, low=low, flip=True); lamp(b, skin(s * .47, .535, False, .010), .036, AMBER, deep=.05, low=low, flip=True)
        b.as_(MATT).tube([(s * .60, .50, .95), (s * .70, .52, .99), (s * .755, .515, 1.035)], .014, 6, CHROME); b.as_(SHINY).turned((s * .775, .50, 1.075), [(0, -.055), (.052, -.035), (.070, .010), (.068, .025)], 'y', 12, IVORY, flip=True); b.turned((s * .775, .474, 1.075), [(.060, 0), (0, .002)], 'y', 12, SKY, flip=True)
        b.as_(SHINY).pad((s * .708, -.34, .80), (.022, .13, .028), CHROME, .010)                                            # door handle
        if not low:                                                                                                         # door lines and a chrome spear
            x = s * .7075; b.as_(MATT).tube([(x, .33, .90), (x, .34, .44), (x, .22, .36), (x, -.40, .36), (x, -.45, .48), (x, -.45, .90)], .0045, 4, COAL, caps=False); b.as_(SHINY).tube([(s * .706, .52, .735), (s * .712, 0, .735), (s * .706, -.46, .735)], .010, 5, CHROME)
    # The face: an oval grille with bars, a badge, pale bumpers.
    grille(b, skin, .575, .280, .145, 5, low)
    b.as_(SHINY).turned(skin(0, .785), [(.042, -.02), (.036, .020), (0, .026)], 'y', 12, GOLD)
    bumper(b, 1.455, .385, .60, True); bumper(b, -1.435, .385, .60, False); plate(b, -1.415, .555, .32); plate(b, 1.505, .405, .26, False)
    b.as_(SHINY).tube([(.36, -1.20, .26), (.36, -1.46, .265)], .026, 8, CHROME); b.as_(SHINY).pad((0, -1.355, .70), (.16, .03, .035), CHROME, .012)
    # Inside: two brown seats, the dashboard, mirror.
    for x in (-.27, .27): seat_back(b, x if False else x, -.30, .92, .36, .40)
    b.as_(MATT).pad((0, .40, .985), (1.02, .16, .10), (0.36, 0.22, 0.15), .04)
    for x, r in ((-.09, .045), (.09, .045)): b.as_(LAMP).turned((x, .318, .995), [(r, 0), (0, .001)], 'y', 12, IVORY, flip=True)
    # A little suitcase strapped on behind: small journeys.
    b.as_(MATT).pad((0, -1.235, .945), (.52, .24, .17), (0.72, 0.36, 0.20), .035); [b.as_(MATT).pad((x, -1.235, .945), (.045, .250, .182), (0.95, 0.80, 0.50), .012) for x in (-.15, .15)]; b.as_(SHINY).pad((0, -1.362, .955), (.10, .02, .025), CHROME, .008)
    ln = steering((0, .245, 1.02), 58, low, .150); shade([b]); wheels = []
    for nme, s, cy in (("wheel_fl", -1, ys[0]), ("wheel_fr", 1, ys[0]), ("wheel_bl", -1, ys[1]), ("wheel_br", 1, ys[1])): wheels.append(disc_wheel(nme, (s * .735, cy, R), R, .20, s, low))
    return [b, g, ln] + wheels, {"seat": (0, -.13, .555), "grip_l": (-.145, .215, 1.065), "grip_r": (.145, .215, 1.065), "foot_l": (-.13, .42, .42), "foot_r": (.13, .42, .42), "sticker": (.712, -.06, .60), "lamp_l": (-.47, 1.34, .69), "lamp_r": (.47, 1.34, .69)}


def sports(low):
    """The little racing car: low, open, a wing behind, number 5."""
    b = V("body", low=low); g = V("glass", low=low); R = .30; ys = (.86, -.80); STR = (0.98, 0.97, 0.94)
    st = [(-1.42, .34, .40, .62, .62), (-1.39, .54, .34, .72, .54), (-1.26, .66, .27, .790, .46), (-.95, .72, .23, .820, .44), (-.45, .735, .21, .810, .44), (0, .735, .21, .800, .44), (.45, .72, .21, .785, .45), (.85, .68, .22, .735, .48), (1.15, .61, .24, .655, .52), (1.36, .49, .27, .565, .56), (1.47, .33, .31, .490, .65), (1.50, .18, .35, .45, .8)]
    def look(c):
        if c.z > .45 and abs(c.x) < .095: return (STR, SHINY)
        if c.z > .45 and .125 < abs(c.x) < .150: return (STR, SHINY)
        return (COAL, MATT) if c.z < .275 else (WHITE, PAINT)
    skin = shell(b, st, low, look, [((x, 0, 0), (1, 0, 0)) for x in (-.150, -.125, -.095, .095, .125, .150)] + [((0, 0, .275), (0, 0, 1))])
    # The open place for the driver: a dark well with a padded rim, a headrest hump behind.
    n = 16 if low else 28; rim = [Vector((.50 * power(math.cos(a), .62), -.14 + .47 * power(math.sin(a), .62), .822)) for a in (2 * PI * k / n for k in range(n))]; b.as_(MATT).face([p - UP * .004 for p in rim], [(0, .5)] * n, "white", BLACK)
    for p, q in zip(rim, rim[1:] + rim[:1]): b.pole(p, q, .034, strip="white", tint=(0.22, 0.22, 0.25), n=6 if low else 8, caps=False)
    b.as_(PAINT).pad((0, -.80, .87), (.44, .52, .20), WHITE, .095, (.10, 0)); b.as_(SHINY).pad((0, -.80, .938), (.17, .44, .09), STR, .04, (.10, 0))
    seat_back(b, 0, -.46, .80, .46, .40, (0.80, 0.26, 0.22))
    # A low curved windscreen.
    m = 6 if low else 10; lo_, hi_ = [], []
    for k in range(m + 1): a = PI * (.13 + .74 * k / m); lo_.append(Vector((.555 * math.cos(a), .16 + .30 * math.sin(a), .80))); hi_.append(Vector((.485 * math.cos(a), .06 + .22 * math.sin(a), 1.015)))
    for k in range(m): g.as_(SHINY).face([lo_[k], lo_[k + 1], hi_[k + 1], hi_[k]], [(0, .5)] * 4, "white", (0.80, 0.93, 1.0), True); b.as_(SHINY).pole(hi_[k], hi_[k + 1], .013, strip="white", tint=CHROME, n=5, caps=False)
    for s in (-1, 1):
        for cy in ys: arch(b, s, cy, R + .01, R + .035, .68, .875, .062, low)
        for z, r in ((.565, .078),): lamp(b, skin(s * .400, z, True, .030), r, deep=.12, low=low)
        lamp(b, skin(s * .235, .505, True, .012), .040, AMBER, deep=.06, low=low)
        for x in (.50, .36): lamp(b, skin(s * x, .62, False, .012), .050, TAIL if x > .4 else AMBER, deep=.05, low=low, flip=True)
        b.as_(MATT).turned((s * .737, .05, .535), [(.170, -.03), (.170, .006), (0, .007)], 'x', 16 if low else 28, STR, flip=s < 0)      # the round field for the number
        five(b, (s * .7455, .05, .535), .105, s)
        b.as_(PAINT).pad((s * .70, .36, .895), (.12, .07, .085), WHITE, .03); b.as_(MATT).tube([(s * .62, .40, .80), (s * .69, .37, .87)], .012, 5, COAL); b.as_(SHINY).pad((s * .70, .323, .895), (.09, .010, .06), SKY, .014)
        b.as_(MATT).pad((s * .735, .03, .255), (.12, 1.00, .07), COAL, .025)
        b.pad((s * .46, -1.28, .925), (.045, .16, .30), COAL, .015, (.16, 0)); b.as_(SHINY).tube([(s * .30, -1.25, .29), (s * .30, -1.50, .30)], .040, 9, CHROME); b.as_(MATT).turned((s * .30, -1.502, .30), [(.030, 0), (0, .001)], 'y', 10, BLACK, flip=True)
    b.as_(PAINT).pad((0, -1.33, 1.085), (1.30, .30, .045), WHITE, .02, (.12, 0)); [b.as_(MATT).pad((s * .655, -1.33, 1.085), (.030, .34, .15), COAL, .012, (.12, 0)) for s in (-1, 1)]; b.as_(SHINY).pad((0, -1.33, 1.110), (.19, .30, .010), STR, .004, (.12, 0))
    grille(b, skin, .405, .250, .062, 3, low, .012, .7); b.as_(MATT).pad((0, 1.44, .285), (.92, .26, .035), COAL, .015); plate(b, -1.445, .455, .30)
    b.as_(MATT).tube([(-.30, 1.02, .725), (.30, 1.02, .725)], .010, 5, COAL); [b.as_(MATT).pad((x, .62, .775), (.14, .20, .012), COAL, .005, (.13, 0)) for x in (-.33, .33)]
    b.as_(MATT).pad((0, .30, .865), (.80, .13, .085), COAL, .035); [b.as_(LAMP).turned((x, .234, .872), [(.040, 0), (0, .001)], 'y', 12, IVORY, flip=True) for x in (-.10, .10)]
    ln = steering((0, .165, .945), 62, low, .150); shade([b]); wheels = []
    for nme, s, cy in (("wheel_fl", -1, ys[0]), ("wheel_fr", 1, ys[0]), ("wheel_bl", -1, ys[1]), ("wheel_br", 1, ys[1])): wheels.append(sport_wheel(nme, (s * .775, cy, R), R, .24, s, low))
    return [b, g, ln] + wheels, {"seat": (0, -.20, .60), "grip_l": (-.145, .140, .985), "grip_r": (.145, .140, .985), "foot_l": (-.13, .35, .36), "foot_r": (.13, .35, .36), "sticker": (.741, -.42, .54), "lamp_l": (-.40, 1.44, .565), "lamp_r": (.40, 1.44, .565)}


def five(b, c, h, s):
    """The number 5 on a side, of flat bars."""
    c = Vector(c); b.as_(MATT); D = lambda y, z, w, t, r=0.0: b.pad(c + Vector((0, s * y * h, z * h)), (.010, w * h, t * h), (0.12, 0.16, 0.30), .002, (r, 0))
    D(.02, .82, .95, .24); D(-.36, .45, .24, .85); D(-.02, .10, .80, .24); D(.36, -.30, .24, .62); D(-.02, -.70, .80, .24); D(-.40, -.52, .22, .24)


def sport_wheel(name, c, R, W, side, low):
    """Five thick spokes in a deep silver rim."""
    c = Vector(c); w = V(name, c, low); w.as_(MATT).ring(c, R - W * .30, W * .30, 'x', 26, 9, RUBBER, flat=1.65); f = side < 0; x = lambda d: c + Vector((side * d, 0, 0))
    w.as_(MATT).turned(x(W * .20), [(R * .70, 0), (0, .001)], 'x', 18, BLACK, flip=f); w.as_(SHINY).turned(x(W * .26), [(R * .78, W * .10), (R * .72, W * .18), (R * .66, W * .02)], 'x', 22, CHROME, flip=f)
    for i in range(5): a = 2 * PI * i / 5; d = Vector((0, math.cos(a), math.sin(a))); w.pole(x(W * .40) + d * R * .08, x(W * .30) + d * R * .70, .036, .026, strip="white", tint=CHROME, n=6)
    w.as_(PAINT).turned(x(W * .36), [(R * .20, 0), (R * .17, W * .16), (0, W * .20)], 'x', 12, WHITE, flip=f); w.as_(MATT).turned(x(-W * .3), [(R * .72, 0), (0, .002)], 'x', 16, BLACK, flip=not f); shade([w], False, .30); return w


def pickup(low):
    """A little lorry of the village road: painted wooden sides, mangoes and sacks on it."""
    b = V("body", low=low); g = V("glass", low=low); R = .335; ys = (.88, -.86)
    st = [(-.53, .60, .32, .90, .40), (-.51, .68, .28, .96, .38), (.10, .70, .27, .975, .38), (.52, .69, .27, .965, .40), (.80, .60, .28, .945, .42), (1.12, .53, .30, .915, .44), (1.30, .48, .33, .87, .50), (1.38, .38, .38, .80, .60), (1.40, .22, .46, .70, .8)]
    skin = shell(b, st, low, lambda c: (COAL, MATT) if c.z < .315 else (WHITE, PAINT), [((0, 0, .315), (0, 0, 1))])
    zs = (.945, 1.00, 1.64, 1.73, 1.855); cabin(b, g, (.640, -.52, .60), (.575, -.50, .32), zs, low, .34, .075, False); deck(b, .60, -.48, .54, .985)
    for s in (-1, 1):
        arch(b, s, ys[0], R + .02, R + .040, .50, .870, .075, low); lamp(b, (s * .60, 1.235, .800), .112, deep=.04, low=low); b.as_(PAINT).turned((s * .60, .99, .800), [(0, 0), (.085, .03), (.135, .12), (.146, .22), (.120, .23)], 'y', 14, WHITE); lamp(b, (s * .63, 1.262, .600), .036, AMBER, deep=.05, low=low)
        b.as_(SHINY).pad((s * .755, .10, .300), (.17, .72, .055), COAL, .025); b.as_(SHINY).pad((s * .702, -.10, .80), (.022, .13, .028), CHROME, .010)
        b.as_(MATT).tube([(s * .60, .54, 1.00), (s * .72, .57, 1.06), (s * .775, .56, 1.13)], .014, 6, CHROME); b.as_(SHINY).pad((s * .80, .55, 1.17), (.13, .045, .15), COAL, .03); b.pad((s * .80, .524, 1.17), (.10, .010, .12), SKY, .02)
        if not low: x = s * .7035; b.as_(MATT).tube([(x, .50, .93), (x, .50, .40), (x, -.20, .37), (x, -.26, .46), (x, -.26, .93)], .0045, 4, COAL, caps=False)
    grille(b, skin, .630, .225, .190, 6, low, .030, .55); b.as_(SHINY).turned(skin(0, .885, True, .0), [(.040, -.03), (.034, .022), (0, .030)], 'y', 12, GOLD)
    bumper(b, 1.505, .395, .66, True, .045); plate(b, 1.560, .420, .28, False)
    # The bed: dark beams, painted boards in frames, chains, a tailgate with flowers.
    y0, y1, hw, z0, z1 = -1.56, -.58, .72, .62, 1.06; b.as_(MATT).box((0, (y0 + y1) / 2, .56), (1.40, y1 - y0, .10), "darkwood", (0.62, 0.42, 0.28), along='y'); [b.box((x, -.55, .43), (.09, 1.70, .12), "white", COAL) for x in (-.34, .34)]
    boards = [(BLUE, YELLOW), (IVORY, RED), (YELLOW, GREEN)]
    for s in (-1, 1):
        x = s * hw
        for k, (t, _) in enumerate(boards): z = z0 + (z1 - z0) * (k + .5) / 3; b.as_(MATT).pad((x, (y0 + y1) / 2, z), (.045, y1 - y0 - .04, (z1 - z0) / 3 - .012), t if k != 1 else IVORY, .010)
        for k in range(4): y = y0 + (y1 - y0) * k / 3; b.as_(MATT).pad((x + s * .020, y + (.03 if k == 0 else -.03 if k == 3 else 0), (z0 + z1) / 2 + .02), (.050, .070, z1 - z0 + .10), RED, .014)
        for k in range(3): y = y0 + (y1 - y0) * (k + .5) / 3; flower(b, (x + s * .024, y, (z0 + z1) / 2), .075, 'x', MAGENTA if k % 2 else ORANGE, YELLOW, low, s < 0)
        b.as_(MATT).pad((x + s * .004, (y0 + y1) / 2, z1 + .035), (.075, y1 - y0 + .05, .045), GOLD if False else (0.95, 0.72, 0.22), .014)
        b.as_(MATT).pad((s * .74, ys[1], .585), (.24, .82, .035), COAL, .012); b.pad((s * .74, -1.30, .30), (.20, .022, .24), RUBBER, .008)
    for y, t in ((y0, 1), (y1, 0)):
        for k, (c1, _) in enumerate(boards): z = z0 + (z1 - z0) * (k + .5) / 3; b.as_(MATT).pad((0, y, z), (1.36, .045, (z1 - z0) / 3 - .012), c1 if k != 1 else IVORY, .010)
        for x in (-.66, 0, .66) if False else (-.66, .66): b.pad((x, y - .012 * t, (z0 + z1) / 2 + .02), (.070, .055, z1 - z0 + .10), RED, .014)
    for x, c1 in ((-.40, MAGENTA), (0, RED), (.40, ORANGE)): flower(b, (x, y0 - .025, (z0 + z1) / 2), .085 if x else .115, 'y', c1, YELLOW, low, True)
    for s in (-1, 1): lamp(b, (s * .56, y0 - .035, .565), .050, TAIL, deep=.03, low=low, flip=True); lamp(b, (s * .43, y0 - .035, .565), .034, AMBER, deep=.03, low=low, flip=True)
    plate(b, y0 - .045, .540, .32); b.as_(SHINY).tube([(-.66, y0 - .06, .42), (.66, y0 - .06, .42)], .034, 8, IVORY)
    # What it carries: a crate of mangoes, two jute sacks, bananas.
    b.as_(MATT).pad((-.36, -.90, .78), (.52, .50, .30), (0.86, 0.62, 0.38), .02, strip="wood"); mango_ = [(0.98, 0.72, 0.16), (0.96, 0.56, 0.16), (0.72, 0.80, 0.26)]
    for k in range(7 if low else 13): a = k * 2.4; r = .055 * math.sqrt(k); b.as_(SHINY).turned((-.36 + math.cos(a) * r * 1.1, -.90 + math.sin(a) * r, .945 + .05 * (1 - r / .2)), [(0, -.055), (.045, -.030), (.058, .008), (.036, .048), (0, .060)], 'z', 8, mango_[k % 3])
    for c, w, a in (((.34, -.86, .82), .23, .2), ((.20, -1.27, .80), .22, -.3)):
        b.as_(MATT).turned(c, [(w * .55, -.20), (w * .98, -.15), (w * 1.02, 0), (w * .90, .14), (w * .42, .20), (w * .20, .22), (w * .34, .29), (0, .27)], 'z', 14, (0.86, 0.70, 0.46), "thatch", 1.2)
    b.as_(MATT).pad((-.30, -1.34, .76), (.40, .30, .22), (0.42, 0.70, 0.30), .08)
    seat_back(b, 0, -.36, .95, .54, .36); b.as_(MATT).pad((0, .44, 1.02), (1.02, .16, .11), (0.32, 0.22, 0.17), .04); [b.as_(LAMP).turned((x, .358, 1.03), [(.045, 0), (0, .001)], 'y', 12, IVORY, flip=True) for x in (-.09, .09)]
    ln = steering((0, .30, 1.05), 55, low, .155); shade([b]); wheels = []
    for nme, s, cy, W in (("wheel_fl", -1, ys[0], .20), ("wheel_fr", 1, ys[0], .20), ("wheel_bl", -1, ys[1], .24), ("wheel_br", 1, ys[1], .24)): wheels.append(disc_wheel(nme, (s * .755, cy, R), R, W, s, low, RED, IVORY, RUBBER_L))
    return [b, g, ln] + wheels, {"seat": (0, -.06, .575), "grip_l": (-.15, .272, 1.095), "grip_r": (.15, .272, 1.095), "foot_l": (-.13, .52, .44), "foot_r": (.13, .52, .44), "sticker": (.707, .22, .62), "lamp_l": (-.60, 1.27, .80), "lamp_r": (.60, 1.27, .80)}


# =============================================================================
# three wheels
# =============================================================================

def cng(low):
    """The green three-wheeler: round nose, big window, a dark hood, bars at the sides; open behind the driver."""
    b = V("body", low=low); g = V("glass", low=low); R = .285; fy, ry = 1.02, -.72; f = V("fork", (0, .70, 1.02), low); CAGE = (0.92, 0.76, 0.24)
    st = [(-1.18, .56, .34, .84, .40), (-1.14, .66, .30, .90, .36), (-.70, .69, .28, .92, .34), (-.30, .685, .28, .86, .34), (-.10, .67, .28, .62, .34), (.10, .65, .28, .44, .36), (.45, .60, .28, .46, .36), (.60, .56, .28, .86, .40), (.80, .47, .30, .98, .46), (1.00, .36, .38, .96, .52), (1.14, .26, .50, .86, .62), (1.18, .16, .60, .76, .8)]
    skin = shell(b, st, low, lambda c: (COAL, MATT) if c.z < .33 else ((1.0, 0.88, 0.40), SHINY) if .63 < c.z < .68 else (WHITE, PAINT), [((0, 0, z), (0, 0, 1)) for z in (.33, .63, .68)])
    # The hood: canvas over hoops, with a pale seam; the window in front leans back.
    n = 10 if low else 16; ys = [-1.16, -.80, -.30, .20, .52, .60]; hood = []
    for k, y in enumerate(ys):
        w = .66 - .04 * max(0, k - 2) ** 1.2; h = 1.94 - (.05 if k == 0 else 0) - .03 * max(0, k - 3); hood.append([Vector((w * power(math.cos(a), .42), y, 1.54 + (h - 1.54) * power(math.sin(a), .55))) for a in (PI * i / n for i in range(n + 1))])
    m = lambda c: Vector((0, c.y, 1.2)); b.add(Part("", outward(quads(hood, False, False), m)), COAL, MATT); b.add(Part("", [f_[::-1] for f_ in outward(quads([[p * 1 - UP * .012 for p in r_] for r_ in hood], False, False), m)]), (0.34, 0.32, 0.30), MATT)
    for r_ in (hood[0], hood[2], hood[-1]):
        for p, q in zip(r_, r_[1:]): b.as_(MATT).pole(p, q, .020, strip="white", tint=CAGE, n=5, caps=False)
    c = sum(hood[0], Vector()) / len(hood[0]); back = [p for p in hood[0]]
    for i in range(2, n - 2 + 1 - 1): pass
    b.as_(MATT).pad((0, -1.165, 1.82), (1.06, .03, .16), COAL, .012)
    for s in (-1, 1):
        for y, z0, x in ((-1.09, .84, .610), (-.30, .86, .650), (.56, .84, .530)): b.as_(MATT).pole((s * x, y, z0), (s * {-1.09: .655, -.30: .655, .56: .57}[y], y - (.06 if y < -1 else 0), 1.56), .024, strip="white", tint=CAGE, n=7)
        # The iron net beside the passengers.
        for k in range(3 if low else 6): y = -1.02 + (.62 / (2 if low else 5)) * k; b.as_(SHINY).pole((s * .665, y, .90), (s * .662, y, 1.54), .008, strip="white", tint=CAGE, n=5, caps=False)
        for z in (1.10, 1.32): b.pole((s * .668, -1.12, z), (s * .668, -.31, z), .008, strip="white", tint=CAGE, n=5, caps=False)
        b.as_(MATT).tube([(s * .60, .56, 1.08), (s * .72, .62, 1.10), (s * .74, .62, 1.18)], .012, 5, COAL); b.as_(SHINY).pad((s * .75, .62, 1.24), (.12, .035, .13), COAL, .025); b.pad((s * .75, .600, 1.24), (.095, .008, .105), SKY, .018)
        lamp(b, (s * .50, -1.165, .72), .052, TAIL, deep=.04, low=low, flip=True); lamp(b, (s * .50, -1.165, .59), .034, AMBER, deep=.04, low=low, flip=True)
        arch(b, s, ry, R + .02, R + .035, .60, .800, .055, low); b.as_(MATT).pad((s * .70, -1.08, .24), (.18, .02, .20), RUBBER, .008)
    # The window with its frame.
    lo_, hi_ = [], []; k_ = 6 if low else 10
    for i in range(k_ + 1): a = PI * (.10 + .80 * i / k_); lo_.append(Vector((.555 * math.cos(a), .585 + .20 * math.sin(a), .93))); hi_.append(Vector((.545 * math.cos(a), .535 + .10 * math.sin(a), 1.75)))
    for i in range(k_): g.as_(SHINY).face([lo_[i], lo_[i + 1], hi_[i + 1], hi_[i]], [(0, .5)] * 4, "white", (0.80, 0.93, 1.0), True); b.as_(MATT).pole(lo_[i], lo_[i + 1], .022, strip="white", tint=CAGE, n=5, caps=False); b.pole(hi_[i], hi_[i + 1], .022, strip="white", tint=CAGE, n=5, caps=False)
    b.pole(lo_[0], hi_[0], .022, strip="white", tint=CAGE, n=5); b.pole(lo_[-1], hi_[-1], .022, strip="white", tint=CAGE, n=5); b.as_(MATT).tube([(-.10, .80, .96), (.06, .755, 1.22)], .008, 4, COAL)
    lamp(b, skin(0, .800, True, .050), .120, deep=.16, low=low)
    for s in (-1, 1): lamp(b, skin(s * .20, .615, True, .015), .038, AMBER, deep=.06, low=low)
    # Seats: the driver's little one, the wide red one behind with a white band.
    b.as_(MATT).box((0, .22, .455), (1.16, .60, .03), "white", (0.26, 0.26, 0.28)); b.pad((0, .02, .520), (.50, .42, .12), (0.30, 0.22, 0.18), .05); b.pad((0, .02, .595), (.50, .42, .10), SEAT, .045); seat_back(b, 0, -.22, .64, .46, .34)
    b.pad((0, -.66, .93), (1.16, .52, .13), (0.80, 0.24, 0.22), .05); b.pad((0, -.98, 1.10), (1.16, .13, .34), (0.80, 0.24, 0.22), .05, (-.12, 0)); b.pad((0, -.965, 1.235), (1.12, .13, .05), IVORY, .02, (-.12, 0))
    # Behind: a painted board with a flower between two leaves.
    b.as_(MATT).pad((0, -1.168, .70), (.62, .030, .26), IVORY, .012); flower(b, (0, -1.186, .70), .105, 'y', MAGENTA, YELLOW, low, True)
    for s in (-1, 1): flower(b, (s * .20, -1.186, .70), .060, 'y', ORANGE, YELLOW, low, True, 5); b.as_(MATT).turned((s * .105, -1.184, .64), [(.035, 0), (0, .004)], 'y', 5, GREEN, flip=True)
    plate(b, -1.175, .475, .30); b.as_(SHINY).tube([(-.60, -1.22, .345), (.60, -1.22, .345)], .028, 7, IVORY)
    # The handlebar turns with the front wheel and its mudguard.
    f.as_(SHINY).tube([(0, .72, 1.00), (0, .82, .80), (0, fy - .04, .52)], .026, 7, STEEL); f.tube([(-.30, .480, 1.090), (-.16, .650, 1.075), (.16, .650, 1.075), (.30, .480, 1.090)], .018, 7, CHROME); [f.as_(MATT).pole((s * .235, .559, 1.083), (s * .311, .467, 1.091), .027, strip="white", tint=COAL, n=8) for s in (-1, 1)]
    f.as_(MATT).pad((0, .70, 1.10), (.22, .10, .08), COAL, .03); f.as_(LAMP).turned((0, .655, 1.128), [(.036, 0), (0, .001)], 'y', 10, IVORY, flip=True)
    rows = []; k_ = 8 if low else 14
    for i in range(k_ + 1):
        a = PI * (.06 + .80 * i / k_); d = Vector((0, math.cos(a), math.sin(a))); rows.append([Vector((x, fy, R)) + d * (R + .035 + dz) for x, dz in ((-.13, -.04), (-.115, .022), (0, .045), (.115, .022), (.13, -.04))])
    f.add(Part("", outward(quads(rows, False, False), lambda c: Vector((0, fy, R)))), WHITE, PAINT); f.as_(SHINY); [f.pole((s * .13, fy, R), (s * .10, fy - .08, .66), .018, strip="white", tint=STEEL, n=6) for s in (-1, 1)]
    shade([b]); shade([f], False, .3); wheels = [disc_wheel("wheel_f", (0, fy, R), R, .15, 1, False if not low else True, IVORY, CHROME, RUBBER_L)] + [disc_wheel(nme, (s * .70, ry, R), R, .16, s, low, IVORY, CHROME, RUBBER_L) for nme, s in (("wheel_bl", -1), ("wheel_br", 1))]
    return [b, g, f] + wheels, {"seat": (0, .09, .715), "grip_l": (-.273, .513, 1.108), "grip_r": (.273, .513, 1.108), "foot_l": (-.15, .42, .48), "foot_r": (.15, .42, .48), "sticker": (.700, -.50, .50), "lamp_l": (0, 1.24, .80)}


def spoke_wheel(name, c, R, w_, low, n=20, tint=CHROME, tyre_=RUBBER, hub=PAINT):
    c = Vector(c); w = V(name, c, low); w.ring(c, R - w_, w_, 'x', 28, 8, tyre_, flat=1.05); w.as_(SHINY).ring(c, R - w_ * 2.0, .014, 'x', 28, 6, tint, flat=1.7); k = n // 2 if low else n
    for i in range(k): a = 2 * PI * i / k; d = Vector((0, math.cos(a), math.sin(a))); e = Vector((0, -d.z, d.y)); s = .030 if i % 2 else -.030; w.pole(c + Vector((s, 0, 0)) + e * .026, c + d * (R - w_ * 2.0), .0045, strip="white", tint=tint, n=5, caps=False)
    w.as_(hub).turned(c - Vector((.045, 0, 0)), [(0, 0), (.030, .004), (.036, .02), (.024, .045), (.036, .07), (.030, .086), (0, .09)], 'x', 10, WHITE); w.as_(LAMP).pad(c + Vector((0, 0, R * .52)), (.018, .05, .085), AMBER, .008); shade([w], False, .2); return w


def guard(m, c, R, a0, a1, w, low, tint=WHITE, code=PAINT, lift=.03):
    """A narrow mudguard over a cycle's wheel; angles in half turns from the front."""
    c = Vector(c); n = 8 if low else 14; rows = []
    for i in range(n + 1): a = PI * (a0 + (a1 - a0) * i / n); d = Vector((0, math.cos(a), math.sin(a))); rows.append([c + d * (R + lift + dz) + Vector((x, 0, 0)) for x, dz in ((-w, -.028), (-w * .8, .008), (0, .022), (w * .8, .008), (w, -.028))])
    m.add(Part("", outward(quads(rows, False, False), lambda q: c)), tint, code)
    m.add(Part("", [f[::-1] for f in outward(quads([[p + (c - p).normalized() * .006 for p in r] for r in rows], False, False), lambda q: c)]), (0.30, 0.30, 0.33), MATT)


def rickshaw(low):
    """The painted rickshaw of Dhaka: cycle in front, a throne with a flowered hood behind."""
    b = V("body", low=low); R = .335; RB = .345; hubs = (Vector((0, 1.16, R)), Vector((0, -.62, RB))); crank = Vector((0, .42, .30)); fr = (0.12, 0.42, 0.50); f = V("fork", (0, .93, .90), low)
    b.as_(PAINT).tube([(0, .925, .80), (0, .46, .33)], .028, 8, WHITE); b.tube([(0, .915, .90), (0, .30, .74)], .024, 8, WHITE); b.tube([(0, .42, .30), (0, .245, .86)], .025, 8, WHITE); b.as_(SHINY).tube([(0, .255, .80), (0, .235, .92)], .020, 7, CHROME)
    b.as_(MATT).pad((0, .215, .920), (.20, .27, .075), SEAT, .035); b.pad((0, .32, .915), (.10, .14, .055), SEAT, .025)
    for s in (-1, 1): b.as_(PAINT).tube([(s * .02, .42, .30), (s * .10, .10, .33), (s * .34, -.18, .40), (s * .40, -.95, .42)], .022, 7, WHITE)
    b.as_(SHINY).pole((-.56, -.62, RB), (.56, -.62, RB), .022, strip="white", tint=STEEL, n=8); b.as_(MATT).tube([(.055, .42, .385), (.055, -.62, RB + .045)], .007, 5, COAL, caps=False); b.tube([(.055, .42, .215), (.055, -.62, RB - .045)], .007, 5, COAL, caps=False); b.as_(SHINY).ring((.055, -.62, RB), .045, .008, 'x', 12, 5, STEEL)
    # The box: painted sides with flowers, a foot board, brass edges.
    y0, y1 = -1.00, -.26; b.as_(PAINT).pad((0, (y0 + y1) / 2, .60), (.94, y1 - y0, .30), WHITE, .05); b.as_(MATT).pad((0, -.10, .435), (.86, .36, .035), "x" and (0.72, 0.46, 0.27), .012, strip="wood")
    for s in (-1, 1):
        b.as_(MATT).pad((s * .474, (y0 + y1) / 2, .61), (.012, .56, .20), IVORY, .004); flower(b, (s * .482, (y0 + y1) / 2, .61), .080, 'x', MAGENTA, YELLOW, low, s < 0); [flower(b, (s * .482, (y0 + y1) / 2 + d, .61), .050, 'x', ORANGE, RED, low, s < 0, 5) for d in (-.18, .18)]
        b.as_(SHINY).tube([(s * .47, y0, .755), (s * .47, y1 + .02, .755), (s * .47, y1 + .03, .47)], .014, 6, GOLD); guard(b, (s * .575, -.62, RB), RB, .12, .92, .055, low, (0.98, 0.80, 0.26), SHINY); b.as_(SHINY).tube([(s * .49, y1 + .02, .76), (s * .50, y1 + .04, .98), (s * .50, -.78, 1.02)], .016, 7, CHROME)
    b.as_(MATT).pad((0, -.62, .815), (.88, .66, .12), (0.84, 0.18, 0.28), .05); b.pad((0, -.97, 1.05), (.88, .13, .44), (0.84, 0.18, 0.28), .05, (-.10, 0)); [b.pad((x, -.895, 1.06), (.012, .010, .34), (1.0, 0.82, 0.30), .003, (-.10, 0)) for x in (-.29, -.145, 0, .145, .29)]
    # The hood, half open: hoops from a hinge at the arm rest, cloth of four colours with golden seams.
    hinge = Vector((0, -.80, .96)); cols = [(0.84, 0.18, 0.28), (0.98, 0.74, 0.20), (0.10, 0.52, 0.55), (0.90, 0.36, 0.52), (0.30, 0.62, 0.30)]; n = 10 if low else 16; hoops = []
    for k in range(6):
        a = math.radians(168 - 17.5 * k); L = .70 - .012 * k; d = Vector((0, math.cos(a), math.sin(a))); hoops.append([hinge + Vector((.50 * power(math.cos(t), .55), 0, 0)) + d * (L * power(math.sin(t), .60)) for t in (PI * i / n for i in range(n + 1))])
    m = lambda c: hinge + Vector((0, -.05, .15))
    for k in range(5):
        fs = outward(quads([hoops[k], hoops[k + 1]], False, False), m); b.add(Part("", fs), cols[k], MATT); b.add(Part("", [[p + (hinge - p).normalized() * .010 for p in q][::-1] for q in fs]), mul(cols[k], .62), MATT)
    for k, h in enumerate(hoops):
        b.as_(SHINY)
        for p, q in zip(h, h[1:]): b.pole(p, q, .014 if k in (0, 5) else .009, strip="white", tint=GOLD, n=5, caps=False)
    if not low:
        for k in range(12): p = hoops[5][2 + k] if 2 + k < n - 1 else None; b.as_(MATT).turned(p + Vector((0, .012, -.020)), [(0, -.030), (.018, -.012), (.014, .010), (0, .016)], 'z', 6, YELLOW if k % 2 else MAGENTA) if p else None
    # The tin plate behind, the pride of every rickshaw: a peacock's fan of colours.
    b.as_(MATT).pad((0, y0 - .020, .575), (.84, .020, .30), IVORY, .008); b.pad((0, y0 - .026, .440), (.84, .014, .022), RED, .004); b.pad((0, y0 - .026, .712), (.84, .014, .022), RED, .004); o = Vector((0, y0 - .034, .485))
    for i in range(7 if low else 9): t = PI * (i + .5) / (7 if low else 9); q = o + Vector((math.cos(t) * .125, 0, math.sin(t) * .155)); b.turned(q, [(.034, 0), (0, .004)], 'y', 8, (BLUE, TEAL, GREEN)[i % 3], flip=True); b.turned(q - Vector((0, .004, 0)), [(.016, 0), (0, .003)], 'y', 6, YELLOW, flip=True)
    b.turned(o + Vector((0, -.003, .030)), [(.055, 0), (0, .006)], 'y', 10, BLUE, flip=True); [flower(b, (s * .30, y0 - .032, .575), .080, 'y', c_, YELLOW, low, True) for s, c_ in ((-1, MAGENTA), (1, ORANGE))]
    lamp(b, (.36, y0 - .030, .39), .034, TAIL, deep=.03, low=low, flip=True); lamp(b, (-.36, y0 - .030, .39), .034, TAIL, deep=.03, low=low, flip=True)
    # Fork, bars, bell, lamp, streamers; a garland.
    f.as_(SHINY).tube([(0, .905, 1.00), (0, .955, .74)], .024, 8, CHROME); [f.tube([(s * .030, .955, .74), (s * .055, 1.03, .62), (s * .055, 1.16, R)], .014, 6, CHROME) for s in (-1, 1)]; guard(f, hubs[0], R, -.05, .80, .045, low)
    f.tube([(-.285, .595, 1.045), (-.21, .78, 1.075), (0, .905, 1.03), (.21, .78, 1.075), (.285, .595, 1.045)], .015, 7, CHROME); [f.as_(MATT).pole((s * .258, .662, 1.056), (s * .290, .580, 1.043), .024, strip="white", tint=(0.84, 0.18, 0.28), n=8) for s in (-1, 1)]
    f.as_(SHINY).turned((.115, .845, 1.075), [(.030, 0), (.030, .016), (.018, .034), (0, .038)], 'z', 10, CHROME); lamp(f, (0, 1.030, .955), .050, deep=.07, low=low)
    for i in range(7 if low else 11): t = PI * i / (6 if low else 10); f.as_(MATT).turned((math.cos(t) * .15, .93 + .03 * math.sin(t), 1.02 - math.sin(t) * .10), [(0, -.026), (.026, -.010), (.027, .008), (0, .024)], 'z', 6, ORANGE if i % 2 else MARI)
    ck = V("crank", crank, low); ck.as_(SHINY).ring(crank + Vector((.055, 0, 0)), .078, .010, 'x', 20, 6, CHROME, flat=.8); ck.pole(crank - Vector((.10, 0, 0)), crank + Vector((.10, 0, 0)), .020, strip="white", tint=STEEL, n=8); arm = .125
    for i in range(5): a = 2 * PI * i / 5; ck.pole(crank + Vector((.055, 0, 0)), crank + Vector((.055, math.cos(a) * .075, math.sin(a) * .075)), .008, strip="white", tint=CHROME, n=5, caps=False)
    for s in (-1, 1): ck.tube([crank + Vector((s * .098, 0, 0)), crank + Vector((s * .104, 0, s * -arm))], .015, 6, CHROME)
    pd = []
    for nme, s in (("pedal_l", -1), ("pedal_r", 1)): c = crank + Vector((s * .165, 0, s * -arm)); p = V(nme, c, low); p.pad(c, (.105, .10, .030), COAL, .010); p.as_(LAMP); [p.pad(c + Vector((0, y, 0)), (.06, .012, .016), AMBER, .004) for y in (-.052, .052)]; pd.append(p)
    shade([b, f]); shade([ck], False, .3)
    return [b, f, ck, spoke_wheel("wheel_f", hubs[0], R, .034, low), spoke_wheel("wheel_bl", (-.575, -.62, RB), RB, .034, low), spoke_wheel("wheel_br", (.575, -.62, RB), RB, .034, low)] + pd, {"seat": (0, .262, 1.012), "grip_l": (-.275, .618, 1.066), "grip_r": (.275, .618, 1.066), "sticker": (.484, -.42, .61)}


# =============================================================================
# two wheels with an engine
# =============================================================================

def moped_wheel(name, c, R, w_, low, rim=IVORY):
    c = Vector(c); w = V(name, c, low); w.as_(MATT).ring(c, R - w_, w_, 'x', 24, 9, RUBBER, flat=1.1)
    for s in (-1, 1): x = lambda d: c + Vector((s * d, 0, 0)); w.as_(MATT).turned(x(w_ * .55), [(R - w_ * 1.6, 0), (R - w_ * 1.85, .006), (R - w_ * 2.05, .006)], 'x', 20, IVORY, flip=s < 0); w.as_(SHINY).turned(x(w_ * .4), [(R - w_ * 1.95, .008), (R * .42, .004), (R * .34, .020), (R * .16, .026), (0, .030)], 'x', 18, rim, flip=s < 0)
    if not low: [w.as_(MATT).turned(c + Vector((s * (w_ * .4 + .010), math.cos(a) * R * .44, math.sin(a) * R * .44)), [(.016, 0), (0, .002)], 'x', 6, BLACK, flip=s < 0) for s in (-1, 1) for a in (2 * PI * i / 6 for i in range(6))]
    shade([w], False, .3); return w


def egg(m, c, size, tint=WHITE, code=PAINT, low=False, e=.8, tilt=0.0, n=None, cutlow=None):
    """A soft body: an ellipsoid with flatter sides."""
    c = Vector(c); a, h = (12, 7) if low else (n or 20, 11); rows = []
    for i in range(1, h): t = -PI / 2 + PI * i / h; rows.append([Vector((size[0] * power(math.cos(p), e) * power(math.cos(t), e), size[1] * power(math.sin(t), .95), size[2] * power(math.sin(p), e) * power(math.cos(t), e))) for p in (2 * PI * k / a for k in range(a))])
    fs = quads(rows, True, False)
    for r_, y in ((rows[0], -size[1]), (rows[-1], size[1])): fs += [[r_[j], r_[(j + 1) % a], Vector((0, y, 0))] for j in range(a)]
    fs = outward(fs, lambda q: Vector((0, 0, 0))); M = Matrix.Translation(c) @ Matrix.Rotation(tilt, 4, 'X'); p = Part("", [[M @ v for v in f] for f in fs]); m.add(p, tint, code); return m


def scooter(low):
    """A round little scooter: shield, step, two cheeks, chrome and a basket of books behind."""
    b = V("body", low=low); R = .235; fc, rc = Vector((0, .74, R)), Vector((0, -.60, R)); f = V("fork", (0, .575, .98), low)
    # The shield in front of the knees, bent round, and the step.
    rows = []; n = 8 if low else 14
    for i in range(n + 1):
        t = i / n; z = .30 + .72 * t; w = .295 - .10 * max(0, t - .55) / .45 + .03 * math.sin(PI * t); y = .43 + .13 * t + .03 * math.sin(PI * t); rows.append([Vector((w * x, y + (1 - x * x) * .085 - .04, z)) for x in (-1, -.8, -.45, 0, .45, .8, 1)])
    front = quads(rows, False, False); b.add(Part("", outward(front, lambda c: c - Vector((0, 1, 0)))), WHITE, PAINT); b.add(Part("", outward([[p - Vector((0, .030, 0)) for p in q] for q in front], lambda c: c + Vector((0, 1, 0)))), IVORY, SHINY)
    edge = [r_[0] for r_ in rows] + rows[-1][1:-1] + [r_[-1] for r_ in rows][::-1]
    for p, q in zip(edge, edge[1:]): b.as_(SHINY).pole(p - Vector((0, .015, 0)), q - Vector((0, .015, 0)), .020, strip="white", tint=CHROME, n=6, caps=False)
    b.as_(PAINT).tube([(0, .500, .36), (0, .575, .62), (0, .610, .98)], .058, 10, WHITE); [b.as_(SHINY).tube([(s * .10, -.70, .74), (s * .11, -.92, .81)], .010, 5, CHROME) for s in (-1, 1)]
    b.as_(PAINT).pad((0, .13, .285), (.50, .74, .085), WHITE, .035); b.as_(MATT).pad((0, .13, .333), (.44, .66, .018), COAL, .008); [b.pad((x, .13, .345), (.022, .62, .010), RUBBER_L, .003) for x in (-.15, -.05, .05, .15)]
    # The body behind: a high tail and a cheek on each side with chrome trims.
    egg(b, (0, -.46, .52), (.200, .47, .275), low=low, e=.75, tilt=.10); [egg(b, (s * .175, -.50, .455), (.125, .335, .190), low=low, e=.85, tilt=.12) for s in (-1, 1)]
    for s in (-1, 1): b.as_(SHINY).tube([(s * .275, -.24, .47), (s * .306, -.46, .475), (s * .275, -.72, .44)], .010, 5, CHROME); [b.as_(MATT).pad((s * .292, -.60 - .045 * i, .40), (.020, .018, .10), COAL, .005) for i in range(3)]
    b.as_(MATT).pad((0, -.14, .775), (.30, .36, .105), (0.42, 0.24, 0.15), .05, (.05, 0)); b.pad((0, -.47, .790), (.28, .30, .100), (0.42, 0.24, 0.15), .05); b.as_(SHINY).tube([(-.155, .02, .745), (-.160, -.50, .745), (0, -.655, .750), (.160, -.50, .745), (.155, .02, .745)], .008, 5, CHROME)
    lamp(b, (0, -.925, .600), .062, TAIL, deep=.06, low=low, flip=True); plate(b, -.915, .455, .22); b.as_(MATT).pad((0, -.88, .345), (.16, .02, .16), RUBBER, .008)
    [b.as_(SHINY).tube([(s * .10, -.70, .80), (s * .13, -.98, .815), (0, -1.03, .815)], .011, 6, CHROME) for s in (-1, 1)]; [b.pole((-.12, y, .812), (.12, y, .812), .008, strip="white", tint=CHROME, n=5, caps=False) for y in (-.78, -.86, -.94)]
    # Books for the maktab, tied with a ribbon.
    b.as_(MATT).pad((0, -.87, .855), (.25, .19, .055), (0.16, 0.46, 0.36), .010); b.pad((0, -.87, .855), (.235, .196, .036), IVORY, .004); b.pad((.01, -.87, .912), (.22, .17, .050), (0.80, 0.30, 0.24), .010, rot=.10); b.pad((.01, -.87, .912), (.205, .176, .032), IVORY, .004, rot=.10); b.pad((0, -.87, .885), (.026, .205, .115), (1.0, 0.80, 0.28), .006)
    b.as_(SHINY).tube([(.17, -.45, .24), (.21, -.62, .22), (.21, -.88, .245)], .032, 8, CHROME); b.as_(MATT).tube([(-.10, .02, .25), (-.20, .02, .06)], .014, 6, COAL); b.as_(SHINY).pole((0, -.60, R), (0, -.40, .34), .05, strip="white", tint=STEEL, n=8)
    # What turns: head with lamp and dials, bars, mirrors, fork, round mudguard.
    f.as_(SHINY).tube([(.030, .640, .46), (.075, .70, .40), (.075, .74, R)], .028, 8, STEEL); egg(f, (0, .550, 1.055), (.150, .115, .085), low=low, e=.85, tilt=-.20); lamp(f, (0, .640, 1.060), .070, deep=.07, low=low); f.as_(LAMP).turned((0, .475, 1.118), [(.048, 0), (0, .001)], 'z', 12, IVORY); f.as_(SHINY).ring((0, .475, 1.118), .050, .007, 'z', 14, 5, CHROME)
    f.as_(SHINY).tube([(-.300, .350, 1.095), (-.17, .500, 1.065), (.17, .500, 1.065), (.300, .350, 1.095)], .018, 7, CHROME); [f.as_(MATT).pole((s * .238, .421, 1.081), (s * .312, .336, 1.097), .028, strip="white", tint=COAL, n=8) for s in (-1, 1)]
    for s in (-1, 1): f.as_(SHINY).tube([(s * .17, .510, 1.075), (s * .235, .555, 1.20)], .008, 5, CHROME); f.turned((s * .240, .560, 1.245), [(0, -.020), (.050, -.012), (.054, .004)], 'y', 12, CHROME, flip=True); f.turned((s * .240, .548, 1.245), [(.048, 0), (0, .001)], 'y', 12, SKY, flip=True)
    guard(f, fc, R, -.02, .98, .085, low, lift=.035); shade([b]); shade([f], False, .3)
    return [b, f, moped_wheel("wheel_f", fc, R, .060, low), moped_wheel("wheel_r", rc, R, .060, low)], {"seat": (0, -.07, .885), "grip_l": (-.275, .374, 1.112), "grip_r": (.275, .374, 1.112), "foot_l": (-.125, .30, .345), "foot_r": (.125, .30, .345), "sticker": (.303, -.42, .50), "lamp_l": (0, .70, 1.06)}


def motorbike(low):
    """A classic motorbike: drop tank, finned engine, chrome pipes, spoked wheels, two leather bags."""
    b = V("body", low=low); R = .325; fc, rc = Vector((0, .78, R)), Vector((0, -.62, R)); f = V("fork", (0, .50, .98), low)
    b.as_(MATT).tube([(0, .48, .92), (0, .34, .50), (0, .22, .27), (0, -.14, .27), (0, -.28, .60)], .026, 8, COAL); b.tube([(0, .47, .90), (0, .10, .74), (0, -.30, .70), (0, -.62, .66)], .026, 8, COAL); [b.tube([(s * .085, -.14, .30), (s * .10, -.40, R + .01), (s * .10, -.62, R)], .020, 7, COAL) for s in (-1, 1)]
    egg(b, (0, .19, .845), (.165, .275, .140), low=low, e=.90, tilt=.10); [b.as_(MATT).pad((s * .150, .10, .835), (.020, .17, .085), RUBBER, .010, (.10, 0)) for s in (-1, 1)]; [egg(b, (s * .150, .245, .850), (.018, .105, .050), IVORY, SHINY, low, tilt=.10) for s in (-1, 1)]; b.as_(SHINY).turned((0, .25, .985), [(.040, 0), (.038, .014), (0, .020)], 'z', 12, CHROME)
    b.as_(MATT).pad((0, -.16, .805), (.27, .36, .095), (0.36, 0.21, 0.14), .045, (.04, 0)); b.pad((0, -.46, .835), (.22, .28, .085), (0.36, 0.21, 0.14), .040, (-.06, 0)); [b.pad((0, y, .853 if y > -.3 else .880), (.20, .012, .010), mul(SEAT, .7), .003) for y in (-.06, -.16, -.26, -.42, -.50)]
    egg(b, (0, -.20, .640), (.105, .165, .125), low=low, e=.7); [b.as_(SHINY).tube([(s * .07, -.05, .755), (s * .085, -.40, .775), (s * .05, -.62, .790)], .013, 6, CHROME) for s in (-1, 1)]
    # The engine: a round case, a leaning cylinder with fins, a carburettor.
    b.as_(SHINY); [b.turned((s * .055, .03, .400), [(.135, 0), (.130, .045), (.085, .070), (0, .078)], 'x', 18, CHROME, flip=s < 0) for s in (-1, 1)]; b.pad((0, .0, .40), (.13, .40, .24), STEEL, .05); b.pole((0, .115, .47), (0, .195, .72), .062, strip="white", tint=STEEL, n=12)
    for i in range(4 if low else 7): t = i / (3 if low else 6); b.as_(SHINY).pole(Vector((0, .120, .490)).lerp(Vector((0, .185, .690)), t), Vector((0, .124, .502)).lerp(Vector((0, .189, .702)), t), .100 - .010 * t, strip="white", tint=CHROME if i % 2 else STEEL, n=14)
    b.as_(SHINY).tube([(.03, .24, .62), (.13, .36, .50), (.155, .22, .285), (.165, -.15, .275), (.170, -.95, .330)], .032, 9, CHROME); b.pole((.170, -.52, .302), (.170, -.98, .332), .048, .040, strip="white", tint=CHROME, n=12); b.as_(MATT).turned((.170, -.982, .332), [(.030, 0), (0, .001)], 'y', 10, BLACK, flip=True)
    guard(b, rc, R, .10, 1.0, .078, low); lamp(b, (0, -1.005, .560), .048, TAIL, deep=.05, low=low, flip=True); plate(b, -1.020, .450, .20); b.as_(SHINY); [b.pole((s * .105, -.60, R + .03), (s * .110, -.44, .70), .018, strip="white", tint=CHROME, n=7) for s in (-1, 1)]; [b.ring(Vector((s * .1065, -.565, .43)).lerp(Vector((s * .1090, -.475, .64)), t), .026, .007, 'z', 10, 5, STEEL) for s in (-1, 1) for t in ((.2, .8) if low else (0, .25, .5, .75, 1))]
    for s in (-1, 1): b.as_(MATT).pad((s * .205, -.62, .600), (.115, .30, .22), SEAT, .035); b.pad((s * .268, -.62, .655), (.014, .29, .12), SEAT_D, .012); [b.as_(SHINY).pad((s * .278, y, .615), (.008, .026, .034), GOLD, .004) for y in (-.70, -.54)]; b.as_(MATT).pole((s * .10, .20, .300), (s * .235, .20, .300), .022, strip="white", tint=RUBBER, n=8)
    b.as_(MATT).tube([(-.08, -.05, .26), (-.20, -.10, .03)], .014, 6, COAL)
    # What turns.
    for s in (-1, 1): f.as_(SHINY).tube([(s * .085, .475, 1.02), (s * .085, .640, .64), (s * .085, .78, R)], .021, 8, CHROME); f.as_(MATT).pole((s * .085, .610, .705), (s * .085, .535, .885), .031, strip="white", tint=COAL, n=8)
    f.as_(MATT).pad((0, .500, .960), (.24, .055, .035), COAL, .012); f.pad((0, .478, 1.022), (.24, .055, .030), COAL, .012); lamp(f, (0, .665, .925), .092, deep=.13, low=low); egg(f, (0, .585, .925), (.100, .090, .100), COAL, SHINY, low, 1.0); [lamp(f, (s * .165, .600, .900), .032, AMBER, deep=.05, low=low) for s in (-1, 1)]
    [(f.as_(SHINY).turned((x, .520, 1.045), [(.044, -.02), (.044, .010), (.038, .014)], 'z', 12, CHROME), f.as_(LAMP).turned((x, .520, 1.057), [(.038, 0), (0, .001)], 'z', 12, IVORY)) for x in (-.055, .055)]
    f.as_(SHINY).tube([(-.345, .280, 1.075), (-.23, .435, 1.125), (-.10, .478, 1.050), (.10, .478, 1.050), (.23, .435, 1.125), (.345, .280, 1.075)], .016, 7, CHROME); [f.as_(MATT).pole((s * .282, .365, 1.102), (s * .353, .269, 1.071), .027, strip="white", tint=COAL, n=8) for s in (-1, 1)]
    for s in (-1, 1): f.as_(SHINY).tube([(s * .215, .462, 1.12), (s * .270, .490, 1.235)], .008, 5, CHROME); f.turned((s * .275, .495, 1.275), [(0, -.020), (.050, -.012), (.054, .004)], 'y', 12, CHROME, flip=True); f.turned((s * .275, .483, 1.275), [(.048, 0), (0, .001)], 'y', 12, SKY, flip=True)
    guard(f, fc, R, .08, .92, .072, low); shade([b]); shade([f], False, .3)
    return [b, f, spoke_wheel("wheel_f", fc, R, .052, low, 24), spoke_wheel("wheel_r", rc, R, .056, low, 24)], {"seat": (0, -.09, .905), "grip_l": (-.317, .317, 1.106), "grip_r": (.317, .317, 1.106), "foot_l": (-.185, .20, .325), "foot_r": (.185, .20, .325), "sticker": (.176, .245, .855), "lamp_l": (0, .72, .925)}


# =============================================================================
# boats
# =============================================================================

def hull(b, L, W, low, bands, up=(.52, .66), deep=.24, bow=.40, sharp=2.4, tones=None):
    """A country boat of planks: high curved ends, bands painted along it. bands: [(tint, code)] from the top plank down.
    -> edge(y), inside(y, z), floor height."""
    ny = 14 if low else 26; rows_n = 6; ys = [L / 2 * math.sin(PI / 2 * (-1 + 2 * i / ny)) ** 1 if False else -L / 2 + L * i / ny for i in range(ny + 1)]; tones = tones or [(0.42, 0.26, 0.17), (0.54, 0.34, 0.21), (0.60, 0.38, 0.23)]
    def line(y):
        t = 2 * y / L; e = abs(t); lift = (up[0] if t > 0 else up[1]) * e ** 2.6; w = W / 2 * max(0.0, 1 - e ** sharp) ** .75; return t, lift, max(.012, w)
    def pt(y, k):                                              # k 0 keel .. 1 edge
        t, lift, w = line(y); a = k * PI / 2; h = bow; return w * math.sin(a) ** .72, -deep * (1 - .15 * abs(t)) + lift + h * (1 - math.cos(a)) ** .92 * (1 + .10 * abs(t))
    ks = [0, .20, .42, .60, .76, .89, 1.0]
    for s in (-1, 1):
        for i in range(ny):
            for j in range(rows_n):
                q = [Vector((s * pt(y, k)[0], y, pt(y, k)[1])) for y, k in ((ys[i], ks[j]), (ys[i + 1], ks[j]), (ys[i + 1], ks[j + 1]), (ys[i], ks[j + 1]))]; uv = [(p.y / 1.6 + j * .31, v) for p, v in zip(q, (0, 0, 1, 1))]; f = q if s > 0 else q[::-1]; u = uv if s > 0 else uv[::-1]; band = rows_n - 1 - j
                tint, code = bands[band] if band < len(bands) else (tones[j % len(tones)], MATT); b.as_(code).face(f, u, "darkwood" if code == MATT and band >= len(bands) else "wood" if code == MATT else "white", tint, True)
                c = Vector((0, sum(p.y for p in q) / 4, .4)); inn = [p + (Vector((0, p.y, p.z + .05)) - p).normalized() * .022 for p in f][::-1]; b.as_(MATT).face(inn, u[::-1], "wood", (0.84, 0.58, 0.36), True)
        pts = [Vector((s * pt(y, 1)[0], y, pt(y, 1)[1] + .008)) for y in ys]
        for p, q in zip(pts, pts[1:]): b.as_(MATT).pole(p, q, .028, strip="darkwood", tint=(0.74, 0.48, 0.28), n=6 if low else 7, caps=False)
    for y in (-L / 2, L / 2):                                 # the posts at both ends
        q = [Vector((0, y * 1.004, pt(y, k)[1])) for k in ks]; [b.as_(MATT).pole(p0, p1, .030, strip="darkwood", tint=(0.62, 0.40, 0.24), n=7, caps=False) for p0, p1 in zip(q, q[1:])]
    edge = lambda y: (pt(y, 1)[0], pt(y, 1)[1])
    def inside(y, z):
        best = 0.0
        for k in range(41): w, h = pt(y, k / 40); best = w if h <= z else best
        return best
    fz = .030; yy = [y / 10 * L / 2 for y in range(-7, 8, 2 if low else 1)]; yy = [y for y in yy if pt(y, 0)[1] < fz - .02]
    for y0, y1 in zip(yy, yy[1:]):
        w0, w1 = inside(y0, fz) * .97, inside(y1, fz) * .97
        for i in range(6): a, c = -1 + i / 3, -1 + (i + 1) / 3; g_ = .006; q = [Vector((w0 * a + g_, y0, fz)), Vector((w0 * c - g_, y0, fz)), Vector((w1 * c - g_, y1, fz)), Vector((w1 * a + g_, y1, fz))]; b.as_(MATT).face(q, [(y0 / 1.6 + i * .37, 0), (y0 / 1.6 + i * .37, 1), (y1 / 1.6 + i * .37, 1), (y1 / 1.6 + i * .37, 0)], "wood", mul((0.92, 0.66, 0.41), .90 + .06 * (i % 3)))
        b.face([Vector((-w0, y0, fz - .008)), Vector((w0, y0, fz - .008)), Vector((w1, y1, fz - .008)), Vector((-w1, y1, fz - .008))], [(0, .5)] * 4, "white", (0.22, 0.14, 0.09))
    for y in ([-.9, 0, .9] if low else [-1.2, -.6, 0, .6, 1.2]):
        w, z = edge(y); zs = [fz + (z - .03 - fz) * i / 4 for i in range(5)]
        for s in (-1, 1):
            q = [(s * (inside(y, h) * .95 - .012), y, h) for h in zs]; [b.as_(MATT).pole(p0, p1, .020, strip="wood", tint=(0.62, 0.40, 0.24), n=5, caps=False) for p0, p1 in zip(q, q[1:])]
    return edge, inside, fz


def eyes(b, edge, inside, y, low, size=.062):
    for s in (-1, 1): z = edge(y)[1]; c = Vector((s * (inside(y, z - .10) + .004), y, z - .10)); b.as_(SHINY).turned(c, [(size, 0), (size * .9, .010), (0, .016)], 'x', 14, IVORY, flip=s < 0); b.turned(c + Vector((s * .012, .012, 0)), [(size * .48, 0), (size * .36, .010), (0, .013)], 'x', 10, (0.08, 0.08, 0.10), flip=s < 0)


def garland(b, edge, y, low, drop=.14, reach=.26):
    w, z = edge(y); n = 11 if low else 19
    for i in range(n): a = PI * i / (n - 1); b.as_(MATT).turned((math.cos(a) * (w + .05), y + math.sin(a) * reach, z + .05 - math.sin(a) * drop), [(0, -.032), (.032, -.012), (.034, .010), (0, .030)], 'z', 7, ORANGE if i % 2 else MARI)


def bench(b, edge, y, tint, low, cloth=True):
    w, z = edge(y); b.as_(MATT).box((0, y, z - .115), (w * 1.88, .30, .045), "wood", (0.78, 0.50, 0.29), .012, along='x')
    if cloth: b.pad((0, y, z - .080), (.52, .27, .045), tint, .020); [b.box((x, y, z - .056), (.035, .272, .006), "white", IVORY) for x in (-.16, 0, .16)]
    return z - .058


def oar(low, tip=None):
    """The paddle: straight shaft, a leaf of a blade, a crossbar on top. Pivot in its middle, the blade points down."""
    H = 1.42; pa = V("paddle", (0, 0, 0), low); pa.as_(MATT).pole((0, 0, -H / 2 + .36), (0, 0, H / 2), .020, .018, strip="wood", tint=(0.88, 0.62, 0.36), n=8); prof = [(-.71, .030), (-.66, .075), (-.56, .098), (-.44, .090), (-.34, .050), (-.27, .022)]
    for (z0, w0), (z1, w1) in zip(prof, prof[1:]):
        t = tip if tip and z1 < -.42 else (0.96, 0.86, 0.68); code = PAINT if tip == WHITE and z1 < -.42 else MATT
        for s in (-1, 1): q = [Vector((-w0, 0, z0)), Vector((w0, 0, z0)), Vector((w1, 0, z1)), Vector((-w1, 0, z1))]; d = Vector((0, s * .012, 0)); q = [p + d * (1 if 0 < i < 3 or True else 0) for i, p in enumerate(q)]; pa.as_(code).face(q if s < 0 else q[::-1], [(0, .2), (0, .8), (.2, .8), (.2, .2)], "wood" if code == MATT else "white", t)
        for s in (-1, 1): q = [Vector((s * w0, -.012, z0)), Vector((s * w0, .012, z0)), Vector((s * w1, .012, z1)), Vector((s * w1, -.012, z1))]; pa.as_(MATT).face(q if s > 0 else q[::-1], [(0, .5)] * 4, "wood", (0.80, 0.56, 0.33))
    pa.as_(MATT).pad((0, 0, H / 2 + .012), (.15, .045, .045), (0.70, 0.44, 0.25), .018); shade([pa], False, .2); return pa, {"grip_top": (0, 0, H / 2 - .02), "grip_low": (0, 0, .10), "blade": (0, 0, -H / 2 + .10)}


def seated(edge, y, seat_z, fz): return {"seat": (0, y, seat_z + .105), "foot_l": (-.17, y + .60, fz + .09), "foot_r": (.17, y + .60, fz + .09)}


def painted(low):
    """The boat of festivals: bands of bright paint, lotus flowers, flags, a swan's neck at the bow."""
    L, W = 3.6, 1.14; b = V("body", low=low); edge, inside, fz = hull(b, L, W, low, [(WHITE, PAINT), ((1.0, 0.94, 0.80), SHINY), ((0.12, 0.44, 0.70), SHINY), ((0.98, 0.74, 0.22), SHINY)], (.74, .74)); e = L / 2
    n = 7 if low else 11
    for s in (-1, 1):
        for i in range(n): y = -1.25 + 2.5 * i / (n - 1); w, z = edge(y); flower(b, (s * (w * .985 + .012), y, z - .088), .034, 'x', (IVORY, MARI)[i % 2], MAGENTA, True, s < 0, 5)
        for i in range(n - 1): y = -1.25 + 2.5 * (i + .5) / (n - 1); w, z = edge(y); b.as_(MATT).turned((s * (w * .955 + .012), y, z - .180), [(.022, 0), (0, .006)], 'x', 6, RED, flip=s < 0)
    for s in (1, -1): w, z = edge(s * (e - .09)); b.as_(SHINY).pad((0, s * (e - .06), z + .02), (.095, .10, .24), GOLD, .035, (s * -.45, 0)); b.turned((0, s * (e - .02), z + .17), [(0, -.055), (.050, -.02), (.040, .03), (0, .075)], 'z', 10, GOLD)
    eyes(b, edge, inside, 1.30, low); garland(b, edge, 1.46, low)
    # Little flags on a string from bow to stern, low beside the child.
    for s in (-1, 1):
        k = 5 if low else 9; pts = [Vector((s * (edge(y)[0] + .02), y, edge(y)[1] + .16 - .05 * math.sin(PI * ((i % 2) / 1)))) for i, y in ((i, -1.15 + 2.3 * i / k) for i in range(k + 1))]
        for i in range(0, k + 1): w, z = edge(pts[i].y); b.as_(MATT).pole((s * w, pts[i].y, z), pts[i], .010, strip="bamboo", tint=BAMBOO, n=5)
        for i, (p, q) in enumerate(zip(pts, pts[1:])):
            b.as_(MATT).pole(p, q, .005, strip="white", tint=IVORY, n=4, caps=False); m = (p + q) / 2; t = (RED, YELLOW, TEAL, MAGENTA, GREEN)[i % 5]; tri = [m + Vector((0, -.055, 0)), m + Vector((0, .055, 0)), m + Vector((s * .01, 0, -.12))]; b.face(tri, [(0, .5)] * 3, "white", t); b.face([p - Vector((s * .006, 0, 0)) for p in tri][::-1], [(0, .5)] * 3, "white", t)
    sz = bench(b, edge, -.36, (0.20, 0.50, 0.72), low); w, z = edge(.74); b.as_(MATT).box((0, .74, z - .115), (w * 1.88, .20, .045), "wood", (0.78, 0.50, 0.29), .012, along='x')
    # In front: a basket of water lilies; behind: a painted clay pitcher.
    c = Vector((0, 1.02, fz)); b.as_(MATT).turned(c, [(.13, 0), (.19, .15), (.205, .17), (.185, .165), (.12, .05)], 'z', 14, [(0.92, 0.74, 0.46), (0.98, 0.80, 0.50), (0.86, 0.62, 0.34), (0.60, 0.44, 0.26), (0.5, 0.36, 0.2)], "thatch", 1.6)
    for i in range(4 if low else 7): a = i * 2.4; r_ = .045 * math.sqrt(i); q = c + Vector((math.cos(a) * r_ * 1.25, math.sin(a) * r_ * 1.25, .17 + .03 * (1 - i / 7))); [b.as_(MATT).turned(q + Vector((0, 0, .018 * k)), [(.052 - .014 * k, 0), (.066 - .018 * k, .030), (.020, .012)], 'z', 7, (0.98, 0.62, 0.78) if i % 2 else (1.0, 0.95, 0.98)) for k in range(2)]
    b.as_(MATT).turned((0, -1.06, fz), [(.07, 0), (.150, .07), (.165, .14), (.120, .215), (.055, .245), (.060, .285), (.082, .305), (.055, .300)], 'z', 14, [(0.74, 0.38, 0.24), (0.80, 0.42, 0.26), (1.0, 0.90, 0.72), (0.80, 0.42, 0.26), (0.74, 0.38, 0.24), (0.74, 0.38, 0.24), (0.80, 0.42, 0.26), (0.3, 0.16, 0.10)])
    pa, sp = oar(low, WHITE); shade([b]); wd, ze = edge(.40); return [b, pa], {**seated(edge, -.36, sz, fz), "sticker": (wd * .985 + .010, .40, ze - .10), **sp}


def sail(low):
    """The sailing boat: a broader hull, a mast of bamboo with stays; the cloth itself is made in the game (its pattern is a choice)."""
    L, W = 3.7, 1.24; b = V("body", low=low); edge, inside, fz = hull(b, L, W, low, [(WHITE, PAINT), (MARI, SHINY)], (.56, .78)); e = L / 2; mast = Vector((0, .66, 0))
    for s in (-1, 1):
        n = 6 if low else 10
        for i in range(n): y = -1.2 + 2.4 * i / (n - 1); w, z = edge(y); b.as_(MATT).turned((s * (w * .985 + .010), y, z - .085), [(.024, 0), (0, .008)], 'x', 7, IVORY, flip=s < 0)
        w, z = edge(.50); b.as_(MATT).pole((s * w, .50, z), (0, .66, 2.42), .007, strip="white", tint=(0.86, 0.74, 0.50), n=4, caps=False)
    b.as_(MATT).pole((0, .66, fz), (0, .66, 2.62), .040, .026, strip="bamboo", tint=BAMBOO, n=9, segs=4); [b.ring((0, .66, z), .036, .008, 'z', 10, 5, (0.62, 0.44, 0.22)) for z in (.62, 1.10, 1.58, 2.06, 2.48)]; b.pole((0, e - .10, edge(e - .10)[1]), (0, .66, 2.52), .007, strip="white", tint=(0.86, 0.74, 0.50), n=4, caps=False)
    tri = [Vector((0, .66, 2.60)), Vector((0, .66, 2.80)), Vector((0, .30, 2.70))]; b.as_(PAINT).face(tri, [(0, .5)] * 3, "white", WHITE); b.face([p + Vector((.006, 0, 0)) for p in tri][::-1], [(0, .5)] * 3, "white", WHITE); b.as_(MATT).pole((0, .66, 2.58), (0, .66, 2.84), .010, strip="bamboo", tint=BAMBOO, n=5)
    for s in (1, -1): w, z = edge(s * (e - .10)); b.as_(SHINY).pad((0, s * (e - .08), z - .02), (.085, .09, .18), GOLD, .03, (s * -.5, 0)); b.as_(PAINT).pad((0, s * (e - .05), z + .085), (.070, .070, .11), WHITE, .03, (s * -.5, 0))
    eyes(b, edge, inside, 1.36, low); sz = bench(b, edge, -.36, (0.86, 0.30, 0.26), low); w, z = edge(.66); b.as_(MATT).box((0, .66, z - .115), (w * 1.88, .24, .050), "wood", (0.78, 0.50, 0.29), .012, along='x')
    # Behind: a coil of rope, a rudder; in front a folded net.
    for i in range(3): b.as_(MATT).ring((.18, -1.04, fz + .02 + .030 * i), .125 - .012 * i, .019, 'z', 16, 6, (0.86, 0.72, 0.48))
    b.as_(MATT).pad((-.20, -1.02, fz + .13), (.26, .30, .24), (0.86, 0.62, 0.38), .02, strip="wood"); [b.as_(SHINY).turned((-.20 + math.cos(k * 2.4) * .07, -1.02 + math.sin(k * 2.4) * .07, fz + .26), [(0, -.05), (.045, -.02), (.050, .010), (0, .045)], 'z', 8, (0.40, 0.66, 0.26)) for k in range(3 if low else 5)]
    w, z = edge(-e + .16); b.as_(MATT).pole((0, -e + .30, z + .06), (.0, -e - .10, z - .55), .018, strip="wood", tint=(0.70, 0.46, 0.27), n=6); b.pad((0, -e - .10, z - .62), (.030, .20, .34), (0.70, 0.46, 0.27), .010, strip="wood")
    pa, sp = oar(low, WHITE); shade([b]); wd, ze = edge(.40); return [b, pa], {**seated(edge, -.36, sz, fz), "sticker": (wd * .985 + .010, .05, ze - .10), "mast": (0, .66, 0), **sp}


def fishing(low):
    """The fisherman's boat: a low roof of woven bamboo behind, nets with floats, a basket of fish, a lantern."""
    L, W = 3.8, 1.22; b = V("body", low=low); edge, inside, fz = hull(b, L, W, low, [(WHITE, PAINT), ((0.94, 0.90, 0.80), MATT)], (.52, .60), tones=[(0.32, 0.24, 0.20), (0.42, 0.31, 0.24), (0.48, 0.35, 0.26)]); e = L / 2
    # The roof (chhoi): woven mats over hoops; low, so that the child in front is seen over it.
    y0, y1 = -1.42, -.80; n = 9 if low else 15; hoops = []
    for y in (y0, (y0 + y1) / 2, y1): w, z = edge(y); w = max(w, .40) if y == y0 else w; hoops.append([Vector((math.cos(a) * w * .98, y, z - .02 + math.sin(a) ** .8 * (.40 if y != y0 else .36))) for a in (PI * i / n for i in range(n + 1))])
    fs = outward(quads(hoops, False, False), lambda c: Vector((0, c.y, .1))); b.as_(MATT)
    for f in fs: b.face(f, [((p.x + 1) * 1.6, (p.y + 2) * 1.6) for p in f], "thatch", (0.92, 0.72, 0.44), True); b.face([p - Vector((p.x, 0, p.z - .1)).normalized() * .014 for p in f][::-1], [(0, .5)] * 4, "thatch", (0.52, 0.38, 0.24), True)
    for h in hoops: [b.pole(p, q, .020, strip="bamboo", tint=BAMBOO, n=6, caps=False) for p, q in zip(h, h[1:])]
    for k in (.25, .5, .75): i = int(round(n * k)); b.pole(hoops[0][i] + UP * .012, hoops[2][i] + UP * .012, .013, strip="bamboo", tint=BAMBOO, n=5)
    c = Vector((0, y1 + .05, edge(y1)[1] + .235)); b.as_(MATT).tube([c + UP * .10, c + UP * .02], .006, 4, COAL); b.as_(SHINY).turned(c - UP * .10, [(.040, 0), (.044, .012), (.030, .024)], 'z', 10, RED); b.as_(LAMP).turned(c - UP * .076, [(.026, 0), (.036, .035), (.026, .07)], 'z', 10, WARM); b.as_(SHINY).turned(c - UP * .006, [(.032, 0), (.024, .020), (0, .03)], 'z', 10, RED)
    # Nets over the edge with floats, a basket with silver fish, a pole with a triangular net laid along the side.
    for s in (-1, 1):
        for i in range(4 if low else 7): y = .30 + .13 * i; w, z = edge(y); b.as_(MATT).turned((s * (w + .035), y, z - .02 - .03 * (i % 2)), [(0, -.030), (.030, -.014), (.030, .014), (0, .030)], 'y', 7, (RED, IVORY)[i % 2])
        rows = []
        for i in range(5 if low else 9): y = .26 + .96 * i / (4 if low else 8); w, z = edge(y); rows.append([Vector((s * (w - .06), y, z + .030)), Vector((s * (w + .034), y, z + .040)), Vector((s * (w + .038), y, z - .10 - .035 * math.sin(i * 1.9)))])
        for f in outward(quads(rows, False, False), lambda c: Vector((0, c.y, .1))): b.as_(MATT).face(f, [(p.y * 3, p.z * 3) for p in f], "lattice", (0.40, 0.62, 0.58))
    c = Vector((0, 1.00, fz)); b.as_(MATT).turned(c, [(.13, 0), (.20, .13), (.215, .15), (.19, .145), (.12, .05)], 'z', 14, [(0.86, 0.66, 0.40), (0.94, 0.74, 0.45), (0.80, 0.56, 0.30), (0.56, 0.40, 0.24), (0.5, 0.36, 0.2)], "thatch", 1.6)
    for i in range(3 if low else 6): a = i * 1.05; q = c + Vector((math.cos(a) * .055, math.sin(a) * .055, .150 + .014 * i)); d = Vector((math.cos(a + .6), math.sin(a + .6), .10)); b.as_(SHINY).pole(q - d * .10, q + d * .05, .012, .038, strip="white", tint=(0.72, 0.82, 0.92), n=7); b.pole(q + d * .05, q + d * .11, .038, .010, strip="white", tint=(0.86, 0.92, 0.97), n=7); b.as_(MATT).pad(q - d * .125, (.012, .05, .07), (0.60, 0.72, 0.86), .004, rot=a - .9)
    b.as_(MATT).pole((-.30, 1.52, edge(1.5)[1] + .02), (-.50, -.62, edge(-.6)[1] + .10), .016, strip="bamboo", tint=BAMBOO, n=6)
    eyes(b, edge, inside, 1.42, low); sz = bench(b, edge, -.30, (0.26, 0.52, 0.40), low); w, z = edge(.70); b.as_(MATT).box((0, .70, z - .115), (w * 1.88, .20, .045), "wood", (0.68, 0.44, 0.27), .012, along='x')
    for s in (1, -1): w, z = edge(s * (e - .08)); b.as_(MATT).pad((0, s * (e - .07), z + .01), (.09, .09, .20), (0.40, 0.27, 0.18), .03, (s * -.5, 0))
    for i in range(3): b.as_(MATT).ring((.24, .42, fz + .02 + .028 * i), .11 - .010 * i, .017, 'z', 14, 6, (0.86, 0.72, 0.48))
    pa, sp = oar(low); shade([b]); wd, ze = edge(.10); return [b, pa], {**seated(edge, -.30, sz, fz), "sticker": (wd * .985 + .010, .05, ze - .10), **sp}


BUILD = {"painted": painted, "sail": sail, "fishing": fishing, "mini": mini, "sports": sports, "pickup": pickup, "cng": cng, "rickshaw": rickshaw, "scooter": scooter, "motorbike": motorbike}

if __name__ == "__main__":
    want = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(BUILD)
    for name in [w for w in want if w in BUILD]:
        for low in (True, False):
            bpy.ops.wm.read_factory_settings(use_empty=True); models, spots = BUILD[name](low); export(name, models, spots, low)
        os.makedirs(WORK, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, name + ".blend"), compress=True)
