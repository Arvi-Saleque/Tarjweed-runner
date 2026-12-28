"""Stage 3, the sixth island: the island of fire flies (no real place) at dusk: a lagoon with water lilies, a wooden walk to a pavilion with flowers, a cave of blue crystals with a golden
mirror before it, a giant tree with a house in it where the great lantern stands; the inside of the cave and of the house. Pictures to aim at: art_source/plans/stage3/concept/16 to 18."""
import math, random
from kit import *
from town import both, star, lamp, petals, arch, opening, tiles, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS, SAND_L
from coral import rock, tie, seg, inside, ROCK, ROPE, ROPE_D, PLANK, BEACH_D
from bamboo import MOSS, ease, line
from valley import way, hall, STONE
from gears import BRASS

ALL = ["glow_land", "glow_walk", "glow_house", "glow_bud", "glow_lily", "glow_cave", "glow_crystal", "glow_mirror", "glow_tree", "glow_lantern", "glow_prism", "glow_fly", "glow_cavern", "glow_roots", "glow_room", "glow_desk", "glow_button", "glow_glass", "glow_boat", "isle_prism"]
GRASS = [(.24, .50, .26), (.30, .58, .30), (.38, .66, .34)]; CRY = [(.10, .52, .92), (.22, .74, 1.0), (.62, .94, 1.0)]; PINKS = [(1.0, .52, .78), (.96, .38, .68), (1.0, .72, .88)]
BANK = [(-18, 6.4), (-13, 6.8), (-9.4, 6.0), (-9.0, 2.6), (-12, 1.0), (-18, 1.4)]
BACK = [(-16.5, -3.6), (-11, -3.0), (-6.6, -2.8), (-2.6, -3.0), (2.0, -3.4), (6.0, -2.8), (12, -2.6), (17.4, -3.6), (19, -9), (15, -16), (2, -17), (-10, -16.4), (-17.6, -11)]
WALK = [(-9.6, 4.4), (-7.2, 5.4), (-3.8, 5.6), (-.6, 4.6), (2.4, 4.2), (5.4, 4.4)]             # the wooden walk from the bank to the pavilion (GlowIsle.WALK)
UPWAY = [(-3.8, -3.6), (-1.0, -4.6), (2.4, -5.0), (5.6, -4.6), (7.6, -5.4)]
TREE = (10.0, 9.4)


def height(x, z):
    p = Vector((x, z)); h = -9
    for k, SH in enumerate((BANK, BACK)):
        S = [Vector(q) for q in SH]; d = min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, SH) else -1); a = .05 - .60 * ease((1.0 - d) / 1.8) - max(0, -d - .6) * .5
        up = 0 if k == 0 else 2.6 * ease((x - 4.4) / 2.6) * ease((-5.6 - z) / 2.0) + 3.6 * ease((-10.5 - z) / 2.6) * ease((3.0 - x) / 2.4); h = max(h, a + up * ease((d + .3) / 1.0))
    return h


def glow_land():
    """The ground, 40 x 26 m: a small bank for the dock at the left in front, the land behind the lagoon, at the right a hill (2.6 up) for the giant tree."""
    m = Model("glow_land"); W = [Vector(p) for p in UPWAY]; st = .85; X0, X1, Z0, Z1 = -20, 21, -18, 9; N, K = int((X1 - X0) / st), int((Z1 - Z0) / st); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            x, z = X0 + st * i, Z0 + st * j; p = Vector((x, z)); h = height(x, z); H[i, j] = h; n = math.sin(x * .8 + 1.7 * math.sin(z * .6)) * math.cos(z * .7); w = line(p, W); g = mix(GRASS[0], GRASS[2], .5 + .5 * n); g = mix((.74, .62, .46), g, ease((w - .8 - .2 * n) / .7)); C[i, j] = mix((.26, .56, .60), mix((.62, .56, .46), g, ease((h + .30) / .22)), ease((h + .75) / .3))
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) < -1.3: continue
            steep = max(H[k] for k in q) - min(H[k] for k in q); c = [C[k] if steep < .75 else mix((.46, .44, .52), MOSS, .3 + .24 * math.sin(k[0] * 2.1 + k[1])) for k in q]; m.face([(X0 + st * a, -(Z0 + st * b), H[a, b]) for a, b in q], Q4, "white", c, steep < .75)
    r = random.Random(17); G = lambda: mix(r.choice([(.50, .50, .58), (.44, .44, .54), (.56, .54, .60)]), MOSS, r.uniform(.05, .3))
    for x, z, s in ((-17.4, 6.6, 1.0), (-9.2, 6.4, .6), (-9.0, 2.4, .7), (-15, .9, .9), (-14, -3.4, 1.1), (-10.6, -2.9, .8), (-1.6, -2.9, .7), (1.8, -3.2, .9), (6.8, -2.6, .8), (11.4, -2.4, 1.0), (15.4, -3, 1.1), (18.6, -6.4, 1.2), (4.2, -6.6, .9), (5.0, -8.8, 1.1), (4.4, -12, 1.2), (-3, 1.2, .6), (13.8, 5.6, .8), (-6.4, 8.2, .6)): rock(m, x, -z, max(-.85, height(x, z) - .35), s, r, G())
    for x, z, a, n in ((-16, 5.0, .8, 16), (-13.4, 1.9, .7, 14), (-12.4, -4.2, .9, 18), (-.6, -3.8, .8, 16), (7.8, -3.4, .9, 18), (13.6, -4.2, .9, 18), (4.4, -4.0, .7, 14)): petals(m, (x, -z, height(x, z) + .25), (a, .5, .40), n, r, big=.15, pinks=PINKS)
    m.baked = True; return m


