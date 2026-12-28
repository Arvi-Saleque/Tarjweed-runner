"""Stage 3, the seventh island: the island of clouds (no real place): a dock at the foot of green cliffs, a water wheel that winds a lift up to a cable station, a red and golden
cable car over a sea of clouds, and on the summit a white hall with a great compass. Pictures to aim at: art_source/plans/stage3/concept/19 to 21. x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, petals, arch, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS
from coral import rock, tie, seg, inside, ROCK, ROPE, ROPE_D, PLANK, BEACH_D
from bamboo import MOSS, ease, line
from gears import BRASS

ALL = ["cloud_land", "cloud_spire", "cloud_pine", "cloud_station", "cloud_gondola", "cloud_inside", "cloud_lift", "cloud_gate", "cloud_rails", "cloud_hoist", "cloud_crate", "cloud_drum", "cloud_sign", "cloud_arrow",
    "cloud_panel", "cloud_hall", "cloud_stand", "cloud_dial", "cloud_ring_a", "cloud_ring_b", "cloud_ring_c", "cloud_needle", "cloud_marker", "cloud_book", "cloud_axle", "cloud_mast", "isle_rudder"]
GRASS = [(.34, .60, .26), (.44, .68, .30), (.54, .76, .36)]; PINKS = [(1.0, .52, .74), (.96, .40, .66), (1.0, .72, .86)]; RED = (.76, .15, .17); RED_L = (.88, .24, .22); IVORY = (.98, .95, .90); MARBLE = (.93, .91, .94); CRAG = [(.58, .57, .62), (.66, .64, .68), (.52, .52, .58)]
SHORE = [(-17, 5.4), (-13, 6.6), (-8, 6.2), (-3, 5.6), (2, 5.0), (6, 4.4), (10, 3.4), (14, 2.0), (19, -2), (22, -9), (20, -19), (8, -20), (-6, -17), (-16, -14), (-19, -6), (-18.4, 1)]
LOW_A = [(-11.6, -2.6), (-6, -2.0), (-1, -2.2), (2.6, -3.0), (3.0, -8), (1, -13), (-6, -14.4), (-12.6, -12), (-13.4, -7)]        # the plateau of the station, 8 m up
TOP_B = [(9.6, -9.4), (13, -8.2), (18.6, -9.4), (20.6, -14), (18, -18.6), (12, -18.8), (9.0, -14)]                              # the summit, 12.5 m up
WAY = [(-12.4, 5.2), (-9.4, 3.4), (-5.0, 2.4), (-1.0, 2.2), (2.4, 1.8), (6.0, 2.4)]


def far(p, L): S = [Vector(q) for q in L]; return min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, L) else -1)


def height(x, z):
    p = Vector((x, z)); n = .5 * math.sin(x * 1.3 + 1.1 * z) + .35 * math.sin(2.3 * x - 1.7 * z); d = far(p, SHORE); h = -.02 - .55 * ease((1.2 - d) / 2.2) - max(0, -d - .8) * .5
    a, b = far(p, LOW_A), far(p, TOP_B); up = max(5.2 * ease((a + .75 + .22 * n) / .7) * .62 + 8.0 * .597 * ease((a + .1) / .5), 0); up = 8.0 * (.42 * ease((a + 1.5 + .4 * n) / .8) + .58 * ease((a + .35) / .5))
    q = 12.5 * (.34 * ease((b + 3.4 + .6 * n) / 1.0) + .30 * ease((b + 1.8 + .5 * n) / .8) + .36 * ease((b + .35) / .5)); mid = 5.2 * ease((far(p, [(2.4, -8.6), (9, -7.6), (17, -5.4), (17, -12), (4, -14)]) + .3 + .4 * n) / .9)
    return h + max(up, q, mid) * ease((d + .2) / 1.0)


def cloud_land():
    """The island, 42 x 28 m: a green shore in front, over it the plateau of the station (8 m) and the summit (12.5 m), between them a high saddle with the falls."""
    m = Model("cloud_land"); W = [Vector(p) for p in WAY]; st = .80; X0, X1, Z0, Z1 = -21, 24, -22, 9; N, K = int((X1 - X0) / st), int((Z1 - Z0) / st); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            x, z = X0 + st * i, Z0 + st * j; p = Vector((x, z)); h = height(x, z); H[i, j] = h; n = math.sin(x * .8 + 1.7 * math.sin(z * .6)) * math.cos(z * .7); w = line(p, W); g = mix(GRASS[0], GRASS[2], .5 + .5 * n); g = mix((.80, .72, .58), g, ease((w - .8 - .2 * n) / .7)) if h < 2 else g; C[i, j] = mix((.40, .78, .80), mix(BEACH_D, g, ease((h + .30) / .22)), ease((h + .75) / .3))
    r = random.Random(5)
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) < -1.3: continue
            steep = max(H[k] for k in q) - min(H[k] for k in q); t = r.uniform(-.06, .06); c = [C[k] if steep < .7 else mix(mul(CRAG[(i * 7 + j * 3) % 3], .86 + .03 * H[k] + t), MOSS, max(0, .22 + .3 * math.sin(k[0] * 2.1 + k[1]))) for k in q]; m.face([(X0 + st * a, -(Z0 + st * b), H[a, b]) for a, b in q], Q4, "white", c, steep < .7)
    for x, z, s in ((-16.4, 5.4, 1.0), (-10.0, 6.4, .7), (-6.6, 6.0, .6), (-1, 5.6, .7), (4.0, 4.9, .8), (9.4, 3.4, 1.0), (12.6, 2.2, 1.1), (-17.6, .4, 1.3), (17, -1.2, 1.3), (-9.6, -.9, .9), (-4.0, -.8, .8), (10.6, -3.6, 1.0), (5.0, -5.4, .9)): rock(m, x, -z, max(-.8, height(x, z) - .3), s, r, mix(r.choice(CRAG), MOSS, .2))
    for x, z, a, n in ((-14.6, 2.0, .9, 16), (-7.6, -.6, .9, 16), (-2.2, -.9, .9, 16), (3.4, 4.0, .6, 10), (10.6, 1.2, .9, 16), (-10.6, -3.4, .8, 14), (-1.0, -3.2, .7, 12), (1.8, -4.4, .7, 12), (10.4, -9.4, .7, 14), (18.6, -10.6, .9, 16)): petals(m, (x, -z, height(x, z) + .25), (a, .55, .42), n, r, big=.16, pinks=PINKS)
    m.baked = True; return m


def crag(m, x, y, h, w, r, top=True):
    """A finger of rock that stands in the sea, its head green."""
    n = 9; lv = [(1.25, 0), (1.0, .18), (.84, .45), (.92, .66), (.80, .86), (.62, 1.0)]; k = [[r.uniform(.82, 1.14) for _ in range(n)] for _ in lv]; P = lambda i, l: (x + w * lv[l][0] * k[l][i % n] * math.cos(math.tau * i / n), y + w * lv[l][0] * k[l][i % n] * math.sin(math.tau * i / n), h * lv[l][1])
    for l in range(5):
        for i in range(n): c = mix(mul(CRAG[(i + l) % 3], .84 + .06 * l), MOSS, .1 + .5 * (l == 4) + .12 * (i % 3 == 0)); m.face([P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], Q4, "white", c)
    m.face([P(i, 5) for i in range(n)], [(.5, .5)] * n, "white", GRASS[1]); m.lathe((x, y, h - .1), [(w * .72, 0), (w * .66, .22), (w * .3, .42), (0, .46)], 9, "white", [GRASS[0], GRASS[1], GRASS[2], GRASS[2]])


def pine(m, x, y, z, s, lean, r):
    """A bent mountain pine with flat cushions of needles."""
    P = [(0, 0, 0), (.25 * lean, .02, .8), (.05 * lean, .05, 1.6), (.55 * lean, 0, 2.4)]; Q = [(x + s * a, y + s * b, z + s * c) for a, b, c in P]; [m.pole(a, b, s * (.17 - .03 * i), s * (.14 - .03 * i), tint=(.44, .30, .22), n=7, caps=False) for i, (a, b) in enumerate(zip(Q, Q[1:]))]
    for a, b, c, w in ((.55 * lean, 0, 2.55, .95), (-.75 * lean, .1, 1.9, .75), (1.15 * lean, -.1, 1.75, .70), (-.35 * lean, -.3, 1.35, .55)):
        c0 = (x + s * a, y + s * b, z + s * c); m.pole(Q[2], c0, s * .06, s * .04, tint=(.44, .30, .22), n=5, caps=False); n = 9; R = [w * r.uniform(.85, 1.12) for _ in range(n)]
        A = [(c0[0] + s * R[i] * math.cos(math.tau * i / n), c0[1] + s * R[i] * .8 * math.sin(math.tau * i / n), c0[2]) for i in range(n)]; B = [(c0[0] + s * R[i] * .55 * math.cos(math.tau * i / n), c0[1] + s * R[i] * .45 * math.sin(math.tau * i / n), c0[2] + s * .28) for i in range(n)]
        for i in range(n): j = (i + 1) % n; m.face([A[i], A[j], B[j], B[i]], Q4, "white", [(.14, .36, .24), (.14, .36, .24), (.30, .56, .32), (.30, .56, .32)]); m.face([A[j], A[i], (c0[0], c0[1], c0[2] - s * .10)], [(.5, .5)] * 3, "white", (.10, .26, .18))
        m.face(B, [(.5, .5)] * n, "white", (.38, .64, .36))


def cloud_spire():
    """Three fingers of rock in the sea, 7 to 11 m high, pines on them."""
    m = Model("cloud_spire"); r = random.Random(4); crag(m, 0, 0, 11, 2.3, r); crag(m, 3.6, -1.6, 7, 1.7, r); crag(m, -3.4, -.8, 8.2, 1.5, r); pine(m, .3, -.2, 11.1, 1.0, 1, r); pine(m, 3.7, -1.7, 7.1, .8, -1, r); petals(m, (-3.4, -1.2, 8.3), (.8, .6, .35), 14, r, big=.18, pinks=PINKS); petals(m, (-.8, -1.0, 11.2), (.8, .6, .35), 14, r, big=.18, pinks=PINKS); m.baked = True; return m


def cloud_pine(): m = Model("cloud_pine"); pine(m, 0, 0, 0, 1.3, 1, random.Random(8)); m.baked = True; return m


def redpost(m, x, y, z0, z1, w=.15): m.pole((x, y, z0), (x, y, z1), w, strip="white", tint=RED, n=8); [m.lathe((x, y, z), [(w * 1.25, 0), (w * 1.35, .08), (w * 1.25, .16)], 10, "white", GOLD) for z in (z0, z1 - .2, z0 + (z1 - z0) * .5)]


def cloud_station():
    """The cable station, 6.4 x 4.6 m, open to the right (+x) and to the front: a stone floor, red posts, a red wall behind with a golden window, a turquoise roof with golden edges, the great cable wheel under it, a pennant."""
    m = Model("cloud_station"); m.box((0, 0, .12), (7.0, 5.0, .30), "white", (.80, .77, .76), .06); m.box((3.9, 0, .10), (1.6, 3.4, .24), "wood", PLANK[0], .03, along="y"); [redpost(m, x, y, .26, 3.5) for x in (-2.9, 0, 2.9) for y in (-2.0, 2.0)]
    m.box((-1.4, 2.0, 1.85), (3.0, .16, 3.1), "white", mul(RED, 1.02)); m.box((-2.9, 0, 1.85), (.16, 4.0, 3.1), "white", mul(RED, .94)); A = arch(-1.4, 1.2, 1.1, 1.6, 7); m.face([(x, 1.90, z) for x, z in A][::-1], [(.5, .5)] * len(A), "white", (1, .82, .46)); [m.pole((x, 1.88, z), (u, 1.88, v), .07, strip="white", tint=GOLD, n=6, caps=False) for (x, z), (u, v) in zip(A, A[1:] + A[:1])]; m.box((-1.4, 1.88, 1.9), (.05, .05, 1.5), "white", GOLD)
    for y in (-2.0, 2.0): m.box((0, y, 3.42), (6.2, .20, .22), "white", GOLD, .03); [m.pole((x, y, 2.9), (x + s * .55, y, 3.35), .06, strip="white", tint=GOLD, n=6) for x, s in ((-2.9, 1), (0, 1), (0, -1), (2.9, -1))]
    m.gable(0, 0, 7.6, 6.0, 3.5, 5.2, "white", (.10, .56, .56), .14, sag=.10, segs=3); [m.pole((-3.7 + .62 * k, s * 3.0, 3.56), (-3.7 + .62 * k, 0, 5.28), .035, strip="white", tint=(.16, .66, .64), n=5, caps=False) for k in range(13) for s in (-1, 1)]; [m.pole((s * 3.8, y0, 3.5), (s * 3.8, 0, 5.24), .09, strip="white", tint=GOLD, n=7) for s in (-1, 1) for y0 in (-3.0, 3.0)]; m.pole((-3.9, 0, 5.28), (3.9, 0, 5.28), .11, strip="white", tint=GOLD, n=8); [m.lathe((s * 3.9, 0, 5.25), [(.12, 0), (.16, .12), (.08, .24), (0, .5)], 9, "white", GOLD) for s in (-1, 1)]
    m.push((0, 0, 3.0)); m.lathe((0, 0, -.12), [(.20, 0), (1.15, 0), (1.15, .06), (1.02, .10), (1.02, .16), (1.15, .20), (1.15, .26), (.20, .26)], 26, "white", BRASS); [m.pole((.1 * math.cos(a), .1 * math.sin(a), .16), (1.05 * math.cos(a), 1.05 * math.sin(a), .16), .05, strip="white", tint=GOLD, n=5) for a in [math.tau * k / 6 for k in range(6)]]; m.pole((0, 0, 0), (0, 0, .9), .12, strip="white", tint=(.42, .40, .44), n=8); m.pop()
    m.pole((-3.5, -2.3, .2), (-3.5, -2.3, 6.4), .06, strip="white", tint=GOLD, n=7); both(m, [(-3.5, -2.3, 6.3), (-3.5, -2.3, 5.2), (-5.4, -2.5, 5.9)], "white", RED_L)
    for y in (-2.0,): [m.pole((x, y, .95), (x + 1.4, y, .95), .045, strip="white", tint=GOLD, n=6) for x in (-2.7, -1.4)]; [m.pole((x, y, .28), (x, y, .95), .035, strip="white", tint=GOLD, n=5) for x in (-2.4, -1.9, -1.4, -.9, -.4)]
    lamp(m, 1.5, -1.9, 3.35, 1.6, .25); lamp(m, 1.5, 1.9, 3.35, 1.6, .25); m.baked = True; return m


def lotus(m, x, y, z, s, tint=GOLD):
    for k, a in enumerate((-1.1, 1.1, -.55, .55, 0)): u, n = (math.sin(a), math.cos(a)), (math.cos(a), -math.sin(a)); P = lambda f, w: (x + s * (u[0] * f + n[0] * w), y - .004 * k, z + s * (u[1] * f + n[1] * w)); m.face([P(0, 0), P(.5, .16), P(1, 0), P(.5, -.16)], Q4, "white", mul(tint, .9 + .05 * k)); m.face([P(0, 0), P(.5, .16), P(1, 0), P(.5, -.16)][::-1], Q4, "white", mul(tint, .9 + .05 * k))


def cloud_gondola():
    """The cable car, red and golden, eight sided, 2.6 m wide; the origin on the cable, its floor 4.0 m below; open windows from 2.95 to 1.55 below."""
    m = Model("cloud_gondola"); n = 8; P = lambda i, q, z: (q * math.cos(math.tau * (i + .5) / n), q * math.sin(math.tau * (i + .5) / n), z); S = lambda a, b, c: [m.face([P(i, a[0], a[1]), P(i + 1, a[0], a[1]), P(i + 1, b[0], b[1]), P(i, b[0], b[1])], Q4, "white", mul(c, .94 + .10 * (i % 2))) for i in range(n)]
    S((.62, -4.25), (1.12, -3.95), mul(RED, .9)); S((1.12, -3.95), (1.34, -2.95), RED_L); [m.face([P(i + 1, 1.30, -2.95), P(i, 1.30, -2.95), P(i, 1.08, -3.95), P(i + 1, 1.08, -3.95)], Q4, "white", mul(RED, .7)) for i in range(n)]; m.face([P(i, 1.10, -3.98) for i in range(n)], [(.5, .5)] * n, "wood", OAK); m.face([P(i, .62, -4.25) for i in range(n)][::-1], [(.5, .5)] * n, "white", mul(RED, .6))
    S((1.40, -1.52), (1.20, -1.10), RED_L); S((1.20, -1.10), (.40, -.80), mul(RED, 1.08)); m.face([P(i, 1.38, -1.52) for i in range(n)][::-1], [(.5, .5)] * n, "white", (.98, .84, .62)); m.face([P(i, .40, -.80) for i in range(n)], [(.5, .5)] * n, "white", GOLD)
    for i in range(n):
        m.pole(P(i, 1.34, -2.95), P(i, 1.36, -1.52), .055, strip="white", tint=GOLD, n=6, caps=False); m.pole(P(i, 1.12, -3.95), P(i, 1.34, -2.95), .045, strip="white", tint=GOLD, n=6, caps=False)
        for q, z, w in ((1.36, -2.95, .07), (1.40, -1.52, .065), (1.13, -3.95, .055), (1.20, -1.10, .05)): m.pole(P(i, q, z), P(i + 1, q, z), w, strip="white", tint=GOLD, n=6, caps=False)
    for i in range(n): a = math.tau * (i + 1) / n; m.push((1.19 * math.cos(a), 1.19 * math.sin(a), -3.72), rot=a + math.pi / 2); lotus(m, 0, -.03, 0, .42); m.pop()
    m.pole((0, 0, -.82), (0, 0, -.22), .13, strip="white", tint=GOLD, n=9); m.box((0, 0, -.12), (1.1, .16, .22), "white", BRASS, .04)
    for s in (-1, 1): m.push((s * .40, .10, .02), rx=math.pi / 2); m.lathe((0, 0, 0), [(.05, 0), (.22, 0), (.22, .05), (.17, .08), (.17, .12), (.22, .15), (.22, .20), (.05, .20)], 16, "white", GOLD); m.pop()
    m.baked = True; return m


def cloud_inside():
    """Inside the cable car, seen from its open back (y -): a floor 5.4 x 3 m, red leather seats at both sides, a red wall with a golden sill .95 high, over it high windows between golden posts, a red ceiling with a lamp."""
    m = Model("cloud_inside"); W, D = 2.9, 1.5; m.box((0, 0, -.06), (2 * W, 2 * D, .12), "wood", OAK, .01, along="x"); m.box((0, D, .46), (2 * W, .14, .94), "white", RED); [m.box((s * W, 0, .46), (.14, 2 * D, .94), "white", mul(RED, .92)) for s in (-1, 1)]
    m.box((0, D - .05, .96), (2 * W + .1, .34, .10), "white", GOLD, .03); [m.box((s * (W - .05), 0, .96), (.30, 2 * D, .10), "white", GOLD, .03) for s in (-1, 1)]; [lotus(m, x, D - .09, .28, .46) for x in (-1.45, 0, 1.45)]
    for x in (-W, -1.0, 1.0, W): m.pole((x, D, .95), (x * .96, D - .06, 3.0), .085, strip="white", tint=GOLD, n=8); m.pole((x * .96, D - .06, 3.0), (x * .80, D - .7, 3.45), .08, strip="white", tint=GOLD, n=8)
    for s in (-1, 1): m.pole((s * W, -D, .95), (s * W * .96, -D, 3.0), .085, strip="white", tint=GOLD, n=8); m.pole((s * W * .96, -D, 3.0), (s * W * .96, D, 3.0), .09, strip="white", tint=GOLD, n=8); m.face([(s * W * .97, D, 3.0), (s * W * .8, D - .7, 3.5), (s * W * .8, -D, 3.5), (s * W * .97, -D, 3.0)][::s], Q4, "white", RED)
    m.pole((-W, D - .05, 3.0), (W, D - .05, 3.0), .10, strip="white", tint=GOLD, n=8); m.face([(-W, D - .04, 3.0), (W, D - .04, 3.0), (W * .8, D - .7, 3.5), (-W * .8, D - .7, 3.5)][::1], Q4, "white", RED_L); m.face([(-W * .8, D - .7, 3.5), (W * .8, D - .7, 3.5), (W * .8, -D, 3.5), (-W * .8, -D, 3.5)], Q4, "white", mul(RED, .86))
    for s in (-1, 1): m.box((s * 2.45, .2, .36), (.72, 2.1, .24), "white", RED_L, .08); m.box((s * 2.74, .2, .72), (.18, 2.1, .62), "white", RED_L, .08); [m.box((s * 2.45, y, .12), (.6, .10, .24), "white", GOLD) for y in (-.7, 1.1)]
    lamp(m, 0, .3, 3.5, 1.5, .2); m.baked = True; return m


def cloud_lift():
    """The passengers' lift, 1.9 x 1.7 m, 3.1 m high; the origin on its floor in the middle: a floor of boards, golden corner posts, a low wall of wood on three sides, a small turquoise roof with a lamp under it; the front is closed by cloud_gate."""
    m = Model("cloud_lift"); m.box((0, 0, -.06), (1.95, 1.75, .14), "wood", OAK, .02, along="x"); m.box((0, 0, -.16), (2.05, 1.85, .10), "white", BRASS, .02)
    for sx in (-1, 1):
        for sy in (-1, 1): m.pole((sx * .92, sy * .82, 0), (sx * .92, sy * .82, 2.5), .065, strip="white", tint=GOLD, n=8); m.lathe((sx * .92, sy * .82, 2.4), [(.09, 0), (.11, .06), (.08, .14)], 8, "white", GOLD)
        m.box((sx * .92, 0, .46), (.06, 1.6, .84), "wood", OAK, .01); m.pole((sx * .92, -.82, .92), (sx * .92, .82, .92), .055, strip="white", tint=GOLD, n=7)
    m.box((0, .82, .46), (1.8, .06, .84), "wood", OAK, .01); m.pole((-.92, .82, .92), (.92, .82, .92), .055, strip="white", tint=GOLD, n=7); m.hip(0, 0, 2.4, 2.2, 2.5, 3.05, .5, "white", (.10, .56, .56), .10, ridge_tint=GOLD); [m.pole(a, b, .055, strip="white", tint=GOLD, n=6) for a, b in (((-1.2, -1.1, 2.5), (1.2, -1.1, 2.5)), ((-1.2, 1.1, 2.5), (1.2, 1.1, 2.5)), ((-1.2, -1.1, 2.5), (-1.2, 1.1, 2.5)), ((1.2, -1.1, 2.5), (1.2, 1.1, 2.5)))]
    m.pole((0, 0, 3.0), (0, 0, 3.4), .07, strip="white", tint=GOLD, n=7); lamp(m, 0, 0, 2.6, 1.1, .1); m.baked = True; return m


