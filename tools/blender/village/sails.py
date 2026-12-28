"""Stage 3, the fifth island: the island of sails (no real place): a coast full of wind, a dock with a brass wind dial, an open sail maker's shop, a gorge with the sea in it for the
hanging bridge, a wind mill with four arms of cloth, and the inside of that mill. Pictures to aim at: art_source/plans/stage3/concept/13 to 15. Here x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, petals, arch, opening, tiles, hull, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS, SAND, SAND_L
from coral import rock, tie, seg, inside, ROCK, ROPE, ROPE_D, PLANK, REDROOF, BEACH, BEACH_D
from bamboo import GRASS, EARTH, MOSS, ease, line
from gears import cog, BRASS, COPPER

ALL = ["sail_land", "sail_dial", "sail_arrow", "sail_sock", "sail_flag", "sail_shop", "sail_bench", "sail_rolls", "sail_mill", "sail_arm", "sail_cloth_sun", "sail_cloth_waves", "sail_cloth_stripes", "sail_folded", "sail_toy", "sail_jib_sun", "sail_jib_waves", "sail_jib_stripes",
    "sail_frame", "sail_lamp", "sail_room", "sail_panel", "sail_pull", "sail_steps", "isle_wing"]
SHORE = [(-17, 6.6), (-12, 6.2), (-8, 6.6), (-3, 7.4), (1.0, 6.4), (2.4, 2.0), (2.2, -4), (2.0, -12), (-3, -15.5), (-12, -14.5), (-18.5, -9), (-19, 0)]
SHORE2 = [(9.6, 5.4), (14, 6.8), (19, 5.6), (21.5, 0), (21, -10), (15, -16), (9.6, -14), (9.0, -6), (9.2, 1)]
WAY = [(-12.4, 5.6), (-8.6, 4.4), (-4.6, 4.2), (-1.4, 3.6), (-.4, 1.4), (-.4, -1.4)]
WAY2 = [(10.6, -7.8), (12.4, -7.2), (14.0, -7.4)]
BLUE, WHITE_ = (.16, .52, .80), (1.0, .97, .88)


def height(x, z):
    p = Vector((x, z)); h = -9
    for k, SH in enumerate((SHORE, SHORE2)):
        S = [Vector(q) for q in SH]; d = min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, SH) else -1); a = -.02 - .55 * ease((1.2 - d) / 2.2) - max(0, -d - .8) * .5
        up = 3.45 * ease((-4.6 - z) / 1.7) * (1 if k else ease((x + 13.5) / 2.4)) if k == 0 else 3.45 * ease((-4.4 - z) / 1.8); h = max(h, a + up * ease((d + .4) / 1.0))
    return h


def sail_land():
    """The island, 44 x 26 m: a low coast with a sandy way, a rocky height behind it, between both heights the sea runs in (x 2.4 to 9): there hangs the bridge at 3.45."""
    m = Model("sail_land"); W = [Vector(p) for p in WAY]; W2 = [Vector(p) for p in WAY2]; st = .85; X0, X1, Z0, Z1 = -21, 24, -18, 10; N, K = int((X1 - X0) / st), int((Z1 - Z0) / st); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            x, z = X0 + st * i, Z0 + st * j; p = Vector((x, z)); h = height(x, z); H[i, j] = h; n = math.sin(x * .8 + 1.7 * math.sin(z * .6)) * math.cos(z * .7); w = min(line(p, W), line(p, W2)); g = mix(GRASS[0], GRASS[2], .5 + .5 * n); g = mix(EARTH, g, ease((w - .9 - .2 * n) / .8)); g = mix(BEACH_D, g, ease((h + .05 + .06 * n) / .10) if z > 2 else 1); C[i, j] = mix((.42, .80, .78), mix(BEACH_D, g, ease((h + .30) / .22)), ease((h + .75) / .3))
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) < -1.4: continue
            steep = max(H[k] for k in q) - min(H[k] for k in q); c = [C[k] if steep < .75 else mix((.62, .56, .54), MOSS, .22 + .24 * math.sin(k[0] * 2.1 + k[1])) for k in q]; m.face([(X0 + st * a, -(Z0 + st * b), H[a, b]) for a, b in q], Q4, "white", c, steep < .75)
    r = random.Random(14)
    for x, z, s in ((-16.4, 6.6, 1.1), (-7, 7.0, .7), (1.6, 6.6, .9), (2.6, 3.0, 1.0), (2.8, -1.0, 1.2), (2.6, -5.4, 1.4), (2.6, -10, 1.3), (9.0, 5.0, 1.0), (8.8, 1.4, 1.2), (8.8, -2.6, 1.3), (8.8, -5.6, 1.4), (9.2, -11, 1.4), (16.6, 6.8, 1.0), (21, 2.6, 1.2), (-18.6, -3, 1.3), (-15.4, -4.4, 1.3), (-11.6, -4.6, 1.0), (-6.4, -4.6, 1.1), (-3.0, -4.7, .8), (12.4, -4.6, 1.0), (17.4, -4.6, 1.2), (5.0, -14.5, 1.2), (4.6, 8.4, .7), (6.8, 6.8, .6)): rock(m, x, -z, max(-.9, height(x, z) - .4), s, r, mix(r.choice(ROCK), MOSS, r.uniform(.05, .3)))
    m.baked = True; return m


def sail_steps():
    """Steps of stone, 12 of them, 1.9 m wide: from the origin 3.45 up and 4.0 back (+y)."""
    m = Model("sail_steps"); r = random.Random(3)
    for k in range(12): z = 3.45 * (k + 1) / 12; m.box((0, .17 + .335 * k, z / 2 - .3), (1.9, .39, z + .6), "white", mix(r.choice([(.70, .68, .66), (.64, .62, .62)]), MOSS, r.uniform(0, .14)), .04); [rock(m, s * 1.15, .17 + .335 * k, z - .45, r.uniform(.24, .36), r, mix(r.choice(ROCK), MOSS, .25)) for s in (-1, 1) if k % 2 == (s > 0)]
    return m


def sail_dial():
    """The brass wind dial of the dock, 3.6 m high: a foot, a round face .62 across its radius at 1.7 with twelve marks (no writing; the arrow is sail_arrow), a mast for the wind sock at 3.45."""
    m = Model("sail_dial"); m.lathe((0, 0, 0), [(.62, 0), (.62, .14), (.44, .24), (.30, .50), (.16, .72), (.14, 1.0)], 18, "white", [mul(BRASS, .85), BRASS, BRASS, mul(BRASS, .9), BRASS, BRASS]); m.push((0, -.02, 1.7), rx=math.pi / 2); m.lathe((0, 0, -.12), [(0, 0), (.70, 0), (.74, .06), (.74, .20), (.64, .26), (.62, .20), (0, .20)], 32, "white", [BRASS, BRASS, BRASS, BRASS, mul(BRASS, 1.12), (.34, .30, .26), (.42, .36, .30)]); m.pop()
    for k in range(12): a = math.tau * k / 12; m.box((.53 * math.cos(a), -.115, 1.7 + .53 * math.sin(a)), (.09 if k % 3 == 0 else .05, .02, .09 if k % 3 == 0 else .05), "white", (1, .90, .60))
    m.pole((0, .06, 2.3), (0, .06, 3.5), .055, strip="white", tint=BRASS, n=9); m.lathe((0, .06, 3.5), [(.10, 0), (.12, .07), (.05, .14), (.08, .22), (0, .34)], 10, "white", GOLD); return m


def sail_arrow():
    """The arrow of the dial, .9 m long, its middle at the origin, pointing to +x, flat to the front."""
    m = Model("sail_arrow"); f = [(-.42, .05), (.12, .05), (.12, .16), (.44, 0), (.12, -.16), (.12, -.05), (-.42, -.05)]; m.face([(x, -.03, z) for x, z in f][::-1], [(.5, .5)] * 7, "white", (1, .80, .30)); m.face([(x, .0, z) for x, z in f], [(.5, .5)] * 7, "white", BRASS); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(.09, 0), (.09, .06), (0, .08)], 12, "white", GOLD); m.pop(); m.baked = True; return m


def sail_sock():
    """The wind sock, 1.9 m long, striped red and white, blown out to +x from its ring at the origin."""
    m = Model("sail_sock"); n = 14; L = 6; R = lambda k: .34 - .036 * k; X = lambda k: .12 + .31 * k; Z = lambda k: -.10 * math.sin(k * .9) - .02 * k
    for k in range(L):
        for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; c = (.90, .22, .20) if k % 2 == 0 else WHITE_; P = lambda t, q: (X(q), R(q) * math.cos(t), Z(q) + R(q) * math.sin(t)); both(m, [P(a, k), P(b, k), P(b, k + 1), P(a, k + 1)], "white", c, mul(c, .72))
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.12, .34 * math.cos(a), .34 * math.sin(a)), (.12, .34 * math.cos(b), .34 * math.sin(b)), .03, strip="white", tint=BRASS, n=5, caps=False)
    for a in (0, 2.1, 4.2): m.pole((-.04, 0, 0), (.12, .34 * math.cos(a), .34 * math.sin(a)), .015, strip="white", tint=ROPE_D, n=4)
    m.baked = True; return m


def sail_flag():
    """A long pennant of cloth, 1.7 m, cream so that the game can give it a colour of its own, blown to +x from its mast at the origin; two tails."""
    m = Model("sail_flag"); n = 8; Z = lambda f: .10 * math.sin(f * 5.4); Y = lambda f: .16 * math.sin(f * 6.0 + .8) * f
    for i in range(n): a, b = i / n, (i + 1) / n; w = lambda f: .30 - .06 * f; both(m, [(1.5 * a, Y(a), Z(a) - w(a)), (1.5 * b, Y(b), Z(b) - w(b)), (1.5 * b, Y(b), Z(b) + w(b)), (1.5 * a, Y(a), Z(a) + w(a))], "white", mul((1, 1, 1), 1 if i % 2 else .90), (.80, .80, .80))
    for s in (-1, 1): both(m, [(1.5, Y(1), Z(1)), (1.95, .05, Z(1) + s * .30), (1.5, Y(1), Z(1) + s * .24)], "white", (.96, .96, .96), (.78, .78, .78))
    m.baked = True; return m


def triangle(m, P, y, kind, k=1.0):
    """A sail with three corners P (x, z): cream cloth, blue hem, and on it a sun, waves or stripes."""
    A, B, C = (Vector(p) for p in P); both(m, [(p.x, y, p.y) for p in (A, B, C)], "white", WHITE_, mul(WHITE_, .84)); c = (A + B + C) / 3; out = -.012; R = min(seg(c, a, b) for a, b in ((A, B), (B, C), (C, A)))
    deco(m, kind, lambda f, g: A.lerp(B, f).lerp(C, g), c, R, y, k)
    for a, b in ((A, B), (B, C), (C, A)): m.pole((a.x, y, a.y), (b.x, y, b.y), .022 * k, strip="white", tint=BLUE, n=5, caps=False)
    for p in (A, B, C): m.push((p.x, y, p.y), rx=math.pi / 2); m.lathe((0, 0, -.03 * k), [(.02 * k, 0), (.05 * k, 0), (.05 * k, .06 * k), (.02 * k, .06 * k)], 9, "white", GOLD); m.pop()


def deco(m, kind, at, c, R, y, k=1.0):
    """What a cloth bears; `at`(f, g): f along its foot, g up to its top."""
    lay = lambda pts, o, t: both(m, [(p[0], y - o, p[1]) for p in pts], "white", t, t) or both(m, [(p[0], y + o, p[1]) for p in pts], "white", t, t)
    if kind == "sun":
        q = 20; lay([(c.x + R * .44 * math.cos(math.tau * i / q), c.y + R * .44 * math.sin(math.tau * i / q)) for i in range(q)], .014 * k, (1, .74, .16))
        for i in range(12): a = math.tau * i / 12; P = lambda t, s: (c.x + R * s * math.cos(t), c.y + R * s * math.sin(t)); lay([P(a - .13, .54), P(a, .86), P(a + .13, .54)], .013 * k, (1, .66, .12))
        for i in range(6): f0, f1 = .08 + .14 * i, .08 + .14 * (i + 1); a, b, d = at(f0, .03), at(f1, .03), at((f0 + f1) / 2, .13); lay([(a.x, a.y), (b.x, b.y), (d.x, d.y)], .013 * k, BLUE)
    elif kind == "waves":
        for j, g in enumerate((.06, .27, .48, .67)):
            n = 14; w = .055
            for i in range(n): f0, f1 = .05 + .9 * i / n, .05 + .9 * (i + 1) / n; z = lambda f: g + .035 * math.sin(f * 20 + j * 1.6); a, b, d, e = at(f0, z(f0)), at(f1, z(f1)), at(f1, z(f1) + w), at(f0, z(f0) + w); lay([(a.x, a.y), (b.x, b.y), (d.x, d.y), (e.x, e.y)], .013 * k, BLUE if j % 2 == 0 else (.30, .74, .86))
    else:
        for j in range(4): g0, g1 = .02 + .24 * j, .14 + .24 * j; a, b, d, e = at(.02, g0), at(.98, g0), at(.98, min(g1, .96)), at(.02, min(g1, .96)); lay([(a.x, a.y), (b.x, b.y), (d.x, d.y), (e.x, e.y)], .013 * k, ((.90, .24, .22), (1, .74, .18), (.20, .66, .50), (.46, .34, .76))[j])


def sail_shop():
    """The sail maker's shop, 7 x 5 m, open to -y: a tiled roof, a striped awning at the left, shelves with rolls of cloth, three sails on the back wall, lanterns, a turquoise banner with a sail; floor .25 up."""
    m = Model("sail_shop"); r = random.Random(8); [m.box((-3.3 + .5 * i, 0, .15), (.48, 5.0, .20), "wood", PLANK[i % 4], .012, along="y") for i in range(14)]; m.box((0, -2.75, .06), (4.0, .6, .14), "white", (.72, .70, .68), .03)
    for x in (-3.3, 3.3):
        for y in (-2.3, 2.3): m.box((x, y, .30), (.5, .5, .6), "white", (.70, .68, .66), .06); m.box((x, y, 1.95), (.26, .26, 2.9), "wood", OAK, .03)
    for i in range(14): m.box((-3.05 + .47 * i, 2.36, 1.75), (.45, .10, 3.0), "wood", mul(PLANK[(i * 3) % 4], .84 + .06 * (i % 2)), .01, along="z")
    for i in range(9): m.box((3.34, 2.1 - .5 * i, 1.0), (.10, .46, 1.6), "wood", mul(PLANK[(i * 3) % 4], .9), .01, along="z")
    for y in (-2.3, 2.3): m.box((0, y, 3.45), (7.2, .26, .30), "wood", OAK, .03)
    m.gable(0, 0, 8.0, 6.2, 3.55, 5.3, "tiles", (.90, .50, .34), .12, ridge=.14); [m.box((x, -3.02, 3.62), (.14, .14, .24), "wood", OAK_D, .01) for x in (-3.4, -1.7, 0, 1.7, 3.4)]; m.box((0, -3.10, 3.50), (8.0, .10, .20), "white", TEAL, .02)
    for i in range(8): a, b = -5.6 + .29 * i, -5.6 + .29 * (i + 1); c = WHITE_ if i % 2 else (.18, .46, .74); both(m, [(a, -2.5, 2.35 + .11 * i), (b, -2.5, 2.35 + .11 * (i + 1)), (b, 1.6, 2.35 + .11 * (i + 1)), (a, 1.6, 2.35 + .11 * i)], "white", c, mul(c, .75)); both(m, [(a, -2.5, 2.35 + .11 * i), (b, -2.5, 2.35 + .11 * (i + 1)), ((a + b) / 2, -2.52, 2.10 + .11 * i)], "white", c, mul(c, .8))
    [m.pole((-5.5, y, 0), (-5.5, y, 2.4), .07, tint=OAK, n=6) for y in (-2.4, 1.5)]
    for k in range(3):                                      # shelves at the left with rolls
        m.box((-2.35, 2.0, .95 + .72 * k), (1.7, .56, .07), "wood", OAK_D, .01); [(m.push((-3.0 + .34 * j, 1.98, 1.13 + .72 * k), rx=math.pi / 2), m.lathe((0, 0, -.25), [(0, 0), (.15, 0), (.15, .50), (0, .50)], 12, "white", mul([(.90, .30, .32), (1, .72, .22), (.20, .60, .74), (.56, .40, .80), (.36, .70, .44)][(j + 2 * k) % 5], 1)), m.pop()) for j in range(5)]
    for x, kind in ((-.55, "waves"), (.85, "stripes"), (2.25, "sun")): triangle(m, [(x - .55, 1.55), (x + .55, 1.55), (x - .10, 3.05)], 2.24, kind, .8)
    m.lathe((2.75, .3, .25), [(.42, 0), (.50, .38), (.48, .48)], 14, "bamboo", (.90, .74, .42)); m.lathe((2.75, .3, .50), [(.40, .10), (.30, .22), (0, .26)], 10, "white", (.96, .90, .78)); [lamp(m, x, -2.2, 3.35, 1.3, .3) for x in (-2.4, 2.4)]
    m.pole((3.9, -2.6, 0), (3.9, -2.6, 3.0), .08, tint=OAK, n=7); m.pole((3.9, -2.6, 2.85), (4.95, -2.6, 2.85), .05, strip="white", tint=GOLD, n=6); both(m, [(4.0, -2.62, 1.2), (4.45, -2.62, .95), (4.9, -2.62, 1.2), (4.9, -2.62, 2.82), (4.0, -2.62, 2.82)], "white", TEAL, mul(TEAL, .8)); triangle(m, [(4.18, 1.75), (4.72, 1.75), (4.42, 2.45)], -2.65, "plain", .4); m.box((4.45, -2.65, 1.62), (.62, .02, .10), "white", GOLD)
    m.baked = True; return m


