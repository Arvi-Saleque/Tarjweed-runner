"""Stage 3, the fourth island: the town of machines (no real place): a gate, an open workshop with a blue dome, a canal, a giant gear with a small tram beside it, a clock tower, and the
inside of that tower. Pictures to aim at: art_source/plans/stage3/concept/10 to 12. Stars here have eight points. Here x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, dome, opening, tiles, petals, arch, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS, SAND, SAND_L, PAVE
from coral import seg, inside, ROPE, ROPE_D, PLANK, REDROOF
from valley import way

ALL = ["gear_land", "gear_gate", "gear_leaf", "gear_shop", "gear_stand", "gear_bowl", "gear_float", "gear_water", "gear_big", "gear_mid", "gear_small", "gear_wall", "gear_box", "gear_lever", "gear_tram", "gear_arch", "gear_tower", "gear_hand_m", "gear_hand_h", "gear_glow",
    "gear_hall", "gear_swing", "gear_desk", "gear_ring", "gear_niche", "gear_door", "isle_gear4", "gear_jet"]
BRASS = (.90, .66, .28); COPPER = (.80, .42, .26); COPPER_D = (.62, .32, .20); GLASS = (.80, .95, 1.0); DARK = (.30, .24, .22)
TRACK = [(12.6, 2.2), (15.6, 3.6), (15.2, 6.8), (10.0, 8.0), (2.6, 8.0), (-3.0, 7.8), (-5.8, 5.4), (-4.2, 1.8), (-.6, .2), (2.6, -.6), (6.2, -2.6), (8.0, -5.4)]      # the way of the tram (GearsIsle.TRACK)


def cog(m, r, thick, teeth, spokes, tint, hub=.22, rim=.20, tooth=.16, dark=.82, c=(0, 0, 0)):
    """A toothed wheel, its axle along y through c."""
    n = teeth * 2; x0, y0, z0 = c; P = lambda q, t, s: (x0 + q * math.cos(t), y0 + s * thick / 2, z0 + q * math.sin(t)); ri = r * (1 - rim); rt = r * (1 + tooth); w = math.tau / n
    for i in range(n):
        a, b = w * i, w * (i + 1); up = i % 2 == 0; o0, o1 = (rt, rt) if up else (r, r)
        for s in (-1, 1): f = [P(ri, a, s), P(o0, a + (.18 * w if up else 0), s), P(o1, b - (.18 * w if up else 0), s), P(ri, b, s)]; m.face(f if s < 0 else f[::-1], Q4, "white", [mul(tint, .92), mul(tint, 1.08), mul(tint, 1.08), mul(tint, .92)])
        m.face([P(o0, a + (.18 * w if up else 0), 1), P(o1, b - (.18 * w if up else 0), 1), P(o1, b - (.18 * w if up else 0), -1), P(o0, a + (.18 * w if up else 0), -1)], Q4, "white", mul(tint, dark)); m.face([P(ri, b, 1), P(ri, a, 1), P(ri, a, -1), P(ri, b, -1)], Q4, "white", mul(tint, dark * .85), True)
        if up: m.face([P(r, a, 1), P(rt, a + .18 * w, 1), P(rt, a + .18 * w, -1), P(r, a, -1)], Q4, "white", mul(tint, dark)); m.face([P(rt, b - .18 * w, 1), P(r, b, 1), P(r, b, -1), P(rt, b - .18 * w, -1)], Q4, "white", mul(tint, dark))
    for i in range(spokes): t = math.tau * i / spokes; m.push((x0, y0, z0), ry=-t); m.box(((ri + r * hub) / 2, 0, 0), (ri - r * hub + .06, thick * .62, r * .13), "white", mul(tint, .97), r * .02); m.pop()
    m.push((x0, y0, z0), rx=math.pi / 2); m.lathe((0, 0, -thick * .62), [(0, 0), (r * hub, 0), (r * hub, thick * 1.24), (r * hub * .6, thick * 1.34), (0, thick * 1.34)], 18, "white", mul(tint, 1.04)); m.pop()


def paved(m, x0, x1, z0, z1, h, r, step=1.3, green=None):
    """A floor of stones; `green`(x, z) says where grass grows."""
    n, k = int((x1 - x0) / step), int((z1 - z0) / step); a, b = (x1 - x0) / n, (z1 - z0) / k
    for i in range(n):
        for j in range(k):
            x, z = x0 + a * i, z0 + b * j; c = mul(PAVE[(i * 3 + j * 5) % 4], r.uniform(.95, 1.04)); g = green(x + a / 2, z + b / 2) if green else 0
            if g: c = mix(c, (.42, .70, .30), g)
            m.face([(x, -(z + b), h), (x + a, -(z + b), h), (x + a, -z, h), (x, -z, h)], Q4, "white", c)


def quay(m, a, b, h, low, r, arches=True):
    """A wall of stone from a to b (x, z), its face to the left of the way, from `low` to h; blind arches with turquoise tiles, a rail of stone above."""
    A, B = Vector(a), Vector(b); L = (B - A).length; t = (B - A) / L; m.push((a[0], -a[1], 0), rot=math.atan2(-t.y, t.x)); n = max(1, int(L / 2.3)); w = L / n
    m.face([(0, 0, low), (L, 0, low), (L, 0, h), (0, 0, h)], [(0, 0), (L / 2, 0), (L / 2, 1), (0, 1)], "plaster", [mul(SAND, .74), mul(SAND, .74), SAND, SAND])
    for i in range(n):
        if arches: opening(m, w * (i + .5), low, w * .62, (h - low) * .84, 0, mix(TEAL, DARK, .25), SAND_L, 4, .05, .10)
        m.box((w * i, -.04, h - .02 + .42), (.34, .34, .9), "white", SAND_L, .04); m.lathe((w * i, -.04, h + .85), [(.16, 0), (.10, .20), (0, .34)], 6, "white", GOLD)
        for k in range(1, 4): m.box((w * (i + k / 4), -.02, h + .26), (.13, .13, .52), "white", SAND_L)
    m.box((L / 2, -.02, h + .56), (L, .22, .12), "white", SAND_L, .02); m.box((L / 2, -.02, h - .08), (L, .20, .18), "white", TEAL, .02); m.pop()


def gear_land():
    """The ground, 40 x 26 m: two terraces of stone with a canal between (x .7 to 4.5), a higher place for the tower at the right behind with steps, beds of flowers; the rails lie in it."""
    m = Model("gear_land"); r = random.Random(3); G = lambda x, z: .75 if (x < -13.5 and z < 1) or (z < -10.5 and x < -1) or (x > 16.6 and z > -5) else 0
    paved(m, -18, .7, -14, 9.4, 0, r, 1.35, G); paved(m, 4.5, 20, -7.2, 9.4, 0, r, 1.35, G); paved(m, 4.5, 20, -15, -7.2, 1.2, r, 1.35)
    m.face([(4.5, 7.2, 0), (20, 7.2, 0), (20, 7.2, 1.2), (4.5, 7.2, 1.2)], Q4, "plaster", SAND)
    for k in range(4): m.box((11.4, 7.2 - .22 - .34 * (3 - k) + .0, .15 * (k + 1)), (5.6 - .2 * k, .44, .30 * (k + 1)), "white", mul(SAND_L, 1 - .03 * k), .03)
    for a, b in (((-18, 9.4), (.7, 9.4)), ((4.5, 9.4), (20, 9.4))): quay(m, a, b, 0, -1.6, r)
    for x, s in ((.7, 1), (4.5, -1)):
        for z0, z1 in ((9.4, 9.0), (7.0, .6), (-1.8, -14)): quay(m, (x, z0) if s > 0 else (x, z1), (x, z1) if s > 0 else (x, z0), 0, -1.6, r, abs(z1 - z0) > 2)
    m.face([(20, -9.4, -1.6), (20, 15, -1.6), (20, 15, 1.2), (20, -9.4, 0)], Q4, "plaster", mul(SAND, .85)); m.face([(-18, 14, -1.6), (-18, -9.4, -1.6), (-18, -9.4, 0), (-18, 14, 0)], Q4, "plaster", mul(SAND, .85))
    L = way(TRACK, .8)                                      # the rails
    for (x, z, ux, uz), (x2, z2, vx, vz) in zip(L, L[1:]):
        a = math.atan2(-(z2 - z), x2 - x); l = math.hypot(x2 - x, z2 - z)
        if not (.4 < x < 4.8): m.box(((x + x2) / 2, -(z + z2) / 2, .025), (.17, 1.5, .05), "wood", OAK_D, 0, rot=a, along="y")
        for s in (-1, 1): m.box(((x + x2) / 2 - uz * s * .5, -((z + z2) / 2 + ux * s * .5), .075), (l * 1.05, .07, .09), "white", (.42, .40, .44), 0, rot=a)
    for x, z, w, d in ((-15, 5.4, 2.4, 1.2), (-7.2, 8.5, 2.6, .9), (-1.2, -4.0, 1.4, 2.6), (6.2, 5.0, 1.5, 2.8), (18.4, .6, 1.6, 4.2), (5.9, -8.6, 1.4, 1.0), (17.2, -8.7, 1.9, 1.0)):
        h = 1.2 if z < -7.2 and x > 4.5 else 0; m.box((x, -z, h + .18), (w, d, .36), "white", SAND_L, .05); m.box((x, -z, h + .22), (w - .24, d - .24, .36), "white", (.40, .28, .18), .02); [petals(m, (x + r.uniform(-.36, .36) * w, -z + r.uniform(-.34, .34) * d, h + .58), (.42, .36, .30), 7, r, big=.15) for _ in range(int(w * d * .5) + 1)]
    m.baked = True; return m


def gear_gate():
    """The gate of the town, its opening 3.8 m wide, 4.9 m high, in a wall 11 m long: a pointed arch with tiles, a half dome behind, two lanterns, a plate with places for four lights over the doors."""
    m = Model("gear_gate"); P = arch(0, 3.8, 0, 4.9, 8); W, H = 2.9, 5.9
    out = [(-W, 0), (-W, H)] + [(-W + 2 * W * i / 10, H + .7 * math.sin(math.pi * i / 10)) for i in range(1, 10)] + [(W, H), (W, 0)]
    for s in (-1, 1): m.box((s * 2.42, .35, 2.7), (.98, 1.1, 5.4), "white", SAND, .06); m.box((s * 2.42, .35, .35), (1.16, 1.3, .7), "white", SAND_L, .06); m.lathe((s * 2.42, .35, 5.4), [(.50, 0), (.56, .14), (.30, .34), (.40, .62), (.16, .95), (0, 1.3)], 12, "white", GOLD); tiles(m, (s * 2.42 - .34, -.215, .9), (1, 0, 0), (0, 0, 1), .68, 4.1, .34, TEAL)
    n = len(P)
    for (a, b), (c, d) in zip(P, P[1:]):                     # the field over the arch
        if b < 2.4 and d < 2.4: continue
        top = lambda x: 5.35 + .75 * math.cos(x / 1.95 * math.pi / 2); both(m, [(a, -.10, b), (c, -.10, d), (c, -.10, top(c)), (a, -.10, top(a))], "white", TEAL)
        m.face([(a, -.10, b), (a, .9, b), (c, .9, d), (c, -.10, d)][::-1], Q4, "white", mul(SAND, .8)); m.pole((a, -.14, b), (c, -.14, d), .09, strip="white", tint=GOLD, n=6, caps=False); m.pole((a, -.12, top(a)), (c, -.12, top(c)), .13, strip="white", tint=SAND_L, n=6, caps=False)
    for x, z, r in ((0, 5.45, .30), (-.85, 5.0, .17), (.85, 5.0, .17), (-1.3, 4.35, .13), (1.3, 4.35, .13)): star(m, (x, -.13, z), (1, 0, 0), (0, 0, 1), r, (1, .92, .66), GOLD, 8)
    dome(m, (0, 1.5, 5.3), 1.9, 20, TEAL, TEAL_L, .15, 7)
    for s, L in ((-1, 2.9), (1, 2.6)):
        x0 = s * 2.9; m.box((x0 + s * L / 2, .45, 1.55), (L, .7, 3.1), "white", SAND, .05); m.box((x0 + s * L / 2, .45, 3.16), (L, .9, .22), "white", SAND_L, .04); tiles(m, (min(x0, x0 + s * L) + .1, .09, 2.35), (1, 0, 0), (0, 0, 1), L - .2, .42, .42, TEAL)
        [m.box((x0 + s * (.3 + .62 * i), .45, 3.42), (.36, .6, .34), "white", SAND_L, .04) for i in range(int(L / .62))]; opening(m, x0 + s * L / 2, .5, 1.0, 1.7, .09, mix(TEAL, DARK, .3), SAND_L, 5)
        lamp(m, s * 2.42, -.55, 3.1, 1.5, .25); m.pole((s * 2.42, -.1, 3.55), (s * 2.42, -.6, 3.5), .05, strip="white", tint=BRASS, n=6)
    m.box((0, -.30, 4.05), (2.7, .22, .62), "white", (.46, .34, .24), .14); m.box((0, -.34, 4.05), (2.56, .20, .48), "white", BRASS, .10); [ (m.push((x, -.44, 4.05), rx=math.pi / 2), m.lathe((0, 0, 0), [(.21, 0), (.21, .05), (.16, .05), (.16, .02), (0, .02)], 14, "white", [mul(BRASS, .8), mul(BRASS, .8), mul(BRASS, .8), DARK, DARK]), m.pop()) for x in (-.93, -.31, .31, .93)]
    return m


def gear_leaf():
    """One leaf of the gate, 1.85 wide, 4.0 high, a pointed top at the hinge's far side; hinge at the origin, it reaches to +x: turquoise lattice in gold, a gear on it (that one is gear_small in the game)."""
    m = Model("gear_leaf"); T = lambda x: 3.35 + 1.25 * (1 - (1 - x / 1.88) ** 2) ** .6; n = 6; X = [1.88 * i / n for i in range(n + 1)]
    for s in (-1, 1):
        for a, b in zip(X, X[1:]): f = [(a, s * .07, 0), (b, s * .07, 0), (b, s * .07, T(b)), (a, s * .07, T(a))]; m.face(f if s < 0 else f[::-1], Q4, "white", [mul(TEAL, .85), mul(TEAL, .85), mul(TEAL, 1.1), mul(TEAL, 1.1)])
    for a, b in zip(X, X[1:]): m.pole((a, 0, T(a)), (b, 0, T(b)), .10, strip="white", tint=BRASS, n=6, caps=False)
    for x in (.08, 1.80): m.box((x, 0, T(x) / 2 - .02), (.16, .20, T(x)), "white", BRASS, .02)
    for z in (.10, 1.0, 2.9): m.box((.94, 0, z), (1.86, .18, .16), "white", BRASS, .02)
    for i in range(5):
        for j in range(8):
            x, z = .30 + .32 * i, .38 + .40 * j
            if z < T(x) - .35 and math.hypot(x - .94, z - 1.95) > .85: star(m, (x, -.085, z), (1, 0, 0), (0, 0, 1), .13, (1, .88, .52), None, 8)
    m.push((.94, -.07, 1.95), rx=math.pi / 2); m.lathe((0, 0, 0), [(.86, 0), (.86, .04), (0, .04)], 26, "white", [BRASS, BRASS, mul(TEAL, .7)]); m.lathe((0, 0, .0), [(.10, 0), (.10, .26), (0, .28)], 10, "white", BRASS); m.pop(); return m