def glow_walk():
    """The wooden walk over the water from the bank to the pavilion, 1.9 m wide, .38 up; seven posts with lantern heads (their light is the game's: GlowIsle.LAMPS)."""
    m = Model("glow_walk"); L = way(WALK, .42); r = random.Random(4)
    for i, ((x, z, ux, uz), (x2, z2, vx, vz)) in enumerate(zip(L, L[1:])): m.box(((x + x2) / 2, -(z + z2) / 2, .33), (math.hypot(x2 - x, z2 - z) * .94, 1.9, .10), "wood", mul(PLANK[i % 4], r.uniform(.78, .9)), .012, rot=math.atan2(-(z2 - z), x2 - x), along="y")
    n = len(L)
    for k in range(9):
        x, z, ux, uz = L[int((n - 1) * k / 8)]
        for s in (-1, 1):
            px, py = x - uz * s * 1.0, -(z + ux * s * 1.0); m.pole((px, py, -1.4), (px, py, .92), .13, .12, tint=mul(OAK_D, .95), n=8); tie(m, px, py, .58, .125); m.lathe((px, py, .92), [(.14, 0), (.10, .09), (0, .13)], 8, "white", (.80, .78, .82))
            if s == (1 if k % 2 else -1) and 0 < k < 8: m.box((px, py, 1.16), (.30, .30, .06), "white", BRASS, .01); [m.box((px + a * .12, py + b * .12, 1.36), (.03, .03, .36), "white", BRASS) for a in (-1, 1) for b in (-1, 1)]; m.box((px, py, 1.36), (.20, .20, .32), "white", (.86, .72, .46), .02); m.lathe((px, py, 1.54), [(.24, 0), (.10, .14), (.05, .16), (0, .26)], 4, "white", BRASS)
    return m


def glow_house():
    """The pavilion on the lake, 6 x 5 m on posts, its floor .38 up: six carved posts, a turquoise roof in two slopes with golden ribs, flowers that climb over it, a bench with cushions, three lanterns; open all round."""
    m = Model("glow_house"); r = random.Random(9); [m.box((-2.85 + .475 * i, 0, .33), (.46, 5.0, .10), "wood", mul(PLANK[i % 4], .84), .012, along="y") for i in range(13)]; P = [(2.75 * math.cos(math.radians(a)), 2.2 * math.sin(math.radians(a))) for a in (30, 90, 150, 210, 270, 330)]; P = [(x * 1.02, y * 1.02) for x, y in P]
    for x, y in P: m.pole((x, y, -1.4), (x, y, .3), .16, tint=OAK_D, n=8); m.lathe((x, y, .38), [(.20, 0), (.20, .24), (.12, .30), (.12, 2.2), (.20, 2.4), (.20, 2.56)], 10, "wood", OAK)
    Q = [(x * 1.32, y * 1.36) for x, y in P]; T = [(x * .34, y * .34) for x, y in P]
    for i in range(6):
        a, b, c, d = Q[i], Q[(i + 1) % 6], T[(i + 1) % 6], T[i]; f = [(a[0], a[1], 2.80), (b[0], b[1], 2.80), (c[0], c[1], 4.05), (d[0], d[1], 4.05)]; both(m, f, "white", (.10, .56, .56) if i % 2 else (.13, .64, .62), (.34, .24, .18), [(0, 0), (1.6, 0), (1.1, 1), (.5, 1)]); m.pole(f[0], f[3], .07, strip="white", tint=GOLD, n=6); m.pole(f[0], f[1], .07, strip="white", tint=GOLD, n=6, caps=False); m.face([(c[0], c[1], 4.05), (0, 0, 4.75), (d[0], d[1], 4.05)][::-1], [(0, 0), (.5, 1), (1, 0)], "white", (.16, .68, .66))
        m.lathe((a[0], a[1], 2.80), [(.09, 0), (.10, .10), (0, .26)], 7, "white", GOLD)
        A, B = P[i], P[(i + 1) % 6]; m.pole((A[0], A[1], 2.82), (B[0], B[1], 2.82), .09, tint=OAK, n=6)
        if i not in (2, 4): m.pole((A[0], A[1], .95), (B[0], B[1], .95), .05, tint=OAK, n=6); [m.box((A[0] + (B[0] - A[0]) * f_, A[1] + (B[1] - A[1]) * f_, .66), (.06, .06, .52), "wood", OAK) for f_ in (.2, .4, .6, .8)]
    m.lathe((0, 0, 4.7), [(.12, 0), (.18, .12), (.08, .24), (.13, .40), (0, .75)], 10, "white", GOLD); m.box((0, 1.5, .62), (3.0, .7, .12), "wood", OAK, .02); m.box((0, 1.86, .98), (3.0, .10, .62), "wood", OAK, .02); [(m.push((x, 1.72, .92), rx=-.25), m.box((0, 0, 0), (.62, .20, .52), "white", c, .09), m.pop()) for x, c in ((-.95, (.62, .26, .56)), (-.2, (.90, .40, .56)), (.62, (.62, .26, .56)))]
    for x, y, z, a, h, n in ((2.4, -1.3, 2.7, .55, .55, 20), (2.6, -1.35, 1.9, .30, .60, 12), (-2.5, -1.3, 2.75, .55, .50, 18), (1.4, -2.6, 2.95, .7, .34, 18), (-1.3, -2.6, 2.95, .7, .34, 18), (3.2, .3, 2.9, .5, .4, 14), (0, -2.7, 3.05, .5, .3, 12), (-2.6, -1.25, 1.6, .26, .5, 8)): petals(m, (x, y, z), (a, .36, h), n, r, big=.15, pinks=PINKS)
    [lamp(m, x, y, 2.78, 1.4, .3) for x, y in ((0, -.6), (-1.5, .2), (1.5, .2))]; m.baked = True; return m


