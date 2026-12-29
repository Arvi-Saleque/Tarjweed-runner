"""Stage 3, the eighth and last island: the island of inventions (no real place; its giant book is the game's own idea): a round island of stone in a golden ring, a gate, a workshop, an open library, and in
the middle a book as large as a house. Pictures to aim at: art_source/plans/stage3/concept/22 to 24. x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, lamp, petals, arch, Q4, OAK, OAK_D, GOLD, LEAFS
from coral import rock, tie, PLANK, ROPE
from gears import BRASS
from cloud import plate, rose, lotus, IVORY, MARBLE, RED

ALL = ["inv_land", "inv_gate", "inv_shop", "inv_library", "inv_arcade", "inv_tower", "inv_wall", "inv_half", "inv_cover", "inv_lock", "inv_dish", "inv_sea", "inv_press", "inv_key", "inv_gems", "inv_keyframe", "inv_shaft", "inv_socket", "inv_bench", "inv_bluebook", "inv_leaf"]
STONE = [(.66, .60, .74), (.58, .53, .68), (.74, .68, .80), (.54, .50, .66)]; BLUE = (.16, .24, .62); BLUE_L = (.26, .38, .78); PURPLE = [(.66, .42, .90), (.78, .56, .96), (.56, .34, .82)]; WARM = (1.0, .82, .44); NAVY = (.10, .15, .42)


def disc(m, cx, cy, r0, r1, z, n, tint, sect=1):
    """A flat ring of n slabs, their colours a little apart."""
    r = random.Random(int(r1 * 10 + cx * 3))
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; P = lambda t, q: (cx + q * math.cos(t), cy + q * math.sin(t), z); c = mul(tint, r.uniform(.93, 1.05)) if sect else tint; m.face([P(a, r0), P(a, r1), P(b, r1), P(b, r0)] if r0 else [P(a, r1), P(b, r1), (cx, cy, z)], Q4 if r0 else [(.5, .5)] * 3, "white", c)


def mosaic(m, cx, cy, R, z):
    disc(m, cx, cy, R * .94, R, z + .012, 40, GOLD, 0); disc(m, cx, cy, R * .62, R * .94, z + .010, 32, (.40, .56, .82)); disc(m, cx, cy, R * .56, R * .62, z + .012, 40, GOLD, 0); disc(m, cx, cy, 0, R * .56, z + .010, 24, (.90, .84, .80))
    for k in range(12): a = math.tau * k / 12; c = (cx + R * .78 * math.cos(a), cy + R * .78 * math.sin(a), z + .02); star(m, c, (math.cos(a), math.sin(a), 0), (-math.sin(a), math.cos(a), 0), R * .13, IVORY, (.96, .72, .40), 4)
    star(m, (cx, cy, z + .02), (1, 0, 0), (0, 1, 0), R * .46, (.66, .48, .80), IVORY, 8); star(m, (cx, cy, z + .03), (1, 0, 0), (0, 1, 0), R * .28, (.98, .84, .50), IVORY, 8)


def inv_land():
    """The round island, 33 m across, its floor at 0: paved in rings, a golden ring round it in the water, two mosaics (at (-9.6, 1.4) and (9.6, 1.4) of the game), in the middle a platform 1.2 m high (radius 6.2, middle at z -4) with lit windows and steps to the front."""
    m = Model("inv_land"); n = 48
    for r0, r1, c in ((0, 7.0, STONE[0]), (7.0, 9.0, STONE[2]), (9.0, 11.2, STONE[1]), (11.2, 13.4, STONE[0]), (13.4, 15.6, STONE[3]), (15.6, 16.5, STONE[2])): disc(m, 0, 0, r0, r1, 0, n, c)
    m.lathe((0, 0, -2.0), [(16.9, 0), (16.7, 1.3), (16.9, 1.34), (16.9, 2.10), (16.5, 2.12)], n, "white", [(.50, .52, .66), (.66, .62, .74), IVORY, IVORY, IVORY]); m.lathe((0, 0, -.62), [(18.0, 0), (18.9, 0), (18.9, .20), (18.0, .20), (18.0, 0)], 64, "white", GOLD)
    for k in range(24):
        a = math.tau * (k + .5) / 24; p = (18.45 * math.cos(a), 18.45 * math.sin(a), -.5); m.lathe(p, [(.55, 0), (.62, .14), (.46, .30), (0, .42)] if k % 2 else [(.34, 0), (.36, .16), (0, .26)], 12, "white", GOLD); m.pole((16.8 * math.cos(a), 16.8 * math.sin(a), -.50), (18.1 * math.cos(a), 18.1 * math.sin(a), -.50), .09, strip="white", tint=BRASS, n=6)
    for s in (-1, 1): mosaic(m, s * 9.6, -1.4, 3.1, 0)
    m.lathe((0, 4.0, 0), [(6.7, 0), (6.7, .22), (6.3, .26), (6.2, 1.06), (6.45, 1.10), (6.45, 1.20), (6.1, 1.21), (0, 1.21)], 40, "white", [MARBLE, MARBLE, GOLD, STONE[2], GOLD, GOLD, STONE[0], STONE[0]]); disc(m, 0, 4.0, 5.2, 5.5, 1.225, 40, GOLD, 0); disc(m, 0, 4.0, 5.5, 5.9, 1.222, 40, BLUE_L)
    for k in range(20):
        a = math.tau * k / 20
        if abs(math.sin(a) + 1) < .12: continue
        m.push((6.26 * math.cos(a), 4.0 + 6.26 * math.sin(a), 0), rot=a + math.pi / 2); A = arch(0, 1.0, .34, .62, 5); m.face([(x, -.05, z) for x, z in A][::-1], [(.5, .5)] * len(A), "white", WARM); [m.pole((x, -.06, z), (u, -.06, v), .04, strip="white", tint=GOLD, n=5, caps=False) for (x, z), (u, v) in zip(A, A[1:] + A[:1])]; m.pop()
    for k in range(5): m.box((0, -2.5 - .42 * k, 1.08 - .23 * k - .2), (3.4, .46, .46), "white", mul(MARBLE, 1 - .03 * k), .02)
    for s in (-1, 1): m.box((s * 1.95, -3.2, .5), (.40, 2.4, 1.0), "white", IVORY, .05); m.lathe((s * 1.95, -4.3, 1.0), [(.26, 0), (.28, .10), (.22, .16), (.30, .36), (.20, .56), (0, .62)], 12, "white", [GOLD, GOLD, IVORY, IVORY, IVORY, IVORY])
    r = random.Random(6)
    for x, z, a in ((-14.6, 5.0, 1.0), (-15.2, -3.4, .9), (14.6, 5.0, 1.0), (15.2, -3.4, .9), (-6.2, 9.4, .8), (6.4, 9.4, .8), (-12.0, 8.6, .9), (12.0, 8.6, .9)): m.box((x, -z, .22), (a * 1.7, a * 1.2, .44), "white", IVORY, .06); petals(m, (x, -z, .62), (a * .8, a * .55, .42), 16, r, big=.17, pinks=PURPLE if a > .85 else [(1, 1, .96), (.98, .94, 1)])
    m.baked = True; return m


def roof4(m, x, y, z, w, h):
    m.hip(x, y, w, w, z, z + h, .02, "white", (.20, .32, .72), .10, ridge_tint=GOLD); m.lathe((x, y, z + h), [(.12, 0), (.18, .12), (.08, .22), (.13, .36), (0, .66)], 9, "white", GOLD)


def window(m, x, y, z, w, h):
    A = arch(x, w, z, h, 6); m.face([(a, y - .02, b) for a, b in A][::-1], [(.5, .5)] * len(A), "white", WARM); [m.pole((a, y - .04, b), (c, y - .04, d), .05, strip="white", tint=GOLD, n=5, caps=False) for (a, b), (c, d) in zip(A, A[1:] + A[:1])]; m.box((x, y - .03, z + h * .45), (.05, .04, h * .8), "white", GOLD)


def vines(m, L, seed, s=1.0): r = random.Random(seed); [petals(m, p, (a * s, .42 * s, h * s), int(16 * a * s) + 6, r, big=.15, pinks=PURPLE) for p, a, h in L]


def inv_gate():
    """The gate of the harbour, 11 m wide: a pointed arch 3.4 m wide and 4.2 high with a lantern, walls, two low towers with blue roofs, blue banners with a golden wheel, purple flowers over all."""
    m = Model("inv_gate"); A = arch(0, 3.4, 0, 4.0, 9); B = arch(0, 4.8, 0, 4.9, 9)
    for (a, b), (c, d), (e, f), (g, h) in zip(A, A[1:], B, B[1:]): both(m, [(e, -.45, f), (g, -.45, h), (c, -.45, d), (a, -.45, b)][::-1], "white", IVORY); both(m, [(e, .45, f), (g, .45, h), (c, .45, d), (a, .45, b)], "white", mul(IVORY, .9)); both(m, [(a, -.45, b), (c, -.45, d), (c, .45, d), (a, .45, b)], "white", STONE[2], STONE[1]); m.pole((a, -.47, b), (c, -.47, d), .06, strip="white", tint=GOLD, n=5, caps=False)
    for s in (-1, 1):
        m.box((s * 3.3, 0, 1.7), (1.9, .8, 3.4), "white", STONE[2], .03); m.box((s * 3.3, 0, 3.46), (2.1, 1.0, .18), "white", GOLD, .02); m.box((s * 5.2, 0, 1.75), (2.0, 1.7, 3.5), "white", IVORY, .04); m.box((s * 5.2, 0, 3.55), (2.2, 1.9, .16), "white", GOLD, .02); roof4(m, s * 5.2, 0, 3.6, 2.6, 1.5); window(m, s * 5.2, -.86, 1.0, .9, 1.5)
        both(m, [(s * 3.3 - .5, -.44, 3.1), (s * 3.3 + .5, -.44, 3.1), (s * 3.3 + .5, -.44, 1.3), (s * 3.3, -.44, 1.0), (s * 3.3 - .5, -.44, 1.3)][::-1], "white", BLUE); plate(m, (s * 3.3, 2.2), .22, .30, -.50, -.45, GOLD, 16); [m.pole((s * 3.3, -.47, 2.2), (s * 3.3 + .28 * math.cos(a), -.47, 2.2 + .28 * math.sin(a)), .02, strip="white", tint=GOLD, n=4) for a in [math.tau * k / 6 for k in range(6)]]
    m.lathe((0, 0, 4.9), [(.3, 0), (.36, .14), (.2, .24), (.3, .5), (.1, .8), (0, 1.0)], 12, "white", GOLD); lamp(m, 0, 0, 3.8, 2.0, .3); vines(m, [((-3.0, -.4, 3.6), 1.3, .5), ((3.0, -.4, 3.6), 1.3, .5), ((-1.7, -.5, 4.5), .7, .5), ((1.7, -.5, 4.5), .7, .5), ((-4.2, -.5, 2.6), .4, .9), ((4.2, -.5, 2.6), .4, .9)], 3); m.baked = True; return m


def shell(m, w, d, h):
    """An open hall: a floor one step high, two pillars, a wall behind and at the sides, over it a round roof of blue tiles in a golden rim; open to -y."""
    m.box((0, 0, .06), (w + .6, d + .6, .24), "white", STONE[2], .04); m.box((0, d / 2, h * .42), (w, .24, h * .84), "wood", mul(OAK, .82)); [m.box((s * w / 2, .3, h * .30), (.24, d - .6, h * .60), "wood", mul(OAK, .74)) for s in (-1, 1)]; n = 12; R = lambda f, q: (-w / 2 * q * math.cos(math.pi * f), h * .58 + h * .40 * q * math.sin(math.pi * f))
    for i in range(n):
        f, g = i / n, (i + 1) / n; a, b = R(f, 1.10), R(g, 1.10); c, e = R(f, 1.0), R(g, 1.0); y0, y1 = -d / 2 - .4, d / 2 + .3; m.face([(a[0], y0, a[1]), (a[0], y1, a[1]), (b[0], y1, b[1]), (b[0], y0, b[1])][::-1], Q4, "white", mul((.22, .35, .76), 1.10 if i % 2 else .92)); m.face([(c[0], y0, c[1]), (c[0], y1, c[1]), (e[0], y1, e[1]), (e[0], y0, e[1])], Q4, "wood", mul(OAK, .6)); m.face([(a[0], y0, a[1]), (b[0], y0, b[1]), (e[0], y0, e[1]), (c[0], y0, c[1])], Q4, "white", IVORY); m.pole((a[0], y0 - .02, a[1]), (b[0], y0 - .02, b[1]), .08, strip="white", tint=GOLD, n=6, caps=False); m.pole((c[0], y0 - .02, c[1]), (e[0], y0 - .02, e[1]), .06, strip="white", tint=GOLD, n=6, caps=False)
    m.face([(R(i / n, 1.0)[0], d / 2 - .13, R(i / n, 1.0)[1]) for i in range(n + 1)][::-1], [(.5, .5)] * (n + 1), "white", (.52, .34, .24))
    for s in (-1, 1): m.lathe((s * w / 2, -d / 2 - .2, .12), [(.36, 0), (.36, .2), (.26, .28), (.24, h * .46), (.36, h * .50), (.38, h * .54)], 12, "white", [GOLD, IVORY, IVORY, IVORY, GOLD, GOLD])
    roof4(m, 0, .3, h * 1.02, w * .34, 1.0); vines(m, [((-w * .46, -d / 2 - .5, h * .74), .8, .7), ((w * .46, -d / 2 - .5, h * .74), .8, .7), ((-w * .54, -d / 2 - .3, h * .44), .5, .9), ((w * .54, -d / 2 - .3, h * .44), .5, .9)], int(w * 10))


def cog(m, x, y, z, r, tint=GOLD, n=10):
    plate(m, (x, z), r * .36, r * .78, y - .06, y, tint, 24); [(m.push((x + r * .84 * math.cos(math.tau * k / n), y - .03, z + r * .84 * math.sin(math.tau * k / n)), ry=-math.tau * k / n), m.box((0, 0, 0), (r * .30, .06, r * .24), "white", tint, .01), m.pop()) for k in range(n)]; [m.pole((x, y - .03, z), (x + r * .5 * math.cos(a), y - .03, z + r * .5 * math.sin(a)), r * .06, strip="white", tint=tint, n=5) for a in [math.tau * k / 5 for k in range(5)]]


def inv_shop():
    """The inventor's workshop, 7 x 4.6 m, open to -y: a golden wheel over it, shelves with jars, cogs on the wall, rolls of paper in a basket (its bench is inv_bench)."""
    m = Model("inv_shop"); shell(m, 7.0, 4.6, 5.0); cog(m, 0, -2.76, 5.0, .85); cog(m, 0, 2.14, 3.1, .9); cog(m, 1.25, 2.14, 3.7, .5, BRASS); cog(m, -1.2, 2.14, 2.5, .45, BRASS); r = random.Random(3)
    for s in (-1, 1):
        for z in (1.5, 2.2, 2.9): m.box((s * 2.55, 2.0, z), (1.5, .36, .07), "wood", OAK_D, .01); [m.lathe((s * 2.55 - .55 + .27 * k, 1.98, z + .04), [(.09, 0), (.10, .18), (.05, .24), (.05, .30)], 8, "white", r.choice([(.30, .56, .76), (.86, .56, .30), (.46, .70, .56), GOLD, (.70, .48, .80)])) for k in range(5)]
    m.lathe((-2.8, -.9, .18), [(.30, 0), (.38, .5), (.40, .54)], 12, "wood", OAK); [m.pole((-2.8 + .14 * math.cos(k), -.9 + .14 * math.sin(k), .3), (-2.8 + .3 * math.cos(k), -.9 + .3 * math.sin(k), 1.2), .06, strip="white", tint=(.97, .92, .80), n=7) for k in range(6)]; lamp(m, 0, -.2, 4.5, 2.2, .6); lamp(m, -2.0, -1.6, 3.9, 1.5, .4); lamp(m, 2.0, -1.6, 3.9, 1.5, .4); m.baked = True; return m