def gear_shop():
    """The open workshop, 7 x 5 m, 7 m high: a blue dome on eight posts with scalloped arches, a bench with a drawing board, shelves with rolls, an armillary, a stool; its floor .2 up. Open to -y."""
    m = Model("gear_shop"); r = random.Random(7); m.box((0, 0, .10), (7.2, 5.4, .20), "white", SAND_L, .05); m.box((0, -2.9, .05), (4.2, .5, .10), "white", SAND_L, .03)
    for x, y in ((-3.1, -2.2), (-1.35, -2.4), (1.35, -2.4), (3.1, -2.2), (-3.1, 2.2), (3.1, 2.2)): m.lathe((x, y, .2), [(.30, 0), (.30, .28), (.20, .36), (.18, 2.5), (.30, 2.72), (.32, 2.86)], 12, "white", [TEAL, TEAL, SAND_L, SAND_L, GOLD, GOLD])
    m.box((0, 2.35, 1.75), (6.4, .22, 3.1), "white", SAND, .03); [m.box((s * 3.15, 1.2, 1.75), (.22, 2.2, 3.1), "white", SAND, .03) for s in (-1, 1)]
    for a, b in ((-3.1, -1.35), (-1.35, 1.35), (1.35, 3.1)):      # arches in front
        c, w = (a + b) / 2, b - a - .3; A = arch(c, w, 2.2, 1.25, 7, .1)
        for (p, q), (u, v) in zip(A, A[1:]): m.face([(p, -2.42, q), (u, -2.42, v), (u, -2.42, 3.75), (p, -2.42, 3.75)][::-1], Q4, "white", mix(SAND, TEAL, .55)); m.pole((p, -2.46, q), (u, -2.46, v), .06, strip="white", tint=GOLD, n=5, caps=False)
    m.box((0, 0, 3.92), (7.3, 5.5, .36), "white", SAND_L, .06); tiles(m, (-3.55, -2.765, 3.78), (1, 0, 0), (0, 0, 1), 7.1, .30, .30, TEAL); dome(m, (0, 0, 4.1), 2.75, 28, TEAL, TEAL_L, .16, 9)
    m.box((-.9, .1, 1.02), (2.7, 1.15, .12), "wood", OAK, .02); [m.box((-.9 + sx * 1.2, .1 + sy * .45, .60), (.14, .14, .80), "wood", OAK_D, .02) for sx in (-1, 1) for sy in (-1, 1)]
    m.push((-1.25, .2, 1.42), rx=-.95); m.box((0, 0, 0), (1.5, 1.05, .05), "wood", OAK_D, .01); m.box((0, 0, .035), (1.36, .92, .02), "white", (.97, .90, .72)); [m.lathe((x, y, .05), [(q, 0), (q, .004), (q * .8, .004)], 18, "white", (.40, .30, .22)) for x, y, q in ((-.28, .05, .30), (.30, -.12, .18), (.34, .24, .12))]; m.pop()
    for i, x in enumerate((-2.3, 2.1)):
        for k in range(3): m.box((x, 2.05, 1.3 + .62 * k), (1.6, .40, .07), "wood", OAK_D, .01); [m.pole((x - .62 + .22 * j, 1.92, 1.42 + .62 * k), (x - .62 + .22 * j, 2.2, 1.42 + .62 * k), .075, strip="white", tint=(.96, .88, .70), n=7) if (j + k + i) % 3 else m.box((x - .62 + .22 * j, 2.05, 1.52 + .62 * k), (.13, .28, .36), "white", ((.72, .24, .22), (.14, .46, .52), (.88, .62, .24))[(j + k) % 3], .01) for j in range(6)]
    m.lathe((2.35, -.6, .2), [(.42, 0), (.50, .5), (.46, .8)], 12, "wood", OAK); [m.pole((2.35 + .22 * math.cos(k * 1.3), -.6 + .22 * math.sin(k * 1.3), .5), (2.35 + .34 * math.cos(k * 1.3), -.6 + .34 * math.sin(k * 1.3), 1.55 + .1 * (k % 2)), .07, strip="white", tint=(.96, .88, .70), n=7) for k in range(5)]
    m.lathe((-.6, -.95, .2), [(.10, 0), (.08, .5), (.28, .56), (.28, .64), (0, .64)], 10, "wood", OAK)
    for x in (-2.2, 2.2): lamp(m, x, -1.9, 3.1, 1.3, .45)
    [m.lathe((0, 1.9, 2.55), [(.50, -.02), (.53, 0), (.50, .02)], 22, "white", GOLD), [m.pole((.5 * math.cos(math.tau * i / 14), 1.9 + .5 * math.sin(math.tau * i / 14) * q, 2.55 + .5 * math.sin(math.tau * i / 14) * w), (.5 * math.cos(math.tau * (i + 1) / 14), 1.9 + .5 * math.sin(math.tau * (i + 1) / 14) * q, 2.55 + .5 * math.sin(math.tau * (i + 1) / 14) * w), .025, strip="white", tint=GOLD, n=5, caps=False) for q, w in ((0, 1), (.7, .7), (-.7, .7)) for i in range(14)]]
    m.baked = True; return m


