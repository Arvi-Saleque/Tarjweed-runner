"""Stage 3, the third island: the valley of a thousand falls (no real place): a dry garden, a mill whose great wheel stands still, a wooden flume, a cave behind a fall, a
water gate high up; and the inside of the cave. Pictures to aim at: art_source/plans/stage3/concept/07 to 09. Here x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS
from coral import rock, tie, seg, inside, ROCK, ROPE, ROPE_D, PLANK, REDROOF, BEACH, BEACH_D
from bamboo import GRASS, EARTH, MOSS, ease, line

ALL = ["vale_land", "vale_mill", "vale_scoop", "vale_rim", "vale_flume", "vale_cave", "vale_curtain", "vale_gate", "vale_door", "vale_ctrl", "vale_spoke", "vale_bed", "vale_run", "vale_dry", "vale_green", "vale_stone",
    "vale_tunnel", "vale_arches", "vale_landing", "vale_pots", "vale_trough", "isle_wheel3", "vale_bed0", "vale_rill", "vale_steps"]
STONE = [(.66, .66, .68), (.58, .59, .62), (.72, .72, .72)]; SOIL = (.72, .54, .34); BRASS = (.86, .62, .26); WATERS = [(.36, .80, .90), (.52, .90, .96)]
SHORE = [(-15.5, 11), (-11, 11.6), (-5, 11.2), (1, 11.0), (4.2, 8.6), (6.0, 6.6), (11, 6.2), (15, 3.6), (19, 1), (21, -6), (20, -15), (10, -19), (-6, -19), (-16, -15), (-18.6, -5), (-17.4, 3)]
POOL = [(5.4, 3.2), (8.6, 1.4), (12.6, 4.6)]                       # the pool before the cave, open to the sea at the right
WAY = [(-15.4, 9.0), (-11.4, 8.2), (-8.4, 6.4), (-8.0, 3.2), (-5.2, 1.6), (-1.2, .6), (2.4, 1.2), (4.2, .4), (5.2, -3.6), (6.0, -6.8), (8.2, -8.6)]
GARDEN = (-1.6, 5.6)                                                # its middle; 4.6 x 2.9
BED = [(-3.6, 1.4), (-2.6, 2.6), (-.7, 3.4), (-1.0, 4.9), (-3.0, 5.7), (-3.2, 6.9), (-1.2, 7.7), (.8, 7.6)]   # the irrigation channel, from the mill down and round the garden


def height(x, z):
    p = Vector((x, z)); S = [Vector(q) for q in SHORE]; d = min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, SHORE) else -1)
    h = -.02 - .55 * ease((1.2 - d) / 2.2) - max(0, -d - .8) * .42
    up = .32 * ease((-1.4 - z) / 1.8) * ease((-5.6 - x) / 1.8) + 5.0 * ease((-5.2 - z) / 2.4) * ease((x - 4.6) / 2.2) + 3.4 * ease((-8.0 - z) / 3.4) * ease((5.4 - x) / 2.4) + .55 * ease((-13 - x) / 1.6) * ease((z - 6.6) / 1.4)
    s = line(p, [Vector(q) for q in POOL]); h += up * ease(d / 1.8); g = (1.9 if x < 7 else 2.6)
    if s < g + 1.6 and h > -1.4: h -= (h + 1.4) * (1 - ease((s - g) / 1.6))
    q = math.hypot(x + 7.5, z + 1.9)
    if q < 3.0: h -= (h + .9) * (1 - ease((q - 1.9) / 1.0))                     # the pit under the great wheel
    if ((x - GARDEN[0]) / 4.8) ** 2 + ((z - GARDEN[1]) / 3.0) ** 2 < 1: h = max(h, .12)
    return h


def vale_land():
    """The valley, 44 x 32 m: green, a sandy way, the mill's terrace, the high bank of the lake at the right behind, a pool before the cave; the garden's soil is dry earth."""
    m = Model("vale_land"); W = [Vector(p) for p in WAY]; st = .85; X0, X1, Z0, Z1 = -21, 24, -21, 15; N, K = int((X1 - X0) / st), int((Z1 - Z0) / st); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            x, z = X0 + st * i, Z0 + st * j; p = Vector((x, z)); h = height(x, z); H[i, j] = h; n = math.sin(x * .8 + 1.7 * math.sin(z * .6)) * math.cos(z * .7); w = line(p, W); s = line(p, [Vector(q) for q in POOL])
            g = mix(GRASS[0], GRASS[2], .5 + .5 * n); g = mix(EARTH, g, ease((w - .9 - .2 * n) / .8)); g = mix((.60, .60, .54), g, ease((s - 2.4) / 1.0)); q = ((x - GARDEN[0]) / 4.7) ** 2 + ((z - GARDEN[1]) / 2.9) ** 2; g = mix(mul(SOIL, 1 + .10 * n), g, ease((q - .92) / .22)); C[i, j] = mix((.42, .80, .80), mix(BEACH_D, g, ease((h + .30) / .22)), ease((h + .75) / .3))
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) < -1.3: continue
            steep = max(H[k] for k in q) - min(H[k] for k in q); c = [C[k] if steep < .75 else mix((.58, .58, .60), MOSS, .35 + .3 * math.sin(k[0] * 2.1 + k[1])) for k in q]; m.face([(X0 + st * a, -(Z0 + st * b), H[a, b]) for a, b in q], Q4, "white", c, steep < .75)
    r = random.Random(11)
    for x, z, s in ((3.6, 4.6, .6), (4.2, 5.8, .8), (6.4, 5.6, .7), (9.0, 6.2, .9), (13.6, 5.4, 1.0), (15.6, 2.4, 1.1), (12.6, -.4, .9), (4.0, 1.6, .5), (-16.6, 5.4, 1.2), (-17.8, -1, 1.3), (-13.4, 10.8, .8), (-6.6, 11, .7), (1.6, 10.6, .8), (18.4, -2.2, 1.3), (4.4, -7.2, 1.0), (-1, -8.6, 1.2), (-12.6, -8.6, 1.4), (15.4, -6.2, 1.2)): rock(m, x, -z, max(-.8, height(x, z) - .3), s, r, mix(r.choice(ROCK), MOSS, .3))
    n = 26                                                      # the garden: a low wall of stones, posts with a rope
    for i in range(n):
        a = math.tau * i / n; x, z = GARDEN[0] + 4.75 * math.cos(a), GARDEN[1] + 2.95 * math.sin(a)
        if abs(a - 4.35) < .22: continue
        m.box((x, -z, .16), (1.02, .34, .34), "white", mix(r.choice(STONE), MOSS, r.uniform(0, .25)), .06, rot=-math.atan2(2.95 * math.cos(a), -4.75 * math.sin(a)))
    P = [(GARDEN[0] + 5.1 * math.cos(math.tau * (i + .5) / 12), GARDEN[1] + 3.3 * math.sin(math.tau * (i + .5) / 12)) for i in range(12)]
    for i, (x, z) in enumerate(P):
        m.pole((x, -z, 0), (x, -z, 1.0), .12, tint=OAK, n=7); m.lathe((x, -z, 1.0), [(.13, 0), (.13, .05), (0, .12)], 7, "white", (.93, .93, .95)); tie(m, x, -z, .66, .115)
        if i in (8,): continue
        x2, z2 = P[(i + 1) % 12]; Q = [(x + (x2 - x) * f, -(z + (z2 - z) * f), .80 - .22 * 4 * f * (1 - f)) for f in (0, .25, .5, .75, 1)]
        for a, b in zip(Q, Q[1:]): m.pole(a, b, .045, strip="white", tint=ROPE, n=5, caps=False)
    m.baked = True; return m


def way(P, step=.25):
    """A soft line through points: [(x, z, ux, uz)] with its direction."""
    P = [Vector(p) for p in P]; out = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]; k = max(2, int((c - b).length / step))
        for j in range(k): t = j / k; out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(P[-1]); return [(p.x, p.y, *((out[min(i + 1, len(out) - 1)] - out[max(i - 1, 0)]).normalized())) for i, p in enumerate(out)]


def vale_bed0(): return vale_bed(True)


def vale_bed(broken=False):
    """The channel of stone from the mill round the garden (BED), without water; .9 m wide. vale_bed0: three stretches of it are gone."""
    m = Model("vale_bed0" if broken else "vale_bed"); L = way(BED, .42); r = random.Random(4)
    for i, ((x, z, ux, uz), (x2, z2, vx, vz)) in enumerate(zip(L, L[1:])):
        if broken and any(a < i / len(L) < b for a, b in ((.20, .30), (.46, .57), (.76, .86))): continue
        h = max(height(x, z), .02) + .05; h2 = max(height(x2, z2), .02) + .05
        for s in (-1, 1): m.box(((x + x2) / 2 - uz * s * .44, -((z + z2) / 2 + ux * s * .44), (h + h2) / 2 + .06), (math.hypot(x2 - x, z2 - z) * 1.06, .20, .30), "white", mix(r.choice(STONE), MOSS, r.uniform(0, .2)), .04, rot=math.atan2(-(z2 - z), x2 - x))
        P = lambda p, u, w, hh, s: (p[0] - w * s * .38, -(p[1] + u * s * .38), hh + .02); m.face([P((x, z), ux, uz, h, 1), P((x2, z2), vx, vz, h2, 1), P((x2, z2), vx, vz, h2, -1), P((x, z), ux, uz, h, -1)], Q4, "white", mul(SOIL, .82))
    return m


def vale_run():
    """The water of that channel."""
    m = Model("vale_run"); L = way(BED, .42)
    for i, ((x, z, ux, uz), (x2, z2, vx, vz)) in enumerate(zip(L, L[1:])):
        h = max(height(x, z), .02) + .13; h2 = max(height(x2, z2), .02) + .13; P = lambda px, pz, u, w, hh, s: (px - w * s * .37, -(pz + u * s * .37), hh); c = WATERS[i // 2 % 2]
        m.face([P(x, z, ux, uz, h, 1), P(x2, z2, vx, vz, h2, 1), P(x2, z2, vx, vz, h2, -1), P(x, z, ux, uz, h, -1)], Q4, "white", c, True); m.face([P(x, z, ux, uz, h + .01, .15), P(x2, z2, vx, vz, h2 + .01, .10), P(x2, z2, vx, vz, h2 + .01, -.05), P(x, z, ux, uz, h + .01, -.02)], Q4, "white", (.93, .99, 1), True)
    m.baked = True; return m


SPOTS = [(-4.6, 4.4), (-4.9, 6.2), (-2.2, 4.4), (-2.0, 6.7), (.6, 4.6), (1.4, 6.0), (-.2, 6.3), (2.0, 4.8), (-3.6, 7.9), (-.6, 3.0), (.4, 8.0), (-5.4, 5.4)]


def vale_dry():
    """The plants of the garden without water: bent, brown, their leaves hanging; cracks in the soil."""
    m = Model("vale_dry"); r = random.Random(3)
    for x, z in SPOTS:
        s = r.uniform(.8, 1.1); m.pole((x, -z, .1), (x + .06, -z, .1 + .5 * s), .045, .03, strip="white", tint=(.56, .50, .22), n=5)
        for k in range(6): a = math.tau * k / 6 + r.uniform(0, .5); c = mix((.62, .56, .22), (.50, .52, .24), r.random()); Q = [(x + .06 + q * math.cos(a) * s, -z + q * math.sin(a) * s, .1 + zz * s) for q, zz in ((0, .5), (.24, .60), (.42, .36), (.46, .10))]; w = (-math.sin(a) * .08, math.cos(a) * .08); [both(m, [(p[0] - w[0], p[1] - w[1], p[2]), (p[0] + w[0], p[1] + w[1], p[2]), (q2[0] + w[0] * .8, q2[1] + w[1] * .8, q2[2]), (q2[0] - w[0] * .8, q2[1] - w[1] * .8, q2[2])], "white", c, mul(c, .8)) for p, q2 in zip(Q, Q[1:])]
    for k in range(30):
        a, q = r.uniform(0, 6.28), math.sqrt(r.random()) * .86; x, z = GARDEN[0] + 4.6 * q * math.cos(a), GARDEN[1] + 2.8 * q * math.sin(a); t = r.uniform(0, 3.1); l = r.uniform(.25, .55); d = (math.cos(t) * l, math.sin(t) * l); n = (-math.sin(t) * .025, math.cos(t) * .025)
        m.face([(x - d[0], -z - d[1], .150), (x + n[0], -z + n[1], .150), (x + d[0], -z + d[1], .150), (x - n[0], -z - n[1], .150)], Q4, "white", mul(SOIL, .55))
    m.baked = True; return m


def vale_green():
    """The same garden with water: round green plants with flowers, and grass over the soil."""
    m = Model("vale_green"); r = random.Random(5); n = 30; m.face([(GARDEN[0] + 4.55 * math.cos(math.tau * i / n), -(GARDEN[1] + 2.75 * math.sin(math.tau * i / n)), .145) for i in range(n)][::-1], [(.5, .5)] * n, "white", mix(SOIL, GRASS[1], .62))
    for j, (x, z) in enumerate(SPOTS):
        s = r.uniform(1.25, 1.65); hue = [(1, .46, .66), (1, .80, .24), (1, .52, .34), (.62, .46, .94), (1, 1, 1)][j % 5]
        for k in range(9): a = math.tau * k / 9 + r.uniform(0, .4); e = r.uniform(.35, .95); c = mul(r.choice(LEAFS), r.uniform(.95, 1.25)); tip = (x + .52 * s * math.cos(a) * math.cos(e), -z + .52 * s * math.sin(a) * math.cos(e), .16 + .70 * s * math.sin(e)); w = (-math.sin(a) * .11, math.cos(a) * .11); mid = ((x + tip[0]) / 2, (-z + tip[1]) / 2, (.12 + tip[2]) / 2 + .10); both(m, [(x, -z, .12), (mid[0] - w[0], mid[1] - w[1], mid[2]), tip, (mid[0] + w[0], mid[1] + w[1], mid[2])], "white", c, mul(c, .8))
        for k in range(4):
            a = math.tau * k / 4 + r.uniform(0, 1); c = (x + .26 * s * math.cos(a), -z + .26 * s * math.sin(a), .16 + s * r.uniform(.55, .85)); m.pole((x, -z, .2), c, .018, strip="white", tint=(.30, .55, .22), n=4, caps=False)
            for q in range(5): b = math.tau * q / 5; both(m, [c, (c[0] + .10 * math.cos(b - .5), c[1] + .10 * math.sin(b - .5), c[2] + .03), (c[0] + .16 * math.cos(b), c[1] + .16 * math.sin(b), c[2] + .05), (c[0] + .10 * math.cos(b + .5), c[1] + .10 * math.sin(b + .5), c[2] + .03)], "white", hue, mul(hue, .85))
            m.lathe((c[0], c[1], c[2] + .01), [(.05, 0), (0, .05)], 6, "white", (1, .86, .30))
    m.baked = True; return m


def vale_mill():
    """The mill, 5 x 4 m: stone below, wood above, two red roofs, lit windows, a chimney; its axle comes out at the right (+x), 2.0 m up over its floor. Front at -y."""
    m = Model("vale_mill"); r = random.Random(8)
    for k in range(5):
        for x0, y0, x1, y1 in ((-2, -1.6, 2, -1.6), (2, -1.6, 2, 1.8), (-2, 1.8, -2, -1.6)):
            L = math.hypot(x1 - x0, y1 - y0); n = int(L / .8); a = math.atan2(y1 - y0, x1 - x0)
            for i in range(n): f = (i + .5 + .25 * (k % 2)) / (n + .25); m.box((x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, .28 + .52 * k), (L / n * .98, .30, .50), "white", mix(r.choice(STONE), MOSS, .25 if k == 0 else .05), .06, rot=a)
    m.box((0, .1, 1.3), (3.9, 3.3, 2.6), "white", (.44, .44, .46)); m.box((0, .1, 3.3), (4.1, 3.5, 1.5), "wood", mul(OAK, 1.1), .02, along="z")
    for x in (-2, 0, 2): m.box((x, -1.70, 3.3), (.18, .16, 1.5), "wood", OAK_D, .02)
    m.gable(0, .1, 5.2, 4.8, 3.95, 5.7, "tin", REDROOF, .10, ridge=.12); m.box((-1.0, .9, 5.7), (.62, .62, 1.7), "white", STONE[1], .05); m.box((-1.0, .9, 6.55), (.80, .80, .18), "white", STONE[2], .04)
    m.gable(-.1, -2.2, 2.6, 1.9, 2.35, 3.0, "tin", mul(REDROOF, .95), .08, ridge=.08); [m.pole((x, -2.85, 0), (x, -2.85, 2.35), .08, tint=OAK_D, n=6) for x in (-1.2, 1.0)]
    m.box((-.1, -1.78, 1.05), (.95, .10, 1.9), "wood", OAK_D, .02); m.lathe((.20, -1.86, 1.0), [(0, 0), (.05, .03), (0, .06)], 6, "white", GOLD)
    for x, z, w in ((1.25, 1.55, .62), (-1.35, 1.55, .5), (-.95, 3.35, .62), (.95, 3.35, .62)): m.box((x, -1.80, z), (w + .16, .08, .78), "wood", OAK_D, .02); m.box((x, -1.85, z), (w, .04, .62), "white", (1, .86, .42)); m.box((x, -1.88, z), (.05, .03, .62), "wood", OAK_D); m.box((x, -1.88, z), (w, .03, .05), "wood", OAK_D)
    m.pole((1.9, 0, 2.0), (3.0, 0, 2.0), .20, tint=OAK_D, n=10); return m


def vale_rim():
    """The great wheel, 5.6 m across, axle along y at the origin, 12 empty places between its two rims (vale_scoop goes there)."""
    m = Model("vale_rim"); n = 24; r = 2.8
    for s in (-1, 1):
        for q, t in ((r, .34), (r * .62, .16)):
            for i in range(n): a = math.tau * (i + .5) / n; m.push((q * math.cos(a), s * .50, q * math.sin(a)), ry=-a); m.box((0, 0, 0), (t, .14, q * 2 * math.tan(math.pi / n) + .02), "wood", mul(OAK, 1.08 if i % 2 else .98), .015); m.pop()
        for i in range(8): a = math.tau * i / 8; m.pole((.3 * math.cos(a), s * .50, .3 * math.sin(a)), (r * math.cos(a), s * .50, r * math.sin(a)), .095, tint=OAK_D, n=6, caps=False); m.push((r * math.cos(a), s * .58, r * math.sin(a)), rx=math.pi / 2 * s); m.lathe((0, 0, 0), [(.09, 0), (.08, .04), (0, .07)], 8, "white", (.62, .64, .70)); m.pop()
        m.push((0, s * .50, 0), rx=math.pi / 2); m.lathe((0, 0, -.18), [(0, 0), (.50, 0), (.50, .36), (0, .36)], 14, "wood", OAK_D); m.lathe((0, 0, -.24), [(0, 0), (.22, 0), (.22, .48), (0, .48)], 10, "white", (.50, .52, .58)); m.pop()
    for i in range(12): a = math.tau * i / 12; m.pole((r * .8 * math.cos(a), -.5, r * .8 * math.sin(a)), (r * .8 * math.cos(a), .5, r * .8 * math.sin(a)), .05, tint=OAK_D, n=5, caps=False)
    m.pole((0, -1.1, 0), (0, 1.3, 0), .16, tint=OAK_D, n=9); return m


def vale_scoop():
    """One wooden vessel of the wheel, .86 long along y; open to +z, its place on the rim is the origin (the wheel's outside at +x)."""
    m = Model("vale_scoop"); O = mul(OAK, 1.22)
    m.box((-.24, 0, -.24), (.62, .84, .07), "wood", O, .01, along="y"); m.push((.10, 0, -.02), ry=.5); m.box((0, 0, 0), (.07, .84, .54), "wood", mul(O, .95), .01, along="y"); m.pop(); m.box((-.52, 0, -.06), (.07, .84, .40), "wood", mul(O, .9), .01, along="y"); [m.box((-.22, s * .40, -.06), (.62, .06, .38), "wood", mul(O, 1.05), .01) for s in (-1, 1)]; return m


def vale_flume():
    """The wooden channel on trestles, 13 m along x from the wheel (x 0) up to the lake (x 13): its floor from 5.05 to 5.31, its feet reach down to 0."""
    m = Model("vale_flume"); h = lambda x: 5.05 + .02 * x; r = random.Random(2)
    for i in range(10):
        x0, x1 = 1.3 * i, 1.3 * (i + 1); m.box(((x0 + x1) / 2, 0, (h(x0) + h(x1)) / 2), (1.31, 1.0, .10), "wood", PLANK[i % 4], .01, tilt=(0, 0))
        for s in (-1, 1): m.box(((x0 + x1) / 2, s * .52, (h(x0) + h(x1)) / 2 + .26), (1.30, .10, .58), "wood", mul(PLANK[(i * 3 + (s > 0)) % 4], 1.02), .01); m.box((x0 + .05, s * .60, h(x0) + .22), (.14, .10, .74), "wood", OAK_D, .01)
    for x in (.9, 4.4, 7.9, 11.4):
        for s in (-1, 1): m.pole((x, s * 1.0, -.4), (x, s * .52, h(x)), .13, tint=OAK_D, n=7); m.box((x, s * 1.0, .1), (.56, .56, .8), "white", STONE[0], .06)
        m.box((x, 0, h(x) - .12), (.22, 1.7, .18), "wood", OAK, .02); m.pole((x, -.95, 1.6), (x, .75, 3.6), .07, tint=OAK, n=6); m.pole((x, .95, 1.6), (x, -.75, 3.6), .07, tint=OAK, n=6)
        for d in (-1, 1): m.pole((x, 0, h(x) - 1.6), (x + 1.3 * d, 0, h(x) - .16), .07, tint=OAK, n=6)
    return m


def stream(m, P, w, k=5):
    """Falling water: a band w wide through the points P (y, z), of k strips."""
    for i in range(k):
        c = (1, 1, 1) if i % 2 else (.74, .94, 1.0); a, b = -w / 2 + w * i / k, -w / 2 + w * (i + 1) / k
        for (y, z), (y2, z2) in zip(P, P[1:]): both(m, [(a, y2, z2), (b, y2, z2), (b, y, z), (a, y, z)], "white", c, c)


def vale_cave():
    """The hill with the cave, 11 m wide, 6.5 m high, its mouth to -y (4.4 m wide): dark inside, two lanterns, steps of stone before it. The fall before it is vale_curtain."""
    m = Model("vale_cave"); r = random.Random(12); n = 11
    A = [(2.3 * math.cos(math.pi * i / n) * (1 + .06 * math.sin(i * 2.3)), 3.7 * math.sin(math.pi * i / n) ** .8 if 0 < i < n else -.8) for i in range(n + 1)]
    B = [(5.6 * math.cos(math.pi * i / n) * (1 + .05 * math.sin(i * 1.7)), 6.3 * math.sin(math.pi * i / n) ** .75 if 0 < i < n else -.8) for i in range(n + 1)]
    for i in range(n):
        g = lambda k: mix(ROCK[1], MOSS, ease((B[k][1] - 4) / 2)); d = mul(ROCK[0], .80 + .12 * (i % 2)); m.face([(A[i][0], 0, A[i][1]), (B[i][0], .8, B[i][1]), (B[i + 1][0], .8, B[i + 1][1]), (A[i + 1][0], 0, A[i + 1][1])], Q4, "white", [d, g(i), g(i + 1), d])
        m.face([(B[i][0], .8, B[i][1]), (B[i][0] * 1.02, 5.5, B[i][1] * .9), (B[i + 1][0] * 1.02, 5.5, B[i + 1][1] * .9), (B[i + 1][0], .8, B[i + 1][1])], Q4, "white", mix(MOSS, GRASS[1], ease((B[i][1] - 3) / 2)))
        a, b = (.30, .27, .28), (.10, .10, .14); m.face([(A[i + 1][0], 0, A[i + 1][1]), (A[i + 1][0] * .8, 4.0, A[i + 1][1] * .8), (A[i][0] * .8, 4.0, A[i][1] * .8), (A[i][0], 0, A[i][1])], Q4, "white", [a, b, b, a])
    m.face([(-2.4, 4.0, -.8), (2.4, 4.0, -.8), (2.4, 4.0, 3.4), (-2.4, 4.0, 3.4)], Q4, "white", (.10, .12, .20)); m.face([(-2.4, 0, .0), (2.4, 0, .0), (2.0, 4.0, .05), (-2.0, 4.0, .05)], Q4, "white", [(.42, .40, .38), (.42, .40, .38), (.14, .16, .24), (.14, .16, .24)])
    for x, y, z, s in ((-3.2, -.5, -.6, 1.1), (3.3, -.4, -.6, 1.2), (-4.8, .2, -.6, 1.4), (5.0, .3, -.6, 1.3), (-2.5, .2, 3.3, .8), (1.6, .3, 4.0, .8), (0, .5, 4.6, .9), (2.9, .5, 2.8, .7)): rock(m, x, y, z, s, r, mix(ROCK[int(abs(x)) % len(ROCK)], MOSS, .25))
    for s in (-1, 1): m.pole((s * 2.5, -.35, 2.25), (s * 2.5, -.75, 2.45), .05, strip="white", tint=(.36, .26, .18), n=5); lamp(m, s * 2.5, -.78, 2.40, 1.1, .12)
    m.box((0, -.7, -.12), (3.4, 1.2, .32), "white", STONE[0], .08); return m


def vale_curtain():
    """The fall that hangs before the cave, 5.4 m wide, 5 m high; in the middle it is open."""
    m = Model("vale_curtain")
    for x, w, z in ((-2.35, 1.5, 4.7), (2.35, 1.5, 4.6)): m.push((x, -1.1, 0)); stream(m, [(1.9, z + .25), (.4, z + .2), (0, z - .2), (-.25, -.7)], w, 5); m.pop()
    m.push((0, -1.1, 0)); stream(m, [(1.9, 5.5), (.4, 5.4), (0, 5.0), (-.15, 3.5)], 3.4, 11); m.pop()
    for i in range(14): x = -3.2 + .49 * i; (abs(x) > 1.4) and m.lathe((x, -1.35 - .1 * (i % 3), -.75), [(.46, 0), (.40, .16), (0, .32)], 8, "white", (.95, 1, 1))
    m.baked = True; return m


def vale_gate():
    """The water gate of the lake: two posts of stone with a beam, 4 m apart, walls at both sides, an axle to the control wheel at the left. The doors (vale_door) hang between."""
    m = Model("vale_gate"); r = random.Random(4)
    for s in (-1, 1):
        for k in range(5): m.box((s * 2.35, 0, .3 + .62 * k), (.95 - .03 * k, .95 - .03 * k, .60), "white", mix(r.choice(STONE), MOSS, .3 if k == 0 else .05), .07)
        m.box((s * 2.35, 0, 3.36), (1.15, 1.15, .20), "white", STONE[2], .05)
        for k in range(3): m.box((s * (3.4 + 1.0 * k), .1, .35), (.98, .6, .9), "white", mix(r.choice(STONE), MOSS, .2), .08); m.pole((s * (3.4 + 1.0 * k), .1, .7), (s * (3.4 + 1.0 * k), .1, 1.6), .10, tint=OAK, n=7)
        m.pole((s * 2.8, .1, 1.35), (s * 5.6, .1, 1.35), .06, tint=OAK, n=6)
    m.box((0, 0, 3.05), (4.0, .34, .36), "wood", OAK_D, .03); m.pole((-2.9, -.62, 1.5), (-.6, -.62, 3.0), .06, strip="white", tint=BRASS, n=7); m.pole((-.6, -.62, 3.0), (.6, -.62, 3.0), .10, strip="white", tint=BRASS, n=8); return m


def vale_door():
    """One leaf of the gate, 1.85 wide, 2.7 high; its hinge at the origin, it reaches to +x."""
    m = Model("vale_door"); [m.box((.20 + .36 * i, 0, 1.4), (.34, .12, 2.7), "wood", PLANK[i % 4], .015, along="z") for i in range(5)]
    for z in (.35, 2.45): m.box((.92, -.09, z), (1.84, .08, .24), "wood", OAK_D, .02); [m.lathe((x, -.13, z), [(0, 0), (.05, .02), (0, .04)], 6, "white", (.72, .74, .80)) for x in (.2, 1.6)]
    m.push((.92, -.09, 1.4), ry=-.80); m.box((0, 0, 0), (2.5, .07, .20), "wood", OAK, .02); m.pop(); m.box((.92, 0, 2.82), (1.88, .20, .14), "wood", OAK_D, .02); return m


def vale_ctrl():
    """The control wheel of brass on a foot of stone, its middle 1.5 up, flat to the front (-y); three spokes (vale_spoke) are missing."""
    m = Model("vale_ctrl"); m.box((0, .1, .25), (1.3, .9, .5), "white", STONE[0], .08); m.box((0, .1, .56), (.9, .6, .14), "white", BRASS, .03); m.box((0, .22, 1.05), (.36, .26, 1.0), "wood", OAK_D, .04); n = 28
    m.push((0, 0, 1.5), rx=math.pi / 2)
    for i in range(n):
        a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.86 * math.cos(a), .86 * math.sin(a), .1), (.86 * math.cos(b), .86 * math.sin(b), .1), .095, strip="white", tint=mul(BRASS, 1 + .08 * (i % 2)), n=8, caps=False)
    m.lathe((0, 0, -.14), [(0, 0), (.24, 0), (.24, .30), (.12, .36), (0, .36)], 16, "white", BRASS)
    for k in range(3): a = math.pi / 2 + math.tau * k / 3; m.lathe((.80 * math.cos(a), .80 * math.sin(a), .06), [(0, 0), (.13, 0), (.13, .12), (.07, .16), (0, .16)], 9, "white", mul(BRASS, .7))
    m.pop(); return m