def books(m, x0, x1, y, z, r, h=.44):
    x = x0
    while x < x1 - .08: w = r.uniform(.07, .13); m.box((x + w / 2, y, z + h * r.uniform(.40, .48)), (w * .92, .26, h * r.uniform(.80, .96)), "white", r.choice([(.70, .22, .24), (.18, .34, .62), (.88, .66, .30), (.24, .50, .40), (.52, .30, .58), (.90, .84, .74)]), 0); x += w


def inv_library():
    """The last library, 7.4 x 4.8 m, open to -y: shelves of books to the roof on three sides, a round window on the sea behind, a carpet, lanterns, a ladder; the reading desk is inv_bench."""
    m = Model("inv_library"); shell(m, 7.4, 4.8, 5.2); r = random.Random(7); plate(m, (0, 3.7), 0, .72, 2.10, 2.2, (.52, .60, .92), 24); plate(m, (0, 3.7), .70, .84, 2.04, 2.2, GOLD, 24); [m.box((0, 2.06, 3.7), s, "white", GOLD) for s in ((.05, .05, 1.4), (1.4, .05, .05))]
    for z in (.30, .86, 1.42, 1.98, 2.54): m.box((0, 2.05, z - .03), (6.9, .40, .06), "wood", OAK_D, .01); [books(m, a, b, 2.05, z, r) for a, b in ((-3.4, -1.2), (-1.1, 1.1), (1.2, 3.4))]
    [m.box((x, 2.05, 1.6), (.08, .42, 2.9), "wood", OAK_D, .01) for x in (-3.45, -1.15, 1.15, 3.45)]
    for s in (-1, 1):
        for z in (.30, .86, 1.42, 1.98): m.push((s * 3.36, .8, 0), rot=-s * math.pi / 2); m.box((0, 0, z - .03), (2.4, .36, .06), "wood", OAK_D, .01); books(m, -1.15, 1.15, 0, z, r); m.pop()
    [m.pole((2.0 + dx, 1.3, .2), (2.0 + dx, 1.9, 3.0), .04, tint=OAK, n=6) for dx in (-.25, .25)]; [m.pole((1.75, 1.36 + .11 * k, .5 + .5 * k), (2.25, 1.36 + .11 * k, .5 + .5 * k), .03, tint=OAK, n=5) for k in range(5)]
    [m.lathe((0, -.6, .185), [(q, 0), (q + w, .004)], 32, "white", c) for q, w, c in ((0, 1.6, (.62, .24, .40)), (1.6, .14, GOLD), (1.74, .22, NAVY))]; [lamp(m, x, -1.0, 4.4, 1.8, .6) for x in (-2.0, 0, 2.0)]; m.baked = True; return m