def gear_stand():
    """The frame of the water clock for the table, 1.9 m high, 1.3 wide: a brass foot and two posts with a bow, holders for two bowls at .45 and 1.25; a dial at the right with marks (no writing)."""
    m = Model("gear_stand"); m.box((0, 0, .08), (1.4, .72, .16), "wood", OAK, .03); m.box((0, 0, .19), (1.2, .58, .08), "white", BRASS, .02)
    for s in (-1, 1): m.lathe((s * .56, 0, .2), [(.08, 0), (.05, .06), (.045, 1.45), (.08, 1.5), (.08, 1.56), (0, 1.64)], 10, "white", BRASS)
    for i in range(8): a, b = math.pi * i / 8, math.pi * (i + 1) / 8; m.pole((.56 * math.cos(a), 0, 1.72 + .30 * math.sin(a)), (.56 * math.cos(b), 0, 1.72 + .30 * math.sin(b)), .035, strip="white", tint=BRASS, n=6, caps=False)
    for z in (.62, 1.42): [m.pole((s * .56, 0, z), (s * .44, 0, z), .03, strip="white", tint=BRASS, n=6) for s in (-1, 1)]; [m.pole((.45 * math.cos(math.tau * i / 16), .45 * math.sin(math.tau * i / 16), z), (.45 * math.cos(math.tau * (i + 1) / 16), .45 * math.sin(math.tau * (i + 1) / 16), z), .025, strip="white", tint=BRASS, n=5, caps=False) for i in range(16)]
    m.push((.98, -.05, 1.0), rx=math.pi / 2); m.lathe((0, 0, -.03), [(.36, 0), (.36, .06), (.32, .06), (.31, .04), (0, .04)], 26, "white", [BRASS, BRASS, BRASS, (.99, .95, .82), (.99, .95, .82)]); m.pop(); [m.box((.98 + .26 * math.cos(math.tau * k / 12), -.095, 1.0 + .26 * math.sin(math.tau * k / 12)), (.035, .01, .035), "white", TEAL) for k in range(12)]; m.pole((.60, 0, 1.0), (.70, 0, 1.0), .03, strip="white", tint=BRASS, n=6); return m