def vale_spoke():
    """One spoke of the control wheel, from the origin .72 up."""
    m = Model("vale_spoke"); m.pole((0, 0, .16), (0, 0, .78), .075, strip="white", tint=(1, .78, .36), n=9); m.lathe((0, 0, .74), [(.10, 0), (.12, .06), (.10, .12)], 10, "white", (1, .84, .46)); m.lathe((0, 0, .12), [(.09, 0), (.11, .05), (.09, .10)], 10, "white", (1, .84, .46)); return m


def vale_stone():
    """A stepping stone, 1.5 m, moss at its edge, its top at the origin."""
    m = Model("vale_stone"); n = 11; r = random.Random(9); k = [r.uniform(.9, 1.1) for _ in range(n)]; P = lambda i, q, z: (q * k[i % n] * math.cos(math.tau * i / n), q * .82 * k[i % n] * math.sin(math.tau * i / n), z)
    for (q, z, c), (q2, z2, c2) in zip(((.62, -1.2, .6), (.78, -.25, .8), (.72, -.04, 1.0)), ((.78, -.25, .8), (.72, -.04, 1.0), (.60, 0, 1.1))):
        for i in range(n): g = MOSS if z2 > -.1 and i % 3 else STONE[0]; m.face([P(i, q, z), P(i + 1, q, z), P(i + 1, q2, z2), P(i, q2, z2)], Q4, "white", [mul(g, c), mul(g, c), mul(STONE[0], c2), mul(STONE[0], c2)])
    m.face([P(i, .60, 0) for i in range(n)], [(.5, .5)] * n, "white", mul(STONE[2], 1.08)); return m