def inv_bench():
    """A long table of dark wood, 3 x 1.2 m, .95 m high, golden corners, with drawers."""
    m = Model("inv_bench"); m.box((0, 0, .90), (3.0, 1.2, .10), "wood", mul(OAK, .95), .02, along="x"); m.box((0, .05, .70), (2.7, .95, .30), "wood", OAK_D, .02); [m.box((x, -.44, .70), (.74, .04, .20), "wood", OAK, .01) for x in (-.88, 0, .88)]; [m.lathe((x, -.47, .70), [(.0, -.03), (.04, 0), (0, .03)], 7, "white", GOLD) for x in (-.88, 0, .88)]; [m.pole((x, y, 0), (x, y, .85), .08, .07, tint=OAK_D, n=8) for x in (-1.3, 1.3) for y in (-.42, .42)]; [m.box((x, y, .90), (.18, .18, .12), "white", GOLD, .01) for x in (-1.43, 1.43) for y in (-.53, .53)]; m.baked = True; return m


def inv_arcade():
    """The arcade behind the court, 17 m wide in a soft bow, 4.4 m high: seven arches on ivory columns, a lantern in every other one, purple flowers along the top."""
    m = Model("inv_arcade"); n = 7; P = [(17 * (i / n - .5), 2.2 * (1 - (2 * i / n - 1) ** 2)) for i in range(n + 1)]
    for x, y in P: m.lathe((x, y, 0), [(.40, 0), (.40, .2), (.27, .28), (.24, 2.5), (.36, 2.62), (.38, 2.8)], 10, "white", [GOLD, IVORY, IVORY, IVORY, GOLD, GOLD])
    for i in range(n):
        a, b = P[i], P[i + 1]; N = 7; q = [(f, 2.75 + 1.05 * math.sin(math.pi * f)) for f in [k / N for k in range(N + 1)]]; L = lambda t, h: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, h)
        for (f, z), (g, v) in zip(q, q[1:]): both(m, [L(f, z), L(g, v), L(g, 4.2), L(f, 4.2)], "white", IVORY, STONE[1]); m.pole(L(f, z), L(g, v), .05, strip="white", tint=GOLD, n=5, caps=False)
        m.pole(L(0, 4.25), L(1, 4.25), .14, strip="white", tint=GOLD, n=7, caps=False); i % 2 == 0 and lamp(m, *L(.5, 3.7), 1.7, .2)
        c = L(.5, 4.3); vines(m, [(c, 1.1, .45), (L(.02, 3.8), .4, .8)], i + 20)
    m.baked = True; return m


