"""Stage 2, the town of books (no real place): sand coloured walls, turquoise tiles, red roofs, pink flowers.
Pictures to aim at: art_source/plans/stage2/concept/target_*.png. All of it uses the village's one material."""
import math, random
from kit import *

ALL = ["town_far", "town_gate", "town_stall", "town_house_a", "town_house_b", "town_arcade", "town_pier", "town_wheel", "town_boat", "town_quay", "town_square", "town_pot",
    "town_blooms", "town_climber", "town_cypress", "town_book_pile", "town_box", "town_box_open", "town_lamp", "town_flags", "town_hills", "town_hill", "town_rowboat", "town_banks"]
SAND = (1.0, .84, .61); SAND_L = (1.0, .93, .77); SAND_D = (.90, .70, .47); TEAL = (.06, .56, .58); TEAL_L = (.32, .80, .78); NAVY = (.10, .32, .56); GEM = (.05, .60, .54); GEM_L = (.24, .80, .68)
ROOF = (.96, .56, .38); GOLD = (1.0, .78, .30); INK = (.30, .22, .20); LEAFS = [(.26, .52, .22), (.36, .64, .26), (.46, .72, .30)]; PINKS = [(.98, .40, .68), (.94, .28, .58), (1.0, .60, .80)]
OAK = (.80, .52, .30); OAK_D = (.52, .32, .19); PAVE = [(.94, .77, .53), (.88, .70, .47), (.97, .82, .59), (.84, .66, .45)]; COVERS = [(.72, .20, .22), (.10, .44, .48), (.90, .62, .22), (.22, .34, .62), (.30, .54, .30), (.56, .26, .50)]
Q4 = [(0, .2), (.2, .2), (.2, .8), (0, .8)]


def both(m, pts, strip, tint, back=None, uv=None):
    uv = uv or [(.5, .5)] * len(pts); m.face(pts, uv, strip, tint); m.face(pts[::-1], uv[::-1], strip, back or mul(tint, .8))


def walls(m, w, d, h, tint=SAND, z=0.0):
    """The four plain walls of a house, put on after the soft shadows are baked (else a whole wall is as dark as its corners): light in the middle."""
    n, k = 4, 4
    for s in range(4):
        L, D = (w, d) if s % 2 == 0 else (d, w); m.push((0, 0, z), rot=s * math.pi / 2)
        for i in range(n):
            for j in range(k):
                q = [(i / n, j / k), ((i + 1) / n, j / k), ((i + 1) / n, (j + 1) / k), (i / n, (j + 1) / k)]; sh = lambda a, b: mul(tint, min(1.05, .84 + .20 * min(1, b * 3) - .24 * max(0, b - .72) / .28 - .06 * abs(2 * a - 1) ** 3))
                m.face([(L * (a - .5), -D / 2, h * b) for a, b in q], [(L * a / 3, b) for a, b in q], "plaster", [sh(a, b) for a, b in q])
        m.pop()


def opening(m, x, z, w, h, y=0.0, tint=INK, rim=SAND_L, n=5, deep=.07, wide=.13, strip="white"):
    """A pointed window or door on a wall that looks to -y: a dark face and a rim that stands out."""
    p = arch(x, w, z, h, n); q = arch(x, w + 2 * wide, z, h + wide * 1.3, n)
    m.face([(a, y - .012, b) for a, b in p][::-1], [(a, .1 + .8 * (b - z) / h) for a, b in p][::-1], strip, [mul(tint, .75 + .5 * (1 - (b - z) / h)) for a, b in p][::-1])
    for (a, b), (c, d), (e, f), (g, i) in zip(p, p[1:], q, q[1:]):
        m.face([(e, y - deep, f), (g, y - deep, i), (c, y - deep, d), (a, y - deep, b)][::-1], Q4, "white", rim); m.face([(e, y - deep, f), (e, y, f), (g, y, i), (g, y - deep, i)][::-1], Q4, "white", mul(rim, .84))


def far_opening(m, x, z, w, h, y=0.0, tint=INK, rim=SAND_L):
    """The same seen from far away: two flat pointed shapes, nine triangles."""
    for g, d, c in ((.10, .02, rim), (0, .04, tint)): u = w / 2 + g; m.face([(x - u, y - d, z), (x + u, y - d, z), (x + u, y - d, z + h * .62), (x, y - d, z + h + g * 1.4), (x - u, y - d, z + h * .62)], [(.5, .5)] * 5, "white", c)


def dome(m, c, r, n=28, a=GEM, b=GEM_L, drum=.35, k=9, tip=True):
    x, y, z = c; m.lathe((x, y, z), [(r, 0), (r, r * drum), (r * 1.08, r * drum), (r * 1.08, r * (drum + .08)), (r, r * (drum + .08))], n, "white", [SAND_L, GOLD, GOLD, GOLD])
    p = [(r * math.cos(t) * (1 + .06 * math.sin(2 * t)), r * 1.06 * math.sin(t)) for t in [math.pi / 2 * i / k for i in range(k)]] + [(0, r * 1.09)]
    m.lathe((x, y, z + r * (drum + .08)), p, n, "white", [mix(a, b, i / k) for i in range(k + 1)], ribs=.07, blend=True)
    if tip: m.lathe((x, y, z + r * (drum + 1.15)), [(r * .09, 0), (r * .10, r * .05), (r * .035, r * .11), (r * .07, r * .18), (r * .03, r * .25), (0, r * .42)], 8, "white", GOLD)


def star(m, c, ux, uz, r, tint, mid=None, n=8):
    """A flat star of n points, r wide, in the plane of ux and uz (looks along ux x uz)."""
    c, ux, uz = Vector(c), Vector(ux), Vector(uz); pt = lambda t, q: c + (ux * math.cos(t) + uz * math.sin(t)) * q
    ring = [pt(math.pi * i / n, r if i % 2 == 0 else r * .62) for i in range(2 * n)]; m.face(ring, [(.5, .5)] * len(ring), "white", tint)
    if mid: o = ux.cross(uz) * .006; m.face([pt(math.pi / 4 + math.tau * i / 6, r * .34) + o for i in range(6)], [(.5, .5)] * 6, "white", mid)


def tiles(m, origin, ux, uz, w, h, cell, ground=TEAL, rim=True):
    """A tiled field: a turquoise ground, cream stars in rows, little gold stones between them."""
    o, ux, uz = Vector(origin), Vector(ux).normalized(), Vector(uz).normalized(); out = ux.cross(uz) * .010; P = lambda a, b, k=0: o + ux * a + uz * b + out * k
    m.face([P(0, 0), P(w, 0), P(w, h), P(0, h)], Q4, "white", [mul(ground, .92), mul(ground, .92), mul(ground, 1.12), mul(ground, 1.12)])
    nx, nz = max(1, round(w / cell)), max(1, round(h / cell)); a, b = w / nx, h / nz; r = min(a, b) * .46
    for i in range(nx):
        for j in range(nz): star(m, P(a * (i + .5), b * (j + .5), 1), ux, uz, r, SAND_L, TEAL_L)
    for i in range(nx - 1):
        for j in range(nz - 1): q = r * .26; c = (a * (i + 1), b * (j + 1)); m.face([P(c[0] - q, c[1], 1), P(c[0], c[1] - q, 1), P(c[0] + q, c[1], 1), P(c[0], c[1] + q, 1)], Q4, "white", GOLD)
    if rim:
        e = cell * .14
        for (x0, z0, x1, z1) in ((0, 0, w, e), (0, h - e, w, h), (0, 0, e, h), (w - e, 0, w, h)): m.face([P(x0, z0, 2), P(x1, z0, 2), P(x1, z1, 2), P(x0, z1, 2)], Q4, "white", SAND_L)