def hall(m, r, L, w, hgt, y0=0.0, tone=1.0):
    """The rock of a cave seen from inside: a round passage w wide and hgt high, L long to +y."""
    n, k = 12, int(L / 2); R = {}
    for j in range(k + 1):
        for i in range(n + 1): a = math.pi * i / n; q = 1 + .10 * math.sin(i * 2.3 + j * 1.7) + r.uniform(-.05, .05); R[i, j] = (w / 2 * q * math.cos(a) * (1 + .12 * math.sin(a)), y0 + L * j / k, -.9 if i in (0, n) else hgt * q * math.sin(a) ** .8)
    for j in range(k):
        for i in range(n): c = [mul(mix((.46, .42, .42), (.30, .34, .44), min(1, (R[i, j][1]) / 34)), tone * (.80 + .26 * math.sin(i * 1.3 + j) ** 2)) for _ in range(4)]; m.face([R[i + 1, j], R[i + 1, j + 1], R[i, j + 1], R[i, j]], Q4, "white", c)


def vale_tunnel():
    """Inside the cave: a high passage 13 m wide and 30 m long over still water, ledges with rocks, stones that hang and stand, lanterns on chains. One comes in at y -4; it ends at y 26."""
    m = Model("vale_tunnel"); r = random.Random(21); hall(m, r, 32, 13, 7.2, -5)
    for k in range(20): s = 1 if k % 2 else -1; y = -4 + 1.5 * k; rock(m, s * r.uniform(5.0, 6.2), y, -.9, r.uniform(.9, 1.5), r, mul((.50, .47, .48), r.uniform(.8, 1.1)))
    for k in range(16): x, y = r.uniform(-4.6, 4.6), r.uniform(-3, 25); h = r.uniform(.7, 1.7); z = 6.2 - abs(x) * .32; m.lathe((x, y, z - h + .8), [(0, 0), (.10, h * .35), (.28, h)], 7, "white", mul((.46, .43, .45), r.uniform(.85, 1.1)))
    for y in (2, 9, 16, 23):
        for s in (-1, 1): m.pole((s * 5.3, y, 3.6), (s * 4.5, y, 3.8), .06, strip="white", tint=(.34, .25, .18), n=5); lamp(m, s * 4.5, y, 3.75, 1.3, .25)
    m.box((-4.4, -2.6, -.30), (3.4, 3.6, .7), "white", (.52, .50, .48), .1); m.pole((-3.1, -1.2, -.6), (-3.1, -1.2, .95), .13, tint=OAK, n=8); tie(m, -3.1, -1.2, .55, .13); return m


