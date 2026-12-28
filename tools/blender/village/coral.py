"""Stage 3, the coral island (no real place): white sand, turquoise water, a red-roofed boat shed, a jetty the storm has broken, stone arches in the sea.
Pictures to aim at: art_source/plans/stage3/concept/. Built in the game's own places: here x right, y = -z of the game."""
import math, random
from kit import *
from town import both, star, hull, petals, lamp, Q4, OAK, OAK_D, TEAL, TEAL_L, GOLD, LEAFS, PINKS, SAND_L

ALL = ["isle_land", "isle_jetty", "isle_plank", "isle_shed", "isle_arches", "isle_reef", "isle_reef_b", "isle_wreck", "isle_bridge", "isle_misty", "isle_dolphin", "isle_star", "isle_toolbox", "isle_boards",
    "isle_crane", "isle_crank", "isle_net", "isle_cart", "isle_span", "isle_deck", "isle_farshore", "isle_gear"]
BEACH = (1.0, .92, .72); BEACH_D = (.93, .80, .56); GRASS = [(.40, .68, .24), (.50, .76, .30), (.58, .82, .34)]; ROCK = [(.66, .66, .70), (.74, .73, .76), (.58, .58, .64)]; ROPE = (.93, .78, .50); ROPE_D = (.80, .62, .36)
PLANK = [(.86, .60, .36), (.80, .54, .31), (.90, .65, .40), (.76, .50, .29)]; REDROOF = (.88, .26, .20)
# the shore (x, z of the game), round the island
SHORE = [(-9.6, 4.9), (-6.0, 5.6), (-2.0, 6.3), (2.2, 6.4), (5.0, 5.0), (7.4, 3.9), (10.2, 4.6), (13.6, 4.2), (16.0, 1.0), (16.4, -4.0), (14.0, -8.6), (9.0, -12.0), (2.0, -14.0), (-5.0, -14.0), (-11.0, -11.6), (-15.0, -8.0), (-19.6, -7.2), (-22.0, -3.8), (-20.6, -.2), (-16.0, 1.2), (-12.6, 3.0)]
# the sandy way past the four levels
WAY = [(-7.4, 5.4), (-5.4, 4.4), (-2.6, 3.4), (.6, 3.0), (3.6, 2.6), (6.4, 1.4), (8.8, -.6), (10.8, -2.8), (13.6, -4.2)]


def seg(p, a, b):
    d = b - a; t = max(0, min(1, (p - a).dot(d) / max(1e-9, d.length_squared))); return (p - a - d * t).length


def inside(p, L):
    c = False
    for (x0, y0), (x1, y1) in zip(L, L[1:] + L[:1]):
        if (y0 > p.y) != (y1 > p.y) and p.x < (x1 - x0) * (p.y - y0) / (y1 - y0) + x0: c = not c
    return c


def isle_land():
    """The whole island, 40 x 22 m: the sand slopes into the water, grass inland, a low green hill behind and a rocky head on the left for the lighthouse."""
    m = Model("isle_land"); S = [Vector(p) for p in SHORE]; W = [Vector(p) for p in WAY]; step = .75; X0, X1, Z0, Z1 = -27, 21, -19, 11; ease = lambda t: t * t * (3 - 2 * t) if 0 < t < 1 else (0 if t <= 0 else 1)
    far = lambda p: min(seg(p, a, b) for a, b in zip(S, S[1:] + S[:1])) * (1 if inside(p, SHORE) else -1); way = lambda p: min(seg(p, a, b) for a, b in zip(W, W[1:]))
    N, K = int((X1 - X0) / step), int((Z1 - Z0) / step); H, C = {}, {}
    for i in range(N + 1):
        for j in range(K + 1):
            p = Vector((X0 + step * i, Z0 + step * j)); d = far(p); n = math.sin(p.x * .9 + 1.7 * math.sin(p.y * .5)) * math.cos(p.y * .8)
            h = -.02 - .55 * ease((1.7 - d) / 2.9) - max(0, -d - .8) * .42; hill = 1.9 * math.exp(-((p.x + 1) / 7.5) ** 2 - ((p.y + 10.6) / 2.6) ** 2) + 1.7 * math.exp(-((p.x + 18.2) / 2.7) ** 2 - ((p.y + 3.4) / 2.5) ** 2)
            H[i, j] = max(-1.7, h + hill * ease(d / 1.6)); g = ease((d - 3.0 - .5 * n) / 1.3) * ease((way(p) - 1.05 - .15 * n) / .7); g = max(g, ease((hill - .25) / .5)); sand = mix(BEACH_D, BEACH, ease((d + .3) / 2.2)); sand = mul(sand, 1 + .03 * n)
            C[i, j] = mix(sand if d > -.4 else mix(sand, (.42, .84, .80), ease((-d - .2) / 1.6)), mix(GRASS[0], GRASS[2], .5 + .5 * n), g)
    P = lambda i, j: (X0 + step * i, -(Z0 + step * j), H[i, j])
    for i in range(N):
        for j in range(K):
            q = [(i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)]
            if max(H[k] for k in q) > -1.25: m.face([P(*k) for k in q], Q4, "white", [C[k] for k in q], True)
    rnd = random.Random(3)                                   # rocks round the head and along the back
    for x, z, r in [(-21.6, -1.2, 1.3), (-22.4, -3.6, 1.6), (-20.2, .4, 1.0), (-20.6, -6.4, 1.3), (-17.6, .9, .8), (-16.4, -7.6, 1.1), (15.4, 3.2, .9), (16.6, -.6, 1.2), (16.2, -5.4, .9), (13.0, -9.6, 1.3), (6.4, -13.2, 1.2), (-9.6, -12.8, 1.3), (-14.0, -9.2, 1.0), (-13.4, 2.8, .7)]: rock(m, x, -z, -.7, r, rnd)
    m.baked = True; return m