def cloud_gate():
    """The gate of the lift, 1.8 m wide, .9 high, in the plane of y; its left end at the origin (it slides to the left)."""
    m = Model("cloud_gate"); m.box((.9, 0, .50), (1.74, .04, .70), "wood", mul(OAK, 1.1), .01); [m.pole((0.04, 0, z), (1.76, 0, z), .045, strip="white", tint=GOLD, n=6) for z in (.10, .90)]; [m.pole((x, 0, .08), (x, 0, .92), .045, strip="white", tint=GOLD, n=6) for x in (.04, .9, 1.76)]; [m.pole((a, -.03, .14), (b, -.03, .86), .022, strip="white", tint=GOLD, n=5) for a, b in ((.08, .86), (.86, .08), (.94, 1.72), (1.72, .94))]; m.baked = True; return m


def cloud_rails():
    """The guide of the lift: two rails 11.4 m high at x -1.2 and 1.2 behind it (y .95), rungs between them, on top a beam with the wheel for the rope (axle at (0, .3, 11.3))."""
    m = Model("cloud_rails"); [(m.box((s * 1.2, .95, 5.6), (.20, .22, 11.6), "wood", OAK_D, .02), m.box((s * 1.10, .84, 5.6), (.06, .06, 11.4), "white", BRASS)) for s in (-1, 1)]; [m.box((0, 1.0, .9 + 1.7 * k), (2.4, .10, .16), "wood", OAK, .02) for k in range(6)]; [m.pole((-1.2, 1.02, .9 + 1.7 * k), (1.2, 1.02, 2.6 + 1.7 * k), .05, tint=OAK, n=5) for k in range(5)]
    m.box((0, .62, 11.36), (2.8, .9, .22), "wood", OAK_D, .03); [m.box((s * .22, .3, 11.3), (.08, .5, .60), "white", BRASS, .02) for s in (-1, 1)]; m.push((-.13, .3, 11.3), ry=math.pi / 2); m.lathe((0, 0, 0), [(.05, 0), (.36, 0), (.36, .06), (.28, .10), (.28, .16), (.36, .20), (.36, .26), (.05, .26)], 20, "white", GOLD); m.pop(); m.baked = True; return m