def sail_bench():
    """The work table of the shop, 2.9 x 1.3 m, 1.02 high: spools of thread, a cushion with pins, a pair of shears."""
    m = Model("sail_bench"); m.box((0, 0, .98), (2.9, 1.3, .10), "wood", OAK, .02); [m.box((sx * 1.3, sy * .52, .48), (.14, .14, .94), "wood", OAK_D, .02) for sx in (-1, 1) for sy in (-1, 1)]; m.box((0, 0, .32), (2.6, .9, .06), "wood", OAK_D, .01)
    for x, y, c in ((1.22, .38, (.90, .28, .26)), (1.22, .08, (.22, .52, .82)), (-1.26, .42, (1, .74, .22))): m.lathe((x, y, 1.03), [(.10, 0), (.10, .03), (.06, .04), (.085, .06), (.085, .22), (.06, .24), (.10, .25), (.10, .28), (0, .28)], 12, "white", [PLANK[0], PLANK[0], c, c, c, c, PLANK[0], PLANK[0], PLANK[0]])
    m.lathe((-1.22, -.36, 1.03), [(.13, 0), (.15, .06), (.10, .14), (0, .16)], 12, "white", (.92, .34, .40)); [(m.pole((-1.22 + .05 * math.cos(k * 1.3), -.36 + .05 * math.sin(k * 1.3), 1.15), (-1.22 + .10 * math.cos(k * 1.3), -.36 + .10 * math.sin(k * 1.3), 1.27), .006, strip="white", tint=(.8, .8, .85), n=4), m.lathe((-1.22 + .10 * math.cos(k * 1.3), -.36 + .10 * math.sin(k * 1.3), 1.26), [(0, 0), (.02, .02), (0, .04)], 6, "white", [(1, .8, .2), (.2, .6, .8), (1, 1, 1)][k % 3])) for k in range(5)]
    return m