def lily(m, f):
    """A pink water lily: f 0 a bud .. 1 wide open, its heart golden; 1.5 m wide when open."""
    for ring, (n, L, e0, e1, w) in enumerate(((8, .78, 1.42, .28, .21), (7, .66, 1.46, .62, .18), (6, .50, 1.50, .95, .14))):
        e = e0 + (e1 - e0) * f
        for k in range(n):
            a = math.tau * (k + .5 * (ring % 2)) / n; d = (math.cos(a), math.sin(a)); s = (-d[1], d[0]); r0 = .06 + .06 * f; Q = []
            for t, ww in ((0, .4), (.45, 1.0), (.8, .72), (1.0, 0)): b = e + .30 * t * (1 - f); r = r0 + L * t * math.cos(b); z = .06 + L * t * math.sin(b) + .10 * t * t * f; Q.append(((d[0] * r, d[1] * r, z), ww * w))
            for (p, u), (q, v) in zip(Q, Q[1:]):
                c = mix(PINKS[1], PINKS[2], .3 + .3 * ring); c2 = mix(c, (1, .92, .97), .5); pts = [(p[0] - s[0] * u, p[1] - s[1] * u, p[2]), (p[0] + s[0] * u, p[1] + s[1] * u, p[2]), (q[0] + s[0] * v, q[1] + s[1] * v, q[2]), (q[0] - s[0] * v, q[1] - s[1] * v, q[2])]; both(m, pts, "white", c2, c) if v else both(m, pts[:3], "white", c2, c)
    if f > .5: m.lathe((0, 0, .06), [(0, 0), (.15, .02), (.17, .12), (.10, .20), (0, .22)], 12, "white", [(1, .72, .20), (1, .80, .30), (1, .90, .50), (1, .96, .70), (1, 1, .84)])
    for k, (a, q, s) in enumerate(((.4, .95, .5), (2.4, 1.0, .56), (4.4, .92, .48))): c = (q * math.cos(a), q * math.sin(a)); n = 14; m.face([(c[0] + s * math.cos(a + .25 + (math.tau - .5) * i / n), c[1] + s * math.sin(a + .25 + (math.tau - .5) * i / n), .02) for i in range(n + 1)] + [(c[0], c[1], .02)], [(.5, .5)] * (n + 2), "white", (.30, .60, .32) if k % 2 else (.36, .66, .34))
    m.baked = True; return m


def glow_bud(): return lily(Model("glow_bud"), 0)
def glow_lily(): return lily(Model("glow_lily"), 1)


def crystal(m, x, y, z, h, w, lean, c, r):
    """One six sided crystal that stands and leans."""
    n = 6; t = r.uniform(0, 1); dx, dy = lean; P = lambda i, q, f: (x + dx * f * h + w * q * math.cos(math.tau * i / n + t), y + dy * f * h + w * q * math.sin(math.tau * i / n + t), z + h * f); top = (x + dx * h * 1.0, y + dy * h * 1.0, z + h)
    for i in range(n): k = .72 + .5 * ((i * 5) % 6) / 6; m.face([P(i, .8, 0), P(i + 1, .8, 0), P(i + 1, 1, .72), P(i, 1, .72)], Q4, "white", [mul(c[0], k), mul(c[0], k), mul(c[1], k), mul(c[1], k)]); m.face([P(i, 1, .72), P(i + 1, 1, .72), top], [(.5, .5)] * 3, "white", [mul(c[1], k), mul(c[1], k), mul(c[2], min(1.05, k + .2))])


def glow_crystal():
    """A cluster of blue crystals, 1.6 m high."""
    m = Model("glow_crystal"); r = random.Random(5); [crystal(m, x, y, -.1, h, w, l, CRY, r) for x, y, h, w, l in ((0, 0, 1.6, .26, (.02, 0)), (.32, -.12, 1.05, .20, (.28, -.10)), (-.32, -.08, 1.15, .20, (-.26, -.05)), (.12, .28, .9, .17, (.10, .24)), (-.18, -.34, .62, .14, (-.12, -.30)), (.46, .16, .55, .13, (.42, .16)))]; m.baked = True; return m


def glow_prism():
    """The blue crystal of the great lantern, 1.1 m high, a double pyramid; its middle at the origin."""
    m = Model("glow_prism"); n = 8; P = lambda i, q, z: (q * math.cos(math.tau * i / n), q * math.sin(math.tau * i / n), z)
    for i in range(n): k = .74 + .46 * ((i * 3) % 8) / 8; m.face([P(i, .26, .08), P(i + 1, .26, .08), (0, 0, .58)], [(.5, .5)] * 3, "white", [mul(CRY[1], k), mul(CRY[1], k), mul(CRY[2], k + .1)]); m.face([(0, 0, -.58), P(i + 1, .26, -.08), P(i, .26, -.08)], [(.5, .5)] * 3, "white", [mul(CRY[0], k), mul(CRY[1], k), mul(CRY[1], k)]); m.face([P(i, .26, -.08), P(i + 1, .26, -.08), P(i + 1, .26, .08), P(i, .26, .08)], Q4, "white", mul(CRY[2], k))
    m.baked = True; return m