def gear_bowl():
    """A bowl of glass, .9 m wide, .42 deep, its rim at the origin."""
    m = Model("gear_bowl"); p = [(.10, -.40), (.26, -.36), (.38, -.22), (.44, 0), (.46, .02), (.42, 0), (.36, -.20), (.24, -.33), (0, -.36)]; m.lathe((0, 0, 0), p, 20, "white", [mix(GLASS, (.60, .84, .95), i / 9) for i in range(9)], blend=True); m.baked = True; return m


def gear_float():
    """The float: a yellow disc with a rod that stands up, .75 m; the disc at the origin."""
    m = Model("gear_float"); m.lathe((0, 0, -.05), [(0, 0), (.20, .01), (.22, .05), (.18, .10), (0, .10)], 16, "white", (1, .80, .26)); m.pole((0, 0, .04), (0, 0, .62), .022, strip="white", tint=BRASS, n=6); m.lathe((0, 0, .62), [(.05, 0), (.06, .05), (0, .10)], 8, "white", GOLD); return m


def gear_water():
    """The water in a bowl: a disc .4 across its radius, .1 thick, its top at the origin (the game sets its height and size)."""
    m = Model("gear_water"); m.lathe((0, 0, -.30), [(0, 0), (.22, .04), (.36, .20), (.40, .30), (0, .30)], 18, "white", [(.16, .56, .84), (.18, .60, .86), (.24, .68, .90), (.46, .84, .96), (.56, .90, 1)], blend=True); m.baked = True; return m