def sail_rolls():
    """A roll of cloth for the table, .9 m long along x, cream (the game colours it), the end of the cloth hanging to -y."""
    m = Model("sail_rolls"); m.push((0, 0, .17), ry=math.pi / 2); m.lathe((0, 0, -.45), [(0, 0), (.17, 0), (.17, .90), (0, .90)], 16, "white", (1, 1, 1)); m.pop(); both(m, [(-.44, -.10, .30), (.44, -.10, .30), (.44, -.52, .02), (-.44, -.52, .02)], "white", (.95, .95, .95), (.8, .8, .8)); m.baked = True; return m


def sail_mill():
    """The wind mill, 10 m high: a round stone tower with a turquoise band, a balcony, a tiled cap, an arched door with steps, lit round windows; its axle comes out at (0, -2.05, 7.3) for the four arms."""
    m = Model("sail_mill"); r = random.Random(6); R = lambda z: 2.35 - .125 * z
    for i in range(6): a, b = 1.05 * i, 1.05 * (i + 1); m.lathe((0, 0, 0), [(R(a), a), (R(b), b)], 22, "plaster", [mul(SAND_L, .90 + .02 * i), mul(SAND_L, .93 + .015 * i)], u_rep=2)
    for k in range(34): a, z = r.uniform(0, 6.28), r.uniform(.2, 5.6); m.push((0, 0, 0), rot=a); m.box((0, -R(z) - .005, z), (.44, .05, .22), "white", mix(SAND, (.74, .70, .66), r.random()), .03); m.pop()
    m.lathe((0, 0, 4.55), [(R(4.55) + .02, 0), (R(4.55) + .06, .04), (R(5.0) + .06, .44), (R(5.0) + .02, .48)], 24, "white", TEAL); [(m.push((0, 0, 0), rot=math.tau * k / 14), star(m, (0, -R(4.8) - .08, 4.78), (1, 0, 0), (0, 0, 1), .15, (1, .92, .62), None, 8), m.pop()) for k in range(14)]
    m.lathe((0, 0, 3.0), [(R(3), 0), (2.95, .02), (2.95, .16), (R(3), .18)], 24, "wood", OAK, u_rep=4); [(m.box((2.82 * math.cos(math.tau * k / 18), 2.82 * math.sin(math.tau * k / 18), 3.55), (.10, .10, .78), "wood", OAK_D, .01), m.pole((2.82 * math.cos(math.tau * k / 18), 2.82 * math.sin(math.tau * k / 18), 3.92), (2.82 * math.cos(math.tau * (k + 1) / 18), 2.82 * math.sin(math.tau * (k + 1) / 18), 3.92), .05, tint=OAK, n=5, caps=False)) for k in range(18)]
    m.lathe((0, 0, 6.3), [(1.60, -.04), (1.98, 0), (1.98, .14), (1.62, .20)], 22, "wood", OAK, u_rep=4); m.lathe((0, 0, 6.5), [(1.90, 0), (1.70, .75), (1.20, 1.65), (.60, 2.45), (.12, 2.95)], 22, "tiles", (.88, .42, .32), u_rep=5); m.lathe((0, 0, 9.4), [(.16, 0), (.20, .10), (.09, .20), (.14, .34), (0, .62)], 10, "white", GOLD)
    m.pole((0, -.8, 7.3), (0, -2.05, 7.3), .20, strip="wood", tint=OAK_D, n=10); m.box((0, -1.5, 7.3), (.62, .9, .62), "wood", OAK, .05)
    m.push((0, -R(.6) + .06, 0)); opening(m, 0, .30, 1.15, 2.05, 0, (.12, .50, .50), GOLD, 7, .12, .14); m.pop(); [m.box((0, -R(0) - .28 - .34 * k, .10 * (3 - k) / 2 + .0), (2.0 + .3 * k, .40, .10 * (3 - k)), "white", (.74, .70, .66), .03) for k in range(3)]
    for a, z in ((-.62, 2.2), (.62, 2.2), (0, 5.7)): m.push((0, 0, 0), rot=a); m.push((0, -R(z) - .02, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(.34, 0), (.34, .06), (.26, .07), (0, .04)], 16, "white", [GOLD, GOLD, (1, .84, .42), (1, .92, .62)]); m.pop(); m.pop()
    for x, y, z, a, h, n in ((-2.0, -1.5, .45, .8, .55, 24), (2.1, -1.4, .45, .8, .55, 24)): petals(m, (x, y, z), (a, .5, h), n, r, big=.13, pinks=[(.94, .26, .24), (.98, .40, .32), (1, .56, .44)])
    lamp(m, -1.15, -2.45, 2.7, 1.1, .15); lamp(m, 1.15, -2.45, 2.7, 1.1, .15); m.baked = True; return m