def rock(m, x, y, z, r, rnd, c=None):
    c = c or rnd.choice(ROCK); n = 8; k = [rnd.uniform(.82, 1.12) for _ in range(n)]; t = rnd.uniform(0, 6); h = r * rnd.uniform(1.25, 1.6); lv = [(1.0, 0), (1.02, .38), (.78, .78), (.40, 1.0)]
    P = lambda i, l: (x + r * lv[l][0] * k[i % n] * math.cos(math.tau * i / n + t), y + r * lv[l][0] * k[(i + l) % n] * math.sin(math.tau * i / n + t), z + h * lv[l][1] * (1 + .10 * math.sin(i * 2.1 + t)))
    for l in range(3):
        for i in range(n): a, b = mul(c, (.72, .92, 1.08)[l]), mul(c, (.92, 1.08, 1.18)[l]); m.face([P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], Q4, "white", [a, a, b, b])
    m.face([P(i, 3) for i in range(n)], [(.5, .5)] * n, "white", mul(c, 1.2))


def tie(m, x, y, z, r):
    """Rope wound round a post."""
    for k in range(3): m.lathe((x, y, z + .075 * k), [(r, 0), (r + .045, .02), (r + .045, .055), (r, .075)], 10, "white", ROPE if k % 2 else ROPE_D)


def isle_jetty():
    """The jetty, 9.8 m out into the water (-y), 2.5 m wide, its deck .32 up. The storm took the planks from 2.4 to 7.0 m: six places of .766 (isle_plank)."""
    m = Model("isle_jetty"); rnd = random.Random(5); n = 0
    for k in range(5):
        y = -.35 - 2.3 * k
        for s in (-1, 1):
            m.pole((s * 1.32, y, -1.7), (s * 1.32, y, 1.12), .17, .16, tint=mul(OAK_D, 1.1), n=9); m.lathe((s * 1.32, y, 1.12), [(.18, 0), (.19, .10), (.13, .17), (0, .19)], 9, "white", (.93, .93, .95)); tie(m, s * 1.32, y, .72, .165)
        m.pole((-1.2, y, .06), (1.2, y, .06), .09, tint=OAK_D, n=6)
    for s in (-1, 1):
        m.box((s * .92, -4.9, .16), (.18, 9.8, .16), "wood", mul(OAK_D, 1.15), .02)
        for k in range(4):
            a = -.35 - 2.3 * k; Q = lambda t: (s * 1.32, a - 2.3 * t, .84 - .26 * math.sin(math.pi * t))
            if k in (1, 2): continue                          # (the ropes at the gap are torn)
            for i in range(6): m.pole(Q(i / 6), Q((i + 1) / 6), .04, strip="white", tint=ROPE if i % 2 else ROPE_D, n=5, caps=False)
        for y, d in ((-2.65, -.5), (-7.25, .5)): m.pole((s * 1.36, y, .78), (s * 1.42, y + d, .30), .035, strip="white", tint=ROPE, n=5)
    y = 0.0
    while y < 9.75:
        if not 2.36 < y + .19 < 7.0: m.box((rnd.uniform(-.03, .03), -y - .19, .28), (2.5, .36, .10), "wood", rnd.choice(PLANK), .02)
        y += .383
    for x, y, r in ((-.75, 2.52, .35), (.62, 2.50, -.3), (.8, 6.86, .3), (-.5, 6.9, -.25)): m.box((x, -y, .24), (.85, .24, .08), "wood", mul(rnd.choice(PLANK), .85), .01, rot=r, tilt=(.10, .16 * (1 if x < 0 else -1)))
    return m


def isle_plank():
    """One new piece of the deck: two boards, 2.5 x .74 m, on their cross piece."""
    m = Model("isle_plank"); [m.box((0, s * .19, .05), (2.5, .36, .11), "wood", mul(PLANK[2 if s > 0 else 0], 1.06), .025) for s in (-1, 1)]
    for x in (-.95, .95): [m.lathe((x, s * .19, .105), [(.045, 0), (.04, .02), (0, .03)], 6, "white", (.70, .70, .74)) for s in (-1, 1)]
    return m