def petals(m, c, size, n, rnd, leaf=True, big=.11, pinks=PINKS, round_=10):
    """A heap of bougainvillea: a soft ball of leaves (size: half widths) set with n four-petalled flowers."""
    c = Vector(c); a, b, h = size
    if leaf:
        m.push(c, scale=(a, b, h)); m.lathe((0, 0, -.86), [(0, 0), (.62, .16), (.90, .52), (.96, .92), (.74, 1.42), (.40, 1.66), (0, 1.74)], round_, "white", [mul(LEAFS[0], .8), LEAFS[0], LEAFS[0], LEAFS[1], LEAFS[1], LEAFS[2], LEAFS[2]], blend=True); m.pop()
    for i in range(n):
        z = 1 - 1.55 * (i + .5) / n; t = i * 2.39996 + rnd.uniform(-.3, .3); r = math.sqrt(max(0, 1 - z * z)); d = Vector((r * math.cos(t), r * math.sin(t), z)); p = c + Vector((d.x * a, d.y * b, d.z * h)) * 1.02
        d = (d + Vector((0, -.35, .25)) + Vector([rnd.uniform(-.3, .3) for _ in range(3)])).normalized(); u = d.cross(Vector((.2, .1, 1))).normalized(); v = d.cross(u); s = big * rnd.uniform(.8, 1.25); k = rnd.choice(pinks); turn = rnd.random() * 3
        for j in range(4):
            q = turn + j * math.pi / 2; e0, e1, e2 = (u * math.cos(q + w) + v * math.sin(q + w) for w in (-.62, 0, .62)); m.face([p, p + e0 * s * .8 + d * s * .30, p + e1 * s * 1.25 + d * s * .42, p + e2 * s * .8 + d * s * .30], [(.5, .5)] * 4, "white", [mul(k, .82), k, mul(k, 1.12), k])


def books(m, x0, x1, y, z, h, rnd, deep=.26):
    """A row of books standing on a shelf, their backs to -y."""
    x = x0
    while x < x1 - .05:
        w = min(rnd.uniform(.07, .13), x1 - x); k = h * rnd.uniform(.78, 1.0); c = rnd.choice(COVERS); m.box((x + w / 2, y, z + k / 2), (w * .94, deep, k), "white", c, 0, skip="bottom")
        for f in (.22, .78): m.face([(x + w * .05, y - deep / 2 - .004, z + k * f - .012), (x + w * .95, y - deep / 2 - .004, z + k * f - .012), (x + w * .95, y - deep / 2 - .004, z + k * f + .012), (x + w * .05, y - deep / 2 - .004, z + k * f + .012)], Q4, "white", GOLD)
        x += w


def lying(m, x, y, z, w, d, h, c, rot=0.0):
    """One closed book lying down: cover, white leaves, a plain gold line round the cover."""
    m.push((x, y, z), rot=rot); t = h * .16; m.box((0, 0, t / 2), (w, d, t), "white", c, 0); m.box((.012, 0, h / 2), (w - .05, d - .04, h - 2 * t), "white", (1, .95, .84), 0); m.box((0, 0, h - t / 2), (w, d, t), "white", c, 0); m.box((-w / 2 + .012, 0, h / 2), (.03, d, h), "white", mul(c, .88), 0)
    for a, b, p, q in ((0, d * .40, w * .84, .014), (0, -d * .40, w * .84, .014), (w * .42, 0, .014, d * .8), (-w * .42, 0, .014, d * .8)): m.box((a, b, h + .002), (p, q, .004), "white", GOLD, 0, skip="bottom")
    m.pop()


def lamp(m, x, y, z, s=1.0, chain=.3):
    """A hanging brass lamp; its glass is bright."""
    m.push((x, y, z), scale=s); m.pole((0, 0, 0), (0, 0, chain), .012, strip="white", tint=GOLD, n=5, caps=False); m.lathe((0, 0, -.46), [(.03, 0), (.10, .05), (.13, .10), (.13, .34), (.15, .36), (.09, .44), (.02, .50)], 8, "white", [GOLD, GOLD, (1, .93, .62), GOLD, mul(GOLD, .86), mul(GOLD, .9)]); [m.pole((.13 * math.cos(t), .13 * math.sin(t), -.36), (.13 * math.cos(t), .13 * math.sin(t), -.12), .014, strip="white", tint=mul(GOLD, .8), n=4, caps=False) for t in (.4, 1.97, 3.54, 5.11)]; m.pop()


def awning(m, x0, x1, y0, z0, y1, z1, n, a=(.93, .36, .22), b=(1.0, .82, .50)):
    """A striped cloth from the wall (y1, z1) out to (y0, z0), sagging a little, with round flaps at the front."""
    for i in range(n):
        p, q = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n; c = a if i % 2 else b
        for k in range(3):
            f, g = k / 3, (k + 1) / 3; h = lambda t: (y0 + (y1 - y0) * t, z0 + (z1 - z0) * t - .10 * math.sin(math.pi * t)); (ya, za), (yb, zb) = h(f), h(g); both(m, [(p, ya, za), (q, ya, za), (q, yb, zb), (p, yb, zb)], "white", mul(c, .94 + .05 * k), mul(c, .74))
        r = (q - p) / 2; both(m, [(p, y0, z0)] + [(p + r - r * math.cos(t), y0 - .01, z0 - .10 - r * .75 * math.sin(t)) for t in [math.pi * j / 5 for j in range(6)]] + [(q, y0, z0)], "white", c, mul(c, .8))


def cypress(m, x, y, z, h, n=9):
    m.pole((x, y, z), (x, y, z + h * .12), h * .018, tint=OAK_D, n=5, caps=False); m.lathe((x, y, z + h * .08), [(0, 0), (h * .085, h * .05), (h * .115, h * .22), (h * .095, h * .50), (h * .052, h * .76), (0, h * .92)], n, "white", [mul((.24, .50, .28), k) for k in (.62, .75, .92, 1.12, 1.3, 1.42)], ribs=.10, blend=True)


def tree(m, x, y, z, r, rnd):
    """A round leafy tree seen from far away."""
    m.pole((x, y, z), (x, y, z + r * .9), r * .10, tint=OAK_D, n=5, caps=False)
    for i in range(2): t = i * 2.1 + rnd.random(); q = r * (.78 if i else 1.0); d = 0 if not i else r * .62; g = mix(LEAFS[0], LEAFS[2], rnd.random() * .7); m.lathe((x + d * math.cos(t), y + d * math.sin(t), z + r * .7 + (.35 * r if not i else .1 * r * i)), [(0, 0), (q * .8, q * .22), (q, q * .72), (q * .7, q * 1.3), (0, q * 1.62)], 6, "white", [mul(g, k) for k in (.66, .8, 1.0, 1.18, 1.3)], blend=True)


def roofed(m, x, y, z, w, d, h, rot=0.0, tint=SAND, n=2, door=True, roof=1.4):
    """A small red roofed house for far away: arched windows on its front and right side."""
    m.push((x, y, z), rot=rot); m.box((0, 0, h / 2), (w, d, h), "plaster", tint, 0, skip="bottom"); m.box((0, 0, h - .12), (w + .16, d + .16, .24), "white", SAND_L, 0); m.hip(0, 0, w + .9, d + .9, h, h + roof, max(.3, w - d + .6), "tiles", ROOF, thick=.10, u_m=2.4, ridge=0)
    for i in range(n): px = (i - (n - 1) / 2) * w / n; far_opening(m, px, h * .42, w / n * .42, h * .40, -d / 2)
    for s in (-1, 1): m.push((s * w / 2, 0, 0), rot=s * math.pi / 2); far_opening(m, 0, h * .42, d * .26, h * .40, 0); m.pop()
    m.pop()