def inv_tower():
    """A slim tower of ivory stone, 3 m wide, 8.4 m high, a blue roof with a golden top, lit windows, a blue banner."""
    m = Model("inv_tower"); m.box((0, 0, 2.9), (2.7, 2.7, 5.8), "white", STONE[2], .06); [m.box((0, 0, z), (3.0, 3.0, .22), "white", GOLD if z > 3 else IVORY, .03) for z in (.12, 4.1, 5.8)]; roof4(m, 0, 0, 5.9, 3.7, 2.0); window(m, 0, -1.36, 4.4, .8, 1.2); window(m, 0, -1.36, .9, 1.1, 1.7); both(m, [(-.45, -1.42, 4.0), (.45, -1.42, 4.0), (.45, -1.42, 3.0), (0, -1.42, 2.75), (-.45, -1.42, 3.0)][::-1], "white", BLUE); star(m, (0, -1.44, 3.45), (1, 0, 0), (0, 0, 1), .26, GOLD, None, 8); vines(m, [((1.2, -1.3, 2.2), .5, 1.2), ((-1.2, -1.3, 1.2), .6, .8), ((1.1, -1.3, 5.6), .6, .4)], 11); m.baked = True; return m


def inv_wall():
    """The wall of memories, 8 m wide, 5 m high, looking to -y: a round field of blue mosaic between two columns, in it seven round golden places (one in the middle of the top row ... two, three, two)."""
    m = Model("inv_wall"); m.box((0, .3, 2.5), (7.4, .5, 5.0), "white", STONE[2], .04); [m.lathe((s * 3.7, 0, 0), [(.46, 0), (.46, .24), (.32, .34), (.30, 4.3), (.44, 4.46), (.46, 4.7)], 12, "white", [GOLD, IVORY, IVORY, IVORY, GOLD, GOLD]) for s in (-1, 1)]; m.box((0, .2, 4.95), (8.4, .9, .26), "white", GOLD, .03); plate(m, (0, 2.45), 0, 2.30, .02, .06, (.24, .36, .70), 36); plate(m, (0, 2.45), 2.24, 2.42, -.02, .06, GOLD, 40)
    for q, k, c in ((2.05, 28, (.90, .80, .62)), (1.62, 22, (.44, .58, .88)), (.95, 14, (.90, .80, .62))): [star(m, (q * math.cos(math.tau * i / k), .0, 2.45 + q * math.sin(math.tau * i / k)), (1, 0, 0), (0, 0, 1), .10, c, None, 4) for i in range(k)]
    vines(m, [((-3.6, -.2, 4.7), .9, .5), ((3.6, -.2, 4.7), .9, .5), ((-3.9, -.3, 3.4), .45, 1.0), ((3.9, -.3, 3.4), .45, 1.0), ((-3.6, -.4, .4), .8, .5), ((3.6, -.4, .4), .8, .5)], 9); m.baked = True; return m