def gear_big(): m = Model("gear_big"); cog(m, 2.5, .62, 20, 8, COPPER, .20, .20, .11); return m
def gear_mid(): m = Model("gear_mid"); cog(m, 1.25, .56, 10, 5, mix(COPPER, BRASS, .35), .24, .26, .20); return m
def gear_small(): m = Model("gear_small"); cog(m, .62, .16, 10, 6, BRASS, .26, .30, .20); return m


def gear_wall():
    """What the giant wheel stands in: a wall of stone 9.4 m long with a wide pointed niche, two brass axles that come out: at (-1.6, 3.1) for gear_big and at (2.35, 3.1) for gear_mid (it is missing); flowers, tiles."""
    m = Model("gear_wall"); r = random.Random(9); m.box((0, .9, 2.6), (9.4, .9, 5.2), "white", SAND, .06); m.box((0, .9, 5.3), (9.8, 1.2, .30), "white", SAND_L, .05); tiles(m, (-4.6, .435, 4.55), (1, 0, 0), (0, 0, 1), 9.2, .55, .55, TEAL)
    m.push((-1.6, .44, 3.1), rx=math.pi / 2); m.lathe((0, 0, 0), [(3.05, 0), (3.05, .06), (2.85, .06), (2.85, .01), (0, .01)], 34, "white", [SAND_L, SAND_L, SAND_L, mul(SAND, .55), mul(SAND, .5)]); m.lathe((0, 0, 0), [(.30, 0), (.30, 1.35), (.20, 1.45), (0, 1.45)], 14, "white", BRASS); m.pop()
    m.push((2.35, .44, 3.1), rx=math.pi / 2); m.lathe((0, 0, 0), [(.95, 0), (.95, .08), (.80, .10), (0, .10)], 24, "white", BRASS); [m.lathe((.84 * math.cos(math.tau * k / 8), .84 * math.sin(math.tau * k / 8), .08), [(.06, 0), (.05, .05), (0, .06)], 7, "white", mul(BRASS, 1.15)) for k in range(8)]; m.lathe((0, 0, 0), [(.22, 0), (.22, 1.30), (.15, 1.38), (0, 1.38)], 14, "white", mul(BRASS, 1.1)); m.pop()
    for s in (-1, 1): m.box((s * 4.55, .55, 2.75), (.7, 1.2, 5.5), "white", SAND_L, .06); m.lathe((s * 4.55, .55, 5.5), [(.36, 0), (.42, .12), (.20, .30), (.28, .52), (0, .95)], 10, "white", GOLD)
    for x, z, a, h, n in ((-3.9, 5.2, .7, .5, 24), (-4.2, 4.3, .5, .6, 18), (3.8, 5.3, .8, .5, 26), (4.1, 4.5, .45, .7, 16)): petals(m, (x, .35, z), (a, .35, h), n, r, big=.13)
    m.box((-1.6, -.35, .30), (2.2, 1.1, .6), "white", SAND_L, .06); m.baked = True; return m


def gear_box():
    """The lever's box, 1.3 m wide, 1.05 high: turquoise with golden bands, a slot on top; the lever is gear_lever at (0, 0, .95)."""
    m = Model("gear_box"); m.box((0, 0, .50), (1.3, .80, .92), "white", TEAL, .10); [m.box((s * .56, 0, .50), (.12, .86, .98), "white", BRASS, .04) for s in (-1, 1)]; m.box((0, 0, .96), (.9, .30, .06), "white", BRASS, .02); star(m, (0, -.41, .50), (1, 0, 0), (0, 0, 1), .26, (1, .88, .5), TEAL_L, 8); m.box((0, 0, .05), (1.4, .9, .12), "white", mul(BRASS, .85), .03); return m


def gear_lever():
    """The lever itself, 1 m up from the origin, a ball on its end."""
    m = Model("gear_lever"); m.pole((0, 0, -.05), (0, 0, .82), .055, .045, strip="white", tint=BRASS, n=9); m.lathe((0, 0, .80), [(0, 0), (.11, .04), (.14, .13), (.10, .22), (0, .26)], 14, "white", (1, .80, .36)); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, -.09), [(0, 0), (.13, 0), (.13, .18), (0, .18)], 12, "white", mul(BRASS, .85)); m.pop(); return m


def gear_tram():
    """The small tram, 4 m long, 1.8 wide, open sides, a red roof with a scalloped edge, a lamp at its front (+x); wheels on the rails; its floor .62 up."""
    m = Model("gear_tram"); R, R2 = (.80, .24, .22), (.62, .16, .16); m.box((0, 0, .52), (4.0, 1.7, .20), "wood", OAK_D, .03)
    for x in (-1.25, 1.25):
        for s in (-1, 1): m.push((x, s * .52, .30), rx=math.pi / 2); m.lathe((0, 0, -.06), [(0, 0), (.28, 0), (.28, .12), (.10, .14), (0, .14)], 16, "white", (.36, .34, .38)); m.pop()
    for s in (-1, 1): m.box((0, s * .82, .98), (3.9, .10, .74), "white", R, .03); [m.box((x, s * .885, .98), (.92, .03, .52), "white", mul(R, 1.15), .01) for x in (-1.35, 0, 1.35)]; [star(m, (x, s * .905, .98), (s * -1, 0, 0), (0, 0, 1), .19, (1, .84, .42), None, 8) for x in (-1.35, 0, 1.35)]; m.box((0, s * .82, 1.40), (4.0, .16, .10), "wood", OAK, .02)
    for x in (-1.98, 1.98): m.box((x, 0, .98), (.10, 1.7, .74), "white", R, .03); m.box((x, 0, 1.40), (.16, 1.8, .10), "wood", OAK, .02)
    for x in (-1.9, -.65, .65, 1.9):
        for s in (-1, 1): m.box((x, s * .80, 2.1), (.10, .10, 1.5), "wood", OAK, .02)
    n = 8
    for i in range(n):
        a, b = -1.05 + 2.1 * i / n, -1.05 + 2.1 * (i + 1) / n; z = lambda y: 2.86 + .34 * (1 - (y / 1.05) ** 2); both(m, [(-2.25, a, z(a)), (2.25, a, z(a)), (2.25, b, z(b)), (-2.25, b, z(b))], "white", R if i % 2 else mul(R, 1.12), R2)
    for s in (-1, 1):
        for i in range(12): x = -2.25 + .375 * i; both(m, [(x, s * 1.05, 2.86), (x + .375, s * 1.05, 2.86), (x + .31, s * 1.07, 2.68), (x + .19, s * 1.07, 2.62), (x + .06, s * 1.07, 2.68)], "white", R if i % 2 else (1, .84, .42), R2)
    m.box((0, 0, 3.24), (2.8, .7, .10), "white", R2, .03); m.push((2.04, 0, 1.02), ry=math.pi / 2); m.lathe((0, 0, 0), [(.20, 0), (.22, .08), (.16, .12), (0, .13)], 16, "white", [BRASS, BRASS, (1, .94, .70), (1, .97, .80)]); m.pop(); lamp(m, 1.2, -.0, 2.75, 1.0, .15)
    for x in (-1.0,): m.box((x, .45, .95), (1.2, .5, .10), "wood", OAK, .02); m.box((x, .72, 1.25), (1.2, .08, .5), "wood", OAK, .02)
    return m