def town_far(name="town_far", around=True):
    """The town on its hill as one sees it across the water, 58 m wide, its front to -y, made to be looked at from 25 m or more: four garden terraces with
    arches, the stair, the round library with its dome and the sign of the open book, red roofs, a fall of water, cypresses, an old bridge on the left."""
    m = Model(name); rnd = random.Random(5); G = (.50, .74, .32); T = [(26, 0, 2.6), (21, 2.6, 5.0), (16.4, 5.0, 7.4), (12, 7.4, 9.8)]; W = 48
    half = lambda r, t: (r * math.cos(t), -r * math.sin(t))                                        # t: 0 right .. pi left, the front only
    for r, z0, z1 in T:
        n = 34
        for i in range(n):
            t0, t1 = math.pi * i / n, math.pi * (i + 1) / n; a, b = half(r, t0), half(r, t1); m.face([(*b, z0), (*a, z0), (*a, z1), (*b, z1)], [(r * t1 / 3, 0), (r * t0 / 3, 0), (r * t0 / 3, 1), (r * t1 / 3, 1)], "plaster", [mul(SAND_D, .96)] * 2 + [SAND] * 2)
            c, d = half(r - 5.2, t0), half(r - 5.2, t1); m.face([(*b, z1), (*a, z1), (*c, z1), (*d, z1)], Q4, "white", [G, G, mul(G, .86), mul(G, .86)]); e, f = half(r + .14, t0), half(r + .14, t1); m.face([(*f, z1 - .1), (*e, z1 - .1), (*e, z1 + .32), (*f, z1 + .32)], Q4, "white", SAND_L); m.face([(*f, z1 + .32), (*e, z1 + .32), (*a, z1 + .32), (*b, z1 + .32)], Q4, "white", SAND_L)
        k = int(r * .62)
        for i in range(k):
            t = math.pi * (i + .5) / k
            if abs(t - math.pi / 2) < 2.6 / r or not .07 < t / math.pi < .93: continue
            m.push((*half(r, t), z0), rot=math.pi / 2 - t); far_opening(m, 0, .1, 1.25, (z1 - z0) * .76, -.05, (.44, .34, .30)); m.pop()
            if i % 2: petals(m, (*half(r - .7, t), z1 + .45), (1.1, .7, .62), 5, rnd, big=.46, round_=6)
            elif i % 4 == 0: tree(m, *half(r - 1.8, t), z1, rnd.uniform(1.0, 1.5), rnd)
            else: cypress(m, *half(r - 1.5, t), z1, rnd.uniform(3.2, 4.4), 6)
    for (r, z0, z1), spots in zip(T, ((.17, .30, .72, .85), (.22, .37, .66, .80), (.27, .74))):    # red roofs on the steps
        for i, f in enumerate(spots): t = f * math.pi; roofed(m, *half(r - 3.0, t), z1 - .05, rnd.uniform(3.6, 4.8), 2.7, rnd.uniform(2.0, 2.9), math.pi / 2 - t, (SAND, SAND_L, SAND_D)[i % 3], 3 if i % 2 else 2)
    for (r, z0, z1) in T:                                                                           # the stair in the middle, its walls, the water beside it
        n = 9; y0, y1 = -r - 1.9, -r + .5
        for k in range(n): f = (k + .5) / n; m.box((0, y0 + (y1 - y0) * f, z0 + (z1 - z0) * (k + 1) / n / 2 + .02), (2.6, (y1 - y0) / n, (z1 - z0) * (k + 1) / n), "white", mul(SAND_L, .90 + .10 * (k % 2)), 0, skip="bottom")
        for s in (-1, 1): m.box((s * 1.5, (y0 + y1) / 2 + .3, z0 + 1.5), (.34, y1 - y0 - .3, z1 - z0 + .7), "plaster", SAND, 0, skip="bottom")
        m.box((0, y1 + 2.2, z1 + .03), (2.6, 4.4, .06), "white", SAND_L, 0, skip="bottom")
        for q in (3.0,): m.box((q, -math.sqrt(r * r - q * q) - .06, (z0 + z1) / 2), (1.1, .16, z1 - z0 + .1), "white", (.80, .96, 1.0), 0); [m.box((q - .36 + .24 * k, -math.sqrt(r * r - q * q) - .16, (z0 + z1) / 2), (.07, .04, z1 - z0), "white", (1, 1, 1), 0) for k in range(4)]
    m.lathe((3.0, -27.4, 0), [(1.7, 0), (1.7, .5), (1.45, .5), (1.45, .34), (0, .34)], 18, "white", [SAND_L, SAND_L, SAND_L, (.34, .78, .86)])
    m.push((0, 0, 9.8)); m.lathe((0, 0, 0), [(8.6, 0), (8.6, .5), (0, .5)], 24, "white", [SAND_D, SAND_L])   # the library
    m.lathe((0, 0, .5), [(6.4, 0), (6.4, 4.3), (7.0, 4.3), (7.0, 4.75), (5.8, 4.75), (5.8, 6.0), (6.1, 6.05), (6.1, 6.35), (5.4, 6.35)], 24, "plaster", [SAND, SAND_L, SAND_L, SAND_L, TEAL, SAND_L, SAND_L, SAND_L])
    for i in range(12):
        t = math.tau * i / 12
        if math.cos(t) < -.1: continue
        m.push((0, 0, .5), rot=t); opening(m, 0, .1, 1.9, 3.7, -6.42, (.62, .38, .22), n=3, wide=.2, deep=.12); [m.box((0, -6.46, .75 + .85 * k), (1.6, .06, .52), "books", (1, .92, .84), 0, u_m=um("books", .52)) for k in range(3)]; m.pop()
        m.push((0, 0, .5), rot=t + math.pi / 12); m.lathe((0, -6.65, 0), [(.30, 0), (.22, .25), (.20, 3.6), (.34, 3.9), (.34, 4.3)], 7, "white", SAND_L); m.pop()
    for i in range(24):
        t = math.tau * i / 24
        if math.cos(t) > -.1: u = Vector((math.cos(t), math.sin(t), 0)); star(m, u.cross(Vector((0, 0, 1))) * 5.86 + Vector((0, 0, 5.88)), u, (0, 0, 1), .46, SAND_L, GOLD)
    dome(m, (0, 0, 6.85), 5.1, 28, drum=.10, k=8)
    m.push((0, -4.95, 8.2), rx=.20, scale=1.05)                                                    # the open book, the sign of the town (no letters on it)
    for s in (-1, 1):
        for o, sc, c in ((0, 1.10, GOLD), (-.05, 1.0, (1, .96, .84))): q = [(0, o - .28, -.08 * (sc > 1)), (s * 1.75 * sc, o - .50, .28 - .1 * (sc > 1)), (s * 1.75 * sc, o - .42, 2.0 * sc), (0, o - .16, 1.66 * sc)]; m.face(q if s > 0 else q[::-1], [(.5, .5)] * 4, "white", c)
        for k in range(4): z = .55 + .30 * k; q = [(s * .28, -.41, z), (s * 1.42, -.545, z + .22), (s * 1.42, -.545, z + .30), (s * .28, -.41, z + .08)]; m.face(q if s > 0 else q[::-1], [(.5, .5)] * 4, "white", (.84, .66, .40))
    m.pop(); m.pop()
    for s in (-1, 1):                                                                               # wings of arches, end towers
        m.box((s * 11.0, 2.0, 11.6), (8.6, 3.0, 3.6), "plaster", SAND, 0, skip="bottom"); m.box((s * 11.0, 2.0, 13.5), (8.9, 3.3, .3), "white", SAND_L, 0); [far_opening(m, s * (8.0 + 1.7 * i), 9.9, 1.0, 2.6, .5, (.46, .35, .30)) for i in range(5)]; roofed(m, s * 16.6, 1.6, 7.4, 3.2, 3.2, 7.4, 0, SAND_L, 1, roof=1.7)
    if not around: return m
    for i in range(7): x = -24.5 - 4.1 * i; p = arch(0, 2.9, 0, 3.9, 4); p = p if area(p) < 0 else p[::-1]; m.panel((x, 2, 0), (1, 0, 0), (0, 0, 1), [(-2.05, 0), (2.05, 0), (2.05, 5.2), (-2.05, 5.2)], [p], "plaster", SAND_D, 3.0, None, grad=(mul(SAND_D, .9), SAND)); m.box((x, 2.6, 5.5), (4.1, 1.6, .6), "white", SAND_L, 0)
    for i in range(13): s = 1 if i % 2 else -1; x = s * rnd.uniform(27, 44); y = rnd.uniform(-12, 0); (tree(m, x, y, -.1, rnd.uniform(1.5, 2.6), rnd) if i % 4 else roofed(m, x, y - 1, 0, 4.8, 3.2, 3.0, -s * .25, SAND, 3))
    for i in range(4): cypress(m, rnd.choice((-1, 1)) * rnd.uniform(25, 42), rnd.uniform(-14, -4), 0, rnd.uniform(4, 6), 7)
    return m