def glow_cave():
    """The hill with the crystal cave, 12 m wide, 7 m high, its mouth to -y, 6 m wide: dark blue inside with crystals, stones hanging from its rim, violet flowers; a landing of wood before it at (0, -2.2), .3 up."""
    m = Model("glow_cave"); r = random.Random(12); n = 13
    A = [(3.0 * math.cos(math.pi * i / n) * (1 + .07 * math.sin(i * 2.3)), 4.3 * math.sin(math.pi * i / n) ** .8 if 0 < i < n else -.8) for i in range(n + 1)]; B = [(6.0 * math.cos(math.pi * i / n) * (1 + .05 * math.sin(i * 1.7)), 7.0 * math.sin(math.pi * i / n) ** .75 if 0 < i < n else -.8) for i in range(n + 1)]; RK = (.62, .56, .60)
    for i in range(n):
        g = lambda k: mix(RK, MOSS, ease((B[k][1] - 4) / 2.2)); d = mul(RK, .82 + .12 * (i % 2)); m.face([(A[i][0], 0, A[i][1]), (B[i][0], .8, B[i][1]), (B[i + 1][0], .8, B[i + 1][1]), (A[i + 1][0], 0, A[i + 1][1])], Q4, "white", [d, g(i), g(i + 1), d]); m.face([(B[i][0], .8, B[i][1]), (B[i][0] * 1.02, 5.8, B[i][1] * .9), (B[i + 1][0] * 1.02, 5.8, B[i + 1][1] * .9), (B[i + 1][0], .8, B[i + 1][1])], Q4, "white", mix(MOSS, GRASS[1], ease((B[i][1] - 3) / 2)))
        a, b = (.30, .30, .44), (.06, .16, .34); m.face([(A[i + 1][0], 0, A[i + 1][1]), (A[i + 1][0] * .8, 4.4, A[i + 1][1] * .8), (A[i][0] * .8, 4.4, A[i][1] * .8), (A[i][0], 0, A[i][1])], Q4, "white", [a, b, b, a])
        if 2 < i < n - 1: m.lathe((A[i][0], .05, A[i][1] - r.uniform(.5, 1.0) + .12), [(0, 0), (.08, .3), (.20, 1.0)], 6, "white", mul(RK, 1.12))
    m.face([(-3, 4.4, -.8), (3, 4.4, -.8), (3, 4.4, 4.2), (-3, 4.4, 4.2)], Q4, "white", [(.06, .30, .52), (.06, .30, .52), (.04, .12, .28), (.04, .12, .28)])
    for x, y, z, h, w, l in ((-1.7, 2.4, -.5, 1.9, .30, (-.12, 0)), (-1.1, 2.0, -.5, 1.2, .22, (.22, -.1)), (-2.2, 1.9, -.5, 1.0, .20, (-.3, -.1)), (1.5, 3.0, -.5, 2.3, .34, (.10, 0)), (2.1, 2.5, -.5, 1.3, .24, (.28, -.1)), (.7, 3.4, -.5, 1.5, .24, (-.12, 0))): crystal(m, x, y, z, h, w, l, CRY, r)
    for x, y, z, s in ((-4.0, -.5, -.6, 1.2), (4.1, -.4, -.6, 1.3), (-5.3, .2, -.6, 1.4), (5.4, .3, -.6, 1.4), (-2.9, .3, 3.9, .8), (2.4, .4, 4.4, .8), (0, .6, 5.3, .9)): rock(m, x, y, z, s, r, mix(RK, MOSS, .25))
    for x, z, a, h, k in ((-3.6, 4.4, .7, .7, 22), (3.5, 4.5, .7, .7, 22), (-1.6, 5.9, .8, .5, 22), (1.4, 6.1, .8, .5, 22), (-4.6, 2.6, .5, .8, 16), (4.8, 2.4, .5, .8, 16)): petals(m, (x, .25, z), (a, .4, h), k, r, big=.16, pinks=[(.74, .46, .92), (.86, .56, .96), (.98, .60, .86)])
    [m.box((-1.7 + .43 * i, -1.6, .24), (.41, 3.0, .10), "wood", mul(PLANK[i % 4], .8), .012, along="y") for i in range(9)]; [(m.pole((sx * 1.85, y, -1.2), (sx * 1.85, y, .85), .12, tint=OAK_D, n=8), tie(m, sx * 1.85, y, .5, .12)) for sx in (-1, 1) for y in (-3.0, -.3)]; m.baked = True; return m


def glow_mirror():
    """The golden mirror on its foot, 2.0 m high: an oval in a rich frame, its middle 1.25 up, flat to the front (-y); the glass pale blue."""
    m = Model("glow_mirror"); n = 26; P = lambda i, a, b, y: (a * math.cos(math.tau * i / n), y, 1.25 + b * math.sin(math.tau * i / n)); m.lathe((0, 0, 0), [(.42, 0), (.44, .08), (.20, .16), (.09, .30), (.12, .44), (.07, .54)], 14, "white", GOLD)
    f = [P(i, .44, .60, -.05) for i in range(n)]; m.face(f, [(.5, .5)] * n, "white", [mix((.52, .74, .92), (.96, 1, 1), .5 + .5 * math.sin(math.tau * i / n + .8)) for i in range(n)]); m.face([P(i, .50, .66, .06) for i in range(n)][::-1], [(.5, .5)] * n, "white", mul(GOLD, .8))
    for i in range(n): m.pole(P(i, .49, .65, 0), P(i + 1, .49, .65, 0), .075, strip="white", tint=mul(GOLD, 1 + .08 * (i % 2)), n=7, caps=False)
    for i in range(0, n, 2): x, y, z = P(i, .56, .72, 0); m.lathe((x, y, z - .05), [(0, 0), (.055, .03), (.055, .08), (0, .11)], 7, "white", (1, .88, .50))
    m.lathe((0, 0, 1.95), [(.10, 0), (.14, .08), (.06, .16), (.10, .24), (0, .40)], 9, "white", GOLD); m.baked = True; return m