ARM = 3.5


def sail_arm():
    """One arm of the mill without its cloth, 3.6 m up from the origin: a spar with a light frame to its right (+x), 1.5 wide."""
    m = Model("sail_arm"); m.pole((0, 0, 0), (0, 0, ARM + .1), .085, .055, tint=OAK_D, n=8)
    for z, w in ((.75, .95), (ARM, 1.55)): m.pole((0, -.02, z), (w, -.02, z), .045, tint=OAK, n=6)
    m.pole((.95, -.02, .75), (1.55, -.02, ARM), .04, tint=OAK, n=6); [m.pole((0, .03, z), (.95 + .6 * (z - .75) / (ARM - .75), .03, z), .022, tint=OAK, n=5) for z in (1.45, 2.15, 2.85)]; m.lathe((1.55, -.02, ARM - .05), [(0, 0), (.08, .04), (.08, .10), (0, .14)], 8, "white", GOLD); return m


def cloth(kind):
    """The cloth of one arm, spread in its frame (same origin as sail_arm), with the pattern of the child's own little boat."""
    m = Model("sail_cloth_" + kind); W = lambda z: .92 + .6 * (z - .75) / (ARM - .75); n = 5
    for i in range(n):
        a, b = .80 + (ARM - .85) * i / n, .80 + (ARM - .85) * (i + 1) / n; y = lambda z: -.05 - .10 * math.sin(math.pi * (z - .8) / (ARM - .85)); both(m, [(.05, y(a), a), (W(a), y(a) - .03, a), (W(b), y(b) - .03, b), (.05, y(b), b)], "white", mul(WHITE_, 1 if i % 2 else .97), mul(WHITE_, .82))
    c = Vector((.66, 2.35)); deco(m, kind, lambda f, g: Vector((.08 + (W(.8 + (ARM - .85) * g) - .12) * f, .80 + (ARM - .85) * g)), c, .72, -.165, 1.4)
    for a, b in (((.05, .8), (W(.8), .8)), ((W(.8), .8), (W(ARM - .05), ARM - .05)), ((.05, ARM - .05), (W(ARM - .05), ARM - .05))): m.pole((a[0], -.08, a[1]), (b[0], -.08, b[1]), .030, strip="white", tint=BLUE, n=5, caps=False)
    m.baked = True; return m