def isle_shed():
    """The boat builder's shed, 8 x 5.6 m, open to the sea in front (-y) and on the left: a red roof, turquoise feet, a frieze of stars, tools on the walls, a boat being built."""
    m = Model("isle_shed"); rnd = random.Random(9); w, d, h = 4.0, 5.6, 3.1
    for i in range(16): m.box((-3.75 + .5 * i, d / 2, .05), (.48, d + .3, .10), "wood", mul(PLANK[i % 4], .92), .012)
    for x, y in ((-w, 0), (w, 0), (-w, d / 2), (-w, d), (w, d), (1.9, 0)): m.box((x, y, .32), (.50, .50, .62), "white", TEAL, .05); m.box((x, y, 1.75), (.32, .32, 2.9), "wood", OAK, .03)
    for a, b in (((-w, d), (w, d)), ((w, 0), (w, d))):                      # the closed sides: upright boards
        A, B = Vector(a), Vector(b); L = (B - A).length; n = int(L / .46); r = math.atan2((B - A).y, (B - A).x)
        for i in range(n): c = A.lerp(B, (i + .5) / n); m.box((c.x, c.y, 1.75), (L / n - .02, .10, 2.85), "wood", mul(PLANK[(i * 3) % 4], .86 + .06 * (i % 2)), .01, rot=r, along="z")
    for i in range(5): m.box((2.12 + .43 * i, 0, 1.75), (.41, .10, 2.85), "wood", mul(PLANK[(i * 3) % 4], .9), .01, along="z")          # the wall beside the door
    for i in range(7):                                                     # a low lattice on the left
        y = .35 + i * .36; [m.pole((-w, y, .3), (-w, y + s * .55, .98), .035, tint=mul(OAK, 1.1), n=5, caps=False) for s in (-1, 1)]
    m.box((-w, 1.4, 1.02), (.14, 2.7, .12), "wood", OAK_D, .02)
    m.box((0, 0, h + .16), (2 * w + .5, .30, .34), "wood", OAK, .03); m.box((0, -.16, h + .16), (2 * w + .2, .05, .26), "white", TEAL, .01); [star(m, (-3.6 + .8 * i, -.195, h + .16), (1, 0, 0), (0, 0, 1), .11, (1, .93, .62)) for i in range(10)]
    m.box((-w, d / 2, h + .16), (.30, d + .3, .34), "wood", OAK, .03); m.box((w, d / 2, h + .16), (.30, d + .3, .34), "wood", OAK, .03); m.box((0, d, h + .16), (2 * w + .4, .30, .34), "wood", OAK, .03)
    top = h + 2.25
    for y in (0, d): both(m, [(-w, y, h + .3), (w, y, h + .3), (0, y, top - .1)], "wood", mul(PLANK[0], .95), mul(PLANK[0], .7), [(0, 0), (4, 0), (2, 1)])
    m.box((0, -.06, h + 1.05), (.62, .10, .62), "wood", OAK_D, .02); m.box((0, -.10, h + 1.05), (.42, .06, .42), "white", (.20, .16, .16), 0); m.push((0, d / 2, 0), rot=math.pi / 2)
    m.gable(0, 0, d + 1.5, 2 * w + 1.5, h + .02, top, "tin", REDROOF, .10, ridge=.11); m.pop()
    for s in (-1, 1): m.box((s * (w + .75) / 2, -.77, (h + .02 + top) / 2 - .05), (math.hypot(w + .75, top - h) + .1, .10, .24), "wood", mul(OAK, 1.12), .02, tilt=(0, s * math.atan2(top - h, w + .75)))
    # tools: on the back wall and inside beside the door
    def tools(y, s, x0):
        m.box((x0, y, 2.15), (2.3, .06, 1.25), "wood", mul(OAK, 1.18), .02); f = y + s * .06
        m.pole((x0 - .8, f, 1.75), (x0 - .8, f, 2.45), .035, tint=OAK_D, n=5); m.box((x0 - .8, f, 2.5), (.34, .10, .15), "white", (.55, .57, .62), .02)
        both(m, [(x0 - .35, f, 1.8), (x0 - .12, f, 1.8), (x0 - .20, f, 2.35), (x0 - .32, f, 2.35)], "white", (.78, .80, .84)); m.box((x0 - .26, f, 2.45), (.26, .06, .20), "wood", mul(RED, .9), .02)
        [m.pole((x0 + .35, f, 2.6), (x0 + .35 + k * .22, f, 1.75), .028, .015, strip="white", tint=GOLD, n=5) for k in (-1, 1)]; m.lathe((x0 + .35, f, 2.58), [(0, 0), (.07, .02), (.07, .09), (0, .11)], 8, "white", GOLD)
        m.box((x0 + .85, f, 2.15), (.12, .05, .85), "white", (1, .80, .30), .01)
    tools(d - .10, -1, -1.6); tools(.09, 1, 3.0)
    m.push((2.05, 3.5, .70), rot=math.pi / 2, scale=.62); hull(m, 2.7, .95, .75, [mul(REDROOF, .9), (.98, .96, .90), (.98, .96, .90)], up=.5, n=10); m.pop()
    for y in (2.4, 4.6): m.box((2.05, y, .38), (1.7, .16, .16), "wood", OAK_D, .02); [m.box((2.05 + s * .7, y, .22), (.16, .16, .30), "wood", OAK_D, .02) for s in (-1, 1)]
    for x, y in ((-w, -.02),): [m.lathe((x, y - .20, 1.9 + .0 * k), [(.0, 0)], 6, "white", ROPE) for k in ()]
    n = 14; [m.pole((w - .55 + .34 * math.cos(math.tau * i / n), -.16 - .02 * k, 1.75 + .42 * math.sin(math.tau * i / n)), (w - .55 + .34 * math.cos(math.tau * (i + 1) / n), -.16 - .02 * k, 1.75 + .42 * math.sin(math.tau * (i + 1) / n)), .05, strip="white", tint=ROPE if (i + k) % 2 else ROPE_D, n=5, caps=False) for i in range(n) for k in range(2)]
    for x in (-2.0, .4): lamp(m, x, .5, h - .55, .85)
    return m