def vale_arches():
    """A wall across the passage with two arched ways through (each 3.6 m wide) and above each a plate of stone with a golden rim (left empty: the writing hangs before it)."""
    m = Model("vale_arches"); r = random.Random(5); n = 9
    for s in (-1, 1):
        c = s * 2.7
        for i in range(n):
            a, b = math.pi * i / n, math.pi * (i + 1) / n; P = lambda t, q, y: (c + q * math.cos(t), y, .7 + q * 1.05 * math.sin(t)); k = mul(r.choice(STONE), .92)
            m.face([P(b, 1.8, -.35), P(b, 2.3, -.35), P(a, 2.3, -.35), P(a, 1.8, -.35)][::-1], Q4, "white", k); m.face([P(a, 1.8, -.35), P(b, 1.8, -.35), P(b, 1.8, .6), P(a, 1.8, .6)][::-1], Q4, "white", mul(k, .6))
        for q in (-1, 1): [m.box((c + q * 2.05, .1, -.6 + .5 * k), (.52, .9, .48), "white", mul(r.choice(STONE), .92), .05) for k in range(3)]
        m.box((c, -.42, 3.45), (2.5, .16, 1.15), "white", BRASS, .10); m.box((c, -.50, 3.45), (2.25, .10, .92), "white", (.98, .93, .78), .08)
    lamp(m, 0, -.6, 3.0, 1.3, .3)
    for x, z, w, h in ((0, 1.6, .85, 5.0), (0, 5.6, 13, 3.2), (-6.0, 1.6, 2.6, 5.6), (6.0, 1.6, 2.6, 5.6), (-2.7, 3.6, 5, 2.0), (2.7, 3.6, 5, 2.0)): m.box((x, .25, z), (w, .7, h), "white", mul((.44, .42, .45), r.uniform(.9, 1.08)), .12)
    return m