def gear_arch():
    """A low bridge of stone for the rails over the canal, 5.4 m along x, 2.6 wide, its top at 0; one arch, tiles, a rail at both sides."""
    m = Model("gear_arch"); n = 12; w = 1.3
    for s in (-1, 1):
        for i in range(n): a, b = -2.7 + 5.4 * i / n, -2.7 + 5.4 * (i + 1) / n; z = lambda x: -1.7 + 1.35 * math.sqrt(max(0, 1 - (x / 1.95) ** 2)) if abs(x) < 1.95 else -1.7; f = [(a, s * w, z(a)), (b, s * w, z(b)), (b, s * w, .02), (a, s * w, .02)]; m.face(f if s < 0 else f[::-1], Q4, "white", [mul(SAND, .8), mul(SAND, .8), SAND_L, SAND_L]); m.face([(a, -w, z(a)), (a, w, z(a)), (b, w, z(b)), (b, -w, z(b))], Q4, "white", mul(SAND, .6)) if s > 0 else None
        tiles(m, (-2.6, s * w - .012, -.34), (1, 0, 0), (0, 0, 1), 5.2, .28, .28, TEAL) if s < 0 else None; m.box((0, s * (w - .06), .42), (5.4, .16, .10), "white", SAND_L, .02); [m.lathe((-2.5 + 1.0 * k, s * (w - .06), .0), [(.08, 0), (.11, .14), (.06, .28), (.09, .40)], 7, "white", SAND_L) for k in range(6)]
    m.face([(-2.7, -w, .01), (2.7, -w, .01), (2.7, w, .01), (-2.7, w, .01)], Q4, "white", PAVE[0]); m.baked = True; return m


FACE = (0, -1.62, 8.3)                                     # the middle of the clock's face


def gear_tower():
    """The clock tower, 14 m high: three storeys of warm stone with tiles, a round face (its hands are models of their own), a door, a balcony with a carved rail at 5.4 m, a small dome; low wings with arches at both sides."""
    m = Model("gear_tower"); r = random.Random(2)
    for z0, w, h in ((0, 4.0, 5.2), (5.4, 3.2, 5.6), (11.0, 2.3, 1.7)): m.box((0, 0, z0 + h / 2), (w, w, h), "white", SAND, .08); m.box((0, 0, z0 + h + .06), (w + .5, w + .5, .28), "white", SAND_L, .06); [m.box((sx * w / 2, sy * w / 2, z0 + h / 2), (.42, .42, h), "white", SAND_L, .05) for sx in (-1, 1) for sy in (-1, 1)]
    opening(m, 0, 0, 1.7, 3.0, -2.0, (.30, .20, .14), GOLD, 7, .10, .18); [m.box((s * .42, -2.05, 1.05), (.76, .06, 2.0), "wood", OAK_D, .02) for s in (-1, 1)]; tiles(m, (-1.7, -2.012, 3.75), (1, 0, 0), (0, 0, 1), 3.4, 1.0, .5, TEAL); [opening(m, s * 1.42, .6, .5, 1.9, -2.0, mix(TEAL, DARK, .2), SAND_L, 5) for s in (-1, 1)]
    for q in range(4):
        m.push((0, 0, 0), rot=q * math.pi / 2); m.push((0, -1.60, 8.3), rx=math.pi / 2); m.lathe((0, 0, 0), [(1.36, 0), (1.36, .10), (1.18, .12), (1.16, .06), (0, .06)], 34, "white", [GOLD, GOLD, GOLD, (1, .96, .84), (1, .97, .88)]); m.pop(); [m.box((1.0 * math.cos(math.tau * k / 12), -1.675, 8.3 + 1.0 * math.sin(math.tau * k / 12)), (.17 if k % 3 == 0 else .08, .02, .17 if k % 3 == 0 else .08), "white", TEAL) for k in range(12)]; tiles(m, (-1.3, -1.612, 5.6), (1, 0, 0), (0, 0, 1), 2.6, .8, .4, TEAL); star(m, (0, -1.63, 10.35), (1, 0, 0), (0, 0, 1), .34, (1, .9, .6), TEAL, 8); opening(m, 0, 11.2, .7, 1.25, -1.15, (.9, .72, .36), GOLD, 5, .05, .08); m.pop()
    m.box((0, -.3, 5.42), (5.4, 5.0, .20), "white", SAND_L, .05); [m.lathe((-2.5 + .5 * k, -2.7, 5.5), [(.07, 0), (.10, .18), (.05, .40), (.09, .62)], 6, "white", SAND_L) for k in range(11)]; [m.lathe((s * 2.55, -2.2 + .5 * k, 5.5), [(.07, 0), (.10, .18), (.05, .40), (.09, .62)], 6, "white", SAND_L) for k in range(5) for s in (-1, 1)]; m.box((0, -2.7, 6.17), (5.3, .20, .12), "white", GOLD, .02); [m.box((s * 2.55, -1.2, 6.17), (.20, 3.1, .12), "white", GOLD, .02) for s in (-1, 1)]
    dome(m, (0, 0, 12.95), 1.15, 18, TEAL, TEAL_L, .15, 7); [m.lathe((sx * 1.5, sy * 1.5, 11.2), [(.18, 0), (.20, .5), (.10, .7), (0, 1.1)], 8, "white", GOLD) for sx in (-1, 1) for sy in (-1, 1)]
    for s in (-1, 1):
        for i in range(2): c = s * (3.35 + 2.7 * i); m.box((c, .5, 1.7), (2.7, 2.4, 3.4), "white", SAND, .05); opening(m, c, 0, 1.9, 2.9, -.70, (.28, .20, .16), SAND_L, 7, .10, .2); m.box((c, .5, 3.5), (2.8, 2.7, .24), "white", SAND_L, .05); tiles(m, (c - 1.2, -.712, 3.02), (1, 0, 0), (0, 0, 1), 2.4, .30, .30, TEAL)
        dome(m, (s * 6.05, .5, 3.6), 1.05, 16, TEAL, TEAL_L, .12, 6)
    m.baked = True; return m