def sail_cloth_sun(): return cloth("sun")
def sail_cloth_waves(): return cloth("waves")
def sail_cloth_stripes(): return cloth("stripes")


def sail_folded():
    """The cloth of an arm rolled up against its spar and tied (same origin)."""
    m = Model("sail_folded"); m.pole((.12, -.06, .85), (.12, -.06, ARM - .1), .13, .13, strip="white", tint=WHITE_, n=10); [m.lathe((.12, -.06, z), [(.15, 0), (.17, .03), (.15, .06)], 10, "white", ROPE_D) for z in (1.0, 1.7, 2.4, 3.1)]; m.baked = True; return m


def sail_toy():
    """The child's own small boat, 1.1 m long, its bow at +x, on two feet, with a mast and without a sail (sail_jib_*: same origin)."""
    m = Model("sail_toy"); m.push((0, 0, .16), scale=.34); hull(m, 1.6, .62, .60, [mul(OAK, .8), mul(OAK, 1.1), PLANK[0]], up=.5, n=12); m.box((0, 0, .40), (2.2, .9, .06), "wood", mul(OAK, 1.15), .01, along="x"); m.pop(); m.pole((.05, 0, .22), (.05, 0, 1.45), .028, .02, tint=OAK_D, n=7); m.lathe((.05, 0, 1.45), [(.03, 0), (.045, .03), (0, .08)], 8, "white", GOLD); return m