def swirl(m, x, y, z, s, up=1):
    P = [(x + s * (.10 + .30 * t) * math.cos(6.2 * t), y + up * s * (.10 + .30 * t) * math.sin(6.2 * t), z) for t in [i / 9 for i in range(10)]]; [m.pole(a, b, .035 * s + .015, strip="white", tint=GOLD, n=5, caps=False) for a, b in zip(P, P[1:])]


def inv_half():
    """One half of the giant book as it lies open: 3.7 m wide (x 0 at the spine to 3.7), 5.2 deep, .55 thick; below the blue cover with golden edges, on it the block of pages, its top blue and gold like a sea chart. The underside is the outside of the book: ornaments in gold."""
    m = Model("inv_half"); W, D = 3.7, 2.6; m.box((W / 2, 0, .07), (W, 2 * D, .14), "white", BLUE, .03)
    for y in (-D + .06, D - .06): m.box((W / 2, y, .07), (W, .14, .19), "white", GOLD, .02)
    m.box((W - .06, 0, .07), (.14, 2 * D, .19), "white", GOLD, .02); m.box((W / 2 - .08, 0, .33), (W - .34, 2 * D - .36, .38), "white", (.97, .92, .80), .03); [m.box((W / 2 - .06, 0, .20 + .09 * k), (W - .30, 2 * D - .32, .018), "white", (.86, .76, .58)) for k in range(4)]
    m.face([(.02, -D + .22, .525), (W - .30, -D + .22, .525), (W - .30, D - .22, .525), (.02, D - .22, .525)], Q4, "white", [(.16, .30, .62), (.22, .40, .74), (.16, .30, .62), (.12, .24, .54)]); E = [(.10, -D + .34), (W - .42, -D + .34), (W - .42, D - .34), (.10, D - .34)]; [m.pole((*a, .535), (*b, .535), .035, strip="white", tint=GOLD, n=5) for a, b in zip(E, E[1:] + E[:1])]; [swirl(m, W - .95, s * (D - .85), .54, .9, s) for s in (-1, 1)]
    E = [(.30, -D + .34), (W - .36, -D + .34), (W - .36, D - .34), (.30, D - .34)]; [m.pole((*a, -.01), (*b, -.01), .04, strip="white", tint=GOLD, n=5) for a, b in zip(E, E[1:] + E[:1])]; [swirl(m, x, s * (D - .9), -.01, 1.1, s) for s in (-1, 1) for x in (.95, W - .95)]; n = 16; [m.pole((W / 2 + .95 * math.cos(math.tau * i / n), .95 * math.sin(math.tau * i / n), -.01), (W / 2 + .95 * math.cos(math.tau * (i + 1) / n), .95 * math.sin(math.tau * (i + 1) / n), -.01), .05, strip="white", tint=GOLD, n=5, caps=False) for i in range(n)]
    for k in range(8): a, b = math.tau * k / 8, math.tau * (k + .5) / 8; c = math.tau * (k - .5) / 8; Q = lambda t, q: (W / 2 + q * math.cos(t), q * math.sin(t), -.03); m.face([Q(0, 0), Q(b, .34), Q(a, .82), Q(c, .34)], Q4, "white", mul(GOLD, .92 + .10 * (k % 2)))
    [m.box((W - .20, s * (D - .2), .07), (.5, .5, .22), "white", mul(GOLD, 1.04), .03) for s in (-1, 1)]; m.baked = True; return m