def vale_landing():
    """The landing under the earth where the boat arrives: a floor of stone, walls of rock round it, a way up of 12 steps to the daylight at the right behind. The control wheel stands in the middle."""
    m = Model("vale_landing"); r = random.Random(31); hall(m, r, 12, 13.5, 7.4, -3, 1.12); m.box((.6, 4.2, -.35), (12, 7.6, .7), "white", (.62, .60, .56), .08)
    for i in range(7):
        for j in range(4): m.box((-4.6 + 1.6 * i + .4 * (j % 2), 1.4 + 1.5 * j, .02), (1.5, 1.4, .06), "white", mul((.66, .64, .60), r.uniform(.9, 1.06)), .03)
    for k in range(12): m.box((3.9, 3.6 + .46 * k, .16 + .30 * k), (3.0, .56, .34 + .001 * k), "white", mul(STONE[k % 3], .98), .03); [m.box((3.9 + s * 1.75, 3.6 + .46 * k, .30 + .30 * k), (.55, .56, .8), "white", mix(STONE[1], MOSS, .3), .06) for s in (-1, 1)]
    m.face([(1.9, 8.9, 2.4), (5.9, 8.9, 2.4), (5.9, 8.9, 7.2), (1.9, 8.9, 7.2)], Q4, "white", [(.98, .99, .86), (.98, .99, .86), (.62, .86, .98), (.62, .86, .98)])
    for x, w, h in ((-4.6, 5.2, 7.4), (-.4, 4.2, 7.8), (7.0, 2.6, 7.4)): m.box((x, 9.4, h / 2 - 1), (w, 1.0, h), "white", mul((.42, .40, .44), r.uniform(.92, 1.06)), .3)
    for x, y, s in ((-5.4, 2, 1.3), (-5.8, 5, 1.5), (-3.4, 7.6, 1.4), (-.6, 8.2, 1.5), (6.2, 1.4, 1.1)): rock(m, x, y, -.4, s, r, mul((.50, .48, .48), 1.05))
    for x, y in ((-3.6, 6.2), (1.2, 7.4)): m.pole((x, y + .5, 3.4), (x, y, 3.6), .06, strip="white", tint=(.34, .25, .18), n=5); lamp(m, x, y, 3.55, 1.3, .25)
    m.pole((-3.4, .9, -.4), (-3.4, .9, 1.0), .13, tint=OAK, n=8); tie(m, -3.4, .9, .6, .13); return m