def glow_tree():
    """The giant tree, 16 m high, its trunk 3.6 m thick: at 5.2 m a round deck with a rail and a house in the trunk, open to -y (the great lantern stands in it at (0, -2.5, 5.2)); a wooden stair winds up
    round it as in bamboo.wood_tree (from the front left up to the front, GlowIsle.stair); lanterns hang from its boughs, flowers climb."""
    m = Model("glow_tree"); r = random.Random(3); T = (.46, .34, .28); n = 16; prof = [(0, 3.0), (.6, 2.3), (1.8, 1.9), (3.6, 1.75), (5.2, 1.9), (7.4, 1.6), (9.0, 1.2)]
    R = lambda k, a: prof[k][1] * (1 + .12 * math.sin(3 * a + k) + .06 * math.sin(7 * a) + (.24 * max(0, math.sin(5 * a)) if k == 0 else 0))
    for k in range(len(prof) - 1):
        for i in range(n):
            a, b = math.tau * i / n, math.tau * (i + 1) / n; mid = math.degrees((a + b) / 2) % 360
            if k in (4,) and 236 < mid < 304: continue                       # the mouth of the house
            m.face([(R(k, a) * math.cos(a), R(k, a) * math.sin(a), prof[k][0]), (R(k, b) * math.cos(b), R(k, b) * math.sin(b), prof[k][0]), (R(k + 1, b) * math.cos(b), R(k + 1, b) * math.sin(b), prof[k + 1][0]), (R(k + 1, a) * math.cos(a), R(k + 1, a) * math.sin(a), prof[k + 1][0])], [(i / 3, 0), ((i + 1) / 3, 0), ((i + 1) / 3, 1), (i / 3, 1)], "wood", mul(T, 1 + .14 * math.sin(i * 2.4)), True)
    m.box((0, .2, 6.3), (2.2, 1.0, 2.2), "white", (1, .74, .36)); A = arch(0, 2.5, 5.2, 2.7, 9); [m.pole((x, -1.75, z), (u, -1.75, v), .15, tint=OAK, n=7, caps=False) for (x, z), (u, v) in zip(A, A[1:])]; both(m, [(-2.0, -1.5, 7.7), (2.0, -1.5, 7.7), (1.2, -.6, 8.9), (-1.2, -.6, 8.9)], "tiles", (.62, .40, .30)); m.pole((-2.1, -1.5, 7.7), (0, -1.6, 8.5), .10, tint=OAK_D, n=6); m.pole((2.1, -1.5, 7.7), (0, -1.6, 8.5), .10, tint=OAK_D, n=6)
    for a, b, w in (((0, 0, 7.6), (5.6, .8, 11.2), .75), ((0, 0, 7.4), (-5.8, .5, 10.8), .75), ((0, .3, 8.0), (.8, 4.6, 12.0), .65), ((0, 0, 8.4), (-1.8, -2.2, 12.8), .55), ((0, 0, 8.4), (2.4, -2.0, 12.6), .5)): m.pole(a, b, w, w * .4, tint=T, n=8, segs=3, bend=.4, caps=False)
    for x, y, z, s in ((5.6, .9, 11.9, 2.9), (-5.8, .6, 11.6, 3.0), (.8, 4.8, 12.8, 3.2), (-1.8, -1.8, 13.8, 3.0), (2.8, -1.6, 13.6, 2.8), (-3.8, 2.8, 13.4, 2.8), (3.8, 3.0, 13.2, 2.7), (7.4, -.6, 10.4, 1.9), (-7.6, -.6, 10.2, 2.0), (.2, .8, 15.2, 2.7)):
        q = 11; t = r.uniform(0, 6); lv = [(-.72, .55), (-.30, .96), (.22, 1.0), (.66, .72), (.96, .22)]; P = lambda i, l: (x + s * lv[l][1] * (1 + .12 * math.sin(3 * i + l + t)) * math.cos(math.tau * i / q + t), y + s * lv[l][1] * (1 + .12 * math.cos(2 * i + l)) * math.sin(math.tau * i / q + t), z + s * .70 * lv[l][0])
        for l in range(4):
            for i in range(q): c0, c1 = mix((.16, .40, .24), (.36, .62, .34), l / 4), mix((.16, .40, .24), (.36, .62, .34), (l + 1) / 4); k = 1 + .10 * math.sin(i * 1.9 + l); m.face([P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], Q4, "white", [mul(c0, k), mul(c0, k), mul(c1, k), mul(c1, k)])
        m.face([P(i, 4) for i in range(q)], [(.5, .5)] * q, "white", (.40, .66, .36)); m.face([P(i, 0) for i in range(q)][::-1], [(.5, .5)] * q, "white", (.12, .30, .20)); [m.lathe((x + s * .9 * math.cos(k * 2.1 + t), y + s * .8 * math.sin(k * 2.1 + t), z + s * .2), [(0, -.12), (.12, 0), (0, .12)], 6, "white", PINKS[k % 3]) for k in range(4)]
    F, ro, q = 5.2, 4.1, 28
    for i in range(q):
        a, b = math.tau * i / q, math.tau * (i + 1) / q; P = lambda t, w, z: (w * math.cos(t), w * math.sin(t), z); c = mul(PLANK[i % 4], .86); m.face([P(a, 1.4, F), P(a, ro, F), P(b, ro, F), P(b, 1.4, F)], [(0, 0), (1.3, 0), (1.3, 1), (0, 1)], "wood", c); m.face([P(b, 1.4, F - .18), P(b, ro, F - .18), P(a, ro, F - .18), P(a, 1.4, F - .18)], [(0, 0), (1.3, 0), (1.3, 1), (0, 1)], "wood", mul(OAK_D, .8)); m.face([P(a, ro, F - .18), P(b, ro, F - .18), P(b, ro, F), P(a, ro, F)], Q4, "wood", OAK); deg = math.degrees(a) % 360
        if not 214 < deg < 240: m.pole(P(a, ro - .1, F), P(a, ro - .1, F + .85), .05, tint=OAK, n=5); m.pole(P(a, ro - .1, F + .82), P(b, ro - .1, F + .82), .055, tint=OAK, n=5, caps=False)
    ST, LOW, HIGH, RAD = 26, math.radians(-120), math.radians(-120 - 296), 3.25
    for k in range(ST):
        a = LOW + (HIGH - LOW) * (k + .5) / ST; z = F * (k + 1) / ST - .06; m.push((RAD * math.cos(a), RAD * math.sin(a), z), rot=a); m.box((0, 0, 0), (1.5, .70, .10), "wood", mul(PLANK[k % 4], .9), .012, along="x"); m.pole((.70, 0, 0), (.70, 0, .85), .04, tint=OAK, n=5); m.pole((-.5, 0, -.05), (-1.3, 0, -.7), .05, tint=OAK_D, n=5); m.pop()
        b = LOW + (HIGH - LOW) * (k + 1.5) / ST; k < ST - 1 and m.pole(((RAD + .70) * math.cos(a), (RAD + .70) * math.sin(a), z + .83), ((RAD + .70) * math.cos(b), (RAD + .70) * math.sin(b), z + .83 + F / ST), .045, tint=OAK, n=5, caps=False)
    for x, y, z, a, h, c in ((3.0, -2.9, 5.5, .8, .4, 16), (-1.9, -3.7, 5.5, .8, .4, 16), (-3.8, 1.2, 5.4, .6, .5, 12), (2.2, -1.6, 1.0, .9, .6, 16), (-2.6, -1.4, .8, .9, .6, 16)): petals(m, (x, y, z), (a, .4, h), c, r, big=.16, pinks=PINKS)
    for x, y, z, d in ((4.2, -.4, 9.4, .8), (-4.4, -.4, 9.2, .8), (6.4, .2, 9.6, 1.0), (-6.6, .2, 9.4, 1.1), (2.4, -2.6, 9.9, .9), (-2.5, -2.5, 10.0, 1.0)): lamp(m, x, y, z, 1.5, d)
    m.baked = True; return m