def hand(name, L, w):
    m = Model(name); m.face([(-w, 0, -.12), (w, 0, -.12), (w * .8, 0, L * .7), (0, 0, L), (-w * .8, 0, L * .7)], [(.5, .5)] * 5, "white", (.16, .30, .40)); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, -.02), [(.12, 0), (.12, .06), (0, .08)], 12, "white", GOLD); m.pop(); m.baked = True; return m


def gear_hand_m(): return hand("gear_hand_m", 1.0, .06)
def gear_hand_h(): return hand("gear_hand_h", .64, .08)


def gear_glow():
    """The clock's face by night: a warm disc before the stone one."""
    m = Model("gear_glow"); m.push((0, 0, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(1.16, 0), (0, .001)], 30, "white", [(1, .84, .42), (1, .95, .70)], blend=True); m.pop(); m.baked = True; return m


def gear_hall():
    """The inside of the tower, 15 m wide, 9 m high, open to -y: a round hall of stone and wood, three tall turquoise windows, brass pillars, a balcony door at the right, a floor with a star; its wheels are the game's."""
    m = Model("gear_hall"); n = 18; R = 7.4; H = 9.0; r = random.Random(5); P = lambda t, z, q=R: (q * math.cos(t), q * .82 * math.sin(t) + .6, z)
    for i in range(n):
        a, b = math.radians(-14 + 208 * i / n), math.radians(-14 + 208 * (i + 1) / n); win = i in (4, 5, 8, 9, 12, 13); q = [P(b, 0), P(a, 0), P(a, H), P(b, H)]; m.face(q, [(0, 0), (.7, 0), (.7, 2), (0, 2)], "plaster", [mul(SAND, .62), mul(SAND, .62), mul(SAND, .40), mul(SAND, .40)]); m.face([P(b, 0, R - .03), P(a, 0, R - .03), P(a, 1.1, R - .03), P(b, 1.1, R - .03)], Q4, "white", mul(TEAL, .8))
    for t in (54, 90, 126, 162):
        a = math.radians(t - 4); m.push(P(a, 0, R - .10), rot=a - math.pi / 2); w, h = 1.7, 5.4; A = arch(0, w, 1.5, h, 8); m.face([(x, 0, z) for x, z in A][::-1], [(.5, .5)] * len(A), "white", [mix((.10, .52, .62), (.62, .96, 1.0), (z - 1.5) / h) for x, z in A][::-1])
        for (x, z), (u, v) in zip(A, A[1:]): m.pole((x, -.05, z), (u, -.05, v), .09, strip="white", tint=BRASS, n=5, caps=False)
        [m.pole((x, -.04, 1.5), (x, -.04, 1.5 + h * (.93 if abs(x) < .1 else .74)), .03, strip="white", tint=DARK, n=4) for x in (-.42, 0, .42)]; [m.pole((-w / 2, -.04, z), (w / 2, -.04, z), .03, strip="white", tint=DARK, n=4) for z in (2.5, 3.5, 4.5)]; m.pop()
    for t in (36, 72, 108, 144): a = math.radians(t); x, y, _ = P(a, 0, R - .45); m.lathe((x, y, 0), [(.34, 0), (.34, .4), (.20, .5), (.18, H - 1), (.34, H - .6)], 10, "white", [BRASS, BRASS, mul(BRASS, .8), mul(BRASS, .7), BRASS])
    m.face([(R * math.cos(math.tau * i / 30), R * .84 * math.sin(math.tau * i / 30) + .4, .0) for i in range(30)], [(.5, .5)] * 30, "white", mul(PAVE[1], .82)); star(m, (0, -.4, .012), (1, 0, 0), (0, 1, 0), 2.6, mul(TEAL, .9), (.94, .80, .5), 8); [m.lathe((0, -.4, .006), [(q, 0), (q + .12, .004)], 40, "white", BRASS) for q in (2.9, 4.6)]
    for z in (6.9,): [m.pole(P(math.radians(-10 + 200 * i / 12), z, R - .5), P(math.radians(-10 + 200 * (i + 1) / 12), z, R - .5), .20, tint=OAK_D, n=6, caps=False) for i in range(12)]
    for y in (1.0, 3.6): m.box((0, y, 7.5), (13, .34, .42), "wood", OAK_D, .04)
    for x, y in ((-3.6, 1.2), (3.6, 1.2)): lamp(m, x, y, 6.6, 1.7, .8)
    m.push((6.35, -.4, 0), rot=-1.35); opening(m, 0, 0, 1.9, 3.7, 0, (.98, .78, .52), GOLD, 7, .10, .18); m.pop(); return m


