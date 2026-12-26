"""Things of stage 1 (ছোট্ট পায়ের পথ): the letter signs of the path, the board of dots, the cart of the fair."""
import math
from kit import *

ALL = ["sign_pole", "sign_plate", "dot_board", "dot_tray", "dot_gem", "fair_cart", "cart_wheel", "doel_feather"]
FACE = (1.0, .97, .87); RIM = (1.0, .74, .20); RIM_D = (.80, .50, .10); OAK = (.78, .52, .30)


def ring(w, h, r, n=5):
    """A rounded rectangle, counter-clockwise seen from the front (x, z)."""
    out = []
    for cx, cz, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for k in range(n + 1): a = math.radians(a0 + 90 * k / n); out.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return out


def shell(m, rows, strip="white", smooth=True):
    """rows: [(ring, y, tint)]: walls between them; the last one is closed with a face."""
    for (a, y0, c0), (b, y1, c1) in zip(rows, rows[1:]):
        for i in range(len(a)):
            j = (i + 1) % len(a); m.face([(a[i][0], y0, a[i][1]), (a[j][0], y0, a[j][1]), (b[j][0], y1, b[j][1]), (b[i][0], y1, b[i][1])], [(0, .1), (1, .1), (1, .9), (0, .9)], strip, [c0, c0, c1, c1], smooth)


def lid(m, loop, y, tint, strip="white", back=False):
    cx, cz = sum(p[0] for p in loop) / len(loop), sum(p[1] for p in loop) / len(loop)
    if not back:   # one clean face
        m.face([(x, y, z) for x, z in loop], [(.5 + (x - cx) * .2, .5 + (z - cz) * .2) for x, z in loop], strip, tint); return
    for i in range(len(loop)):
        a, b = loop[i], loop[(i + 1) % len(loop)]; t = [(a[0], y, a[1]), (b[0], y, b[1]), (cx, y, cz)]; m.face(t[::-1] if back else t, [(.2, .2), (.8, .2), (.5, .8)], strip, tint)


def plaque(m, w, h, deep=.13, rim=.085, r=.16):
    """A cream face in a thick golden frame, its middle at the origin, looking to -y."""
    o, i, f = ring(w, h, r), ring(w - rim, h - rim, r - rim * .4), ring(w - rim * 2, h - rim * 2, r - rim * .8); s = ring(w - .05, h - .05, r - .02)
    lid(m, s, deep / 2, OAK, "wood", True); shell(m, [(s, deep / 2, OAK), (o, deep / 2 - .02, RIM_D), (o, -deep / 2 + .035, RIM), (ring(w - .03, h - .03, r - .012), -deep / 2 + .008, (1, .84, .38)), (i, -deep / 2, (1, .88, .46)), (ring(w - rim * 1.75, h - rim * 1.75, r - rim * .7), -deep / 2 + .014, RIM), (f, -deep / 2 + .034, RIM_D)]); lid(m, f, -deep / 2 + .034, FACE)
    for x in (-1, 1):
        for z in (-1, 1): m.push((x * (w / 2 - rim * 1.02), -deep / 2 - .002, z * (h / 2 - rim * 1.02)), rx=math.pi / 2); m.lathe((0, 0, 0), [(.026, 0), (.020, .012), (0, .018)], 8, "white", (1, .92, .62)); m.pop()


def sign_pole():
    """The post a letter sign hangs on, 1.72 m; the plate's middle comes to z 1.16."""
    m = Model("sign_pole"); m.pole((0, .06, -.1), (0, .06, 1.70), .085, .072, tint=OAK, n=10); m.lathe((0, .06, 1.69), [(.10, 0), (.11, .05), (.05, .11), (0, .12)], 10, "wood", (.62, .40, .22)); [m.lathe((0, .06, z), [(.083, 0), (.094, .015), (.094, .055), (.082, .07)], 10, "white", (.93, .82, .58)) for z in (.42, .50)]; return m


def sign_plate(): m = Model("sign_plate"); plaque(m, 1.12, 1.02); m.bake(ground=False); m.baked = True; return m


def dot_board():
    """The big board on its feet; the middle of its face stands at z 1.62."""
    m = Model("dot_board")
    for x in (-1, 1): m.pole((x * 1.18, .10, 0), (x * 1.0, .07, 1.2), .085, .075, tint=OAK, n=9); m.pole((x * 1.02, .75, 0), (x * .95, .12, 1.5), .06, .05, tint=mul(OAK, .8), n=8)
    m.push((0, 0, 1.62)); plaque(m, 2.72, 1.92, .17, .13, .22); m.pop(); return m


def dot_tray():
    """A shallow wooden tray for the dots, 2 m wide, its floor at z .06."""
    m = Model("dot_tray"); o, i = ring(2.1, .78, .16), ring(1.94, .62, .10); m.push((0, 0, 0), rx=-math.pi / 2); m.push((0, 0, 0), 0, (1, 1, 1))
    shell(m, [(o, 0, mul(OAK, .75)), (o, -.16, OAK), (ring(2.06, .74, .14), -.19, (.92, .68, .42)), (ring(1.98, .66, .12), -.19, (.92, .68, .42)), (i, -.06, mul(OAK, .7))], "wood"); lid(m, i, -.06, (.70, .46, .27), "wood"); m.pop(); m.pop(); return m