def jib(kind):
    m = Model("sail_jib_" + kind); triangle(m, [(-.52, .46), (.50, .46), (.05, 1.40)], -.02, kind, .7); m.pole((-.54, 0, .45), (.52, 0, .45), .018, tint=OAK, n=6); m.baked = True; return m


def sail_jib_sun(): return jib("sun")
def sail_jib_waves(): return jib("waves")
def sail_jib_stripes(): return jib("stripes")


def sail_frame():
    """The way in to the hanging bridge: two posts 3.4 m high with a beam, 3.4 m wide, hooks for four lanterns (sail_lamp at x -1.05, -.35, .35, 1.05, z 3.05), a brass winch at the right whose axle is at (2.25, -.1, .95)."""
    m = Model("sail_frame"); [(m.box((s * 1.6, 0, 1.7), (.28, .28, 3.4), "wood", OAK, .03), tie(m, s * 1.6, 0, 1.0, .19), m.box((s * 1.6, 0, .12), (.6, .6, .3), "white", (.70, .68, .66), .06)) for s in (-1, 1)]; m.box((0, 0, 3.35), (4.0, .30, .28), "wood", OAK_D, .03); [m.pole((s * 1.6, 0, 2.7), (s * 1.0, 0, 3.25), .07, tint=OAK, n=6) for s in (-1, 1)]; [m.pole((x, 0, 3.22), (x, 0, 3.05), .02, strip="white", tint=BRASS, n=5) for x in (-1.05, -.35, .35, 1.05)]
    m.box((2.25, .1, .14), (1.2, 1.2, .28), "white", (.70, .68, .66), .06); [m.box((2.25 + s * .42, .1, .65), (.16, .56, .90), "white", BRASS, .05) for s in (-1, 1)]; return m