def glow_lantern():
    """The great lantern, 2.5 m high: a golden foot and hood round eight clear panes (only their ribs are here), a ring on top; its crystal (glow_prism) at 1.25."""
    m = Model("glow_lantern"); n = 8; P = lambda i, q, z: (q * math.cos(math.tau * (i + .5) / n), q * math.sin(math.tau * (i + .5) / n), z)
    m.lathe((0, 0, 0), [(.86, 0), (.90, .12), (.74, .22), (.78, .32), (.70, .42)], 16, "white", [GOLD, GOLD, mul(GOLD, .86), GOLD, GOLD]); m.lathe((0, 0, 1.95), [(.74, 0), (.80, .06), (.62, .24), (.34, .40), (.16, .46), (.18, .54), (0, .62)], 16, "white", GOLD)
    for i in range(n): m.pole(P(i, .68, .40), P(i, .74, 1.2), .040, strip="white", tint=GOLD, n=6, caps=False); m.pole(P(i, .74, 1.2), P(i, .68, 1.98), .040, strip="white", tint=GOLD, n=6, caps=False); m.pole(P(i, .74, 1.2), P(i + 1, .74, 1.2), .022, strip="white", tint=mul(GOLD, .9), n=5, caps=False); star(m, (.80 * math.cos(math.tau * i / n), .80 * math.sin(math.tau * i / n), .22), (-math.sin(math.tau * i / n), math.cos(math.tau * i / n), 0), (0, 0, 1), .09, (1, .94, .70), None, 8)
    [m.pole((.16 * math.cos(math.tau * k / 12), 0, 2.70 + .16 * math.sin(math.tau * k / 12)), (.16 * math.cos(math.tau * (k + 1) / 12), 0, 2.70 + .16 * math.sin(math.tau * (k + 1) / 12)), .035, strip="white", tint=GOLD, n=6, caps=False) for k in range(12)]; m.pole((0, 0, .42), (0, 0, .70), .10, .05, strip="white", tint=GOLD, n=9); m.baked = True; return m


def glow_glass():
    """The panes of the great lantern (the game gives them light): a bellied glass from .42 to 1.96."""
    m = Model("glow_glass"); m.lathe((0, 0, 0), [(.64, .42), (.70, 1.2), (.64, 1.96)], 8, "white", [(1, .86, .46), (1, .95, .72), (1, .86, .46)], blend=True); m.baked = True; return m


def glow_fly():
    """A fire fly, .36 m: a dark head, a glowing body, two pale wings; looking to -y."""
    m = Model("glow_fly"); m.lathe((0, .06, 0), [(0, -.09), (.085, -.03), (.09, .04), (0, .11)], 10, "white", [(1, .80, .20), (1, .90, .34), (1, .98, .62), (1, 1, .8)], blend=True); m.lathe((0, -.10, .01), [(0, -.06), (.062, 0), (0, .06)], 9, "white", (.24, .18, .16)); [m.lathe((s * .03, -.155, .02), [(0, -.018), (.018, 0), (0, .018)], 6, "white", (1, 1, 1)) for s in (-1, 1)]
    for s in (-1, 1): both(m, [(s * .03, .0, .07), (s * .20, -.03, .22), (s * .24, .08, .20), (s * .12, .12, .10)], "white", (.92, .97, 1), (.78, .86, .95))
    m.baked = True; return m


def glow_cavern():
    """Inside the crystal cave: a passage 15 m wide, 26 m long over still water with ledges, blue crystals along both sides, stones and crystals that hang; at the end a dark way out between roots (glow_roots)."""
    m = Model("glow_cavern"); r = random.Random(33); hall(m, r, 28, 15, 7.6, -5, .92)
    for k in range(18): s = 1 if k % 2 else -1; y = -3.5 + 1.5 * k; rock(m, s * r.uniform(5.4, 6.8), y, -.9, r.uniform(.9, 1.6), r, mul((.40, .42, .54), r.uniform(.85, 1.1)))
    for k in range(14):
        s = 1 if k % 2 else -1; y = -2 + 1.7 * k; x = s * r.uniform(4.8, 5.8); [crystal(m, x + dx, y + dy, -.2, h * r.uniform(.8, 1.2), w, l, CRY, r) for dx, dy, h, w, l in ((0, 0, 1.7, .26, (-s * .10, 0)), (-s * .4, -.2, 1.0, .19, (-s * .3, -.1)), (s * .1, .4, 1.1, .18, (0, .2)))]
    for k in range(18): x, y = r.uniform(-5, 5), r.uniform(-3, 21); h = r.uniform(.7, 1.6); z = 6.6 - abs(x) * .32; m.lathe((x, y, z - h + .8), [(0, 0), (.12, h * .4), (.26, h)], 6, "white", [mul(CRY[1], .9), mul(CRY[0], .8), (.30, .32, .44)] if k % 2 else (.40, .40, .50))
    m.box((-4.0, -2.4, -.28), (4.4, 3.8, .7), "white", (.46, .46, .54), .1); m.box((0, 21.0, -.20), (8.0, 4.0, .8), "white", (.46, .46, .54), .1); m.baked = True; return m


