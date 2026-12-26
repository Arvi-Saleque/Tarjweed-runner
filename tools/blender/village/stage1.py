"""Things of stage 1 (ছোট্ট পায়ের পথ): the letter signs of the path, the board of dots, the cart of the fair."""
import math, random
from kit import *

ALL = ["sign_pole", "sign_plate", "dot_board", "dot_tray", "dot_gem", "fair_cart", "cart_wheel", "doel_feather", "story_book", "pop_mound", "book_rest", "pop_pond", "letter_stone", "wood_stick", "big_leaf", "bamboo_stack", "lotus_leaf", "leaf_medal", "bamboo_bundle", "life_vest", "water_can", "kid_book", "paper_map", "sugar_sack", "sack_cloth", "sweet_jar"]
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


def story_book():
    """The open book of stories, 1.9 m wide, lying a little open: thick pages with a painted meadow. Its middle at the origin."""
    m = Model("story_book"); n = 12; W, D = .98, .66; hump = lambda t: .10 * math.sin(math.pi * min(1, t * 1.15)) ** .8 * (1 - t * .35) + .035
    paper, ink = (.99, .95, .84), (.62, .78, .40)
    for s in (-1, 1):
        P = [(s * W * k / n, hump(k / n)) for k in range(n + 1)]
        for k in range(n):
            (x0, z0), (x1, z1) = P[k], P[k + 1]; v = [i / 8 for i in range(9)]
            for a, b in zip(v, v[1:]):
                edge = lambda t, u: max(0, 1 - min(1, 14 * min(t, 1.02 - t, u, 1 - u))); c = [mix(mix(ink, (.50, .70, .32), .5 + .5 * math.sin(9 * t + 7 * u)), paper, edge(t, u) if t > .08 else edge(1 - .5, u)) for t, u in ((k / n, a), ((k + 1) / n, a), ((k + 1) / n, b), (k / n, b))]
                q = [(x0, -D + 2 * D * a, z0), (x1, -D + 2 * D * a, z1), (x1, -D + 2 * D * b, z1), (x0, -D + 2 * D * b, z0)]; m.face(q if s > 0 else q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", c if s > 0 else c[::-1], True)
            for y, o in ((-D, 1), (D, -1)): q = [(x0, y, 0), (x1, y, 0), (x1, y, z1), (x0, y, z0)]; m.face(q if s * o > 0 else q[::-1], [(0, 0), (.2, 0), (.2, 1), (0, 1)], "white", mul(paper, .90))
        q = [(s * W, -D, 0), (s * W, D, 0), (s * W, D, P[-1][1]), (s * W, -D, P[-1][1])]; m.face(q if s > 0 else q[::-1], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", mul(paper, .88))
        m.box((s * W * .52, 0, -.012), (W * 1.08, D * 2.12, .03), "white", (.10, .44, .33), .01)
    m.pole((0, -D * 1.05, -.01), (0, D * 1.05, -.01), .035, strip="white", tint=(.95, .72, .22), n=8); return m


def pop_mound():
    """The ants' house as it rises out of the book, .56 m wide: a heap of soft earth with a round door."""
    m = Model("pop_mound"); C = (.74, .50, .30); rd = random.Random(3); n, k = 30, 11; wob = lambda a, t: 1 + .07 * math.sin(2 * a + 1 + 3 * t) + .045 * math.sin(5 * a + 7 * t) + .03 * math.sin(9 * a - 5 * t)
    R = [[(.29 * (1 - t) ** .62 * wob(6.2832 * i / n, t) * math.cos(6.2832 * i / n), .26 * (1 - t) ** .62 * wob(6.2832 * i / n, t) * math.sin(6.2832 * i / n), .28 * (1 - (1 - t) ** 1.9) ** .9 + .006 * math.sin(11 * i + 17 * t)) for i in range(n)] for t in [q / k * .985 for q in range(k + 1)]]
    for a in range(k):
        for i in range(n): j = (i + 1) % n; c = [mul(C, .74 + .34 * p / k + .07 * math.sin(q * 6.2832 / n * 7 + p * 1.7) + .05 * math.sin(q * 6.2832 / n * 13 - p)) for q, p in ((i, a), (i + 1, a), (i + 1, a + 1), (i, a + 1))]; m.face([R[a][i], R[a][j], R[a + 1][j], R[a + 1][i]], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", c, True)
    m.push((.02, -.236, .082), rx=math.radians(68)); m.lathe((0, 0, 0), [(.070, 0), (.060, .012), (0, .016)], 16, "white", (.13, .07, .04)); m.pop()
    pea = lambda x, y, z, r, c: m.lathe((x, y, z), [(0, -r), (r * .8, -r * .6), (r, 0), (r * .8, r * .6), (0, r)], 7, "white", c)
    for q in range(14): a = math.pi * (-.18 + 1.36 * q / 13); pea(.02 + .080 * math.cos(a), -.244 + .034 * math.sin(a), .082 + .080 * math.sin(a), rd.uniform(.015, .020), mul((.86, .62, .40), rd.uniform(.88, 1.1)))
    for _ in range(70):
        a, t = rd.uniform(0, 6.28), rd.uniform(.02, .9); x, y, z = .29 * (1 - t) ** .62 * math.cos(a), .26 * (1 - t) ** .62 * math.sin(a), .28 * (1 - (1 - t) ** 1.9) ** .9
        if y > -.10 or abs(x - .02) > .11: pea(x, y, z, rd.uniform(.008, .016), rd.choice(((.84, .60, .38), (.66, .44, .26), (.92, .70, .48))))
    return m


def book_rest():
    """A low carved table for the great book of stories, 1.5 m wide, .56 m high; its top leans to the reader."""
    m = Model("book_rest"); W = (.62, .38, .20)
    m.box((0, 0, .50), (1.55, 1.02, .07), "wood", W, .015, tilt=(0, 0)); m.box((0, 0, .44), (1.42, .90, .07), "border", (.98, .74, .42), .0)
    for x in (-1, 1):
        for y in (-1, 1): m.lathe((x * .62, y * .38, 0), [(.07, 0), (.075, .05), (.045, .10), (.06, .22), (.045, .33), (.07, .42)], 10, "wood", mul(W, .9))
        m.box((x * .62, 0, .16), (.05, .74, .05), "wood", mul(W, .8), .01)
    m.box((0, .38, .30), (1.2, .04, .20), "border", (.92, .62, .34), .0); m.box((0, -.38, .30), (1.2, .04, .20), "border", (.92, .62, .34), .0); return m


def pop_pond():
    m = Model("pop_pond"); rd = random.Random(5); m.lathe((0, 0, .006), [(.235, 0), (.20, .001), (0, .002)], 22, "white", [(.22, .60, .74), (.30, .72, .82), (.55, .86, .90)], squash=.72)
    for k in range(20): a = 6.2832 * k / 20; r = rd.uniform(.022, .038); m.lathe((.245 * math.cos(a), .178 * math.sin(a), 0), [(r, 0), (r * .9, r * .7), (0, r)], 7, "stone", mul(STONE, rd.uniform(.85, 1.1)))
    for x, y in ((-.06, .03), (.08, -.04), (.02, .07)): m.lathe((x, y, .010), [(.034, 0), (0, .002)], 9, "white", (.32, .62, .28))
    m.lathe((.08, -.04, .012), [(.006, 0), (.024, .018), (.010, .03), (0, .03)], 8, "white", (1, .62, .78)); return m


def letter_stone():
    """A river stone with a smooth cream face for a letter, 1.3 m across, lying; the face at z .30."""
    m = Model("letter_stone"); n = 26; wob = lambda a, k: 1 + .035 * math.sin(3 * a + k) + .025 * math.sin(5 * a + 1.3 * k); prof = [(.60, 0), (.665, .07), (.67, .15), (.63, .235), (.575, .280), (.555, .286)]; S = (.60, .57, .52); ring_ = lambda r, z, k: [(r * wob(math.tau * i / n, k * .2) * math.cos(math.tau * i / n), r * .92 * wob(math.tau * i / n, k * .2) * math.sin(math.tau * i / n), z) for i in range(n)]
    R = [ring_(r, z, k) for k, (r, z) in enumerate(prof)] + [ring_(.535, .275, 5), ring_(.52, .30, 5)]; col = [mul(S, .7), mul(S, .9), S, mul(S, 1.12), mul(S, 1.2), RIM, RIM_D, FACE]
    for k in range(len(R) - 1):
        for i in range(n): j = (i + 1) % n; m.face([R[k][i], R[k][j], R[k + 1][j], R[k + 1][i]], [(0, .1), (.3, .1), (.3, .9), (0, .9)], "white" if k > 3 else "stone", [col[k], col[k], col[k + 1], col[k + 1]], True)
    m.face(R[-1], [(.5 + p[0] * .3, .5 + p[1] * .3) for p in R[-1]], "white", FACE); return m


def wood_stick():
    """A twig that makes a bridge for ants, 4 m of the small world along x."""
    m = Model("wood_stick"); C = (.60, .42, .26); pts = [(-2.0, .02, .16), (-.9, -.05, .24), (.3, .04, .26), (1.3, -.02, .22), (2.0, .05, .15)]
    for a, b, r0, r1 in zip(pts, pts[1:], (.15, .17, .165, .15), (.17, .165, .15, .11)): m.pole(a, b, r0, r1, tint=C, n=9)
    m.pole((.35, .04, .30), (.75, .42, .62), .06, .03, tint=mul(C, 1.1), n=6); m.pole((-1.0, -.05, .28), (-1.25, -.38, .55), .05, .028, tint=C, n=6); [m.lathe((x, 0, z - .1), [(.10, 0), (.19, .05), (.19, .14), (.10, .19)], 8, "wood", mul(C, .8)) for x, z in ((-.9, .24), (.3, .26))]; return m


def big_leaf():
    """A fallen green leaf that lies across the way, 2.6 m of the small world, standing on its edge like a tent."""
    m = Model("big_leaf"); n = 14; mid = lambda t: Vector((-1.3 + 2.6 * t, 0, 1.15 * math.sin(math.pi * (.08 + .84 * t)))); w = lambda t: 1.0 * math.sin(math.pi * min(1, .05 + .93 * t)) ** .75
    for s in (-1, 1):
        for k in range(n):
            for o0, o1 in ((0, .5), (.5, 1)):
                f = lambda t, o: mid(t) + Vector((0, s * w(t) * o, -.62 * w(t) * o ** 1.6 + .03 * math.sin(t * 30 + s) * o)); a, b = k / n, (k + 1) / n; q = [f(a, o0), f(b, o0), f(b, o1), f(a, o1)]; c = [mix((.62, .80, .30), (.30, .60, .16), o) for o in (o0, o0, o1, o1)]; q = q if s > 0 else q[::-1]; c = c if s > 0 else c[::-1]
                m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", c, True); m.face(q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [mul(x, .72) for x in c[::-1]], True)
    for a, b in zip(range(n), range(1, n + 1)): m.pole(tuple(mid(a / n) + Vector((0, 0, .02))), tuple(mid(b / n) + Vector((0, 0, .02))), .035, strip="white", tint=(.80, .88, .46), n=6, caps=False)
    return m


def bamboo_stack():
    """Cut bamboo for a bridge, tied with rope: 4.8 m along x, 1.05 m high."""
    m = Model("bamboo_stack"); G = [(.44, .62, .22), (.52, .68, .26), (.60, .70, .30), (.40, .56, .20)]; r = .125; k = 0
    for row, count in enumerate((7, 6, 5, 4)):
        for i in range(count):
            y = (i - (count - 1) / 2) * r * 2.04; z = r + row * r * 1.74; a = 2.4 + .12 * math.sin(k * 2.7); b = 2.4 + .12 * math.sin(k * 1.9 + 1); C = G[(k * 7 + row) % 4]
            m.pole((-a, y, z), (b, y, z + .01 * math.sin(k)), r * .98, r * .92, tint=C, n=9, caps=False)
            for x, s in ((-a, -1), (b, 1)):   # the pale cut with its hollow
                ring_ = [(x, y + r * .97 * math.cos(t), z + r * .97 * math.sin(t)) for t in (math.tau * j / 9 for j in range(9))]; hole = [(x, y + r * .5 * math.cos(t), z + r * .5 * math.sin(t)) for t in (math.tau * j / 9 for j in range(9))]
                for j in range(9):
                    q = [ring_[j], ring_[(j + 1) % 9], hole[(j + 1) % 9], hole[j]]; q = q if s > 0 else q[::-1]; m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [(.93, .86, .58)] * 4, False)
                q = hole if s > 0 else hole[::-1]; m.face(q, [(.5, .5)] * 9, "white", [(.36, .28, .13)] * 9, False)
            for x in (-1.45, -.45, .55, 1.5):   # knots
                if row == 3 or abs(i - (count - 1) / 2) > count / 2 - 1.2: m.pole((x + .08 * math.sin(k * 3), y, z), (x + .08 * math.sin(k * 3) + .05, y, z), r * 1.09, r * 1.09, tint=mul(C, .78), n=9, caps=False)
            k += 1
    for x in (-1.55, 0, 1.55):   # ropes over the whole heap
        path = [(-.93, .02), (-.90, .24), (-.52, 1.00), (0, 1.03), (.52, 1.00), (.90, .24), (.93, .02)]
        for d in (-.07, 0, .07):
            for (a, b), (c, e) in zip(path, path[1:]): m.pole((x + d, a, b), (x + d, c, e), .040, tint=(.86, .70, .42), n=6, caps=False)
    return m


def lotus_leaf():
    """A large round leaf on the water, 2.3 m wide, its rim curled up a little."""
    m = Model("lotus_leaf"); n = 72; R = [0, .15, .35, .55, .75, .90, 1.0]
    def at(j, k):
        a = .07 + (math.tau - .14) * k / n; r = R[j]; w = 1.15 * r * (1 + .028 * math.sin(5 * a + .6) * r); up = .02 + .085 * r ** 7 + (.022 * math.sin(6 * a) + .010 * math.sin(13 * a + 1)) * r ** 5 - .012 * r
        return (w * math.cos(a), w * math.sin(a), up)
    def tint(j, k):
        vein = max(0, math.cos(k / n * 12 * math.tau)) ** 6; c = mix((.58, .84, .32), (.24, .64, .22), R[j] ** 1.3); return mix(c, (.66, .84, .42), .55 * vein * (1 - .5 * R[j]))
    for j in range(len(R) - 1):
        for k in range(n):
            q = [at(j, k), at(j + 1, k), at(j + 1, k + 1), at(j, k + 1)]; c = [tint(j, k), tint(j + 1, k), tint(j + 1, k + 1), tint(j, k + 1)]
            m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", c, True)
    for k in range(n):   # the pale underside of the curled rim
        q = [at(5, k + 1), at(6, k + 1), at(6, k), at(5, k)]; m.face([(x, y, z - .006) for x, y, z in q], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [(.62, .74, .40)] * 4, True)
    m.bake(ground=False); m.baked = True; return m


def leaf_medal():
    """The round golden frame of a letter, 1.36 m wide, looking up (+z), its loop to +y; the cream face at z .07."""
    m = Model("leaf_medal"); m.lathe((0, 0, 0), [(.0, .0), (.60, .0), (.66, .02), (.68, .07), (.665, .12), (.625, .135), (.59, .12), (.575, .07)], 40, "white", RIM)
    m.lathe((0, 0, 0), [(.590, .118), (.578, .074), (.545, .073)], 40, "white", RIM_D)
    for k in range(12): a, b = math.tau * k / 12, math.tau * (k + 1) / 12; m.pole((.085 * math.cos(a), .735 + .085 * math.sin(a), .07), (.085 * math.cos(b), .735 + .085 * math.sin(b), .07), .030, tint=RIM, n=7, caps=False)
    m.bake(ground=False); m.baked = True; m.lathe((0, 0, 0), [(.578, .074), (0, .074)], 40, "white", FACE); return m


def bamboo_bundle():
    """Six short canes tied twice, 1.7 m along x: what a child can load into a boat."""
    m = Model("bamboo_bundle"); r = .115; G = [(.46, .66, .22), (.54, .70, .26), (.40, .58, .20)]; k = 0
    for row, count in enumerate((3, 2, 1)):
        for i in range(count):
            y = (i - (count - 1) / 2) * r * 2.05; z = r + row * r * 1.75; a, b, C = .83 + .05 * math.sin(k * 2.1), .83 + .05 * math.sin(k * 1.3 + 2), G[k % 3]; k += 1
            m.pole((-a, y, z), (b, y, z), r * .98, r * .93, tint=C, n=12, caps=False); m.pole((-.05 + .1 * (k % 3), y, z), (.0 + .1 * (k % 3), y, z), r * 1.07, r * 1.07, tint=mul(C, .8), n=12, caps=False)
            for x, s in ((-a, -1), (b, 1)):
                T = [math.tau * j / 12 for j in range(12)]; A = [(x, y + r * .96 * math.cos(t), z + r * .96 * math.sin(t)) for t in T]; H = [(x, y + r * .62 * math.cos(t), z + r * .62 * math.sin(t)) for t in T]
                for j in range(12): q = [A[j], A[(j + 1) % 12], H[(j + 1) % 12], H[j]]; m.face(q if s > 0 else q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [(.96, .90, .62)] * 4, False)
                m.face(H if s > 0 else H[::-1], [(.5, .5)] * 12, "white", [(.42, .32, .15)] * 12, False)
    for x in (-.50, .50):   # rope, three turns
        path = [(-.34, .03), (-.35, .16), (-.17, .47), (0, .60), (.17, .47), (.35, .16), (.34, .03)]
        for d in (-.055, 0, .055):
            for (a, b), (c, e) in zip(path, path[1:]): m.pole((x + d, a, b), (x + d, c, e), .032, tint=(.93, .82, .58), n=7, caps=False)
        m.lathe((x, 0, .60), [(.0, .0), (.055, .01), (.065, .05), (.03, .09), (0, .09)], 8, "wood", (.88, .74, .48))
    return m


def life_vest():
    """A child's orange life vest, its middle at the origin, open to +y (the back) and -y (the front) alike: 0.5 m wide."""
    m = Model("life_vest"); O, D, B = (1.0, .45, .08), (.86, .34, .05), (.16, .16, .19); n = 28
    def el(w, d, z, puff=0): return [(w * math.cos(math.tau * k / n) * (1 + puff), d * math.sin(math.tau * k / n) * (1 + puff), z) for k in range(n)]
    rows = [(el(.215, .165, -.20), D), (el(.245, .195, -.185), O), (el(.262, .210, -.12), O), (el(.250, .200, -.055), D), (el(.262, .210, .01), O), (el(.246, .196, .08), D), (el(.250, .195, .12), O), (el(.215, .165, .175), O), (el(.180, .140, .185), D)]
    for (a, ca), (b, cb) in zip(rows, rows[1:]):
        for k in range(n): m.face([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [ca, ca, cb, cb], True)
    for z in (-.085, .045):   # black belts with a buckle
        a, b = el(.268, .216, z - .016), el(.268, .216, z + .016)
        for k in range(n): m.face([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [B] * 4, True)
        m.box((0, -.218, z), (.075, .022, .05), "white", (.30, .30, .34), bevel=.006)
    m.box((0, -.206, -.02), (.012, .012, .33), "white", D)
    m.bake(ground=False); m.baked = True; return m


def water_can():
    """A child's watering can, blue with a golden rim, its spout to +x; 0.8 m long."""
    m = Model("water_can"); B, D = (.20, .52, .86), (.12, .34, .62)
    m.lathe((0, 0, 0), [(.0, .0), (.23, .0), (.25, .03), (.24, .20), (.215, .40), (.225, .42), (.21, .44), (.19, .42), (.19, .30), (0, .28)], 22, "white", B); m.lathe((0, 0, .395), [(.222, 0), (.235, .015), (.222, .03)], 22, "white", RIM)
    pts = [(.20, 0, .12), (.36, 0, .24), (.48, 0, .42), (.56, 0, .56)]
    for (a, b), r in zip(zip(pts, pts[1:]), (.055, .047, .040)): m.pole(a, b, r, r * .88, tint=B, n=10, caps=False)
    m.pole((.545, 0, .535), (.60, 0, .63), .045, .095, tint=RIM, n=14)
    arc = [(-.20, 0, .10), (-.36, 0, .18), (-.42, 0, .32), (-.34, 0, .44), (-.20, 0, .40)]
    for a, b in zip(arc, arc[1:]): m.pole(a, b, .028, tint=D, n=8, caps=False)
    top = [(-.17, 0, .42), (-.10, 0, .58), (.03, 0, .64), (.14, 0, .56), (.18, 0, .42)]
    for a, b in zip(top, top[1:]): m.pole(a, b, .024, tint=D, n=8, caps=False)
    m.bake(ground=False); m.baked = True; return m


def kid_book():
    """A closed book lying flat, 0.46 x 0.34 m, green with a golden band; no writing on it."""
    m = Model("kid_book"); G = (.05, .46, .32); m.box((0, 0, .012), (.46, .34, .024), "white", G, bevel=.008); m.box((.012, 0, .055), (.42, .31, .062), "white", (.98, .94, .82), bevel=.006); m.box((0, 0, .098), (.46, .34, .024), "white", G, bevel=.008); m.box((-.222, 0, .055), (.030, .34, .10), "white", mul(G, .85), bevel=.012); m.box((.10, 0, .111), (.05, .34, .004), "white", RIM); m.box((-.02, 0, .112), (.012, .30, .004), "white", RIM)
    return m


def paper_map():
    """An old paper with a painted way on it, 1.5 x 1.05 m, a little curled: lies in the xy plane, looks up."""
    m = Model("paper_map"); nx, ny = 30, 21; P = (.96, .86, .62)
    def z(u, v): return .05 * math.sin(u * 5.5 + .5) + .14 * abs(u) ** 5 * 8 + .10 * (abs(v) * 2) ** 6 * .5
    def tint(u, v):   # u -.5..5 over the length, v over the height
        rim = max(abs(u), abs(v)) * 2; c = P
        if rim < .86:
            c = (.62, .80, .38); river = abs(v + .24 - .05 * math.sin(u * 7)); way = abs(u - .22 * math.sin(v * 7.5 + .4))
            if river < .085: c = (.36, .70, .80)
            if way < .035 and v > -.40: c = (.93, .76, .46)
            for a, b, r, q in ((-.30, .22, .075, (.26, .56, .22)), (.30, .28, .08, (.26, .56, .22)), (-.34, .02, .06, (.30, .60, .24)), (.34, .02, .065, (.26, .56, .22)), (.10, .34, .05, (.88, .26, .22)), (-.08, .36, .045, (.95, .72, .20)), (-.02, -.24, .05, (.72, .52, .24))):
                if math.hypot(u - a, (v - b) * .8) < r: c = q
        elif rim > .95: c = mul(P, .84)
        return c
    for i in range(nx):
        for j in range(ny):
            uv = [(i / nx - .5, j / ny - .5), ((i + 1) / nx - .5, j / ny - .5), ((i + 1) / nx - .5, (j + 1) / ny - .5), (i / nx - .5, (j + 1) / ny - .5)]; rag = lambda u, v: (1.5 * u * (1 + .02 * math.sin(v * 31)), 1.05 * v * (1 + .02 * math.sin(u * 27)), z(u, v)); q = [rag(*a) for a in uv]; c = [tint(*a) for a in uv]
            m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", c, True); m.face([(x, y, w - .008) for x, y, w in q][::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [mul(P, .9)] * 4, True)
    m.bake(ground=False); m.baked = True; return m


def sugar_sack():
    """An open sack of white sugar, 0.95 m high, a little hole at its front (Godot: +z)."""
    m = Model("sugar_sack"); J, D = (.86, .68, .42), (.70, .52, .30)
    m.lathe((0, 0, 0), [(.0, .0), (.36, .0), (.44, .06), (.47, .24), (.45, .46), (.40, .66), (.42, .74), (.46, .80), (.47, .86), (.43, .88), (.39, .82), (.37, .74)], 26, "wood", J); m.lathe((0, 0, 0), [(.395, .68), (.425, .70), (.395, .73)], 26, "wood", D)
    for k in range(40): a = math.tau * k * .618; r = .36 * math.sqrt((k + .5) / 40); s = .055 + .02 * math.sin(k * 2.3); m.lathe((r * math.cos(a), r * math.sin(a), .72 + .22 * (1 - (r / .37) ** 2)), [(0, 0), (s, s * .5), (s * .6, s * 1.1), (0, s * 1.2)], 5, "white", (1, 1, 1), )
    m.lathe((0, 0, .70), [(.375, 0), (.30, .10), (.16, .19), (0, .22)], 20, "white", (.99, .99, 1.0)); m.push((0, -.462, .30), 0, 1, math.pi / 2); m.lathe((0, 0, -.01), [(.0, .012), (.062, .010), (.075, .0)], 10, "white", (.36, .24, .13)); m.pop()
    return m


def sack_cloth():
    """A round red cloth with a rope that closes a sack; its middle at the sack's mouth."""
    m = Model("sack_cloth"); R = (.90, .22, .20); m.lathe((0, 0, 0), [(0, .30), (.18, .27), (.34, .17), (.45, .02), (.50, -.10), (.47, -.11), (.44, -.02)], 26, "white", R); m.lathe((0, 0, 0), [(.455, .02), (.49, .0), (.49, -.045), (.455, -.05)], 26, "wood", (.93, .82, .58))
    for k in range(7): a = math.tau * k / 7; m.lathe((.24 * math.cos(a), .24 * math.sin(a), .225), [(0, 0), (.045, .008), (.045, .022), (0, .03)], 8, "white", (1, .95, .84))
    m.lathe((0, 0, .29), [(0, 0), (.05, .01), (.06, .05), (.03, .10), (0, .11)], 10, "white", RIM); return m


def sweet_jar():
    """A tall glass jar of round sweets with a golden lid, 0.8 m."""
    m = Model("sweet_jar"); C = ((1, .62, .16), (.96, .30, .38), (1, .92, .74), (.42, .76, .40), (.95, .50, .72)); k = 0
    for ring_, z in ((6, .09), (6, .22), (6, .35), (6, .48)):
        for i in range(ring_): a = math.tau * (i + .5 * (k // 6 % 2)) / ring_; m.lathe((.165 * math.cos(a), .165 * math.sin(a), z - .07), [(0, 0), (.066, .03), (.078, .07), (.066, .11), (0, .14)], 9, "white", C[(k * 3 + i) % 5]); k += 1
        m.lathe((0, 0, z - .07), [(0, 0), (.066, .03), (.078, .07), (.066, .11), (0, .14)], 9, "white", C[(k * 2) % 5])
    m.lathe((0, 0, 0), [(0, 0), (.27, .0), (.275, .015), (.0, .02)], 24, "white", (.72, .88, .92)); m.lathe((0, 0, .60), [(.20, 0), (.24, .02), (.25, .10), (.22, .14), (.0, .16)], 22, "white", RIM); m.lathe((0, 0, .75), [(0, 0), (.05, .01), (.06, .05), (0, .09)], 10, "white", RIM_D)
    return m