def inv_cover():
    """The spine of the giant book, 5.2 m along y at x 0, round and blue with golden bands."""
    m = Model("inv_cover"); m.push((0, 2.6, .16), rx=math.pi / 2); m.lathe((0, 0, 0), [(.24, 0), (.24, 5.2)], 12, "white", NAVY); [m.lathe((0, 0, z), [(.25, 0), (.28, .05), (.28, .15), (.25, .20)], 12, "white", GOLD) for z in (.05, 1.2, 2.5, 3.8, 4.95)]; m.pop(); m.baked = True; return m


def spikes(k, R, r): return [((R if i % 2 == 0 else r) * math.sin(math.tau * i / (2 * k)), (R if i % 2 == 0 else r) * math.cos(math.tau * i / (2 * k))) for i in range(2 * k)]


def inv_lock():
    """The lock before the giant book, 1.5 m wide, looking to -y, its middle at the origin: a golden shield with a dark eight pointed star for the key."""
    m = Model("inv_lock"); plate(m, (0, 0), 0, .78, .0, .12, GOLD, 32); plate(m, (0, 0), .66, .80, -.05, .12, mul(GOLD, 1.05), 32); S = spikes(8, .54, .36); m.face([(x, -.012, z) for x, z in S][::1], [(.5, .5)] * 16, "white", (.22, .10, .16)); m.face([(x, -.012, z) for x, z in S][::-1], [(.5, .5)] * 16, "white", (.22, .10, .16)); [m.pole((a[0], -.02, a[1]), (b[0], -.02, b[1]), .035, strip="white", tint=(1, .92, .60), n=5, caps=False) for a, b in zip(S, S[1:] + S[:1])]; plate(m, (0, 0), 0, .13, -.03, 0, (.10, .05, .08), 14); m.baked = True; return m