def town_hill(): return town_far("town_hill", False)   # (the hill alone, for the map)


def town_gate():
    """The gate, 7.6 m wide, 8 m high: a tall tiled frame round one deep pointed arch, a lamp in it, teeth along the top."""
    m = Model("town_gate"); W, H, D = 7.4, 7.3, 1.8; w, h = 3.7, 5.7; a = arch(0, w, 0, h, 9); hole = a if area(a) < 0 else a[::-1]; out = [(-W / 2, 0), (W / 2, 0), (W / 2, H), (-W / 2, H)]
    for (x0, z0), (x1, z1) in zip(a, a[1:]): m.face([(x0, -D / 2, z0), (x0, D / 2, z0), (x1, D / 2, z1), (x1, -D / 2, z1)], Q4, "white", mul(TEAL, 1.05 if z0 < 3.5 else .9))
    for i in range(6):                                                                             # stars on the inner cheeks
        for s in (-1, 1): [star(m, (s * (w / 2 - .012), -.45 + .9 * j, .55 + .62 * i), (0, -s, 0), (0, 0, 1), .24, SAND_L, GOLD) for j in range(2)]
    for s in (-1, 1): m.face([(s * W / 2, -s * D / 2, 0), (s * W / 2, s * D / 2, 0), (s * W / 2, s * D / 2, H), (s * W / 2, -s * D / 2, H)], Q4, "plaster", [SAND_D, SAND_D, SAND, SAND])
    y = -D / 2 - .03
    for s in (-1, 1): tiles(m, (s * 2.92 - .56, y, .75), (1, 0, 0), (0, 0, 1), 1.12, 4.9, .56)
    tiles(m, (-3.48, y, 5.98), (1, 0, 0), (0, 0, 1), 6.96, 1.10, .55)
    for i in range(7):
        for s in (-1, 1):
            x, z = s * (2.16 - .30 * (i % 2)), 3.55 + .36 * i
            if z < 5.8 and abs(x) > (w / 2 + .5) * max(0, 1 - max(0, z - 3.3) / 2.9) ** .75 + .1: star(m, (x, y - .01, z), (1, 0, 0), (0, 0, 1), .20, TEAL_L, GOLD)
    m.frame((-W / 2, -D / 2), (W / 2, -D / 2), [(p + W / 2, q) for p, q in a], .26, .16, SAND_L, "white"); m.frame((-W / 2, -D / 2), (W / 2, -D / 2), [(p + W / 2, q) for p, q in arch(0, w + .54, 0, h + .34, 9)], .12, .10, GOLD, "white")
    for s in (-1, 1): m.box((s * W / 2 * .985, 0, .35), (.7, D + .4, .7), "white", SAND_D, .05); m.box((s * 2.2, 0, .30), (.62, D + .3, .6), "white", SAND_L, .05)
    m.box((0, 0, H + .14), (W + .44, D + .44, .28), "white", SAND_L, .05); [m.box((-W / 2 + .30 + .85 * k, 0, H + .62), (.50, D * .8, .70), "plaster", SAND, .07) for k in range(9)]; lamp(m, 0, 0, 5.0, 1.5, .5); m.bake(rays=28)
    m.panel((0, -D / 2, 0), (1, 0, 0), (0, 0, 1), out, [hole], "plaster", SAND, 3.0, None, grad=(SAND_D, SAND_L)); m.panel((0, D / 2, 0), (-1, 0, 0), (0, 0, 1), out, [hole], "plaster", SAND, 3.0, None, grad=(SAND_D, SAND_L))
    m.baked = True; return m


def town_stall():
    """The book stall, 4 m wide: a carved counter, shelves full of books, a striped awning, two lamps."""
    m = Model("town_stall"); rnd = random.Random(3); m.box((0, .62, 1.55), (3.9, .10, 3.1), "darkwood", OAK_D, 0); m.box((0, -.55, .48), (3.8, .80, .96), "wood", OAK, .04, u_m=1.6); m.box((0, -.58, 1.00), (4.0, 1.02, .09), "wood", mul(OAK, 1.12), .02)
    for i in range(3): x = (i - 1) * 1.24; m.box((x, -.965, .48), (1.08, .04, .66), "white", OAK_D, 0); [star(m, (x - .27 + .54 * j, -.99, .33 + .30 * k), (1, 0, 0), (0, 0, 1), .15, mul(OAK, 1.2), OAK_D) for j in range(2) for k in range(2)]
    for z in (1.12, 1.72, 2.32): m.box((0, .42, z), (3.8, .36, .05), "wood", OAK, 0); books(m, -1.8, 1.8, .42, z + .03, .46, rnd)
    for s in (-1, 1): m.box((s * 1.94, .30, 1.6), (.12, .7, 3.2), "wood", OAK, .02); m.pole((s * 1.96, -1.25, 0), (s * 1.96, -1.25, 2.62), .065, tint=OAK, n=8); m.pole((s * 1.96, -1.25, 2.1), (s * 1.96, -.6, 2.75), .04, tint=OAK_D, n=6)
    awning(m, -2.25, 2.25, -1.62, 2.62, .72, 3.42, 11); m.pole((-2.2, -1.25, 2.66), (2.2, -1.25, 2.66), .05, tint=OAK_D, n=6)
    for x, k in ((-1.45, 3), (-.95, 2), (1.35, 4)): [lying(m, x + .02 * (i % 2), -.62, 1.05 + .10 * i, .40, .30, .095, COVERS[(k + i) % 6], .15 * (i % 3 - 1)) for i in range(k)]
    lamp(m, -1.55, -1.3, 2.55, .85, .12); lamp(m, 1.55, -1.3, 2.55, .85, .12); return m


