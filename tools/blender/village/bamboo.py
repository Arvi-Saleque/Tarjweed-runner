"""Stage 3, the second island: the whispering bamboo wood (no real place): a stream between mossy rocks, a village in one great tree with a winding stair, a cable station,
falls behind. Pictures to aim at: art_source/plans/stage3/concept/04 to 06. Here x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS
from coral import rock, tie, seg, inside, ROCK, ROPE, ROPE_D, PLANK, REDROOF, BEACH, BEACH_D

ALL = ["wood_land", "wood_tree", "wood_arm", "wood_basket", "wood_fruit", "wood_station", "wood_wheel", "wood_hang", "wood_falls", "wood_squirrel", "wood_logs", "wood_bits", "wood_deck", "wood_cabin", "wood_mast", "wood_winch", "isle_pulley"]
GRASS = [(.30, .58, .20), (.38, .68, .24), (.46, .74, .28)]; EARTH = (.88, .72, .46); BAM = (.62, .78, .30); STRAW = (.90, .74, .42); MOSS = (.44, .62, .26)
SHORE = [(-13, 8.4), (-8, 9.4), (-3, 8.4), (1.0, 9.2), (6, 9.6), (12, 9.4), (18, 8), (24, 4), (27.5, -5), (26, -15), (8, -19), (-6, -18), (-14, -13), (-17, -5), (-15.5, 2)]
STREAM = [(8.6, -10.6), (6.8, -6.2), (5.4, -1.8), (4.8, 3.0), (3.4, 11)]
GORGE = [(18.2, -21), (18.3, -7), (19.0, -1.5), (23.5, 4.5), (28, 8)]   # the sea runs in under the hanging bridge
WAY = [(-13.4, 7.0), (-10.4, 5.4), (-7.6, 4.0), (-3.6, 2.8), (.6, 2.0), (3.2, 1.9), (6.4, 2.2), (9.4, 2.6), (12.4, .8), (13.2, -2.6), (12.4, -5.8)]
TREE = (-4.6, 4.6)                        # the great tree, x and y here


def ease(t): return 0 if t <= 0 else 1 if t >= 1 else t * t * (3 - 2 * t)


def line(p, L): return min(seg(p, a, b) for a, b in zip(L, L[1:]))


def height(x, z):
    """The ground of the wood at a place of the game (the same numbers stand in bamboo_isle.gd for the way up)."""
    p = Vector((x, z)); S = [Vector(q) for q in SHORE]; d = min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, SHORE) else -1)
    h = -.02 - .55 * ease((1.4 - d) / 2.4) - max(0, -d - .8) * .42
    up = 2.6 * ease((x - 8.6) / 2.2) * ease((-1.2 - z) / 3.4) + 2.4 * ease((-10.5 - z) / 3.0) * ease((abs(x - 8.6) - 2.0) / 2.0) + 1.0 * ease((-8.5 - z) / 3) * ease((3 - x) / 6)
    s = line(p, [Vector(q) for q in STREAM]); h += up * ease(d / 2); g = line(p, [Vector(q) for q in GORGE]); h -= (h + 1.5) * (1 - ease((g - 2.3) / 1.5)) if h > -1.5 and g < 3.8 else 0; return max(-1.7, h - (h + 1.15) * (1 - ease((s - 1.0) / 1.0)) if s < 2.0 else h)


def wood_land():
    """The island, 44 x 30 m: a sandy way through the green, a stream that has cut itself in, a cliff on the right behind for the hanging bridge."""
    m = Model("wood_land"); W = [Vector(p) for p in WAY]; R = [Vector(p) for p in STREAM]; st = .85; X0, X1, Z0, Z1 = -20, 30, -21, 13; N, K = int((X1 - X0) / st), int((Z1 - Z0) / st); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            x, z = X0 + st * i, Z0 + st * j; p = Vector((x, z)); h = height(x, z); H[i, j] = h; n = math.sin(x * .8 + 1.7 * math.sin(z * .6)) * math.cos(z * .7); w = line(p, W); s = line(p, R)
            g = mix(GRASS[0], GRASS[2], .5 + .5 * n); g = mix(EARTH, g, ease((w - .95 - .2 * n) / .8)); g = mix((.60, .60, .54), g, ease((min(s, line(p, [Vector(q) for q in GORGE]) - 1.6) - 1.5) / .8)); C[i, j] = mix((.42, .80, .74), mix(BEACH_D, g, ease((h + .30) / .22)), ease((h + .75) / .3))
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) < -1.3: continue
            steep = max(H[k] for k in q) - min(H[k] for k in q); c = [C[k] if steep < .75 else mix((.58, .58, .60), MOSS, .35 + .3 * math.sin(k[0] * 2.1 + k[1])) for k in q]; m.face([(X0 + st * a, -(Z0 + st * b), H[a, b]) for a, b in q], Q4, "white", c, steep < .75)
    r = random.Random(6)
    for k in range(26):                                  # mossy stones on both sides of the stream
        f = k / 26 * (len(R) - 1); a, b = R[int(f)], R[min(int(f) + 1, len(R) - 1)]; p = a.lerp(b, f % 1); t = (b - a).normalized(); s = (1 if k % 2 else -1) * r.uniform(1.25, 1.9); x, z = p.x - t.y * s, p.y + t.x * s
        if abs(x - 4.9) < 1.8 and 1.0 < z < 3.0: continue
        rock(m, x, -z, -.75, r.uniform(.35, .75), r, mix(r.choice(ROCK), MOSS, r.uniform(.1, .5)))
    for x, z, s in ((-15.4, 4, 1.2), (-16.4, -1, 1.3), (-12, 9.2, .8), (-5, 9, .7), (8, 9.8, .9), (14, 9.2, 1.1), (19.4, 6.6, 1.2), (-15.6, -8.6, 1.4), (10.4, -4.6, 1.0), (9.4, -7.4, 1.2), (14.8, -8.6, 1.1)): rock(m, x, -z, max(-.8, height(x, z) - .3), s, r, mix(r.choice(ROCK), MOSS, .3))
    for k in range(4): x, z = 4.0 + .55 * k, 1.95 + .1 * (k % 2); m.lathe((x, -z, -.8), [(.36, 0), (.36, .72), (.30, .80), (0, .82)], 9, "white", [mul(ROCK[1], .8), ROCK[1], mix(ROCK[1], MOSS, .4), mix(ROCK[1], MOSS, .5)], squash=.85)
    m.baked = True; return m


STEPS, LOW, HIGH, RAD = 24, math.radians(-62), math.radians(-62 + 292), 2.75   # the winding stair: from the front right, round behind, up to the balcony
FLOOR = 4.7


def wood_tree():
    """The great tree with its village, 13 m high: a balcony at 4.7 m round a straw-roofed house, two small houses on boughs, the stair that winds round the trunk."""
    m = Model("wood_tree"); r = random.Random(3); T = (.56, .40, .27); n = 14
    prof = [(0, 1.75), (.5, 1.25), (1.5, .98), (3.0, .92), (4.6, 1.05), (6.4, .80)]; R = lambda k, a: prof[k][1] * (1 + .13 * math.sin(3 * a + k) + .07 * math.sin(7 * a) + (.20 * max(0, math.sin(5 * a)) if k == 0 else 0))
    for k in range(len(prof) - 1):
        for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.face([(R(k, a) * math.cos(a), R(k, a) * math.sin(a), prof[k][0]), (R(k, b) * math.cos(b), R(k, b) * math.sin(b), prof[k][0]), (R(k + 1, b) * math.cos(b), R(k + 1, b) * math.sin(b), prof[k + 1][0]), (R(k + 1, a) * math.cos(a), R(k + 1, a) * math.sin(a), prof[k + 1][0])], [(i / 3, 0), ((i + 1) / 3, 0), ((i + 1) / 3, 1), (i / 3, 1)], "wood", mul(T, 1 + .12 * math.sin(i * 2.4)), True)
    B = [((0, 0, 5.8), (3.9, 1.2, 8.6), .55), ((0, 0, 5.4), (-4.2, .6, 8.2), .58), ((0, 0, 6.0), (.4, 3.4, 9.6), .5), ((0, 0, 6.2), (-1.4, -1.6, 10.2), .42), ((.6, .2, 3.3), (4.9, -.6, 5.1), .40), ((-.6, .2, 3.5), (-5.0, -.4, 5.5), .40)]
    for a, b, w in B: m.pole(a, b, w, w * .42, tint=T, n=8, segs=3, bend=.35, caps=False)
    for x, y, z, s in ((3.9, 1.4, 9.2, 2.3), (-4.2, .8, 8.9, 2.4), (.4, 3.4, 10.0, 2.6), (-1.2, -.6, 11.2, 2.4), (1.9, .4, 11.0, 2.2), (-2.7, 2.6, 10.4, 2.2), (2.5, 2.9, 10.2, 2.1), (5.6, .9, 8.0, 1.5), (-6.0, .9, 7.8, 1.6), (0, .9, 12.2, 2.0)):
        q = 11; t = r.uniform(0, 6); lv = [(-.72, .55), (-.30, .96), (.22, 1.0), (.66, .72), (.96, .22)]
        P = lambda i, l: (x + s * lv[l][1] * (1 + .12 * math.sin(3 * i + l + t)) * math.cos(math.tau * i / q + t), y + s * lv[l][1] * (1 + .12 * math.cos(2 * i + l)) * math.sin(math.tau * i / q + t), z + s * .72 * lv[l][0])
        for l in range(4):
            for i in range(q): c0, c1 = mix(LEAFS[0], LEAFS[2], l / 4), mix(LEAFS[0], LEAFS[2], (l + 1) / 4); k = 1 + .10 * math.sin(i * 1.9 + l); m.face([P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], Q4, "white", [mul(c0, k), mul(c0, k), mul(c1, k), mul(c1, k)])
        m.face([P(i, 4) for i in range(q)], [(.5, .5)] * q, "white", LEAFS[2]); m.face([P(i, 0) for i in range(q)][::-1], [(.5, .5)] * q, "white", mul(LEAFS[0], .8))
    # the balcony and its rail (open where the stair arrives and where the lift is)
    q = 26; ro = 3.35
    for i in range(q):
        a, b = math.tau * i / q, math.tau * (i + 1) / q; P = lambda t, w, z: (w * math.cos(t), w * math.sin(t), z); c = mul(PLANK[i % 4], .98)
        m.face([P(a, .8, FLOOR), P(a, ro, FLOOR), P(b, ro, FLOOR), P(b, .8, FLOOR)], [(0, 0), (1.3, 0), (1.3, 1), (0, 1)], "wood", c); m.face([P(b, .8, FLOOR - .16), P(b, ro, FLOOR - .16), P(a, ro, FLOOR - .16), P(a, .8, FLOOR - .16)], [(0, 0), (1.3, 0), (1.3, 1), (0, 1)], "wood", mul(OAK_D, .9)); m.face([P(a, ro, FLOOR - .16), P(b, ro, FLOOR - .16), P(b, ro, FLOOR), P(a, ro, FLOOR)], Q4, "wood", OAK)
        deg = math.degrees(a) % 360
        if i % 2 == 0: m.pole(P(a, 1.0, 3.4), P(a, ro - .25, FLOOR - .12), .07, tint=OAK_D, n=5, caps=False)
        if not (205 < deg < 238 or 318 < deg < 344): m.pole(P(a, ro - .10, FLOOR), P(a, ro - .10, FLOOR + .85), .055, strip="bamboo", tint=BAM, n=6); [m.pole(P(a, ro - .10, FLOOR + u), P(b, ro - .10, FLOOR + u), .045, strip="bamboo", tint=mul(BAM, 1.1), n=5, caps=False) for u in (.44, .82)]
    hut(m, 0, .25, FLOOR, 1.75, 1.9, 1.7, True)
    for x, y, z, s in ((4.9, -.6, 5.0, .92), (-5.0, -.4, 5.4, .95)): m.lathe((x, y, z), [(0, 0), (1.45 * s, 0), (1.45 * s, .14), (0, .14)], 18, "wood", mul(PLANK[1], .95)); hut(m, x, y, z + .14, .95 * s, 1.15, 1.05, False); k = 14; [m.pole((x + 1.36 * s * math.cos(math.tau * i / k), y + 1.36 * s * math.sin(math.tau * i / k), z + .1), (x + 1.36 * s * math.cos(math.tau * i / k), y + 1.36 * s * math.sin(math.tau * i / k), z + .62), .035, strip="bamboo", tint=BAM, n=5) for i in range(k)]; [m.pole((x + 1.36 * s * math.cos(math.tau * i / k), y + 1.36 * s * math.sin(math.tau * i / k), z + .6), (x + 1.36 * s * math.cos(math.tau * (i + 1) / k), y + 1.36 * s * math.sin(math.tau * (i + 1) / k), z + .6), .035, strip="bamboo", tint=mul(BAM, 1.1), n=5, caps=False) for i in range(k)]
    # the stair
    for i in range(STEPS):
        f, g = i / (STEPS - 1), (i + 1) / (STEPS - 1); a, b = LOW + (HIGH - LOW) * f, LOW + (HIGH - LOW) * g; z = .10 + (FLOOR - .10) * f
        m.push((RAD * math.cos(a), RAD * math.sin(a), z), rot=a); m.box((0, 0, 0), (1.25, .62, .10), "wood", mul(PLANK[i % 4], 1.02), .02, along="x"); m.pop()
        m.pole((1.0 * math.cos(a), 1.0 * math.sin(a), z - .35), (RAD * math.cos(a), RAD * math.sin(a), z - .06), .05, tint=OAK_D, n=5, caps=False)
        o = RAD + .60; m.pole((o * math.cos(a), o * math.sin(a), z), (o * math.cos(a), o * math.sin(a), z + .85), .04, strip="bamboo", tint=BAM, n=5)
        if i < STEPS - 1: z2 = .10 + (FLOOR - .10) * g; m.pole((o * math.cos(a), o * math.sin(a), z + .83), (o * math.cos(b), o * math.sin(b), z2 + .83), .045, strip="bamboo", tint=mul(BAM, 1.1), n=5, caps=False)
    m.box((0, -3.30, FLOOR - .75), (.62, .04, 1.25), "white", TEAL, 0); star(m, (0, -3.335, FLOOR - .70), (1, 0, 0), (0, 0, 1), .20, GOLD, TEAL_L)
    for x, y, z in ((3.0, -1.2, 6.9), (-2.9, -1.3, 7.0), (4.4, -1.6, 6.9), (-4.6, -1.5, 7.3)): lamp(m, x, y, z, .9, .7)
    return m


def hut(m, x, y, z, r, h, up, big):
    """A round house of bamboo with a straw roof; its door to the front, warm windows."""
    n = 16
    for i in range(n):
        a, b = math.tau * i / n, math.tau * (i + 1) / n; mid = (a + b) / 2; deg = math.degrees(mid) % 360; P = lambda t, q: (x + r * math.cos(t), y + r * math.sin(t), z + q); door = 258 < deg < 283; win = 214 < deg < 236 or 304 < deg < 326
        m.face([P(a, 0), P(b, 0), P(b, h), P(a, h)], [(0, 0), (.4, 0), (.4, 1), (0, 1)], "bamboo", mul(STRAW, .92 + .08 * (i % 2)), False)
        if door or win: s = 1.015; lo, hi = (0, h * .74) if door else (h * .38, h * .72); F = lambda t, q: (x + r * s * math.cos(t), y + r * s * math.sin(t), z + q); m.face([F(a + .03, lo), F(b - .03, lo), F(b - .03, hi), F(a + .03, hi)], Q4, "white", (.36, .24, .16) if door else (1.0, .84, .42))
        if i % 2 == 0: m.pole(P(a, 0), P(a, h), .05, tint=OAK_D, n=5, caps=False)
    q = 20; ro = r * 1.42
    for l, (r0, z0, r1, z1) in enumerate(((ro, h - .22, r * .82, h + up * .52), (r * .82, h + up * .52, .05, h + up))):
        for i in range(q): a, b = math.tau * i / q, math.tau * (i + 1) / q; w = 1 + .02 * math.sin(i * 3); m.face([(x + r0 * w * math.cos(a), y + r0 * w * math.sin(a), z + z0), (x + r0 * w * math.cos(b), y + r0 * w * math.sin(b), z + z0), (x + r1 * math.cos(b), y + r1 * math.sin(b), z + z1), (x + r1 * math.cos(a), y + r1 * math.sin(a), z + z1)], [(i / 4, 0), ((i + 1) / 4, 0), ((i + 1) / 4, 1), (i / 4, 1)], "thatch", mul((1, .90, .66), .92 + .10 * (i % 2)), True)
    m.face([(x + ro * math.cos(math.tau * i / q), y + ro * math.sin(math.tau * i / q), z + h - .23) for i in range(q)][::-1], [(.5, .5)] * q, "thatch", (.62, .48, .30)); m.lathe((x, y, z + h + up - .06), [(.12, 0), (.16, .10), (.05, .22), (0, .34)], 8, "white", GOLD)


def wood_arm():
    """The arm of the lift: a post on the balcony, a beam 1.9 m out along +x with its wheel; the rope hangs from (1.75, 0, 2.05)."""
    m = Model("wood_arm"); m.box((0, 0, 1.15), (.26, .26, 2.3), "wood", OAK, .03); m.box((.80, 0, 2.30), (2.3, .22, .24), "wood", OAK, .03, along="x"); m.pole((.05, 0, 1.35), (1.05, 0, 2.2), .08, tint=OAK_D, n=6); m.box((0, 0, .06), (.7, .7, .12), "wood", OAK_D, .02)
    m.push((1.75, 0, 2.28), rx=math.pi / 2); m.lathe((0, 0, -.16), [(.08, 0), (.30, 0), (.24, .06), (.24, .26), (.30, .32), (.08, .32)], 18, "white", mul(OAK, 1.25)); m.lathe((0, 0, -.19), [(0, 0), (.09, 0), (.09, .38), (0, .38)], 10, "white", GOLD); m.pop(); return m


def wood_basket(fruit=False):
    """The basket of the lift, 1.3 m wide, on four ropes from the origin; its floor 1.75 below."""
    m = Model("wood_basket"); n = 14; lv = [(.42, -1.75), (.56, -1.55), (.64, -1.25), (.68, -1.08)]; P = lambda i, l: (lv[l][0] * math.cos(math.tau * i / n), lv[l][0] * math.sin(math.tau * i / n), lv[l][1])
    for l in range(3):
        for i in range(n): c = mul(STRAW, (.86, 1.0)[(i + l) % 2]); q = [P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)]; both(m, q, "bamboo", c, mul(c, .75), [(0, 0), (.3, 0), (.3, 1), (0, 1)])
    m.face([P(i, 0) for i in range(n)], [(.5, .5)] * n, "bamboo", mul(STRAW, .7)); m.face([P(i, 0) for i in range(n)][::-1], [(.5, .5)] * n, "bamboo", mul(STRAW, .6))
    for i in range(n): m.pole(P(i, 3), P(i + 1, 3), .05, strip="white", tint=ROPE_D if i % 2 else ROPE, n=5, caps=False)
    for i in (0, 4, 7, 11): m.pole((0, 0, 0), P(i, 3), .028, strip="white", tint=ROPE, n=5, caps=False)
    m.lathe((0, 0, -.08), [(0, 0), (.08, .02), (.08, .10), (0, .12)], 8, "white", (.44, .46, .52)); return m


def wood_fruit():
    """Oranges and mangoes heaped up as they lie in the basket (their middle at the origin, .5 m across)."""
    m = Model("wood_fruit"); r = random.Random(5)
    for k in range(11): a, q = k * 2.4, .13 * math.sqrt(k); c = [(1.0, .58, .12), (1.0, .72, .16), (.98, .50, .10)][k % 3]; m.lathe((q * math.cos(a), q * math.sin(a), .20 - q * .42 - .10), [(0, 0), (.10, .03), (.14, .12), (.10, .22), (0, .25)], 9, "white", [mul(c, .8), c, mul(c, 1.08), mul(c, 1.15), c])
    for k in range(5): a = k * 1.3; x, y = .30 * math.cos(a), .30 * math.sin(a); both(m, [(x * .5, y * .5, .28), (x + .06, y, .30), (x * 1.5, y * 1.5, .40), (x - .06, y, .34)], "white", LEAFS[k % 3])
    return m


def wood_station():
    """The station of the cable way: a red roof on four posts over an axle that has lost its wheel; the cable leaves to +x, 3 m up."""
    m = Model("wood_station"); [m.box((-1.3 + .52 * i, 0, .16), (.50, 2.8, .12), "wood", PLANK[i % 4], .02, along="y") for i in range(6)]
    for x in (-1.35, 1.35):
        for y in (-1.2, 1.2): m.box((x, y, .22), (.46, .46, .44), "white", (.64, .64, .68), .05); m.box((x, y, 1.65), (.24, .24, 2.6), "wood", OAK, .03)
    for y in (-1.2, 1.2): m.box((0, y, 2.95), (3.3, .22, .24), "wood", OAK, .03)
    for x in (-1.35, 1.35): m.box((x, 0, 2.95), (.22, 2.9, .24), "wood", OAK, .03)
    m.gable(0, 0, 4.2, 3.7, 2.95, 4.35, "tin", REDROOF, .09, ridge=.10)
    for y in (-.62, .62): m.box((0, y, .95), (.36, .22, 1.5), "wood", mul(OAK, 1.05), .04)
    m.pole((0, -.85, 1.45), (0, .85, 1.45), .09, strip="white", tint=(.46, .48, .54), n=10); m.pole((1.35, 0, 3.0), (1.9, 0, 3.0), .06, tint=OAK_D, n=6); return m


def wood_wheel():
    """The lost wooden wheel of the cable way, 1.1 m across, its axle at the origin along y."""
    m = Model("wood_wheel"); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, -.19), [(.10, 0), (.55, 0), (.55, .08), (.44, .13), (.44, .25), (.55, .30), (.55, .38), (.10, .38)], 26, "wood", OAK); m.lathe((0, 0, -.21), [(.10, 0), (.20, 0), (.20, .42), (.10, .42)], 14, "white", (.40, .28, .20)); m.pop(); return m


def wood_hang():
    """The hanging bridge over the gorge, 10 m along x: both ends hang there with ropes, its middle is gone from 3.4 to 6.6 (3.08)."""
    m = Model("wood_hang"); z = lambda x: -.9 * math.sin(math.pi * x / 10); r = random.Random(8)
    for x in (0, 10):
        for s in (-1, 1): m.box((x, s * .85, .55), (.30, .30, 1.7), "wood", OAK_D, .03); tie(m, x, s * .85, .9, .17); m.lathe((x, s * .85, 1.40), [(.18, 0), (.19, .09), (0, .17)], 8, "white", (.93, .93, .95))
    for a, b in ((0, 3.4), (6.6, 10)):
        k = a + .2
        while k < b: m.box((k, 0, z(k)), (.34, 1.5, .07), "wood", r.choice(PLANK), .015, tilt=(0, .09 * math.cos(math.pi * k / 10) * 3), along="y"); k += .42
        for s in (-1, 1):
            for i in range(7): t0, t1 = a + (b - a) * i / 7, a + (b - a) * (i + 1) / 7; m.pole((t0, s * .85, z(t0) + 1.0), (t1, s * .85, z(t1) + 1.0), .04, strip="white", tint=ROPE if i % 2 else ROPE_D, n=5, caps=False); m.pole((t0, s * .80, z(t0)), (t0, s * .85, z(t0) + 1.0), .025, strip="white", tint=ROPE, n=4, caps=False)
    return m


def wood_falls():
    """Falls in steps down a mossy cliff, 13 m wide and 9 m high, the front at y 0: three bands of water, white where they break."""
    m = Model("wood_falls"); r = random.Random(9)
    for x, w, h in ((-5.2, 3.0, 6.5), (-2.6, 2.4, 8.6), (1.4, 2.0, 7.4), (4.4, 3.4, 8.2), (0, 14, 3.0), (-6.6, 2.6, 4.2), (6.6, 2.4, 5.0)): m.box((x, 1.6 + r.uniform(0, .8), h / 2 - .6), (w, 2.6, h), "white", mix(r.choice(ROCK), (.44, .46, .50), .4), .35); m.box((x, 1.5, h - .55), (w * 1.02, 2.7, .28), "white", mul(MOSS, r.uniform(.9, 1.2)), .10)
    for x, w, z1, y in ((-.6, 1.9, 7.2, -.10), (-4.0, 1.1, 5.8, .1), (3.0, 1.2, 6.6, .0)):
        k = 6
        for i in range(k): c = (1, 1, 1) if i % 2 else (.74, .94, 1.0); a, b = x - w / 2 + w * i / k, x - w / 2 + w * (i + 1) / k; both(m, [(a, y - .55, -.6), (b, y - .55, -.6), (b, y - .20, z1), (a, y - .20, z1)], "white", c, c); both(m, [(a, y - .20, z1), (b, y - .20, z1), (b, y + 1.4, z1 + .15), (a, y + 1.4, z1 + .15)], "white", c, c)
        for i in range(5): m.lathe((x + r.uniform(-.6, .6) * w, y - .9 + r.uniform(-.3, .2), -.72), [(.42, 0), (.38, .16), (0, .30)], 8, "white", (.95, 1, 1))
    return m


def wood_squirrel():
    """A small brown squirrel that sits, .55 m high, looking to -y."""
    m = Model("wood_squirrel"); F, L = (.72, .42, .22), (.96, .82, .62); m.lathe((0, .02, 0), [(.0, 0), (.13, .03), (.15, .14), (.10, .28), (.05, .34)], 10, "white", F, squash=1.1); m.lathe((0, -.05, .30), [(0, 0), (.09, .04), (.105, .11), (.07, .18), (0, .21)], 10, "white", F, squash=1.15); m.lathe((0, -.11, .05), [(0, 0), (.08, .05), (.07, .16), (0, .20)], 8, "white", L)
    for s in (-1, 1): m.lathe((s * .055, -.03, .47), [(.03, 0), (.025, .05), (0, .09)], 6, "white", F); m.lathe((s * .045, -.155, .40), [(0, 0), (.018, .015), (0, .03)], 6, "white", (.10, .08, .08)); m.pole((s * .07, -.10, .20), (s * .03, -.19, .24), .025, strip="white", tint=F, n=5); m.lathe((s * .09, -.09, 0), [(.05, 0), (.045, .05), (0, .07)], 6, "white", L)
    P = [(0, .14, .06), (0, .27, .12), (0, .32, .28), (0, .28, .44), (0, .20, .50)]; W = [.05, .10, .12, .11, .05]
    for (a, b), (u, v) in zip(zip(P, P[1:]), zip(W, W[1:])): m.pole(a, b, u, v, strip="white", tint=mul(F, 1.18), n=8)
    m.baked = True; return m


def wood_logs():
    """Two fallen logs with moss and a small sign post of bamboo beside them."""
    m = Model("wood_logs"); m.pole((-1.1, 0, .20), (1.1, .15, .20), .20, tint=OAK_D, n=9); m.pole((-.7, .45, .17), (1.2, .55, .17), .17, tint=mul(OAK_D, 1.15), n=9); [m.lathe((x, .02, .34), [(.18, 0), (.12, .06), (0, .08)], 7, "white", MOSS, squash=.7) for x in (-.6, .3)]; return m


HANG = lambda x: -.9 * math.sin(math.pi * x / 10)


def wood_bits():
    """What hangs down where the bridge is broken (same origin as wood_hang); it goes when the bridge is mended."""
    m = Model("wood_bits"); z = HANG
    for x, d in ((3.4, .3), (6.6, -.3)): m.box((x + d, .1, z(x) - .5), (.32, 1.3, .07), "wood", PLANK[1], .01, tilt=(.5, .9), along="y"); m.pole((x, -.8, z(x) + 1), (x + d, -.7, z(x) - .8), .03, strip="white", tint=ROPE, n=5)
    return m


def wood_deck():
    """The middle of the hanging bridge, 3.2 m, new boards and ropes; its origin is where it hangs when it is whole (x 3.4 to 6.6 of wood_hang)."""
    m = Model("wood_deck"); z = HANG; k = 3.55
    while k < 6.6: m.box((k, 0, z(k)), (.34, 1.5, .07), "wood", mul(PLANK[int(k * 7) % 4], 1.12), .015, tilt=(0, .27 * math.cos(math.pi * k / 10)), along="y"); k += .42
    for s in (-1, 1):
        for i in range(6): t0, t1 = 3.4 + 3.2 * i / 6, 3.4 + 3.2 * (i + 1) / 6; m.pole((t0, s * .85, z(t0) + 1.0), (t1, s * .85, z(t1) + 1.0), .045, strip="white", tint=mul(ROPE, 1.08) if i % 2 else ROPE, n=5, caps=False); m.pole((t0, s * .80, z(t0)), (t0, s * .85, z(t0) + 1.0), .028, strip="white", tint=ROPE, n=4, caps=False)
        for t in (3.4, 6.6): tie(m, t, s * .85, z(t) + .95, .07)
    return m


def wood_cabin():
    """The hanging cabin of the cable way: a round bamboo basket one can stand in, its floor 3.3 m under the cable; roof of straw, some new boards aboard. Origin: on the cable."""
    m = Model("wood_cabin"); n = 16; F, B = -3.3, -2.45; lv = [(.92, F), (1.08, F + .28), (1.14, F + .60), (1.10, B)]; P = lambda i, l: (lv[l][0] * math.cos(math.tau * i / n), lv[l][0] * math.sin(math.tau * i / n), lv[l][1])
    for l in range(3):
        for i in range(n): c = mul(STRAW, (.84, 1.0)[(i + l) % 2]); both(m, [P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], "bamboo", c, mul(c, .75), [(0, 0), (.3, 0), (.3, 1), (0, 1)])
    m.lathe((0, 0, F - .05), [(.0, 0), (.94, 0), (.94, .08), (0, .08)], n, "wood", OAK)
    for l, w in ((0, .07), (3, .085)):
        for i in range(n): m.pole(P(i, l), P(i + 1, l), w, strip="bamboo", tint=BAM, n=6, caps=False)
    for i in range(6):
        a = math.tau * (i + .5) / 6; Q = [(1.12 * math.cos(a), 1.12 * math.sin(a), B), (1.16 * math.cos(a), 1.16 * math.sin(a), -1.6), (.98 * math.cos(a), .98 * math.sin(a), -.95), (.30 * math.cos(a), .30 * math.sin(a), -.48)]
        for u, v in zip(Q, Q[1:]): m.pole(u, v, .06, strip="bamboo", tint=mul(BAM, 1.08), n=6, caps=False)
        m.lathe(Q[0], [(.09, -.08), (.10, 0), (.09, .08)], 7, "white", ROPE)
    for l, (r0, z0, r1, z1) in enumerate(((1.28, -1.06, .70, -.68), (.76, -.72, .10, -.42))):
        for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; q = [(r0 * math.cos(a), r0 * math.sin(a), z0), (r0 * math.cos(b), r0 * math.sin(b), z0), (r1 * math.cos(b), r1 * math.sin(b), z1), (r1 * math.cos(a), r1 * math.sin(a), z1)]; both(m, q, "bamboo", mul(STRAW, (.90, 1.04)[i % 2]), mul(STRAW, .6), [(0, 0), (.3, 0), (.3, 1), (0, 1)])
    m.box((0, 0, -.28), (.10, .34, .42), "white", (.18, .52, .36), .02); [m.lathe((0, s * .18, -.10), [(0, -.02), (.05, 0), (0, .02)], 8, "white", GOLD) for s in (-1, 1)]
    m.push((0, 0, .02), rx=math.pi / 2); m.lathe((0, 0, -.12), [(.05, 0), (.30, 0), (.30, .05), (.23, .08), (.23, .16), (.30, .19), (.30, .24), (.05, .24)], 18, "wood", OAK); m.pop()
    for k in range(4): m.box((-.42, .40 - .04 * (k % 2), F + .12 + .11 * k), (.86, .34, .10), "wood", PLANK[k % 4], .015, along="x")
    for x in (-.66, -.18): m.pole((x, .20, F + .08), (x, .60, F + .54), .03, strip="white", tint=ROPE, n=5)
    return m


def wood_mast():
    """A mast that carries the cable, 6 m high, with an arm; the cable lies at the origin of x and y, 6 m up."""
    m = Model("wood_mast"); m.box((0, .8, .15), (.9, .9, .3), "white", (.62, .62, .66), .06); m.pole((0, .8, 0), (0, .8, 6.3), .17, .13, tint=OAK_D, n=9); m.pole((0, .95, 6.1), (0, -.25, 6.1), .09, tint=OAK, n=7); m.pole((0, .8, 5.0), (0, .15, 6.05), .07, tint=OAK, n=6); m.lathe((0, .8, 6.3), [(.18, 0), (.18, .06), (0, .22)], 9, "tin", REDROOF); [m.lathe((0, .8, z), [(.19, 0), (.20, .05), (.19, .10)], 9, "white", ROPE) for z in (1.5, 1.62, 4.0)]
    m.push((0, 0, 6.0), rx=math.pi / 2); m.lathe((0, 0, -.07), [(.04, 0), (.17, 0), (.12, .07), (.17, .14), (.04, .14)], 12, "wood", OAK); m.pop(); return m


def wood_winch():
    """The stand of a winch, .95 m to its axle (which is isle_crank): two cheeks on a sledge with iron at the corners."""
    m = Model("wood_winch"); m.box((0, 0, .10), (1.5, 1.05, .20), "wood", OAK_D, .04)
    for s in (-1, 1): m.box((s * .66, 0, .60), (.20, .60, .90), "wood", OAK, .05); m.box((s * .66, 0, 1.0), (.22, .34, .26), "wood", mul(OAK, 1.1), .06); m.box((s * .66, -.31, .30), (.24, .04, .22), "white", (.44, .46, .52), .01); [m.lathe((s * .66, y, .20), [(.06, 0), (.05, .05), (0, .07)], 7, "white", (.62, .64, .70)) for y in (-.42, .42)]
    return m


def isle_pulley():
    """The second part of the great bridge: a golden pulley in its fork with an emerald, 1.4 m high, flat to the front (-y)."""
    m = Model("isle_pulley"); m.push((0, 0, .60), rx=math.pi / 2); m.lathe((0, 0, -.12), [(.15, 0), (.52, 0), (.52, .06), (.43, .10), (.43, .14), (.52, .18), (.52, .24), (.15, .24)], 36, "white", GOLD); m.lathe((0, 0, .12), [(.46, 0), (.44, .02), (.38, .02), (.36, 0)], 36, "white", (1, .90, .55))
    m.lathe((0, 0, -.16), [(0, .44), (.13, .47), (.19, .41), (.19, .05), (.13, 0), (0, .02)], 8, "white", [(.72, 1, .82), (.36, .96, .58), (.06, .62, .34), (.06, .62, .34), (.36, .96, .58), (.72, 1, .82)]); m.pop()
    for s in (-1, 1): m.box((0, s * .19, .88), (.20, .05, .80), "white", mul(GOLD, .92), .02); m.lathe((0, s * .19, 1.02), [(0, -.045), (.05, 0), (0, .045)], 8, "white", (1, .94, .66))
    m.box((0, 0, 1.28), (.26, .46, .10), "white", mul(GOLD, .95), .03); n = 14
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.15 * math.cos(a), 0, 1.47 + .15 * math.sin(a)), (.15 * math.cos(b), 0, 1.47 + .15 * math.sin(b)), .042, strip="white", tint=GOLD, n=7, caps=False)
    m.baked = True; return m