def cloud_hoist():
    """The crane of the lift station: a mast 6.2 m high with an arm to the front (y -), braces, a golden cap; the pulley hangs at (0, -1.5, 5.75) (wood_wheel, axle along x there)."""
    m = Model("cloud_hoist"); m.box((0, .2, .2), (1.6, 1.8, .4), "white", (.74, .72, .72), .06); m.box((0, 0, 3.2), (.34, .34, 6.0), "wood", OAK, .03); m.box((0, -.7, 6.2), (.30, 2.6, .30), "wood", OAK_D, .03, along="y"); m.pole((0, 0, 4.6), (0, -1.1, 6.05), .10, tint=OAK, n=7); [m.pole((s * .7, .4, .4), (0, .06, 2.6), .09, tint=OAK, n=7) for s in (-1, 1)]; [m.box((0, 0, z), (.42, .42, .14), "white", BRASS, .02) for z in (.6, 3.2, 5.9)]
    [m.box((s * .20, -1.5, 5.9), (.07, .30, .70), "white", BRASS, .02) for s in (-1, 1)]; m.lathe((0, 0, 6.35), [(.16, 0), (.18, .10), (.08, .20), (0, .42)], 9, "white", GOLD); lamp(m, 0, -.35, 6.05, 1.3, .3); m.baked = True; return m