def house(name, w, d, h, floors, seed, balcony=True):
    m = Model(name); m.box((0, 0, .25), (w + .16, d + .16, .5), "white", SAND_D, .04)
    m.box((0, 0, h - .22), (w + .22, d + .22, .18), "white", SAND_L, .03); m.hip(0, 0, w + 1.1, d + 1.1, h, h + 1.5, max(.3, w - d + .6), "tiles", ROOF, thick=.12, u_m=2.4, ridge=.09)
    opening(m, -w * .22, 0, 1.15, 2.2, -d / 2, (.16, .50, .50), SAND_L, 7, .10, .18); [star(m, (-w * .22 + s * .24, -d / 2 - .02, .55 + .5 * k), (1, 0, 0), (0, 0, 1), .13, TEAL_L, GOLD) for s in (-1, 1) for k in range(3)]; opening(m, w * .24, .9, .9, 1.35, -d / 2, INK, SAND_L, 6, .09, .14)
    if floors > 1:
        for i in range(3): opening(m, (i - 1) * w * .29, 3.35, .78, 1.45, -d / 2, INK, SAND_L, 6, .09, .13)
        if balcony:
            y = -d / 2; m.box((0, y - .5, 3.02), (w * .84, 1.0, .14), "wood", OAK_D, .02); m.box((0, y - .95, 3.46), (w * .84, .06, .70), "lattice", OAK, 0, u_m=um("lattice", .70)); m.box((0, y - .95, 3.84), (w * .86, .12, .08), "wood", mul(OAK, 1.1), .01)
            for i in range(4): x = (i / 3 - .5) * w * .82; m.pole((x, y - .95, 3.0), (x, y - .95, 5.0), .05, tint=OAK, n=6); m.pole((x, y - .95, 2.98), (x, y, 2.4), .05, tint=OAK_D, n=5)
            m.box((0, y - .5, 5.06), (w * .92, 1.24, .10), "wood", OAK, .02)
    if floors > 2: [opening(m, (i - 1) * w * .29, 5.95, .84, 1.5, -d / 2, INK, SAND_L, 6, .09, .13) for i in range(3)]; m.box((0, -d / 2 - .16, 5.80), (w * .94, .34, .12), "white", SAND_L, .02)
    for s in (-1, 1):
        m.push((s * w / 2, 0, 0), rot=s * math.pi / 2); [opening(m, x, 3.3 * f + (.9 if not f else .05), .72, 1.35, 0, INK, SAND_L, 5, .08, .12) for x in (-d * .24, d * .24) for f in range(floors)]; m.pop()
    m.box((0, -d / 2 - .02, h - .52), (w * .98, .05, .40), "white", TEAL, 0); n = int(w / .5); [star(m, ((i - (n - 1) / 2) * w / n, -d / 2 - .055, h - .52), (1, 0, 0), (0, 0, 1), .17, SAND_L, GOLD) for i in range(n)]; m.bake(rays=28); walls(m, w, d, h); m.baked = True; return m


def town_house_a(): return house("town_house_a", 5.4, 4.4, 5.7, 2, 1)
def town_house_b(): return house("town_house_b", 4.6, 4.0, 3.4, 1, 2)


def town_arcade():
    """A covered walk of four arches, 9.6 m, a red roof on it."""
    m = Model("town_arcade"); A = [arch(x, 1.8, 0, 2.9, 7) for x in (-3.6, -1.2, 1.2, 3.6)]; hole = lambda l: l if area(l) < 0 else l[::-1]
    for a in A:
        for (x0, z0), (x1, z1) in zip(a, a[1:]): m.face([(x0, -1.4, z0), (x0, -1.0, z0), (x1, -1.0, z1), (x1, -1.4, z1)], Q4, "white", mul(SAND, .84))
        m.frame((-4.8, -1.4), (4.8, -1.4), [(p + 4.8, q) for p, q in a], .15, .09, SAND_L, "white")
    m.box((0, 1.2, 1.8), (9.6, .3, 3.6), "plaster", mul(SAND, .78), 0); [m.box((s * 4.75, 0, 1.8), (.12, 2.7, 3.6), "plaster", SAND, 0) for s in (-1, 1)]; m.box((0, 0, .06), (9.8, 3.0, .12), "white", SAND_L, .02); m.hip(0, -.05, 10.5, 3.9, 3.6, 4.9, 7.2, "tiles", ROOF, thick=.12, u_m=2.4, ridge=.08); m.bake(rays=28); m.panel((0, -1.4, 0), (1, 0, 0), (0, 0, 1), [(-4.8, 0), (4.8, 0), (4.8, 3.6), (-4.8, 3.6)], [hole(a) for a in A], "plaster", SAND, 3.0, None, grad=(SAND_D, SAND_L)); m.baked = True; return m


def town_pier():
    """What the water wheel stands in: two walls of stone, the channel, the falling water."""
    m = Model("town_pier"); rnd = random.Random(2)
    for s in (-1, 1):
        for k in range(2 if s < 0 else 4):
            for i in range(3): m.box(((i - 1) * .74 + .18 * (k % 2), s * .95, .28 + .54 * k), (.72, .60, .52), "white", mul(SAND_D, rnd.uniform(.88, 1.08)), .05)
    m.box((2.2, 0, 1.35), (1.7, 1.5, 2.7), "plaster", SAND_D, .06, u_m=2); m.box((2.2, 0, 2.78), (2.0, 1.8, .18), "white", SAND_L, .03); m.box((2.2, -.02, 2.90), (1.5, .8, .08), "white", (.46, .86, .92), 0)
    for i in range(5): x = 1.72 + .24 * i; c = (1, 1, 1) if i % 2 else (.74, .94, 1.0); both(m, [(x, -.95, .0), (x + .24, -.95, .0), (x + .24, -.86, 2.6), (x, -.86, 2.6)], "white", c, c); both(m, [(x, -.86, 2.6), (x + .24, -.86, 2.6), (x + .24, -.3, 2.95), (x, -.3, 2.95)], "white", c, c)
    return m


def town_wheel():
    """The water wheel alone, 5.2 m across, its axle at the origin along y (it is turned in the game)."""
    m = Model("town_wheel"); n = 16; r = 2.6
    for s in (-1, 1):
        for q, t in ((r, .16), (r * .74, .10)):
            for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.push((q * math.cos((a + b) / 2), s * .42, q * math.sin((a + b) / 2)), ry=-(a + b) / 2); m.box((0, 0, 0), (t, .12, q * 2 * math.tan(math.pi / n) + .02), "wood", mul(OAK, .94 + .1 * (i % 2)), 0, u_m=1.4); m.pop()
        for i in range(8): a = math.tau * i / 8; m.pole((.2 * math.cos(a), s * .42, .2 * math.sin(a)), (r * math.cos(a), s * .42, r * math.sin(a)), .06, tint=OAK_D, n=5, caps=False)
        m.push((0, s * .42, 0), rx=math.pi / 2); m.lathe((0, 0, -.12), [(0, 0), (.36, 0), (.36, .24), (0, .24)], 12, "wood", OAK_D); m.pop()
    for i in range(n): a = math.tau * i / n; m.push((r * .99 * math.cos(a), 0, r * .99 * math.sin(a)), ry=-a); m.box((0, 0, 0), (.42, .74, .06), "wood", mul(OAK, 1.08), 0); m.pop()
    m.pole((0, -1.35, 0), (0, 1.35, 0), .13, tint=OAK_D, n=8); return m