def glow_roots():
    """The way out of the cave: roots of the giant tree round an opening 3 m high in a wall of rock, 11 m wide; the opening itself is empty."""
    m = Model("glow_roots"); r = random.Random(8); RK = (.34, .34, .44); A = arch(0, 2.8, -.4, 3.8, 8)
    for x, w, h in ((-6.1, 9.0, 8.4), (6.1, 9.0, 8.4), (0, 3.6, 0)): h and m.box((x, .5, h / 2 - .6), (w, 1.0, h), "white", mul(RK, r.uniform(.9, 1.05)), .25)
    m.box((0, .5, 6.0), (4.4, 1.0, 5.2), "white", RK, .25)
    for k in range(9): s = -1 if k % 2 else 1; x0 = s * r.uniform(1.6, 2.4); Q = [(x0 + s * .5, -.2, -.6), (x0, -.35, 1.4), (x0 - s * .3, -.3, 3.0), (s * r.uniform(0, .6), -.2, 4.2 + .3 * (k % 3)), (s * r.uniform(.6, 2.2), .1, 6.2)]; [m.pole(a, b, .22 - .02 * i, .20 - .02 * i, tint=mul((.46, .34, .26), r.uniform(.85, 1.15)), n=7, caps=False) for i, (a, b) in enumerate(zip(Q, Q[1:]))]
    petals(m, (-2.6, -.3, 3.6), (.6, .3, .5), 14, r, big=.15, pinks=PINKS); petals(m, (2.7, -.3, 3.2), (.6, .3, .5), 14, r, big=.15, pinks=PINKS); m.baked = True; return m


def glow_room():
    """The room in the giant tree, 12 m wide, 6 m high, open to -y: a round wall of wood with four pointed windows on the dusk, cushions, shelves with books, lanterns; the desk and the great lantern are models of their own."""
    m = Model("glow_room"); n = 16; R, H = 6.0, 6.2; P = lambda t, z, q=R: (q * math.cos(t), q * .80 * math.sin(t) + .5, z)
    for i in range(n): a, b = math.radians(-12 + 204 * i / n), math.radians(-12 + 204 * (i + 1) / n); c = mul((.74, .50, .32), .92 + .08 * (i % 2)); m.face([P(b, 0), P(a, 0), P(a, H), P(b, H)], [(0, 0), (.6, 0), (.6, 2), (0, 2)], "wood", [c, c, mul(c, .62), mul(c, .62)]); i % 2 == 0 and m.pole(P(a, 0, R - .06), P(a, H, R - .06), .11, tint=OAK_D, n=6, caps=False)
    for t in (38, 70, 110, 142):
        a = math.radians(t); m.push(P(a, 0, R - .10), rot=a - math.pi / 2); A = arch(0, 1.5, 1.7, 2.7, 8); m.face([(x, 0, z) for x, z in A][::-1], [(.5, .5)] * len(A), "white", [mix((.96, .60, .56), (.36, .32, .66), (z - 1.7) / 2.7) for x, z in A][::-1]); [m.pole((x, -.05, z), (u, -.05, v), .09, tint=OAK, n=6, caps=False) for (x, z), (u, v) in zip(A, A[1:] + A[:1])]; m.box((0, -.05, 2.8), (.06, .05, 2.2), "wood", OAK); m.box((0, -.05, 2.7), (1.4, .05, .06), "wood", OAK); m.pop()
    m.face([(R * math.cos(math.tau * i / 28), R * .82 * math.sin(math.tau * i / 28) + .3, 0) for i in range(28)], [(R * math.cos(math.tau * i / 28) / 2, R * math.sin(math.tau * i / 28) / 2) for i in range(28)], "wood", mul(OAK, .82)); [m.lathe((0, -.2, .006), [(q, 0), (q + .16, .004)], 36, "white", (.62, .30, .52)) for q in (2.6, 3.2)]
    for x, y, c in ((-4.4, 1.8, (.62, .26, .56)), (-3.7, 2.6, (.90, .42, .58)), (4.3, 1.9, (.62, .26, .56)), (3.6, 2.7, (.26, .52, .62))): m.lathe((x, y, 0), [(.44, 0), (.52, .14), (.44, .30), (0, .36)], 14, "white", c)
    m.box((4.9, .2, 1.0), (.5, 1.8, 2.0), "wood", OAK_D, .02); [m.box((4.62, -.5 + .16 * k, .45 + .62 * j), (.10, .13, .42), "white", ((.72, .24, .22), (.14, .46, .52), (.88, .62, .24), (.40, .34, .62))[(k + j) % 4], .01) for k in range(9) for j in range(3)]
    for i in range(8): a = math.radians(-12 + 204 * i / 7); m.pole(P(a, H - .2, R - .1), (0, .6, H + 1.0), .12, tint=OAK_D, n=6, caps=False)
    [lamp(m, x, y, 5.4, 1.6, .6) for x, y in ((-2.8, .6), (2.8, .6))]; m.baked = True; return m


def glow_desk():
    """The carved desk with five round places for golden buttons (glow_button) at x -1.5, -.75, 0, .75, 1.5, z 1.12; 4 m wide, painted flowers in front."""
    m = Model("glow_desk"); m.box((0, 0, .50), (4.0, 1.1, .92), "wood", OAK, .06); m.push((0, -.06, 1.02), rx=.14); m.box((0, 0, 0), (4.2, 1.22, .14), "wood", OAK_D, .04); m.pop(); [m.box((s * 2.02, 0, .54), (.12, 1.18, 1.0), "white", BRASS, .04) for s in (-1, 1)]; m.box((0, -.58, .14), (4.0, .08, .10), "white", BRASS, .02); m.box((0, -.58, .88), (4.0, .08, .08), "white", BRASS, .02)
    for x, c in ((-1.3, PINKS[0]), (0, PINKS[1]), (1.3, PINKS[0])): [m.face([(x + .05 * math.cos(a), -.565, .5 + .05 * math.sin(a)), (x + .20 * math.cos(a - .35), -.565, .5 + .20 * math.sin(a - .35)), (x + .26 * math.cos(a), -.565, .5 + .26 * math.sin(a)), (x + .20 * math.cos(a + .35), -.565, .5 + .20 * math.sin(a + .35))][::1], Q4, "white", c) for a in [math.tau * k / 5 for k in range(5)]]; m.lathe((x, -.57, .5), [(.05, 0)] * 2, 6, "white", GOLD)
    for x in (-1.5, -.75, 0, .75, 1.5): m.lathe((x, -.06, 1.08), [(.32, 0), (.32, .03), (.27, .04), (.27, .01), (0, .01)], 18, "white", [BRASS, BRASS, BRASS, (.30, .22, .16), (.30, .22, .16)])
    m.baked = True; return m