def cloud_crate():
    """The wooden crate on its four ropes; the origin where they meet, its floor 1.9 m below."""
    m = Model("cloud_crate"); m.box((0, 0, -1.40), (1.0, 1.0, .92), "wood", mul(OAK, 1.12), .02); [m.box((x, y, -1.40), (.12, .12, .98), "wood", OAK_D, .01) for x in (-.48, .48) for y in (-.48, .48)]; [m.box((0, s * .51, z), (1.0, .05, .12), "wood", OAK_D, .01) for s in (-1, 1) for z in (-1.80, -1.0)]; [m.pole((-.42, s * .52, -1.76), (.42, s * .52, -1.04), .045, tint=OAK_D, n=5) for s in (-1, 1)]; [m.pole((x, y, -.94), (0, 0, 0), .028, strip="white", tint=ROPE, n=5) for x in (-.44, .44) for y in (-.44, .44)]
    [m.box((x, y, z), (.16, .16, .10), "white", BRASS, .01) for x in (-.48, .48) for y in (-.48, .48) for z in (-1.84, -.94)]; m.lathe((0, 0, -.06), [(.05, 0), (.08, .05), (.05, .12)], 8, "white", BRASS); m.baked = True; return m


def cloud_drum():
    """The winding drum on the axle of the wheel (along y, from 0 to -1.1), rope wound round it, golden rims."""
    m = Model("cloud_drum"); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(.12, 0), (.62, 0), (.62, .08), (.42, .10), (.42, .90), (.62, .92), (.62, 1.0), (.12, 1.0), (.12, 1.15), (0, 1.15)], 20, "white", [GOLD, GOLD, GOLD, OAK, OAK, GOLD, GOLD, GOLD, GOLD, GOLD]); [m.lathe((0, 0, .16 + .11 * k), [(.42, 0), (.48, .03), (.48, .07), (.42, .10)], 16, "white", ROPE if k % 2 else ROPE_D) for k in range(6)]; m.pop(); m.baked = True; return m