def gear_swing():
    """The pendulum, 4.6 m down from the origin: a brass rod with a round weight."""
    m = Model("gear_swing"); m.pole((0, 0, 0), (0, 0, -3.8), .06, strip="white", tint=BRASS, n=8); m.push((0, 0, -4.1), rx=math.pi / 2); m.lathe((0, 0, -.14), [(0, 0), (.56, .02), (.64, .14), (.56, .26), (0, .28)], 26, "white", (1, .78, .34)); m.lathe((0, 0, .14), [(.40, 0), (.38, .03), (.28, .03)], 22, "white", mul(BRASS, .8)); m.pop(); return m


def gear_desk():
    """The control desk of the tower, 4.2 m wide, 1.15 high: turquoise with golden work, four round feet on top at x -1.35, -.45, .45, 1.35 for the rings (gear_ring), a slot for a lever at the right (1.85)."""
    m = Model("gear_desk"); m.box((0, 0, .55), (4.3, 1.2, 1.0), "white", TEAL, .16); m.box((0, 0, 1.08), (4.45, 1.32, .14), "white", BRASS, .05); m.box((0, 0, .06), (4.45, 1.32, .14), "white", BRASS, .05)
    for x in (-1.6, -.55, .55, 1.6): star(m, (x, -.615, .56), (1, 0, 0), (0, 0, 1), .26, (1, .86, .46), TEAL_L, 8)
    for x in (-1.35, -.45, .45, 1.35): m.lathe((x, 0, 1.14), [(.22, 0), (.20, .05), (.08, .09), (.06, .20), (0, .20)], 14, "white", mul(BRASS, 1.1))
    for s in (-1, 1): m.box((s * 2.13, 0, .56), (.14, 1.3, 1.0), "white", BRASS, .05)
    return m


def gear_ring():
    """A golden ring that stands and can be turned round its foot, .62 m wide, its foot at the origin; a mark on its top."""
    m = Model("gear_ring"); n = 20; G = (1, .80, .36)
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((.26 * math.cos(a), 0, .34 + .26 * math.sin(a)), (.26 * math.cos(b), 0, .34 + .26 * math.sin(b)), .062, strip="white", tint=mul(G, 1 + .05 * (i % 2)), n=8, caps=False)
    m.lathe((0, 0, .60), [(.07, 0), (.08, .05), (0, .12)], 8, "white", TEAL_L); m.pole((0, 0, 0), (0, 0, .10), .05, strip="white", tint=G, n=8); return m


def gear_niche():
    """A piece of the balcony: wall with a small golden compartment (its door is gear_door), 2.6 m wide, 3.4 high; warm light inside; its opening at 1.35 up."""
    m = Model("gear_niche"); m.box((0, .5, 1.7), (2.6, .8, 3.4), "white", SAND, .05); [m.box((s * 1.2, .35, 1.7), (.4, 1.0, 3.5), "white", SAND_L, .06) for s in (-1, 1)]; A = arch(0, 1.1, 1.05, 1.25, 7); m.face([(x, .08, z) for x, z in A][::-1], [(.5, .5)] * len(A), "white", [(1, .72, .28), (1, .72, .28)] + [(1, .92, .62)] * (len(A) - 2))
    for (x, z), (u, v) in zip(A, A[1:]): m.pole((x, .04, z), (u, .04, v), .085, strip="white", tint=GOLD, n=6, caps=False)
    m.box((0, -.05, 1.0), (1.4, .42, .14), "white", GOLD, .03); tiles(m, (-.9, .085, 2.6), (1, 0, 0), (0, 0, 1), 1.8, .4, .4, TEAL); m.baked = True; return m


def gear_door():
    """The small door of the compartment, hinge at the origin, 1.1 wide to +x."""
    m = Model("gear_door"); A = arch(.55, 1.1, 0, 1.25, 7); [m.face([(x, s * .05, z) for x, z in (A[::-1] if s < 0 else A)], [(.5, .5)] * len(A), "white", TEAL) for s in (-1, 1)]
    for (x, z), (u, v) in zip(A, A[1:] + A[:1]): m.pole((x, 0, z), (u, 0, v), .07, strip="white", tint=GOLD, n=6, caps=False)
    star(m, (.55, -.06, .55), (1, 0, 0), (0, 0, 1), .30, (1, .86, .46), TEAL_L, 8); return m


def isle_gear4():
    """The fourth part of the great bridge: a double golden gear, the small one before the large one with pierced work between eight spokes, a turquoise half ball in the middle, 1.4 m across, flat to the front."""
    m = Model("isle_gear4"); cog(m, .58, .16, 16, 8, GOLD, .30, .20, .14, .8, (0, .06, .70)); cog(m, .36, .14, 8, 8, (1, .90, .56), .40, .30, .20, .8, (0, -.10, .70))
    m.push((0, -.16, .70), rx=math.pi / 2); m.lathe((0, 0, 0), [(.20, 0), (.20, .05), (.17, .06), (.15, .12), (.08, .18), (0, .20)], 20, "white", [GOLD, GOLD, (.06, .58, .60), (.14, .78, .76), (.50, .96, .92), (.86, 1, .98)], blend=True); m.pop(); m.baked = True; return m


def gear_jet():
    """The water of a fountain: a tall jet and four low bows round it, 3 m high."""
    m = Model("gear_jet"); m.lathe((0, 0, 0), [(.16, 0), (.10, 1.2), (.14, 2.4), (.26, 2.9), (0, 3.05)], 9, "white", [(.74, .94, 1), (.90, .98, 1), (1, 1, 1), (1, 1, 1), (1, 1, 1)])
    for k in range(6): a = math.tau * k / 6; Q = [(1.3 * f * math.cos(a), 1.3 * f * math.sin(a), 1.7 * 4 * f * (1 - f) * .8 + .2 * (1 - f)) for f in (0, .2, .4, .6, .8, 1)]; [m.pole(p, q, .055, strip="white", tint=(.88, .98, 1), n=5, caps=False) for p, q in zip(Q, Q[1:])]
    m.baked = True; return m