def isle_arches():
    """What is left of the great bridge: stone arches of several heights on their rocks, 26 m from end to end, two of them broken off."""
    m = Model("isle_arches"); rnd = random.Random(12); c = (.70, .72, .80)
    for k, (x, r, h, whole) in enumerate(((-11, 1.7, 3.2, 1), (-5.8, 2.0, 5.0, 1), (0, 2.3, 7.2, 1), (6.0, 1.9, 4.6, .55), (11, 1.6, 3.0, 1))):
        for s in (-1, 1):
            for j in range(int(h / .9)): m.box((x + s * r, 0, .45 + .9 * j), (.95, 1.3, .88), "white", mul(c, rnd.uniform(.86, 1.08)), .06)
        n = 9; top = int(h / .9) * .9
        for i in range(n):
            a = math.pi * (i + .5) / n
            if i / n >= whole: continue
            m.push((x + r * math.cos(a), 0, top + r * math.sin(a)), ry=-(a - math.pi / 2)); m.box((0, 0, 0), (r * math.pi / n * 1.12, 1.3, .95), "white", mul(c, rnd.uniform(.90, 1.12)), .06); m.pop()
        for s in (-1, 1): rock(m, x + s * r, rnd.uniform(-.6, .6), -1.0, 1.5, rnd, mul(ROCK[k % 3], .95))
    for x, y, r in ((-13.6, .6, 1.2), (3.2, 1.2, 1.0), (13.4, -.4, 1.4)): rock(m, x, y, -1.0, r, rnd)
    return m


CORALS = [(.98, .48, .50), (.80, .46, .86), (1.0, .66, .34), (.98, .56, .76)]


def reef(name, seed, cols):
    """A bed of coral, 3 m across, .5 m high: branches with round ends and a brain coral. The water is not clear in the game: it stands just out of it."""
    m = Model(name); rnd = random.Random(seed)
    for k in range(7):
        a, r = k * 2.4, .28 + .19 * k; x, y, c = r * math.cos(a), r * math.sin(a) * .8, cols[k % len(cols)]
        if k % 4 == 3: m.lathe((x, y, -.1), [(.34, 0), (.36, .14), (.26, .28), (0, .34)], 10, "white", [mul(c, .7), c, mul(c, 1.15), mul(c, 1.2)], ribs=.14, blend=True); continue
        for i in range(5):
            t, l = math.tau * i / 5 + rnd.uniform(-.3, .3), rnd.uniform(.26, .46); p = Vector((x, y, -.1)); q = p + Vector((math.cos(t) * .22, math.sin(t) * .22, l)); m.pole(p, q, .075, .055, strip="white", tint=mul(c, .86), n=6, caps=False); m.lathe(q - Vector((0, 0, .03)), [(.055, 0), (.075, .05), (0, .11)], 6, "white", mul(c, 1.14))
            u = p.lerp(q, .6); v = u + Vector((math.cos(t + 1.3) * .13, math.sin(t + 1.3) * .13, .16)); m.pole(u, v, .045, .04, strip="white", tint=c, n=5, caps=False); m.lathe(v - Vector((0, 0, .02)), [(.04, 0), (.055, .035), (0, .08)], 6, "white", mul(c, 1.14))
    return m


def isle_reef(): return reef("isle_reef", 1, [CORALS[0], CORALS[2], CORALS[3]])
def isle_reef_b(): return reef("isle_reef_b", 6, [CORALS[1], CORALS[3], CORALS[0]])


def isle_wreck():
    """An old boat on its side against the rocks, ribs showing, its mast broken: not the child's boat (3.03)."""
    m = Model("isle_wreck"); rnd = random.Random(21); D = (.62, .44, .30); m.push((0, 0, .25), rot=.5, rx=.34, ry=-.10); n = 12; hw = lambda f: 1.25 * (1 - abs(2 * f - 1) ** 2.6) + .05; rim = lambda f: 1.15 + .55 * abs(2 * f - 1) ** 2.4
    for i in range(n):
        f0, f1 = i / n, (i + 1) / n; x0, x1 = -2.9 + 5.8 * f0, -2.9 + 5.8 * f1
        for s in (-1, 1):
            for k in range(4):
                if (i, s, k) in {(4, -1, 2), (5, -1, 2), (5, -1, 3), (6, -1, 3), (4, -1, 3), (8, 1, 3), (9, 1, 3), (2, -1, 1), (3, -1, 1)}: continue
                g0, g1 = k / 4, (k + 1) / 4; e = lambda f, g, x: (x, s * hw(f) * (.45 + .55 * g ** .6), rim(f) * g); both(m, [e(f0, g0, x0), e(f1, g0, x1), e(f1, g1, x1), e(f0, g1, x0)], "wood", mul(D, (.80, 1.0, .90, 1.10)[k]), mul(D, .66), [(x0 / 2, .1), (x1 / 2, .1), (x1 / 2, .9), (x0 / 2, .9)])
        if i % 2 == 0: [m.pole((x0, s * hw(f0) * .5, .05), (x0, s * hw(f0) * 1.0, rim(f0) + .08), .06, tint=mul(OAK_D, .9), n=5) for s in (-1, 1)]
        m.face([(x0, -hw(f0) * .45, .02), (x1, -hw(f1) * .45, .02), (x1, hw(f1) * .45, .02), (x0, hw(f0) * .45, .02)], Q4, "wood", mul(D, .7))
    m.pole((.3, 0, .1), (.5, .1, 2.5), .11, .09, tint=OAK_D, n=7); m.pole((.5, .1, 2.45), (1.9, .5, 1.5), .09, .06, tint=OAK_D, n=6); m.pop()
    for x, y, r in ((2.2, .9, .9), (2.9, -.4, .8), (-2.6, 1.0, .6)): rock(m, x, y, -.35, r, rnd)
    return m