def rose(m, c, r, y=0.0, tint=GOLD, mid=(1, .95, .74)):
    """A compass star of eight points in the plane of y, long and short in turn, each half light and half dark."""
    for k in range(8):
        a = math.pi / 2 + math.tau * k / 8; q = r if k % 2 == 0 else r * .62; P = lambda t, f: (c[0] + f * math.cos(t), y - (.012 if k % 2 == 0 else .004), c[1] + f * math.sin(t)); b = math.tau / 16
        for s, f in ((1, 1.08), (-1, .74)): pts = [P(a, 0), P(a + s * b, r * .26), P(a, q)]; m.face(pts if s < 0 else pts[::-1], [(.5, .5)] * 3, "white", mul(tint, f))
    n = 12; m.face([(c[0] + r * .11 * math.cos(math.tau * i / n), y - .02, c[1] + r * .11 * math.sin(math.tau * i / n)) for i in range(n)], [(.5, .5)] * n, "white", mid)


def plate(m, c, r0, r1, y0, y1, tint, n=40):
    """A flat ring (r0 0: a disc) that looks to -y, from y1 (back) to y0 (front)."""
    P = lambda i, q, y: (c[0] + q * math.cos(math.tau * i / n), y, c[1] + q * math.sin(math.tau * i / n))
    for i in range(n):
        m.face([P(i, r0, y0), P(i, r1, y0), P(i + 1, r1, y0), P(i + 1, r0, y0)] if r0 else [P(i + 1, r1, y0), P(i, r1, y0), (c[0], y0, c[1])][::-1], Q4 if r0 else [(.5, .5)] * 3, "white", tint); m.face([P(i, r1, y0), P(i + 1, r1, y0), P(i + 1, r1, y1), P(i, r1, y1)][::1], Q4, "white", mul(tint, .82))
        if r0: m.face([P(i + 1, r0, y0), P(i, r0, y0), P(i, r0, y1), P(i + 1, r0, y1)], Q4, "white", mul(tint, .7))