def vale_pots():
    """The turning part of the small model in the book: a wheel 1.6 m across with eight yellow pots, axle along y at the origin. (Our own model, not a copy of a drawing of al-Jazari.)"""
    m = Model("vale_pots"); n = 16
    for s in (-1, 1):
        for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.72 * math.cos(a), s * .14, .72 * math.sin(a)), (.72 * math.cos(b), s * .14, .72 * math.sin(b)), .045, tint=mul(OAK, 1.15), n=6, caps=False)
        for i in range(4): a = math.tau * i / 8; m.pole((-.72 * math.cos(a), s * .14, -.72 * math.sin(a)), (.72 * math.cos(a), s * .14, .72 * math.sin(a)), .03, tint=OAK_D, n=5)
    m.pole((0, -.42, 0), (0, .42, 0), .06, tint=OAK_D, n=8)
    for i in range(8): a = math.tau * i / 8; m.push((.80 * math.cos(a), 0, .80 * math.sin(a)), ry=-a + math.pi / 2); m.lathe((0, 0, -.10), [(0, 0), (.08, 0), (.13, .20), (.15, .22), (.11, .20), (.07, .04), (0, .03)], 10, "white", (1, .78, .22)); m.pop()
    return m


def vale_trough():
    """What stands round that wheel: a basin below, two cheeks for the axle 1.15 up, a wooden gutter that takes the water at the right above and leads it down to a small field."""
    m = Model("vale_trough"); m.box((0, 0, .10), (1.9, .9, .20), "white", STONE[0], .05); m.box((0, 0, .21), (1.6, .66, .04), "white", WATERS[0]); [m.box((0, s * .36, .66), (.16, .10, 1.1), "wood", OAK, .02) for s in (-1, 1)]
    for (x0, z0), (x1, z1) in zip(((.72, 1.62), (1.25, 1.42), (1.85, .95)), ((1.25, 1.42), (1.85, .95), (2.5, .52))): m.pole((x0, -.10, z0), (x1, -.10, z1), .03, tint=OAK, n=5); m.pole((x0, .10, z0), (x1, .10, z1), .03, tint=OAK, n=5); both(m, [(x0, -.12, z0 - .05), (x1, -.12, z1 - .05), (x1, .12, z1 - .05), (x0, .12, z0 - .05)], "wood", mul(OAK, 1.2), OAK)
    for x, z in ((1.25, 1.36), (1.85, .90)): m.pole((x, 0, 0), (x, 0, z), .045, tint=OAK_D, n=6)
    m.box((2.75, 0, .10), (.9, .9, .20), "white", GRASS[1], .06); [m.lathe((2.5 + .25 * (k % 3), -.25 + .25 * (k // 3), .20), [(.05, 0), (.07, .10), (0, .20)], 6, "white", (LEAFS[1], (1, .5, .66), (1, .82, .3))[k % 3]) for k in range(9)]; return m


def isle_wheel3():
    """The third part of the great bridge: a small golden water wheel in its stand with a blue stone, 1.35 m high, flat to the front (-y)."""
    m = Model("isle_wheel3"); G = GOLD; m.box((0, 0, .10), (.86, .46, .20), "white", G, .05); m.lathe((0, -.24, .12), [(0, 0)] * 2, 6, "white", G); n = 20
    for s in (-1, 1):
        for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.46 * math.cos(a), s * .11, .82 + .46 * math.sin(a)), (.46 * math.cos(b), s * .11, .82 + .46 * math.sin(b)), .05, strip="white", tint=G, n=7, caps=False)
        for i in range(3): a = math.tau * i / 6; m.pole((-.46 * math.cos(a), s * .11, .82 - .46 * math.sin(a)), (.46 * math.cos(a), s * .11, .82 + .46 * math.sin(a)), .035, strip="white", tint=mul(G, .95), n=6)
        m.box((s * .0, s * .20, .50), (.14, .06, .74), "white", mul(G, .92), .02)
    for i in range(10): a = math.tau * i / 10; m.push((.50 * math.cos(a), 0, .82 + .50 * math.sin(a)), ry=-a); m.box((0, 0, 0), (.14, .22, .04), "white", (1, .90, .55), .008); m.pop()
    m.push((0, 0, .82), rx=math.pi / 2); m.lathe((0, 0, -.26), [(0, 0), (.09, .02), (.09, .50), (0, .52)], 12, "white", (1, .92, .60)); m.pop()
    m.push((0, -.22, .12), rx=math.pi / 2); m.lathe((0, 0, 0), [(.15, 0), (.13, .06), (.07, .11), (0, .12)], 8, "white", [(.10, .34, .86), (.20, .52, 1), (.60, .84, 1), (.90, .97, 1)]); m.pop(); m.baked = True; return m


def vale_rill():
    """The water in the flume (same origin as vale_flume), and the sheet that falls from its end on the wheel."""
    m = Model("vale_rill"); h = lambda x: 5.05 + .02 * x + .24
    for i in range(20): a, b = 13 * i / 20, 13 * (i + 1) / 20; m.face([(a, -.45, h(a)), (b, -.45, h(b)), (b, .45, h(b)), (a, .45, h(a))], Q4, "white", WATERS[i % 2], True); m.face([(a, -.10, h(a) + .01), (b, .02, h(b) + .01), (b, .14, h(b) + .01), (a, .04, h(a) + .01)], Q4, "white", (.95, 1, 1), True)
    for i in range(4): a, b = -.42 + .21 * i, -.42 + .21 * (i + 1); c = (1, 1, 1) if i % 2 else (.74, .94, 1.0); [both(m, [(p, b, z), (p, a, z), (q, a, z2), (q, b, z2)], "white", c, c) for p, z, q, z2 in ((0, h(0), -.35, h(0) - .05), (-.35, h(0) - .05, -.62, h(0) - .7), (-.62, h(0) - .7, -.72, h(0) - 1.6))]
    m.baked = True; return m


def vale_steps():
    """Steps of stone up the bank, 16 of them, 1.9 m wide: from the origin 5.0 up and 5.4 back (+y)."""
    m = Model("vale_steps"); r = random.Random(3)
    for k in range(16): z = 5.0 * (k + 1) / 16; m.box((0, .17 + .34 * k, z / 2 - .3), (1.9, .40, z + .6), "white", mix(r.choice(STONE), MOSS, r.uniform(0, .18)), .04); [rock(m, s * 1.15, .17 + .34 * k, z - .45, r.uniform(.24, .36), r, mix(r.choice(ROCK), MOSS, .3)) for s in (-1, 1) if k % 2 == (s > 0)]
    return m