def isle_boards():
    """Boards the storm has scattered on the sand."""
    m = Model("isle_boards"); rnd = random.Random(4)
    for x, y, r, z in ((0, 0, .2, .06), (.35, .5, -.35, .16), (-1.0, .7, .9, .06), (1.5, -.3, -.7, .06), (.1, .2, 1.1, .26)): m.box((x, y, z), (1.7, .30, .10), "wood", rnd.choice(PLANK), .02, rot=r)
    m.box((-1.5, -.4, .22), (.55, .55, .44), "wood", OAK, .03, rot=.3); return m


def isle_bridge():
    """The first of the bridges, 9 m along x: steps on, a rail on both sides, and then it stops over the water (3.04)."""
    m = Model("isle_bridge"); rnd = random.Random(15); z = lambda x: .25 + .95 * math.sin(min(1, max(0, x / 7.0)) * math.pi / 2)
    for k in range(20):
        x = .2 + .40 * k
        if k in (15, 17, 18): continue
        m.box((x, 0, z(x)), (.38, 2.5, .10), "wood", rnd.choice(PLANK), .015, tilt=(0, -math.atan2(z(x + .2) - z(x - .2), .4)), along="y")
    for s in (-1, 1):
        X = [0, 2.2, 4.4, 6.6, 8.6]
        for i, x in enumerate(X): m.box((x, s * 1.32, z(x) - .1 + (.45 if i < 4 else .1)), (.24, .24, 1.8 if i < 4 else 1.2), "wood", OAK, .03); m.box((x, s * 1.32, z(x) + (1.30 if i < 4 else .65)), (.32, .32, .12), "wood", mul(OAK, 1.2), .03); m.pole((x, s * 1.32, -2.0), (x, s * 1.32, z(x)), .14, tint=OAK_D, n=7) if x > 1 else None
        for a, b in zip(X[:3], X[1:4]): [m.pole((a, s * 1.32, z(a) + u), (b, s * 1.32, z(b) + u), .06, tint=mul(OAK, 1.1), n=6, caps=False) for u in (.95, .50)]
        for a, b in zip(X, X[1:]): m.pole((a, s * 1.05, z(a) - .12), (b, s * 1.05, z(b) - .12), .09, tint=OAK_D, n=6)
    return m


def isle_misty():
    """The island of the bamboo, far off in the mist: everything in one pale blue-green, 24 m wide."""
    m = Model("isle_misty"); rnd = random.Random(33); far = (.74, .88, .90); n = 26
    for y, h0, c in ((0, 1.6, (.60, .80, .76)), (3, 3.4, (.66, .84, .82)), (6, 4.6, (.72, .87, .88))):
        zz = lambda i: h0 * max(0, math.sin(math.pi * i / n)) ** .7 * (.86 + .14 * math.sin(i * 1.3 + h0)); xx = lambda i: -12 + 24 * i / n
        for i in range(n): m.face([(xx(i), y, -.8), (xx(i + 1), y, -.8), (xx(i + 1), y, zz(i + 1)), (xx(i), y, zz(i))], Q4, "white", [far, far, c, c])
    for k in range(34):
        x, y = rnd.uniform(-9, 9), rnd.uniform(1, 6.5); h = rnd.uniform(3.4, 6.4) * (1 - .4 * abs(x) / 9); c = mix((.50, .74, .60), far, y / 9 + rnd.uniform(0, .2)); b = rnd.uniform(-.8, .8); z0 = 1.0; m.pole((x, y, z0), (x + b, y, z0 + h), .10, .05, strip="white", tint=c, n=5, caps=False)
        for j in range(4): t = .55 + .15 * j; px, pz = x + b * t, z0 + h * t; [both(m, [(px, y - .02, pz), (px + s * .9, y - .1, pz + .32), (px + s * 1.5, y - .1, pz - .12)], "white", mul(c, 1.06), mul(c, .98)) for s in (-1, 1)]
    m.baked = True; return m