def sail_lamp():
    """A lantern that hangs from its ring at the origin, .75 m, its glass pale (its light is the game's)."""
    m = Model("sail_lamp"); lamp(m, 0, 0, 0, 1.6, .10); return m


def sail_room():
    """The inside of the mill, 12 m wide, 6.5 m high, open to -y: a round room of wood and plaster, three round windows on the sea, great wooden gears on a post, a work bench at the right, lanterns; the panel with four ropes is sail_panel."""
    m = Model("sail_room"); n = 16; R = 6.0; H = 6.6; P = lambda t, z, q=R: (q * math.cos(t), q * .80 * math.sin(t) + .5, z)
    for i in range(n): a, b = math.radians(-10 + 200 * i / n), math.radians(-10 + 200 * (i + 1) / n); m.face([P(b, 0), P(a, 0), P(a, H), P(b, H)], [(0, 0), (.6, 0), (.6, 2), (0, 2)], "plaster", [mul(SAND_L, .74), mul(SAND_L, .74), mul(SAND_L, .50), mul(SAND_L, .50)]); m.face([P(b, 0, R - .03), P(a, 0, R - .03), P(a, 1.2, R - .03), P(b, 1.2, R - .03)], [(0, 0), (.6, 0), (.6, 1), (0, 1)], "wood", mul(OAK, .85)); m.pole(P(a, 0, R - .06), P(a, H, R - .06), .09, tint=OAK_D, n=5, caps=False) if i % 4 == 0 else None
    for t in (40, 90, 140): a = math.radians(t); m.push(P(a, 3.1, R - .10), rot=a - math.pi / 2); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(.95, 0), (.95, .12), (.80, .14), (.78, .04), (0, .04)], 26, "wood", OAK); m.lathe((0, 0, .05), [(.78, 0), (0, .001)], 26, "white", [(.42, .78, .92), (.86, .97, 1)], blend=True); m.pop(); [m.box((0, -.10, 0), s, "wood", OAK_D) for s in ((1.56, .05, .07), (.07, .05, 1.56))]; m.pop()
    m.face([(R * math.cos(math.tau * i / 28), R * .82 * math.sin(math.tau * i / 28) + .3, 0) for i in range(28)], [(R * math.cos(math.tau * i / 28) / 2, R * math.sin(math.tau * i / 28) / 2) for i in range(28)], "wood", mul(OAK, .95))
    for y in (-.6, 2.0): m.box((0, y, 5.9), (11, .30, .36), "wood", OAK_D, .04)
    m.pole((-3.4, 2.6, 0), (-3.4, 2.6, 6), .22, tint=OAK_D, n=10); m.box((3.7, 1.6, .92), (2.0, .9, .10), "wood", OAK, .02); [m.box((3.7 + sx * .85, 1.6 + sy * .34, .45), (.12, .12, .88), "wood", OAK_D, .02) for sx in (-1, 1) for sy in (-1, 1)]; m.push((4.2, 1.75, 1.0), rot=-.3); m.box((0, 0, .02), (.8, .55, .02), "white", (.97, .90, .72)); m.pop(); [lamp(m, x, .2, 5.5, 1.6, .5) for x in (-2.0, 2.4)]
    m.baked = True; return m