def cloud_sign():
    """The brass guide post beside the dock, 2.5 m high: a wooden post with golden bands, on it a round plate with the compass star of the blue book over a mountain, an arm with a lantern; cloud_arrow turns on its top at (0, 0, 2.72)."""
    m = Model("cloud_sign"); m.box((0, 0, .14), (.7, .7, .28), "white", (.74, .72, .74), .06); m.pole((0, 0, .2), (0, 0, 2.6), .15, .13, tint=OAK, n=9); [m.lathe((0, 0, z), [(.18, 0), (.20, .08), (.18, .16)], 12, "white", GOLD) for z in (.28, .8, 2.42)]; plate(m, (0, 1.72), 0, .60, -.20, -.06, OAK_D, 30); plate(m, (0, 1.72), .56, .70, -.26, -.06, GOLD, 30); rose(m, (0, 1.72), .52, -.215)
    m.pole((0, 0, 2.3), (.85, 0, 2.5), .05, strip="white", tint=GOLD, n=6); lamp(m, .82, 0, 2.5, 1.2, .15); m.lathe((0, 0, 2.58), [(.13, 0), (.10, .08), (.05, .12), (.04, .20)], 9, "white", GOLD); m.baked = True; return m


def cloud_arrow():
    """The arrow that turns on the guide post, 1.7 m long, pointing to +x, its pivot at the origin."""
    m = Model("cloud_arrow"); m.box((-.05, 0, .06), (1.2, .08, .12), "white", GOLD, .02); both(m, [(.50, -.05, -.18), (1.0, -.05, .06), (.50, -.05, .30)], "white", RED_L, GOLD); both(m, [(.50, .05, -.18), (1.0, .05, .06), (.50, .05, .30)][::-1], "white", RED_L, GOLD); [m.face([(a[0], -.05, a[1]), (b[0], -.05, b[1]), (b[0], .05, b[1]), (a[0], .05, a[1])], Q4, "white", GOLD) for a, b in (((.5, -.18), (1.0, .06)), ((1.0, .06), (.5, .30)), ((.5, .30), (.5, -.18)))]; both(m, [(-.90, 0, -.16), (-.56, 0, -.02), (-.56, 0, .14), (-.90, 0, .28), (-.74, 0, .06)], "white", GOLD); m.lathe((0, 0, -.06), [(.10, 0), (.12, .10), (.08, .24), (0, .32)], 10, "white", GOLD); m.baked = True; return m


def cloud_panel():
    """The control desk of the cable car, 2.2 m wide: dark wood in a golden frame, a sloping face with a round place for the star (its middle at (.35, -.52, 1.12)) and a small handwheel at the left, a golden ball on top."""
    m = Model("cloud_panel"); m.box((0, 0, .45), (2.2, .9, .9), "wood", OAK_D, .04); m.push((0, -.10, 1.15), rx=-.42); m.box((0, 0, 0), (2.3, .16, 1.10), "wood", mul(OAK_D, .9), .03); [m.box((x, -.06, 0), (.10, .12, 1.14), "white", GOLD, .02) for x in (-1.12, 1.12)]; [m.box((0, -.06, z), (2.3, .12, .10), "white", GOLD, .02) for z in (-.54, .54)]; plate(m, (.45, 0), 0, .42, -.10, -.06, IVORY, 26); plate(m, (.45, 0), .40, .48, -.13, -.06, GOLD, 26); rose(m, (.45, 0), .38, -.105); plate(m, (-.55, 0), .24, .32, -.24, -.18, GOLD, 22); [m.pole((-.55, -.20, 0), (-.55 + .28 * math.cos(math.tau * k / 6), -.20, .28 * math.sin(math.tau * k / 6)), .025, strip="white", tint=GOLD, n=5) for k in range(6)]; m.pop()
    m.lathe((0, .10, 1.60), [(.14, 0), (.16, .06), (.10, .10), (.17, .22), (.12, .36), (0, .40)], 12, "white", GOLD); [m.box((x, 0, .06), (.2, 1.0, .12), "white", GOLD, .02) for x in (-1.0, 1.0)]; m.baked = True; return m