def isle_dolphin():
    """A dolphin in its leap, 2.2 m long, along x with its nose at +x."""
    m = Model("isle_dolphin"); n, k = 14, 12; B, W = (.44, .62, .80), (.94, .97, 1.0); mid = lambda t: Vector((-1.1 + 2.2 * t, 0, .36 * math.sin(math.pi * (t * .92 + .04)) - .1)); r = lambda t: .30 * math.sin(math.pi * min(1, t * .86 + .05)) ** .8 * (1 if t < .82 else 1 - .55 * ((t - .82) / .18) ** .6)
    P = lambda i, j: mid(i / k) + Vector((0, r(i / k) * .92 * math.cos(math.tau * j / n), r(i / k) * math.sin(math.tau * j / n))); tint = lambda j: mix(W, B, max(0, min(1, .5 + 1.3 * math.sin(math.tau * j / n) + .25)))
    for i in range(k):
        for j in range(n): m.face([P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)][::-1], Q4, "white", [tint(j), tint(j), tint(j + 1), tint(j + 1)][::-1], True)
    m.face([P(k, j) for j in range(n)], [(.5, .5)] * n, "white", B); m.face([P(0, j) for j in range(n)][::-1], [(.5, .5)] * n, "white", B)
    for s in (-1, 1):
        both(m, [(-1.02, s * .03, .0), (-1.42, s * .42, .06), (-1.30, s * .12, .02), (-1.24, 0, .0)], "white", B); both(m, [(.42, s * .22, .08), (.20, s * .56, -.16), (.12, s * .24, .02)], "white", mul(B, .92)); m.lathe((.76, s * .150, .115), [(.0, 0), (.034, .03), (.0, .06)], 7, "white", (.08, .09, .14))
    both(m, [(.12, 0, .50), (-.28, 0, .50), (-.36, 0, .74)], "white", mul(B, .94)); m.baked = True; return m


def isle_star():
    """A starfish and two shells on the sand."""
    m = Model("isle_star"); n = 10; R = [.30 if i % 2 == 0 else .12 for i in range(n)]; P = [(R[i] * math.cos(math.tau * i / n), R[i] * math.sin(math.tau * i / n), .02) for i in range(n)]
    for i in range(n): m.face([P[i], P[(i + 1) % n], (0, 0, .10)], [(.5, .5)] * 3, "white", [(.92, .34, .22), (.92, .34, .22), (1.0, .56, .34)])
    for x, y, c in ((.55, .22, (1, .80, .78)), (-.42, .40, (1, .92, .74))):
        for i in range(6): a0, a1 = math.pi * i / 6, math.pi * (i + 1) / 6; both(m, [(x, y, .02), (x + .18 * math.cos(a0), y + .18 * math.sin(a0), .05), (x + .18 * math.cos(a1), y + .18 * math.sin(a1), .05)], "white", mul(c, 1 if i % 2 else .86))
    return m


def isle_toolbox():
    """A small wooden toolbox with brass corners: a mallet, a rule, a brush. (The prize of 3.02.)"""
    m = Model("isle_toolbox"); [m.box(c, s, "wood", OAK, .02) for c, s in (((0, 0, .05), (1.3, .62, .10)), ((0, -.29, .30), (1.3, .06, .50)), ((0, .29, .30), (1.3, .06, .50)), ((-.62, 0, .42), (.07, .62, .74)), ((.62, 0, .42), (.07, .62, .74)))]
    m.pole((-.66, 0, .86), (.66, 0, .86), .055, tint=OAK_D, n=8); [m.box((sx * .60, sy * .29, .12), (.16, .10, .20), "white", GOLD, .02) for sx in (-1, 1) for sy in (-1, 1)]; star(m, (0, -.325, .32), (1, 0, 0), (0, 0, 1), .15, GOLD, OAK_D)
    m.pole((-.25, .05, .2), (-.32, .05, .95), .04, tint=mul(OAK, 1.2), n=6); m.box((-.33, .05, 1.0), (.36, .17, .18), "wood", mul(RED, .85), .03); m.box((.12, -.08, .56), (.12, .03, .86), "white", (1, .80, .30), .01, tilt=(0, .12)); m.pole((.38, .08, .2), (.44, .08, .82), .035, tint=TEAL, n=6); m.box((.45, .08, .92), (.18, .08, .20), "white", (.96, .90, .74), .02); return m


# -- 3.03 and 3.04: timber out of the water, and the first bridge ------------

def isle_crane():
    """A wooden crane worked by hand, 4 m high: its arm reaches 3.1 m out along -y; the rope hangs from (0, -3.1, 3.75). The drum (isle_crank) sits at (0, .15, 1.05)."""
    m = Model("isle_crane"); m.box((0, .1, .10), (1.9, 1.9, .20), "wood", OAK_D, .03)
    for s in (-1, 1): m.box((s * .80, .1, .28), (.22, 1.9, .18), "wood", OAK, .03); m.box((s * .62, .15, .68), (.14, .50, .95), "wood", OAK, .03); m.box((s * .86, .95, .24), (.26, .26, .16), "white", (.52, .54, .60), .03); m.box((s * .86, -.75, .24), (.26, .26, .16), "white", (.52, .54, .60), .03)
    m.box((0, .72, 2.05), (.34, .34, 3.75), "wood", mul(OAK, 1.05), .04); m.box((0, -1.05, 3.92), (.30, 4.5, .32), "wood", OAK, .04, along="y")
    for a, b in (((0, .55, 2.35), (0, -1.15, 3.80)), ((-.75, .1, .35), (-.12, .66, 1.7)), ((.75, .1, .35), (.12, .66, 1.7))): m.pole(a, b, .10, tint=OAK_D, n=6)
    for z in (1.6, 3.55): m.box((0, .72, z), (.40, .40, .12), "white", GOLD, .02)
    for y in (-3.1, .72): m.push((0, y, 4.12), ry=math.pi / 2); m.lathe((0, 0, -.09), [(.10, 0), (.26, .0), (.20, .05), (.20, .13), (.26, .18), (.10, .18)], 16, "white", mul(OAK, 1.2)); m.pop()
    P = [(0, .15, 1.30), (0, .72, 4.36), (0, -3.1, 4.38), (0, -3.34, 4.12), (0, -3.34, 3.75)]
    for a, b in zip(P, P[1:]): m.pole(a, b, .035, strip="white", tint=ROPE, n=5, caps=False)
    return m