def sail_panel():
    """The panel in the mill, 3.2 m wide, 3.4 high, leaning back: four wheels on a beam, a brass desk with four sockets at x -1.05, -.35, .35, 1.05 (the ropes and handles are sail_pull)."""
    m = Model("sail_panel"); m.push((0, .25, 1.75), rx=.16); [m.box((-1.4 + .4 * i, 0, 0), (.39, .10, 3.1), "wood", mul(PLANK[i % 4], .9), .01, along="z") for i in range(8)]; m.pop(); m.box((0, .10, 3.35), (3.4, .34, .30), "wood", OAK_D, .04)
    for x in (-1.05, -.35, .35, 1.05): m.push((x, -.06, 3.12), ry=math.pi / 2); m.lathe((0, 0, -.07), [(0, 0), (.20, 0), (.15, .07), (.20, .14), (0, .14)], 14, "white", BRASS); m.pop()
    m.push((0, -.42, .92), rx=.42); m.box((0, 0, 0), (3.2, 1.0, .20), "white", BRASS, .05); m.box((0, 0, .08), (3.0, .84, .10), "wood", OAK, .02); m.pop(); m.box((0, -.25, .40), (3.0, .8, .80), "wood", OAK_D, .03); return m


def sail_pull():
    """One rope with its handle, white (the game colours it): from the wheel at (0, 0, 2.1) down to the handle at the origin."""
    m = Model("sail_pull"); m.pole((0, 0, .10), (0, .30, 2.1), .040, strip="white", tint=(1, 1, 1), n=7); [m.lathe((0, .015 + .30 * k / 14, .2 + 1.86 * k / 14), [(.046, 0), (.052, .03), (.046, .06)], 7, "white", (.86, .86, .86)) for k in range(14)]; m.lathe((0, 0, -.12), [(.05, 0), (.10, .04), (.10, .14), (.05, .20), (0, .22)], 10, "white", (1, 1, 1)); m.baked = True; return m


def isle_wing():
    """The fifth part of the great bridge: a golden wing of three feathers on a small gear with a sea blue stone, 1.4 m wide, flat to the front (-y)."""
    m = Model("isle_wing"); cog(m, .34, .16, 10, 6, GOLD, .40, .28, .18, .8, (.36, 0, .52))
    for k, (a, L, w) in enumerate(((2.55, 1.02, .17), (2.90, .92, .15), (3.28, .74, .13))):
        ux, uz = math.cos(a), math.sin(a); nx, nz = -uz, ux; P = lambda f, g: (.30 + ux * L * f + nx * w * g, uz * L * f + nz * w * g + .56 + .16 * f * (1 - f)); y = -.02 - .05 * k; pts = [P(.05, -.5), P(.4, -1), P(.8, -.8), P(1, .1), P(.8, .75), P(.4, .9), P(.05, .5)]
        c = [(1, .84, .40), (1, .78, .32), (1, .90, .56)][k]; m.face([(x, y, z) for x, z in pts][::-1], [(.5, .5)] * 7, "white", c); m.face([(x, y + .07, z) for x, z in pts], [(.5, .5)] * 7, "white", mul(c, .8)); [m.face([(p[0], y, p[1]), (q[0], y, q[1]), (q[0], y + .07, q[1]), (p[0], y + .07, p[1])], Q4, "white", mul(c, .75)) for p, q in zip(pts, pts[1:] + pts[:1])]; [both(m, [(x, y - .008, z) for x, z in (P(f, -.04), P(f + .10, -.6), P(f + .13, -.6), P(f + .04, -.02))], "white", mul(c, .8)) for f in (.3, .5, .7)]
    m.push((.36, -.10, .52), rx=math.pi / 2); m.lathe((0, 0, 0), [(.15, 0), (.13, .05), (.08, .10), (0, .11)], 9, "white", [(.06, .44, .70), (.12, .62, .86), (.56, .90, 1), (.90, .98, 1)]); m.pop(); m.baked = True; return m