def dot_gem():
    """One dot of a letter: an emerald in a thin golden rim, .30 m, its middle at the origin."""
    m = Model("dot_gem"); q = lambda s: [(s * math.cos(a) * (1 + .0 * k), s * math.sin(a)) for k, a in enumerate(math.radians(90 * i + d) for i in range(4) for d in (-7, 0, 7))]; G, L = (.02, .46, .30), (.16, .72, .48)
    lid(m, q(.17), .05, RIM_D, back=True); shell(m, [(q(.17), .05, RIM_D), (q(.185), .02, RIM), (q(.18), -.02, (1, .86, .42)), (q(.158), -.03, RIM), (q(.150), -.03, G), (q(.085), -.075, L)], "white", False); lid(m, q(.085), -.075, (.30, .84, .60)); m.bake(ground=False); m.baked = True; return m


def cart_wheel():
    """A wooden wheel, 1.36 m high, turning round x."""
    m = Model("cart_wheel"); n = 24; W = (.50, .30, .17); m.push((0, 0, 0), 0, 1, 0, math.pi / 2); m.lathe((0, 0, -.06), [(.58, 0), (.68, 0), (.69, .06), (.68, .12), (.58, .12), (.565, .06), (.58, 0)], n, "wood", W); m.lathe((0, 0, -.063), [(.672, 0), (.70, .03), (.70, .096), (.672, .126)], n, "metal" if "metal" in ATLAS else "white", (.42, .40, .40)); m.lathe((0, 0, -.13), [(0, 0), (.10, 0), (.14, .05), (.14, .21), (.10, .26), (0, .26)], 12, "wood", mul(W, .85)); m.pop()
    for k in range(10): a = math.tau * k / 10; m.pole((0, math.cos(a) * .12, math.sin(a) * .12), (0, math.cos(a) * .60, math.sin(a) * .60), .042, .034, tint=mul(W, 1.15), n=6)
    return m


def fair_cart():
    """The bullock cart that takes the hay and the flags to the fair, 3 m long, its shafts to -x; axle at z .68."""
    m = Model("fair_cart"); W = (.70, .45, .26); D = (.50, .31, .18)
    for y in (-.62, 0, .62): m.box((.1, y, .86), (2.9, .10, .12), "wood", D, .015)
    for k in range(13): m.box((-1.28 + .23 * k, 0, .95), (.215, 1.52, .05), "wood", mul(W, .92 + .05 * (k % 3)), .008)
    for y in (-1, 1):
        for x in (-1.25, -.42, .42, 1.25): m.pole((.1 + x, y * .72, .92), (.1 + x * 1.02, y * .80, 1.62), .042, tint=D, n=7)
        for z, o in ((1.18, .745), (1.40, .770), (1.60, .795)): m.pole((-1.32, y * o, z), (1.52, y * o, z), .034, strip="wood", tint=BAMBOO, n=7)
    m.pole((-1.2, -.42, .86), (-3.1, -.30, .72), .055, .045, tint=D, n=8); m.pole((-1.2, .42, .86), (-3.1, .30, .72), .055, .045, tint=D, n=8); m.pole((-3.05, -.66, .74), (-3.05, .66, .74), .05, tint=W, n=8); m.pole((0, -.98, .68), (0, .98, .68), .05, tint=D, n=8)
    m.push((.1, 0, .98), 0, (1.36, .76, 1)); m.lathe((0, 0, 0), [(.98, 0), (1.06, .30), (1.10, .62), (.92, .98), (.56, 1.24), (0, 1.36)], 18, "thatch", [mul(THATCH, .8), THATCH, THATCH, THATCH, mul(THATCH, 1.05), THATCH], ribs=.05, u_rep=2, blend=True); m.pop()
    for k in range(9): x = -1.25 + .34 * k; c = (RED, YELLOW, GREEN, BLUE, (1, .55, .2))[k % 5]; m.face([(x, -.845, 1.60), (x + .30, -.845, 1.60), (x + .15, -.875, 1.28)][::1], [(.2, .8), (.8, .8), (.5, .1)], "white", c); m.face([(x, -.845, 1.60), (x + .30, -.845, 1.60), (x + .15, -.875, 1.28)][::-1], [(.2, .8), (.8, .8), (.5, .1)], "white", c)
    return m


def doel_feather():
    """Doel's feather, black with a white side, .62 m along x, lying."""
    m = Model("doel_feather"); n = 14; mid = lambda t: Vector((t * .62, .05 * math.sin(t * 2.6), .035 + .07 * t * t)); w = lambda t: .085 * math.sin(math.pi * min(1, .10 + t * .93)) ** .7
    for s in (-1, 1):
        for k in range(n):
            a, b = k / n, (k + 1) / n; f = lambda t, o: mid(t) + Vector((-.03 * o, s * w(t) * o, .022 * math.sin(o * 3))); c = ((.07, .08, .12), (.13, .16, .26)) if s > 0 or a > .55 else ((.92, .93, .95), (1, 1, 1))
            for o0, o1 in ((0, .5), (.5, 1)): q = [f(a, o0), f(b, o0), f(b, o1), f(a, o1)]; q = q if s > 0 else q[::-1]; m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", mix(*c, o0), True); m.face(q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", mix(*c, o0), True)
    m.pole((-.10, -.012, .02), tuple(mid(.9)), .010, .004, strip="white", tint=(.93, .90, .82), n=5, bend=0); return m