def isle_crank():
    """The drum with its rope and the handle, turned about x; its axle at the origin."""
    m = Model("isle_crank"); m.pole((-.80, 0, 0), (.95, 0, 0), .06, tint=OAK_D, n=8)
    for s in (-1, 1): m.push((s * .48, 0, 0), ry=math.pi / 2); m.lathe((0, 0, -.05), [(0, 0), (.42, 0), (.42, .10), (0, .10)], 16, "wood", OAK); m.pop()
    for k in range(8): m.push((-.36 + .103 * k, 0, 0), ry=math.pi / 2); m.lathe((0, 0, -.05), [(.24, 0), (.31, .03), (.31, .07), (.24, .10)], 14, "white", ROPE if k % 2 else ROPE_D); m.pop()
    m.pole((.95, 0, 0), (.95, 0, .52), .06, tint=(.52, .54, .60), strip="white", n=6); m.pole((.92, 0, .50), (1.35, 0, .50), .055, tint=mul(OAK, 1.2), n=8); return m


def isle_net():
    """The sling: a ring, four ropes and a shallow net 1.9 m wide; it hangs from the origin."""
    m = Model("isle_net"); n = 8; m.push((0, 0, -.12), rx=math.pi / 2)
    for i in range(10): a, b = math.tau * i / 10, math.tau * (i + 1) / 10; m.pole((.11 * math.cos(a), .11 * math.sin(a), 0), (.11 * math.cos(b), .11 * math.sin(b), 0), .03, strip="white", tint=(.42, .44, .50), n=5, caps=False)
    m.pop(); rim = [(.95 * math.cos(math.tau * i / n), .62 * math.sin(math.tau * i / n), -1.25) for i in range(n)]; low = [(.48 * math.cos(math.tau * (i + .5) / n), .32 * math.sin(math.tau * (i + .5) / n), -1.52) for i in range(n)]
    for i in range(0, n, 2): m.pole((0, 0, -.24), rim[i], .032, strip="white", tint=ROPE, n=5, caps=False)
    for i in range(n): m.pole(rim[i], rim[(i + 1) % n], .04, strip="white", tint=ROPE_D, n=5, caps=False); m.pole(rim[i], low[i], .025, strip="white", tint=ROPE, n=4, caps=False); m.pole(rim[(i + 1) % n], low[i], .025, strip="white", tint=ROPE, n=4, caps=False); m.pole(low[i], low[(i + 1) % n], .025, strip="white", tint=ROPE, n=4, caps=False)
    return m


def isle_cart():
    """The cart, 2.6 m long along x, its shaft at -x; the floor .62 up."""
    m = Model("isle_cart"); m.box((0, 0, .62), (2.4, 1.25, .10), "wood", OAK, .02)
    for s in (-1, 1): [m.box((0, s * .62, .82 + .21 * k), (2.4, .07, .19), "wood", PLANK[k + 1], .015) for k in range(2)]; [m.box((x, s * .66, .88), (.10, .08, .56), "wood", OAK_D, .015) for x in (-1.1, 0, 1.1)]
    for s in (-1, 1): [m.box((s * 1.2, 0, .82 + .21 * k), (.07, 1.25, .19), "wood", PLANK[k], .015) for k in range(2)]
    for x in (-.78, .78):
        m.pole((x, -.82, .42), (x, .82, .42), .05, tint=OAK_D, n=6)
        for s in (-1, 1):
            m.push((x, s * .78, .42), rx=math.pi / 2); q = 12
            for i in range(q): a = math.tau * (i + .5) / q; m.push((.36 * math.cos(a), .36 * math.sin(a), 0), rot=a); m.box((0, 0, 0), (.10, .20, .10), "wood", mul(OAK_D, 1.1), .01); m.pop()
            for i in range(6): a = math.tau * i / 6; m.pole((0, 0, 0), (.34 * math.cos(a), .34 * math.sin(a), 0), .03, tint=OAK, n=5, caps=False)
            m.lathe((0, 0, -.08), [(0, 0), (.09, 0), (.09, .16), (0, .16)], 8, "white", GOLD); m.pop()
    m.pole((-1.2, .2, .60), (-2.3, .06, .80), .045, tint=OAK, n=6); m.pole((-1.2, -.2, .60), (-2.3, -.06, .80), .045, tint=OAK, n=6); m.pole((-2.3, -.34, .80), (-2.3, .34, .80), .045, tint=OAK_D, n=6); return m


def span_z(x): return .22 + .85 * math.sin(min(1, x / 4.0) * math.pi / 2) if x < 7.3 else .22 + .85 * math.sin(min(1, (14.6 - x) / 4.0) * math.pi / 2)