def hull(m, L, W, H, colours, up=.75, n=14):
    """A round bellied wooden boat along x, its bow at +x; the water line at z 0. Returns width(f) and rim height(f), f from -1 to 1."""
    w = lambda f: W * (1 - abs(f) ** 2.7) + .03; z = lambda f: H + up * abs(f) ** 2.4; lines = [(-.30, .42), (.18, .74), (.62, .93), (1.0, 1.0)]
    for i in range(n):
        f0, f1 = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
        for s in (-1, 1):
            for (g0, k0), (g1, k1), c in zip(lines, lines[1:], colours): q = [(L * f0, s * w(f0) * k0, z(f0) * g0), (L * f1, s * w(f1) * k0, z(f1) * g0), (L * f1, s * w(f1) * k1, z(f1) * g1), (L * f0, s * w(f0) * k1, z(f0) * g1)]; q = q if s < 0 else q[::-1]; u = [(L * f0 / 2, .1), (L * f1 / 2, .1), (L * f1 / 2, .9), (L * f0 / 2, .9)]; u = u if s < 0 else u[::-1]; m.face(q, u, "wood", c, True); m.face(q[::-1], u[::-1], "wood", mul(OAK, .82), True)
            m.pole((L * f0, s * w(f0), z(f0)), (L * f1, s * w(f1), z(f1)), .07, tint=mul(OAK, 1.15), n=6, caps=False)
        m.face([(L * f0, -w(f0) * .72, .16), (L * f1, -w(f1) * .72, .16), (L * f1, w(f1) * .72, .16), (L * f0, w(f0) * .72, .16)], [(L * f0 / 2, 0), (L * f1 / 2, 0), (L * f1 / 2, 1), (L * f0 / 2, 1)], "wood", OAK)
    for s in (-1, 1): m.lathe((s * L * .995, 0, z(1) - .45), [(.09, 0), (.11, .5), (.17, .62), (.13, .74), (0, .78)], 10, "wood", OAK)
    return w, z


def town_boat():
    """A sail boat, 6.6 m long, its bow at +x, a striped sail that is full of wind."""
    m = Model("town_boat"); hull(m, 3.2, 1.05, .85, [mul(OAK, .72), OAK, TEAL]); m.pole((.2, 0, .1), (.1, 0, 5.4), .085, .06, tint=OAK, n=8); m.pole((2.5, -.02, 1.5), (-1.9, -.02, 6.1), .055, .04, tint=OAK_D, n=6); n = 8
    tp = lambda f: (2.4 - 4.2 * f, -.04 - .10 * math.sin(math.pi * f), 1.62 + 4.4 * f); bt = lambda f: (2.4 - 4.9 * f, -.04 - .30 * math.sin(math.pi * f), 1.50 + .10 * f)
    for i in range(n):
        f0, f1 = i / n, (i + 1) / n; c = (.94, .40, .22) if i % 2 else (1, .88, .64)
        for k in range(3): P = lambda f, g: tuple(Vector(bt(f)).lerp(Vector(tp(f)), g) + Vector((0, -.60 * math.sin(math.pi * f) * math.sin(math.pi * g), 0))); both(m, [P(f0, k / 3), P(f1, k / 3), P(f1, (k + 1) / 3), P(f0, (k + 1) / 3)], "white", mul(c, .94 + .05 * k), mul(c, .88))
    for s in (-1, 1): m.pole((.1, 0, 5.2), (-1.6, s * .8, 1.0), .014, strip="white", tint=(.80, .66, .44), n=4, caps=False)
    [m.box((x, 0, .56), (.26, 1.6, .06), "wood", mul(OAK, 1.1), .01) for x in (-1.5, 1.5)]; m.box((-.7, .1, .42), (.8, .7, .5), "wood", OAK_D, .03); return m


def paving(m, inside, x0, x1, y0, y1, rnd, a=1.0, b=.66, z=0.0):
    """Stone slabs in rows (each row shifted), only where inside(x, y) says so; dark joints under them."""
    j = 0; y = y0
    while y < y1:
        x = x0 - a * (.5 if j % 2 else 0) - rnd.uniform(0, .2)
        while x < x1:
            w = a * rnd.uniform(.82, 1.18)
            if inside(x + w / 2, y + b / 2): c = mul(rnd.choice(PAVE), rnd.uniform(.95, 1.04)); g = .022; m.face([(x + g, y + g, z), (x + w - g, y + g, z), (x + w - g, y + b - g, z), (x + g, y + b - g, z)], Q4, "white", c)
            x += w
        y += b; j += 1


def edge_stones(m, pts, z, rnd, deep=1.0, size=.9, fine=.05):
    """A stone edge along a line of points (the water on the right of the way it runs): a cap and two rows of blocks under it."""
    for p, q in zip(pts, pts[1:]):
        p, q = Vector(p), Vector(q); d = q - p; k = max(1, round(d.length / size)); r = math.atan2(d.y, d.x)
        for i in range(k):
            c = p + d * (i + .5) / k; m.box((c.x, c.y, z + .03), (d.length / k - .02, .52, .22), "white", mul(SAND_L, rnd.uniform(.93, 1.02)), fine, rot=r, skip="" if fine else "bottom")
            for lev in range(2): m.box((c.x, c.y, z - .28 - .38 * lev), (d.length / k - .03, .40, .36), "white", mul(SAND_D, rnd.uniform(.86, 1.06)), fine, rot=r, skip="" if fine else "bottom")


def town_quay():
    """The place at the harbour: 26 x 13 m of paving, a round front edge at the water (-y) that runs back along the right side; bollards with rope."""
    m = Model("town_quay"); rnd = random.Random(8); R = [(-14, -3.1), (-10, -4.1), (-6, -4.75), (-2, -5.05), (2, -4.95), (5.2, -4.35), (7.6, -3.2), (9.2, -1.4), (10.0, 1.0), (10.2, 4.0), (10.2, 9.5)]
    def front(x): return next((y0 + (y1 - y0) * (x - x0) / (x1 - x0) for (x0, y0), (x1, y1) in zip(R, R[1:]) if x0 <= x <= x1 and x1 > x0), 99)
    base = [(x, y, -.03) for x, y in R] + [(-14, 9.5, -.03)]; m.face(base, [(.5, .5)] * len(base), "white", (.58, .44, .30)); paving(m, lambda x, y: x > -14 and y > front(x) + .25 and x < 10.0, -14, 10.4, -5.2, 9.4, rnd); edge_stones(m, R, 0, rnd)
    G = [(.46, .70, .28), (.56, .78, .34), (.50, .74, .30)]                                       # the grass behind and on the left, down to the water, and the lane that leads to the town
    for i in range(12):
        for j in range(8):
            x0, x1, y0, y1 = -62 + 6.05 * i, -62 + 6.05 * (i + 1), 9.3 + 5 * j, 9.3 + 5 * (j + 1); m.face([(x0, y0, -.02), (x1, y0, -.02), (x1, y1, -.02), (x0, y1, -.02)], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + 1 + j + 1) % 3], G[(i + j + 1) % 3]])
            if i < 8 and j < 3: a, b = -4 + 4.44 * j, -4 + 4.44 * (j + 1); x0, x1 = -62 + 6 * i, -62 + 6 * (i + 1); m.face([(x0, a, -.02), (x1, a, -.02), (x1, b, -.02), (x0, b, -.02)], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + j + 2) % 3], G[(i + j + 1) % 3]])
    for (x0, y0, x1, y1) in ((-62, -4, -14, -3.1), (10.6, 9.3, 10.6, 49.3)): m.face([(x0, y0, -1.2), (x1, y1, -1.2), (x1, y1, -.02), (x0, y0, -.02)], Q4, "white", [(.44, .40, .26), (.44, .40, .26), G[0], G[0]])
    lane = lambda y: .5 + 2.5 * ((y - 9.4) / 40); paving(m, lambda x, y: abs(x - lane(y)) < 2.7 - .02 * y, -4, 8, 9.4, 48, rnd, 1.3, 1.1)
    B = [(6.6, -3.5), (8.7, -1.7), (9.75, .8), (9.9, 3.6)]
    for x, y in B: m.lathe((x, y, .1), [(.24, 0), (.24, .12), (.17, .18), (.16, .74), (.23, .80), (.23, .90), (.14, 1.02), (0, 1.06)], 12, "white", [SAND_D, SAND_D, SAND, SAND, SAND_L, SAND_L, SAND_L])
    for (x0, y0), (x1, y1) in zip(B, B[1:]): P = lambda t: (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, .84 - .34 * math.sin(math.pi * t)); [m.pole(P(i / 7), P((i + 1) / 7), .045, strip="white", tint=(.90, .72, .44) if i % 2 else (.82, .62, .36), n=6, caps=False) for i in range(7)]
    return m