def cloud_hall():
    """The hall of the compass on the summit: a round floor of marble 9.6 m across with steps to the front, eight white columns with golden bands, arches, a red dome with golden ribs, 8.4 m high; a low rail at the back; open to the front."""
    m = Model("cloud_hall"); m.lathe((0, 0, -1.0), [(5.1, 0), (5.1, .82), (4.8, .84), (4.8, 1.0), (0, 1.0)], 32, "white", [mul(MARBLE, .82), MARBLE, GOLD, MARBLE, MARBLE]); star_ = [(4.0, .004), (4.2, .004)]; [m.lathe((0, 0, .006), [(q, 0), (q + .12, .002)], 40, "white", c) for q, c in ((4.0, GOLD), (2.6, (.36, .56, .74)), (2.9, GOLD))]
    [m.box((0, -5.0 - .42 * k, -.20 - .22 * k), (3.6 + .3 * k, .9, .24), "white", mul(MARBLE, .97 - .04 * k), .02) for k in range(4)]
    n = 8; A = [math.radians(-90 + 22.5 + 45 * k) for k in range(n)]; C = [(4.1 * math.cos(a), 4.1 * math.sin(a)) for a in A]
    for x, y in C: m.lathe((x, y, 0), [(.42, 0), (.42, .22), (.30, .30), (.27, 1.9), (.25, 3.7), (.38, 3.86), (.40, 4.05)], 12, "white", [MARBLE, MARBLE, IVORY, IVORY, IVORY, GOLD, GOLD]); [m.lathe((x, y, z), [(.31, 0), (.33, .06), (.31, .12)], 12, "white", GOLD) for z in (.32, 3.4)]
    for k in range(n):
        a, b = C[k], C[(k + 1) % n]; N = 8; pts = [(f, 3.7 + .72 * math.sin(math.pi * f)) for f in [i / N for i in range(N + 1)]]
        for (f, z), (g, v) in zip(pts, pts[1:]): P = lambda t, h: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, h); both(m, [P(f, z), P(g, v), P(g, 4.62), P(f, 4.62)], "white", IVORY, mul(IVORY, .86)); m.pole(P(f, z), P(g, v), .05, strip="white", tint=GOLD, n=5, caps=False)
        if k not in (7, 0) and k != n - 1: [m.pole((a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, 0), (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, .78), .07, .05, strip="white", tint=IVORY, n=6) for f in (.2, .35, .5, .65, .8)]; m.box(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, .84), (math.dist(a, b) - .5, .20, .12), "white", MARBLE, .02, rot=math.atan2(b[1] - a[1], b[0] - a[0]))
    m.lathe((0, 0, 4.6), [(4.6, 0), (4.7, .14), (4.5, .28), (4.25, .30)], 32, "white", [GOLD, GOLD, IVORY, IVORY]); D = [(4.2, 0), (4.05, .7), (3.5, 1.5), (2.5, 2.25), (1.2, 2.72), (.3, 2.86)]; m.lathe((0, 0, 4.88), D, 24, "white", [mul(RED, .92), RED, RED, RED_L, RED_L, RED_L]); m.face([(4.1 * math.cos(math.tau * i / 24), 4.1 * math.sin(math.tau * i / 24), 4.75) for i in range(24)][::-1], [(.5, .5)] * 24, "white", (.96, .86, .70))
    for k in range(8): a = math.tau * k / 8; [m.pole((q * 1.01 * math.cos(a), q * 1.01 * math.sin(a), 4.9 + z), (u * 1.01 * math.cos(a), u * 1.01 * math.sin(a), 4.9 + v), .07, strip="white", tint=GOLD, n=5, caps=False) for (q, z), (u, v) in zip(D, D[1:])]
    m.lathe((0, 0, 7.7), [(.42, 0), (.46, .12), (.20, .26), (.30, .50), (.10, .80), (0, 1.2)], 12, "white", GOLD); [lamp(m, 3.5 * math.cos(math.radians(a)), 3.5 * math.sin(math.radians(a)), 4.7, 1.6, .7) for a in (200, 340)]
    r = random.Random(2); [petals(m, (5.0 * math.cos(math.radians(a)), 5.0 * math.sin(math.radians(a)), -.5), (.9, .6, .6), 16, r, big=.16, pinks=PINKS) for a in (205, 335, 160, 20)]; m.baked = True; return m


def cloud_stand():
    """The stand of the great compass: a round golden foot, two arms that hold the dial's axle at (0, 0, 2.05); with a small door in the foot to the front."""
    m = Model("cloud_stand"); m.lathe((0, 0, 0), [(1.7, 0), (1.7, .22), (1.5, .28), (1.3, .60), (1.35, .70), (0, .72)], 28, "white", [MARBLE, MARBLE, GOLD, GOLD, GOLD, BRASS]); [(m.pole((s * 1.0, .1, .66), (s * 1.95, .1, 1.45), .17, strip="white", tint=GOLD, n=8), m.pole((s * 1.95, .1, 1.40), (s * 1.95, .1, 2.1), .17, strip="white", tint=GOLD, n=8), m.push((s * 1.78, 0, 2.05), ry=s * math.pi / 2), m.lathe((0, 0, 0), [(.30, 0), (.34, .10), (.30, .40), (.16, .46), (0, .48)], 14, "white", GOLD), m.pop()) for s in (-1, 1)]
    m.box((0, -1.44, .38), (.66, .14, .36), "white", mul(GOLD, .82), .02); lotus(m, 0, -1.53, .28, .22, (1, .92, .6)); m.baked = True; return m


def cloud_dial():
    """The face of the great compass, looking to -y, its middle at the origin: cream with fine marks, in a deep golden rim 1.78 m in radius; the north mark at the top a red triangle."""
    m = Model("cloud_dial"); plate(m, (0, 0), 0, 1.62, .06, .18, IVORY, 44); plate(m, (0, 0), 1.60, 1.80, -.10, .20, GOLD, 44); plate(m, (0, 0), 0, 1.78, .20, .24, GOLD, 30)
    for k in range(48): a = math.tau * k / 48; q = 1.70; s = .05 if k % 4 == 0 else .025; m.push((q * math.cos(a), -.105, q * math.sin(a)), ry=-a); m.box((0, 0, 0), (s * 2.4, .02, s), "white", OAK_D, 0); m.pop()
    m.face([(-.09, -.115, 1.72), (0, -.115, 1.56), (.09, -.115, 1.72)][::-1], [(.5, .5)] * 3, "white", RED); m.baked = True; return m


def ornament(name, r0, r1, kind, tint):
    """One turning ring of the compass (looks to -y): eight motifs in it, one of them (at the top when it stands right) a golden sun on blue."""
    m = Model(name); plate(m, (0, 0), r0, r1, 0, .05, tint, 40); q = (r0 + r1) / 2; w = (r1 - r0) / 2; [plate(m, (0, 0), a, a + .03, -.02, .02, GOLD, 40) for a in (r0, r1 - .03)]
    for k in range(8):
        a = math.pi / 2 + math.tau * k / 8; c = (q * math.cos(a), q * math.sin(a)); P = lambda t, f: (c[0] + f * math.cos(t), -.012, c[1] + f * math.sin(t))
        if k == 0: plate(m, c, 0, w * .92, -.015, .02, (.14, .40, .70), 18); star(m, (c[0], -.025, c[1]), (1, 0, 0), (0, 0, 1), w * .80, (1, .84, .32), (1, .97, .80), 8)
        elif kind == "leaf": [m.face([P(a, -w * .6), P(a + s * 1.2, w * .42), P(a, w * .72)][::-s], [(.5, .5)] * 3, "white", mul(GOLD, f)) for s, f in ((1, 1.0), (-1, .8))]
        elif kind == "drop": plate(m, c, 0, w * .42, -.012, .02, mul(GOLD, .9), 12); plate(m, c, 0, w * .20, -.018, .02, IVORY, 10)
        else: m.face([P(a + math.tau * i / 4, w * (.7 if i % 2 == 0 else .42)) for i in range(4)], Q4, "white", GOLD)
    m.baked = True; return m