def inv_socket():
    """A round place for a part of the machine, 1.1 m across, lying flat: a golden rim, dark inside, a star that shows it waits."""
    m = Model("inv_socket"); m.lathe((0, 0, 0), [(.56, 0), (.58, .10), (.46, .12), (.44, .05), (0, .05)], 24, "white", [GOLD, GOLD, GOLD, (.24, .20, .30), (.24, .20, .30)]); star(m, (0, 0, .06), (1, 0, 0), (0, 1, 0), .22, BRASS, None, 8); m.baked = True; return m


def inv_dish():
    """The golden dish on which a small island stands, 1.5 m across, .16 m high: moss on top, a rim, little cogs under it."""
    m = Model("inv_dish"); m.lathe((0, 0, 0), [(.30, 0), (.70, .04), (.78, .12), (.76, .17), (.70, .15)], 28, "white", [BRASS, GOLD, GOLD, GOLD, GOLD]); disc(m, 0, 0, 0, .71, .15, 24, (.36, .62, .38)); disc(m, 0, 0, .50, .71, .152, 24, (.30, .66, .86)); m.baked = True; return m


def inv_sea(): m = Model("inv_sea"); disc(m, 0, 0, 0, 1, 0, 32, (.22, .52, .84), 0); m.baked = True; return m


def inv_press():
    """The small hand press on the bench, .9 m high: an iron arm on a golden foot, a screw with a wooden handle (its plate comes down at the origin's front)."""
    m = Model("inv_press"); m.box((0, 0, .06), (.8, .56, .12), "white", BRASS, .03); m.box((0, .18, .42), (.20, .16, .66), "white", (.42, .40, .46), .03); m.box((0, 0, .74), (.24, .52, .14), "white", (.42, .40, .46), .03); m.pole((0, -.12, .30), (0, -.12, .92), .05, strip="white", tint=GOLD, n=8); m.lathe((0, -.12, .24), [(.17, 0), (.17, .07), (.08, .10)], 16, "white", GOLD); m.pole((-.28, -.12, .92), (.34, -.12, .92), .035, strip="white", tint=BRASS, n=6); m.pole((.20, -.12, .92), (.44, -.12, .92), .055, tint=(.62, .30, .20), n=7); m.baked = True; return m


def head(m, gems=True, frame=True):
    """The head of the star key round (0, 0) in the plane of y: eight kites of stone in golden rims, a ball at every point."""
    for k in range(8):
        a = math.pi / 2 + math.tau * k / 8; b, c = a + math.tau / 16, a - math.tau / 16; P = lambda t, q, y=0: (q * math.cos(t), y, q * math.sin(t)); A = [P(0, .10), P(b, .30), P(a, .58), P(c, .30)]
        if gems:
            top = P(a, .30, -.10); bot = P(a, .30, .10)
            for i in range(4): p, q = A[i], A[(i + 1) % 4]; f = (1.0, .82, .66, .88)[i]; m.face([p, q, top][::-1], [(.5, .5)] * 3, "white", (f, f, f)); m.face([p, q, bot], [(.5, .5)] * 3, "white", (f * .8,) * 3)
        if frame: [m.pole(p, q, .032, strip="white", tint=GOLD, n=6, caps=False) for p, q in zip(A[1:], A[2:])]; m.pole(P(0, .08), P(b, .30), .026, strip="white", tint=GOLD, n=5, caps=False); m.push(P(a, .62)); m.lathe((0, 0, -.065), [(0, 0), (.05, .02), (.07, .065), (.05, .11), (0, .13)], 9, "white", (1, .90, .50)); m.pop()
    if frame: plate(m, (0, 0), 0, .11, -.10, .10, GOLD, 14)


def shaft(m):
    m.pole((0, 0, -.60), (0, 0, -1.70), .065, strip="white", tint=GOLD, n=10); [m.lathe((0, 0, z), [(.07, 0), (.12, .03), (.12, .08), (.07, .11)], 12, "white", (1, .90, .50)) for z in (-.76, -.90, -1.72)]; [m.box((.20, 0, z), (.30, .07, w), "white", GOLD, .01) for z, w in ((-1.60, .10), (-1.42, .08))]; m.box((.32, 0, -1.51), (.07, .07, .27), "white", GOLD, .01)