def town_square():
    """A paved lane, 24 x 20 m, for the market and the lanes."""
    m = Model("town_square"); rnd = random.Random(9); m.face([(-12, -6, -.03), (12, -6, -.03), (12, 14, -.03), (-12, 14, -.03)], Q4, "white", (.58, .44, .30)); paving(m, lambda x, y: True, -12, 11.4, -6, 13.6, rnd); return m


def town_pot():
    """A painted pot, 1.5 m high with its pink flowers."""
    m = Model("town_pot"); B, C = (.14, .50, .62), (.98, .86, .60); m.lathe((0, 0, 0), [(.26, 0), (.30, .05), (.42, .22), (.47, .40), (.42, .56), (.34, .64), (.40, .70), (.40, .76), (.32, .76)], 20, "white", [C, B, C, C, B, B, GOLD, GOLD])
    for i in range(10): t = math.tau * i / 10; u = Vector((-math.sin(t), math.cos(t), 0)); star(m, (math.cos(t) * .474, math.sin(t) * .474, .39), u, (-math.cos(t) * .05, -math.sin(t) * .05, 1), .125, B, GOLD)
    petals(m, (0, 0, .98), (.52, .52, .42), 46, random.Random(4), big=.115); return m


def town_blooms():
    """A bush of bougainvillea, 2.2 m wide, on the ground."""
    m = Model("town_blooms"); r = random.Random(6); petals(m, (0, 0, .62), (.80, .62, .62), 50, r, big=.125); petals(m, (-.72, -.08, .42), (.50, .44, .42), 26, r, big=.12); petals(m, (.70, .05, .46), (.54, .44, .46), 28, r, big=.12); return m


def town_climber():
    """Bougainvillea hanging down a wall: 2.2 m wide at the top, 3.4 m long, its back to +y; the top at the origin."""
    m = Model("town_climber"); r = random.Random(7)
    for x, z, a, h, n in ((0, 0, .85, .55, 44), (-.75, -.25, .55, .50, 26), (.72, -.35, .60, .55, 28), (-.35, -.95, .60, .60, 30), (.45, -1.25, .52, .60, 26), (-.05, -1.95, .46, .60, 22), (.10, -2.75, .32, .55, 14)): petals(m, (x, -.12, z), (a, .34, h), n, r, big=.125)
    return m


def town_cypress(): m = Model("town_cypress"); cypress(m, 0, 0, 0, 5.0, 12); return m


def town_book_pile():
    """Books in three leaning piles, 1.3 m high."""
    m = Model("town_book_pile"); rnd = random.Random(12)
    for x, y, n in ((0, 0, 9), (-.72, -.12, 5), (.62, -.22, 3)): [lying(m, x + rnd.uniform(-.05, .05), y + rnd.uniform(-.03, .03), .14 * i, rnd.uniform(.56, .70), rnd.uniform(.42, .50), .135, COVERS[(i * 5 + n) % 6], rnd.uniform(-.35, .35)) for i in range(n)]
    m.push((.98, -.42, .26), ry=-.35); m.box((0, 0, 0), (.08, .40, .56), "white", COVERS[1], .01); m.pop(); return m


def box(name, is_open):
    m = Model(name); W, D, H = 1.05, .70, .52; m.box((0, 0, H / 2), (W, D, H), "wood", OAK, .03, u_m=1.4)
    for x in (-W / 2 + .06, W / 2 - .06): m.box((x, 0, H / 2), (.10, D + .03, H + .01), "white", GOLD, .01)
    m.box((0, -D / 2 - .008, .05), (W + .02, .03, .08), "white", GOLD, .01); star(m, (-.24, -D / 2 - .012, .27), (1, 0, 0), (0, 0, 1), .13, GOLD, OAK_D); star(m, (.24, -D / 2 - .012, .27), (1, 0, 0), (0, 0, 1), .13, GOLD, OAK_D); n = 8
    if is_open: m.box((0, 0, H + .002), (W - .10, D - .10, .01), "white", (.34, .20, .12), 0); m.push((0, D / 2, H), rx=-1.75); m.push((0, -D / 2, 0))
    else: m.push((0, 0, H)); m.push((0, 0, 0))
    P = [(-D / 2 * math.cos(math.pi * k / n), .30 * math.sin(math.pi * k / n)) for k in range(n + 1)]
    for (y0, z0), (y1, z1) in zip(P, P[1:]): both(m, [(-W / 2, y0, z0), (W / 2, y0, z0), (W / 2, y1, z1), (-W / 2, y1, z1)], "wood", mul(OAK, 1.06), OAK_D, [(0, y0 + .5), (.7, y0 + .5), (.7, y1 + .5), (0, y1 + .5)]); [m.face([(x - .05, y0 * 1.02, z0 * 1.02 + .006), (x + .05, y0 * 1.02, z0 * 1.02 + .006), (x + .05, y1 * 1.02, z1 * 1.02 + .006), (x - .05, y1 * 1.02, z1 * 1.02 + .006)], Q4, "white", GOLD) for x in (-W / 2 + .06, W / 2 - .06)]
    for s in (-1, 1): e = [(s * W / 2, y, z) for y, z in P]; both(m, e, "wood", OAK, OAK_D)
    m.pop(); m.pop()
    if not is_open: m.box((0, -D / 2 - .03, H), (.17, .05, .22), "white", GOLD, .02); m.box((0, -D / 2 - .06, H - .03), (.04, .02, .07), "white", INK, 0)
    return m


def town_box(): return box("town_box", False)
def town_box_open(): return box("town_box_open", True)


def town_lamp():
    """A street lamp, 3 m."""
    m = Model("town_lamp"); m.lathe((0, 0, 0), [(.22, 0), (.22, .12), (.10, .24), (.055, .34), (.05, 2.3), (.10, 2.36), (.05, 2.44), (0, 2.46)], 10, "white", [NAVY, NAVY, NAVY, TEAL, GOLD, GOLD, GOLD]); lamp(m, 0, 0, 3.02, 1.25, .01); return m


def town_flags():
    """A string of little flags over the lane, 9 m along x, hanging from 0 at its ends."""
    m = Model("town_flags"); n = 14; C = [(.94, .30, .36), (.98, .76, .24), (.12, .62, .62), (.94, .40, .66)]; P = lambda f: (9 * (f - .5), 0, -1.0 * 4 * f * (1 - f))
    for i in range(n): a, b = P(i / n), P((i + 1) / n); m.pole(a, b, .015, strip="white", tint=(.92, .84, .70), n=4, caps=False); c = C[i % 4]; k = Vector(a).lerp(Vector(b), .5); both(m, [tuple(Vector(a).lerp(Vector(b), .14)), (k.x, 0, k.z - .52), tuple(Vector(a).lerp(Vector(b), .86))], "white", c, mul(c, .88))
    return m