def cloud_ring_a(): return ornament("cloud_ring_a", 1.16, 1.58, "leaf", (.30, .56, .66))
def cloud_ring_b(): return ornament("cloud_ring_b", .78, 1.14, "drop", (.80, .46, .36))
def cloud_ring_c(): return ornament("cloud_ring_c", .44, .76, "dia", (.36, .52, .44))


def cloud_needle():
    """The needle of the compass, its pivot at the origin, 1.36 m to its red point (up: north), the other end golden."""
    m = Model("cloud_needle")
    for s, c in ((1, RED_L), (-1, GOLD)):
        for k, f in ((1, 1.0), (-1, .78)): both(m, [(0, -.07, 0), (k * .13, -.02, 0), (0, -.02, s * 1.36)], "white", mul(c, f), mul(c, f))
    m.push((0, -.04, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(.15, 0), (.15, .05), (.09, .10), (0, .12)], 16, "white", GOLD); m.pop(); m.baked = True; return m


def cloud_marker():
    """The mark of the way one wants to go, on the rim (at the top of a circle of 1.78 round the origin): a blue stone in a golden arrow that looks outward."""
    m = Model("cloud_marker"); m.face([(-.20, -.14, 1.66), (0, -.14, 2.12), (.20, -.14, 1.66)][::-1], [(.5, .5)] * 3, "white", GOLD); m.face([(-.20, -.02, 1.66), (0, -.02, 2.12), (.20, -.02, 1.66)], [(.5, .5)] * 3, "white", mul(GOLD, .7)); plate(m, (0, 1.80), 0, .10, -.18, -.12, (.22, .74, 1.0), 14); m.baked = True; return m


def cloud_book():
    """The reading stand on the summit: a white column with a sloping golden top (1.05 m high) for the blue book."""
    m = Model("cloud_book"); m.lathe((0, 0, 0), [(.40, 0), (.40, .12), (.20, .20), (.16, .7), (.26, .86)], 14, "white", [MARBLE, MARBLE, IVORY, IVORY, GOLD]); m.push((0, 0, 1.0), rx=.42); m.box((0, 0, 0), (1.2, .85, .08), "white", GOLD, .03); m.box((0, -.40, .07), (1.2, .06, .08), "white", GOLD, .02); m.pop(); m.baked = True; return m


def cloud_axle():
    """What bears the great wheel: two frames of beams before and behind it (y -.85 and .85), the axle at (0, 0, 2.6), a trough of stone under it."""
    m = Model("cloud_axle")
    for y in (-.85, .85): [m.pole((s * 1.5, y, -.3), (s * .12, y, 2.7), .13, tint=OAK, n=7) for s in (-1, 1)]; m.box((0, y, .9), (2.2, .16, .18), "wood", OAK_D, .02); m.box((0, y, 2.6), (.50, .26, .50), "wood", OAK_D, .04); m.box((0, y, 2.6), (.30, .30, .30), "white", BRASS, .03)
    [m.box((0, y, .05), (4.6, .3, .5), "white", MARBLE if y > 0 else (.84, .82, .84), .06) for y in (-1.3, 1.3)]; m.face([(-2.3, -1.2, .16), (2.3, -1.2, .16), (2.3, 1.2, .16), (-2.3, 1.2, .16)], Q4, "white", [(.36, .80, .90), (.52, .90, .96), (.36, .80, .90), (.52, .90, .96)]); m.baked = True; return m


def cloud_mast():
    """The mast of the cable way on the summit, red and golden, 4.6 m high, the cable over its wheels at (0, 0, 4.6)."""
    m = Model("cloud_mast"); m.box((0, 0, .15), (1.7, 1.5, .5), "white", MARBLE, .05); [m.pole((sx * .6, sy * .5, .3), (sx * .26, sy * .22, 4.2), .09, strip="white", tint=RED, n=6) for sx in (-1, 1) for sy in (-1, 1)]
    for k in range(4): z0, z1 = .5 + .95 * k, 1.45 + .95 * k; w = lambda z: .6 - .34 * (z - .3) / 3.9; [m.pole((-w(z0), sy * w(z0) * .84, z0), (w(z1), sy * w(z1) * .84, z1), .045, strip="white", tint=RED_L, n=5) for sy in (-1, 1)]; [m.pole((-w(z1), sy * w(z1) * .84, z1), (w(z1), sy * w(z1) * .84, z1), .05, strip="white", tint=GOLD, n=5) for sy in (-1, 1)]
    m.box((0, 0, 4.28), (1.5, .5, .18), "white", GOLD, .03)
    for s in (-1, 1): m.push((s * .5, .10, 4.44), rx=math.pi / 2); m.lathe((0, 0, 0), [(.05, 0), (.20, 0), (.20, .05), (.15, .08), (.15, .12), (.20, .15), (.20, .20), (.05, .20)], 14, "white", BRASS); m.pop()
    m.baked = True; return m


def isle_rudder():
    """The seventh part of the great bridge: a small golden wheel that shows the way, eight round handles, a cream face with a compass star and a red needle; 1.5 m high, flat to the front (-y)."""
    m = Model("isle_rudder"); c = .74; plate(m, (0, c), .42, .56, -.09, .09, GOLD, 32); plate(m, (0, c), 0, .43, -.03, .05, IVORY, 32); rose(m, (0, c), .38, -.035, mul(GOLD, .92)); [m.face(p, [(.5, .5)] * 3, "white", t) for p, t in (([(0, -.085, c), (.07, -.06, c), (.20, -.06, c + .34)], RED_L), ([(-.05, -.06, c + .05), (0, -.085, c), (.20, -.06, c + .34)][::1], mul(RED_L, .8)))]
    for k in range(8): a = math.tau * k / 8; m.pole((.55 * math.cos(a), 0, c + .55 * math.sin(a)), (.66 * math.cos(a), 0, c + .66 * math.sin(a)), .05, strip="white", tint=GOLD, n=7); m.push((.70 * math.cos(a), 0, c + .70 * math.sin(a))); m.lathe((0, 0, -.075), [(0, 0), (.055, .02), (.08, .075), (.055, .13), (0, .15)], 10, "white", (1, .88, .46)); m.pop()
    plate(m, (0, c), 0, .06, -.10, -.03, GOLD, 12); m.baked = True; return m