def glow_button():
    """A golden button with a flower on it, .5 m wide, .12 high."""
    m = Model("glow_button"); m.lathe((0, 0, 0), [(.25, 0), (.26, .05), (.22, .10), (0, .12)], 20, "white", [mul(GOLD, .8), GOLD, (1, .86, .46), (1, .92, .60)]); [m.face([(.03 * math.cos(a), .03 * math.sin(a), .125), (.11 * math.cos(a - .3), .11 * math.sin(a - .3), .122), (.17 * math.cos(a), .17 * math.sin(a), .118), (.11 * math.cos(a + .3), .11 * math.sin(a + .3), .122)], Q4, "white", (.86, .56, .16)) for a in [math.tau * k / 8 for k in range(8)]]; m.baked = True; return m


def glow_boat():
    """The traveller's boat, 5 m long, its bow at +x: a red hull with a white band, a mast, two sails in red and white; one stands in it at (-1.2, 0, .5)."""
    from sails import hull
    m = Model("glow_boat"); hull(m, 2.5, .95, .90, [(.70, .16, .16), (.94, .92, .88), (.80, .22, .20)], up=.6, n=14); m.box((-.2, 0, .46), (3.4, 1.4, .08), "wood", mul(OAK, 1.1), .01, along="x"); m.pole((.3, 0, .3), (.3, 0, 5.0), .08, .05, tint=OAK_D, n=8); m.lathe((.3, 0, 5.0), [(.05, 0), (.09, .08), (0, .2)], 8, "white", GOLD)
    for A, C, n in (((.42, 1.0), (2.3, 1.0), 6), ((.18, 1.0), (-1.9, 1.0), 7)):
        top = 4.8 if n == 7 else 4.3
        for k in range(n):
            f, g = k / n, (k + 1) / n; P = lambda u, s: (A[0] + (C[0] - A[0]) * (1 - u) * s, .22 * math.sin(math.pi * s) * (1 - u), A[1] + (top - A[1]) * u); c = (.90, .20, .20) if k % 2 == 0 else (1, .97, .92); [both(m, [P(f, s), P(f, s + .25), P(g, s + .25), P(g, s)], "white", c, mul(c, .84)) for s in (0, .25, .5, .75)]
        m.pole((A[0], 0, A[1]), (C[0], 0, C[1]), .045, tint=OAK, n=6)
    lamp(m, 2.1, 0, 2.1, 1.2, .2); m.pole((2.1, 0, .9), (2.1, 0, 2.3), .03, tint=OAK_D, n=5); m.baked = True; return m


def isle_prism():
    """The sixth part of the great bridge: a clear blue crystal held in a round golden frame with four claws and a ring, 1.4 m high, flat to the front (-y)."""
    m = Model("isle_prism"); n = 30; c = .66; P = lambda i, q, y=0: (q * math.cos(math.tau * i / n), y, c + q * math.sin(math.tau * i / n))
    for i in range(n): m.pole(P(i, .52), P(i + 1, .52), .075, strip="white", tint=mul(GOLD, 1 + .06 * (i % 2)), n=8, caps=False)
    for k in range(12): a = math.tau * k / 12; m.push((.62 * math.cos(a), 0, c + .62 * math.sin(a)), ry=-a); m.box((0, 0, 0), (.12, .12, .12), "white", mul(GOLD, 1.04), .02); m.pop()
    for k in range(4): a = math.pi / 4 + math.pi / 2 * k; m.pole((.50 * math.cos(a), 0, c + .50 * math.sin(a)), (.24 * math.cos(a), 0, c + .24 * math.sin(a)), .05, .03, strip="white", tint=GOLD, n=7)
    q = 8; Q = lambda i, w, y: (w * math.cos(math.tau * (i + .5) / q), y, c + w * 1.15 * math.sin(math.tau * (i + .5) / q))
    for i in range(q): k = .78 + .4 * ((i * 3) % 8) / 8; m.face([Q(i, .30, 0), Q(i, .17, -.16), Q(i + 1, .17, -.16), Q(i + 1, .30, 0)], Q4, "white", [mul(CRY[0], k), mul(CRY[1], k), mul(CRY[1], k), mul(CRY[0], k)]); m.face([Q(i, .30, 0), Q(i + 1, .30, 0), (0, .20, c)], [(.5, .5)] * 3, "white", mul(CRY[0], k * .8))
    m.face([Q(i, .17, -.16) for i in range(q)], [(.5, .5)] * q, "white", [mix(CRY[1], (1, 1, 1), .3 + .4 * (i % 3) / 2) for i in range(q)]); m.lathe((0, 0, 1.24), [(.08, 0), (.10, .06), (.05, .10)], 9, "white", GOLD); [m.pole((.11 * math.cos(math.tau * i / 12), 0, 1.42 + .11 * math.sin(math.tau * i / 12)), (.11 * math.cos(math.tau * (i + 1) / 12), 0, 1.42 + .11 * math.sin(math.tau * (i + 1) / 12)), .03, strip="white", tint=GOLD, n=6, caps=False) for i in range(12)]; m.baked = True; return m