def isle_span():
    """The first bridge, 14.6 m along x to the shore of the bamboo: both ends stand, the storm took its middle from 4.45 to 10.15 (six places of .95, isle_deck, 1.07 up)."""
    m = Model("isle_span"); rnd = random.Random(16); X = [0, 2.2, 4.3, 7.3, 10.3, 12.4, 14.6]
    for i, x in enumerate(X):
        for s in (-1, 1):
            if i == 3: m.pole((x, s * 1.05, -2.2), (x, s * 1.05, .95), .16, tint=OAK_D, n=8); continue
            z = span_z(x); m.pole((x, s * 1.32, -2.2), (x, s * 1.32, z + .95), .16, .15, tint=OAK_D, n=8); m.lathe((x, s * 1.32, z + .95), [(.17, 0), (.18, .10), (.12, .16), (0, .18)], 9, "white", (.93, .93, .95)); tie(m, x, s * 1.32, z + .60, .155)
    for a, b in ((0, 4.45), (10.15, 14.6)):
        k = a + .19
        while k < b: m.box((k, 0, span_z(k)), (.37, 2.5, .10), "wood", rnd.choice(PLANK), .015, tilt=(0, -math.atan2(span_z(k + .1) - span_z(k - .1), .2)), along="y"); k += .385
    for a, b in zip(X, X[1:]):
        for s in (-1, 1):
            if a in (4.3, 7.3): m.pole((a, s * .95, .96), (b, s * .95, .96), .09, tint=OAK_D, n=6); continue
            m.pole((a, s * 1.0, span_z(a) - .12), (b, s * 1.0, span_z(b) - .12), .09, tint=OAK_D, n=6); Q = lambda t: (a + (b - a) * t, s * 1.32, span_z(a) + (span_z(b) - span_z(a)) * t + .74 - .24 * math.sin(math.pi * t)); [m.pole(Q(i / 5), Q((i + 1) / 5), .04, strip="white", tint=ROPE if i % 2 else ROPE_D, n=5, caps=False) for i in range(5)]
    m.box((4.62, .5, 1.0), (.5, .3, .08), "wood", PLANK[3], .01, rot=.3, tilt=(.1, .3)); m.box((9.95, -.4, 1.0), (.5, .3, .08), "wood", PLANK[1], .01, rot=-.4, tilt=(0, -.3)); return m


def isle_deck():
    """One new section of the bridge, .95 x 2.5 m, with a post and a piece of rope on both sides; its deck at 0."""
    m = Model("isle_deck"); [m.box((-.32 + .32 * k, 0, 0), (.30, 2.5, .11), "wood", mul(PLANK[k], 1.05), .02, along="y") for k in range(3)]
    for s in (-1, 1):
        m.box((0, s * .9, -.10), (.95, .14, .12), "wood", OAK_D, .02); m.pole((0, s * 1.24, -.05), (0, s * 1.24, .72), .055, tint=OAK, n=6); m.pole((-.475, s * 1.24, .66), (.475, s * 1.24, .66), .04, strip="white", tint=ROPE, n=5, caps=False)
    return m


def isle_farshore():
    """The shore of the bamboo island where the first bridge comes to land: a green bank on rocks, 13 m wide; its edge at x 0, the way in along +x."""
    m = Model("isle_farshore"); rnd = random.Random(44); n, k = 13, 9; H = lambda x, y: max(-1.4, .22 * min(1, max(0, (x + .4) / .9)) + (0 if x > -.2 else (x + .2) * 1.3) + 1.1 * max(0, abs(y) - 2.0) / 5 * min(1, max(0, x / 3)) - max(0, abs(y) - 5.2) * 1.1 * (1 if x < 5 else .3))
    P = lambda i, j: (-1.6 + 1.05 * i, -6.8 + 1.7 * j); G = [(.36, .62, .24), (.44, .70, .28), (.32, .56, .22)]
    for i in range(n):
        for j in range(k - 1):
            q = [P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)]; m.face([(x, y, H(x, y)) for x, y in q], Q4, "white", [mix(BEACH_D, GRASS[0], .1) if abs(y) < 1.4 else G[int(abs(x * 3 + y * 5)) % 3] for x, y in q], True)
    for x, y, r in ((-.6, -3.2, 1.0), (-.4, 3.0, 1.1), (-.9, -5.2, 1.3), (-.8, 5.0, 1.2), (.6, 2.3, .6), (.8, -2.4, .6), (3.0, 6.6, 1.3), (3.4, -6.6, 1.2)): rock(m, x, y, -.9, r, rnd, mix(rnd.choice(ROCK), (.42, .58, .34), .28))
    m.baked = True; return m


def isle_gear():
    """The first part of the great bridge: a golden wheel with teeth and a turquoise stone, 1.2 m across, flat to the front (-y)."""
    m = Model("isle_gear"); m.push((0, 0, .62), rx=math.pi / 2); n = 12; m.lathe((0, 0, -.09), [(.17, 0), (.46, 0), (.46, .18), (.17, .18)], 36, "white", GOLD)
    for i in range(n): a = math.tau * i / n; m.push((.52 * math.cos(a), .52 * math.sin(a), 0), rot=a); m.box((0, 0, 0), (.16, .15, .16), "white", mul(GOLD, 1.03), .02); m.pop()
    m.lathe((0, 0, .09), [(.44, 0), (.42, .025), (.36, .025), (.34, 0)], 36, "white", (1, .90, .55)); m.lathe((0, 0, -.12), [(.0, .22), (.12, .25), (.18, .20), (.18, .04), (.12, 0), (0, .02)], 24, "white", [(.70, 1, .97), (.42, 1, .94), (.16, .84, .80), (.16, .84, .80), (.42, 1, .94), (.70, 1, .97)], blend=True); m.pop(); m.baked = True; return m