def inv_keyframe(): m = Model("inv_keyframe"); head(m, False, True); m.baked = True; return m
def inv_gems(): m = Model("inv_gems"); head(m, True, False); m.baked = True; return m
def inv_shaft(): m = Model("inv_shaft"); shaft(m); m.baked = True; return m


def inv_key():
    """The golden part of the star key, whole: head and shaft, 2.4 m high, its star's middle at the origin (the stones are inv_gems, in the colour the child chose)."""
    m = Model("inv_key"); head(m, False, True); shaft(m); m.baked = True; return m


PAPER = (.99, .95, .84); INK = (.62, .48, .30)


def _leaf_z(t):
    """How high the paper lies, 0 at the spine .. 1 at the edge."""
    return .16 * math.sin(math.pi * min(1, t * 1.15) ** .7) + .02


def inv_bluebook():
    """The blue book of the child on its stand, open: on the left the eight islands as golden dots round a star, on the right nothing yet. Its leaves lie at (0, -.22, .80), tilted .95. 2.35 m wide."""
    m = Model("inv_bluebook"); m.box((0, .10, .38), (1.8, .75, .62), "wood", OAK, .04, u_m=1.6); m.box((0, .10, .05), (2.0, .9, .10), "wood", OAK_D, .02); m.box((0, .10, .72), (2.0, .9, .10), "wood", mul(OAK, 1.12), .02)
    m.push((0, -.22, .80), rx=.95); m.box((0, .72, -.05), (2.40, 1.54, .06), "white", BLUE, .02); [m.box((s * 1.10, .72 + q * .68, -.045), (.20, .18, .075), "white", GOLD, .02) for s in (-1, 1) for q in (-1, 1)]; n = 7
    for s in (-1, 1):
        for i in range(n):
            f, g = i / n, (i + 1) / n; z = _leaf_z; q = [(s * 1.10 * f, .05, z(f)), (s * 1.10 * g, .05, z(g)), (s * 1.10 * g, 1.40, z(g)), (s * 1.10 * f, 1.40, z(f))]; m.face(q if s > 0 else q[::-1], Q4, "white", mix(PAPER, (.88, .76, .56), .45 * (1 - f) ** 3)); e = [(s * 1.10 * f, .05, -.02), (s * 1.10 * g, .05, -.02), (s * 1.10 * g, .05, z(g)), (s * 1.10 * f, .05, z(f))]; m.face(e if s > 0 else e[::-1], Q4, "white", mul(PAPER, .88))
    zz = lambda x: _leaf_z(abs(x) / 1.10) + .012
    for k in range(8):
        a = math.tau * k / 8; x, y = -.56 + .33 * math.cos(a), .73 + .42 * math.sin(a); m.face([(x + .065 * math.cos(math.tau * i / 10), y + .065 * math.sin(math.tau * i / 10), zz(x + .065 * math.cos(math.tau * i / 10)) + .004) for i in range(10)], [(.5, .5)] * 10, "white", (.93, .66, .20))
    star(m, (-.56, .73, zz(-.56) + .012), (1, 0, 0), (0, 1, 0), .17, BLUE_L, GOLD); m.pop(); return m


def inv_leaf():
    """One leaf of that book by itself: the spine at the origin, it lies to the right (x), its foot at y .05; both sides are paper, on the upper one a few small drawings."""
    m = Model("inv_leaf"); n = 9
    for i in range(n):
        f, g = i / n, (i + 1) / n; z = lambda t: _leaf_z(t) + .012; q = [(1.09 * f, .055, z(f)), (1.09 * g, .055, z(g)), (1.09 * g, 1.395, z(g)), (1.09 * f, 1.395, z(f))]; c = mix(PAPER, (.88, .76, .56), .45 * (1 - f) ** 3); m.face(q, Q4, "white", c); m.face([(x, y, w - .004) for x, y, w in q][::-1], Q4, "white", mul(c, .97))
    zz = lambda x: _leaf_z(x / 1.10) + .022
    for x, y, r in ((.34, 1.02, .13), (.76, 1.02, .13), (.55, .58, .17)): star(m, (x, y, zz(x) + .006), (1, 0, 0), (0, 1, 0), r, GOLD, BLUE_L)
    for x0, x1, y in ((.22, .90, .30), (.22, .74, .22)): [m.box(((x0 + (x1 - x0) * (i + .5) / 6), y, zz(x0 + (x1 - x0) * (i + .5) / 6)), ((x1 - x0) / 7.4, .016, .005), "white", INK, 0) for i in range(6)]
    return m