def town_hills():
    """Soft blue hills for the end of the world, 150 m wide, one behind the other."""
    m = Model("town_hills"); n = 40
    for y, h0, c, sh in ((0, 9, (.46, .68, .82), 0), (12, 15, (.60, .78, .90), 2.1), (24, 21, (.72, .86, .95), 4.4)):
        z = lambda i: h0 * (.55 + .30 * math.sin(i * .37 + sh) + .15 * math.sin(i * .83 + sh * 2)); x = lambda i: -75 + 150 * i / n
        for i in range(n): m.face([(x(i), y, -2), (x(i + 1), y, -2), (x(i + 1), y, z(i + 1)), (x(i), y, z(i))], Q4, "white", [mix(c, (.86, .93, .95), .55)] * 2 + [c, c])
    m.baked = True; return m


def town_rowboat():
    """The bookseller's boat seen from inside, 7 m long, its bow to -z in the game (+y here): a bench, a crate of tied books, planks."""
    m = Model("town_rowboat"); n = 16; Y0, Y1 = -2.4, 4.7; hw = lambda f: 1.42 * (1 - max(0, f) ** 2.4) + .03; rim = lambda f: .92 + .62 * max(0, f) ** 2.6; D = (.90, .60, .35)
    for i in range(n):
        f0, f1 = i / n, (i + 1) / n; y0, y1 = Y0 + (Y1 - Y0) * f0, Y0 + (Y1 - Y0) * f1
        for s in (-1, 1):
            for k in range(4):
                g0, g1 = k / 4, (k + 1) / 4; e = lambda f, g, y: (s * hw(f) * (.62 + .38 * g), y, rim(f) * g + .06); q = [e(f0, g0, y0), e(f1, g0, y1), e(f1, g1, y1), e(f0, g1, y0)]; both(m, q, "wood", mul(D, (.86, 1.0, .92, 1.05)[k]), mul(D, (.86, 1.0, .92, 1.05)[k]), [(y0 / 2, .1), (y1 / 2, .1), (y1 / 2, .9), (y0 / 2, .9)])
            m.box((s * (hw(f0) + hw(f1)) / 2, (y0 + y1) / 2, (rim(f0) + rim(f1)) / 2 + .09), (.20, math.hypot(y1 - y0, hw(f1) - hw(f0)) + .05, .12), "wood", mul(OAK, 1.2), .03, rot=s * math.atan2(hw(f0) - hw(f1), y1 - y0), tilt=(math.atan2(rim(f1) - rim(f0), y1 - y0), 0))
        m.box((0, (y0 + y1) / 2, .20), (hw(f0) * 1.3, (y1 - y0) - .02, .06), "wood", mul(OAK, 1 - .08 * (i % 2)), .01)
    m.lathe((0, Y1, -.2), [(.13, 0), (.17, 1.85), (.24, 2.05), (.19, 2.20), (0, 2.24)], 14, "wood", mul(OAK, 1.1)); m.box((0, -.35, .62), (2.6, .60, .10), "wood", mul(OAK, 1.1), .03)
    m.push((.50, .85, .24), rot=.10); [m.box((x, y, .27), s, "wood", mul(OAK, 1.05), .02) for x, y, s in ((0, -.42, (1.12, .06, .54)), (0, .42, (1.12, .06, .54)), (-.54, 0, (.06, .84, .54)), (.54, 0, (.06, .84, .54)))]; [star(m, (x, -.452, .27), (1, 0, 0), (0, 0, 1), .11, GOLD, OAK_D) for x in (-.3, 0, .3)]
    for z, w, c, r in ((.30, .94, COVERS[1], 0), (.46, .90, COVERS[2], .10), (.62, .86, COVERS[3], -.06), (.78, .80, COVERS[4], .08)): lying(m, 0, 0, z, w, .62, .15, c, r)
    for a, b in (((-.46, 0), (.46, 0)), ((0, -.36), (0, .36))): m.pole((*a, .95), (*b, .95), .022, strip="white", tint=(.90, .74, .46), n=6); [m.pole((*p, .95), (*p, .34), .022, strip="white", tint=(.90, .74, .46), n=6) for p in (a, b)]
    m.lathe((0, 0, .94), [(0, 0), (.06, .03), (.05, .08), (0, .10)], 8, "white", (.96, .80, .52)); m.pop(); return m


def town_banks():
    """The two banks of the river for the arrival, 76 m long (y 14 at the eye's end, away from it to larger y): grass and a stone edge on the left, a paved quay on the right."""
    m = Model("town_banks"); rnd = random.Random(27); L = [(-7.6, -14), (-7.4, -4), (-7.8, 8), (-8.8, 18), (-10.2, 28), (-13, 38), (-20, 48), (-34, 56), (-60, 60)]; Q = [(7.0, -14), (7.0, 0), (7.4, 10), (7.8, 20), (8.0, 30), (7.6, 40), (6.0, 50), (2, 57), (-8, 60)]
    G = [(.42, .70, .26), (.52, .78, .32), (.46, .74, .28)]; at = lambda E, y: next((x0 + (x1 - x0) * (y - y0) / (y1 - y0) for (x0, y0), (x1, y1) in zip(E, E[1:]) if y0 <= y <= y1), E[-1][0])
    for j in range(25):
        y0, y1 = -14 + 3 * j, -11 + 3 * j; a0, a1 = at(L, min(y0, 60)), at(L, min(y1, 60))
        for i in range(12): f = lambda a, k: a - k * k * .62 - k * 1.2; m.face([(f(a0, i + 1), y0, 0), (f(a0, i), y0, 0), (f(a1, i), y1, 0), (f(a1, i + 1), y1, 0)], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + j + 2) % 3], G[(i + j + 1) % 3]])
        b0, b1 = at(Q, min(y0, 60)), at(Q, min(y1, 60)); m.face([(b0, y0, -.02), (b0 + 11, y0, -.02), (b1 + 11, y1, -.02), (b1, y1, -.02)], Q4, "white", (.58, .44, .30))
        for i in range(8): f = lambda b, k: b + 11 + k * k * .8 + k * 1.2; m.face([(f(b0, i), y0, 0), (f(b0, i + 1), y0, 0), (f(b1, i + 1), y1, 0), (f(b1, i), y1, 0)], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + j + 2) % 3], G[(i + j + 1) % 3]])
    paving(m, lambda x, y: at(Q, y) + .2 < x < at(Q, y) + 10.6 and y < 56, 6, 20, -14, 50, rnd, 1.7, 1.25); paving(m, lambda x, y: at(L, y) - 11 - y * .12 < x < at(L, y) - .2 and y < 47, -32, -6, -14, 47, rnd, 1.9, 1.4, z=.02); edge_stones(m, Q[:-1], 0, rnd, size=1.25, fine=0); edge_stones(m, [(x, y) for x, y in L][::-1], 0, rnd, size=1.6, fine=0)
    for k in range(9): x, y = at(Q, -8 + 5 * k) + .7, -8 + 5 * k; m.lathe((x, y, .1), [(.24, 0), (.24, .12), (.17, .18), (.16, .74), (.23, .80), (.23, .90), (.14, 1.02), (0, 1.06)], 10, "white", [SAND_D, SAND_D, SAND, SAND, SAND_L, SAND_L, SAND_L])
    return m
