"""Mosque, maktab, houses, shops and the station (see kit.py)."""
import math, os
from kit import *

TIN_U = 5.6          # metres one strip of tin covers: ridges about 17 cm apart
ALL = ["mosque", "maktab", "house_tin_a", "house_tin_b", "house_tin_c", "house_tin_d", "house_mud_a", "house_mud_b", "shop_tea", "shop_grocery", "station", "minaret", "rehal_stand", "bookcase"]


def crescent(m, x, y, z, s=1.0):
    """A gold finial: ball, stem and a crescent moon."""
    m.lathe((x, y, z), [(0.09 * s, 0), (0.05 * s, 0.05 * s), (0.10 * s, 0.13 * s), (0.10 * s, 0.17 * s), (0.03 * s, 0.24 * s), (0.02 * s, 0.42 * s), (0, 0.43 * s)], 8, "white", GOLD)
    n = 6 if m.low else 12; c = Vector((x, y, z + 0.60 * s)); R = 0.19 * s; pts = []
    for i in range(n + 1):
        t = math.radians(-235 + 290 * i / n); o = Vector((math.cos(t) * R, 0, math.sin(t) * R)); w = 0.075 * s * math.sin(math.pi * i / n) + 0.004
        pts.append((c + o, c + o * (1 - w / R)))
    for y0, flip in ((-0.025 * s, False), (0.025 * s, True)):
        for (a, b), (a1, b1) in zip(pts, pts[1:]):
            q = [p + Vector((0, y0, 0)) for p in (a, a1, b1, b)]; nn = (q[1] - q[0]).cross(q[2] - q[0]).y; m.face(q if (nn > 0) == flip else q[::-1], [(0, .5)] * 4, "white", GOLD)
    for (a, _), (a1, _) in zip(pts, pts[1:]):
        e = Vector((0, 0.025 * s, 0)); q = [a - e, a1 - e, a1 + e, a + e]; nn = (q[1] - q[0]).cross(q[2] - q[0]); m.face(q if nn.dot(a - c) > 0 else q[::-1], [(0, .5)] * 4, "white", GOLD)


def dome(m, x, y, z, r, h, tint=GREEN, drum=0.35, drum_tint=WHITE, n=20, finial=1.0):
    """Onion dome on a drum with a small gold collar."""
    if drum:
        m.lathe((x, y, z), [(r * 1.04, 0), (r * 1.04, drum * 0.75), (r * 1.10, drum * 0.80), (r * 1.10, drum), (r * 0.9, drum)], n, "plaster", drum_tint)
    prof = []
    k = 6 if m.low else 9
    for i in range(k + 1):
        t = i / k; a = t * math.pi / 2; rr = r * (math.cos(a) ** 0.82) * (1 + 0.10 * math.sin(math.pi * min(1, t * 2.1)) * (1 - t)); prof.append((rr if i < k else 0.0, h * (0.90 * math.sin(a) + 0.10 * t ** 3)))
    cols = [mix(mul(tint, 0.86), mul(tint, 1.18), i / k) for i in range(k)]
    m.lathe((x, y, z + drum), prof, n, "white", cols, ribs=0.05, blend=True)
    if finial: crescent(m, x, y, z + drum + h - 0.05, finial)


def merlons(m, a, b, z, tint, step=0.36, h=0.26, t=0.10):
    """A row of small pointed battlements (the crown of a Bengal mosque)."""
    a, b = Vector((*a, 0)), Vector((*b, 0)); L = (b - a).length; n = max(2, round(L / step)); d = (b - a) / n; u = d.normalized(); back = u.cross(Vector((0, 0, 1))) * -t
    if m.low:
        n = max(1, n // 2); d = (b - a) / n
    w = d.length * 0.40
    for i in range(n):
        c = a + d * (i + 0.5); P = lambda s, zz: c + u * s + Vector((0, 0, z + zz))
        loop = [P(-w, 0), P(w, 0), P(w, h * 0.55), P(0, h), P(-w, h * 0.55)]
        m.face(loop, [(0, 0), (.2, 0), (.2, .6), (.1, 1), (0, .6)], "plaster", tint); m.face([p + back for p in loop][::-1], [(0, .6), (.1, 1), (.2, .6), (.2, 0), (0, 0)], "plaster", mul(tint, 0.9))
        for p, q in zip(loop[1:], loop[2:] + loop[:1]):
            m.face([p, p + back, q + back, q], [(0, 0), (.05, 0), (.05, .5), (0, .5)], "plaster", mul(tint, 0.95))


def steps(m, x, y, w, n, z, run=0.30, tint=STONE):
    """Steps up to height z; the top step's back edge is at y. They come toward the viewer."""
    r = z / n
    for i in range(n):
        d = run * (n - i); m.box((x, y - d / 2, r * i + r / 2), (w + 0.12 * (n - i - 1), d, r), "plaster", mul(tint, 0.94 + 0.05 * i), 0.025, skip="bottom")


def column(m, x, y, z0, z1, r, tint=WHITE, base=GREEN):
    h = z1 - z0
    m.box((x, y, z0 + 0.07), (r * 3.0, r * 3.0, 0.14), "plaster", tint, 0.02)
    m.lathe((x, y, z0 + 0.14), [(r * 1.35, 0), (r * 1.35, 0.05), (r * 1.0, 0.10), (r * 0.86, h - 0.42), (r * 1.15, h - 0.36), (r * 1.15, h - 0.32), (r * 1.5, h - 0.22)], 10, "plaster", tint)
    m.box((x, y, z1 - 0.05), (r * 3.2, r * 3.2, 0.12), "plaster", tint, 0.02)


def window(m, a, b, x, w, z0, h, tint=WHITE, kind="arch", glass="lattice", depth=0.05, wall=0.25, n=5):
    """The moulding and the lattice behind an opening already cut in the wall."""
    loop = arch(x, w, z0, h, n) if kind == "arch" else rect(x, w, z0, h)
    m.frame(a, b, loop, 0.10, depth, tint)
    A, B = Vector((*a, 0)), Vector((*b, 0)); d = (B - A).normalized(); up = Vector((0, 0, 1)); out = d.cross(up)
    o = A - out * (wall * 0.55); m.panel(o, d, up, loop if area(loop) > 0 else loop[::-1], [], glass, WHITE if glass == "lattice" else (0.30, 0.42, 0.50), um("lattice", 0.42), 0.42 if glass == "lattice" else None)
    m.box(A + d * x + out * 0.03 + up * (z0 - 0.05), (w + 0.28, 0.18, 0.09) if abs(d.x) > 0.5 else (0.18, w + 0.28, 0.09), "plaster", tint, 0.02)


def door(m, a, b, x, w, z0, h, kind="arch", tint=WOOD_D, wall=0.25, frame=WOOD, n=6, moulding=0.09):
    loop = arch(x, w, z0, h, n) if kind == "arch" else rect(x, w, z0, h)
    m.frame(a, b, loop, moulding, 0.05, frame, "wood")
    A, B = Vector((*a, 0)), Vector((*b, 0)); d = (B - A).normalized(); up = Vector((0, 0, 1)); out = d.cross(up); o = A - out * (wall * 0.5)
    lp = loop if area(loop) > 0 else loop[::-1]
    # boards run upwards: turn the panel's grain
    m.panel(o, up, -d, [(p[1], -p[0]) for p in lp], [], "wood", tint, 2.0, 0.42 if not m.low else None)
    if not m.low:
        for s in (-1, 1): m.lathe(o + d * (x + s * 0.07) + out * 0.03 + up * (z0 + h * 0.45), [(0.035, 0), (0.045, 0.03), (0, 0.06)], 6, "white", GOLD)


def carpet(m, x, y, w, d, z, tint, rows=0):
    """A plain field inside a band of stars; rows = prayer rows across it."""
    b = 0.20; m.box((x, y, z), (w - 2 * b, d - 2 * b, 0.03), "white", tint, skip="bottom")
    for s in (-1, 1):
        m.box((x, y + s * (d - b) / 2, z), (w, b, 0.032), "border", mix(tint, WHITE, 0.45), u_m=um("border", b), along='x', skip="bottom"); m.box((x + s * (w - b) / 2, y, z), (b, d - 2 * b, 0.032), "border", mix(tint, WHITE, 0.45), u_m=um("border", b), along='y', skip="bottom")
    for i in range(1, rows): m.box((x, y - d / 2 + d * i / rows, z + 0.004), (w - 2 * b, 0.05, 0.03), "white", mix(tint, GOLD, 0.55), skip="bottom")


def rehal(m, x, y, z, rot=0.0, s=1.0):
    """The folding stand with an open book on it."""
    m.push((x, y, z), rot, s)
    for t in (0.62, -0.62):
        m.box((0, 0, 0.17), (0.46, 0.035, 0.42), "wood", WOOD, 0.008, tilt=(t, 0), along='x')
    m.piece(os.path.join(PP, "FsCIGEfTEs.glb"), {"Beige": ("white", (0.99, 0.96, 0.86)), "Golden": ("white", GOLD), "": ("white", GREEN)}, (0, 0, 0.29), 0.50, 0.0, 0.22)
    m.pop()


def pot_plant(m, x, y, z, s=1.0, flower=None):
    m.lathe((x, y, z), [(0.13 * s, 0), (0.18 * s, 0.22 * s), (0.21 * s, 0.24 * s), (0.21 * s, 0.30 * s), (0.17 * s, 0.30 * s), (0.0, 0.27 * s)], 8, "plaster", (0.80, 0.42, 0.28))
    bush(m, x, y, z + 0.45 * s, 0.30 * s, flower)


def bush(m, x, y, z, r, flower=None, leaf=LEAF, seed=1):
    """A round leafy clump, with a few blossoms."""
    rd = random.Random(seed + int(x * 97) + int(y * 31)); k = 3 if m.low else 5
    for i in range(k):
        a = i * 2.4; q = r * (0.45 if i else 0.0); c = Vector((x + math.cos(a) * q, y + math.sin(a) * q, z + r * 0.25 * (i % 2))); rr = r * (0.78 - 0.10 * (i % 3))
        t = mul(leaf, rd.uniform(0.86, 1.14)); m.lathe(c, [(0, -rr * 0.8), (rr * 0.75, -rr * 0.45), (rr, 0.05 * rr), (rr * 0.70, rr * 0.62), (0, rr * 0.9)], 7, "white", [mul(t, 0.72), mul(t, 0.90), t, mul(t, 1.18)])
    if flower and not m.low:
        for i in range(7):
            a = i * 2.4 + 0.5; e = 0.25 + 0.75 * rd.random(); p = Vector((math.cos(a) * r * 1.05 * math.cos(e), math.sin(a) * r * 1.05 * math.cos(e), r * 0.95 * math.sin(e) + 0.1 * r)) + Vector((x, y, z))
            m.lathe(p, [(0, -0.02), (0.055, 0.01), (0, 0.045)], 5, "white", flower)


# =====================================================================
# Mosque
# =====================================================================

def mosque(low=False):
    m = Model("mosque" + ("_low" if low else ""), low); W, D = 5.6, 3.8; P = 0.45; H = 2.9; vy = -D / 2; vd = 1.7
    # plinth with a green band
    m.box((0, -vd / 2, P / 2), (W + 0.7, D + vd + 0.7, P), "stone", STONE, 0.04, u_m=2.4, skip="bottom"); m.box((0, -vd / 2, P - 0.02), (W + 0.8, D + vd + 0.8, 0.08), "plaster", GREEN_L, 0.02)
    a, b = (-W / 2, vy), (W / 2, vy); z0, z1 = P, P + H
    # prayer hall
    front = [arch(W / 2, 1.05, P, 2.1, 7), arch(1.05, 0.72, P + 0.62, 1.35, 6), arch(W - 1.05, 0.72, P + 0.62, 1.35, 6)]
    m.wall(a, b, z0, z1, 0.25, "plaster", WHITE, front, grad=(mul(WHITE, 0.94), WHITE)); door(m, a, b, W / 2, 1.05, P, 2.1, frame=GREEN, tint=(0.36, 0.22, 0.14))
    for x in (1.05, W - 1.05): window(m, a, b, x, 0.72, P + 0.62, 1.35, GREEN_L)
    for s, (p, q) in ((-1, ((-W / 2, D / 2), (-W / 2, -D / 2))), (1, ((W / 2, -D / 2), (W / 2, D / 2)))):
        hs = [arch(D * f, 0.72, P + 0.62, 1.4, 6) for f in (0.28, 0.72)]; m.wall(p, q, z0, z1, 0.25, "plaster", WHITE, hs, grad=(mul(WHITE, 0.94), WHITE))
        for f in (0.28, 0.72): window(m, p, q, D * f, 0.72, P + 0.62, 1.4, GREEN_L)
    m.wall((W / 2, D / 2), (-W / 2, D / 2), z0, z1, 0.25, "plaster", WHITE)
    m.box((0, 0, z1 + 0.03), (W + 0.02, D + 0.02, 0.06), "plaster", mul(CREAM, 0.95))
    # veranda: three arches on columns
    vy0 = vy - vd; A, B = (-W / 2, vy0), (W / 2, vy0); vh = P + 2.55; cw = (W - 0.5) / 3
    holes = [arch(0.25 + cw * (i + 0.5), cw - 0.42, P + 1.0, 1.38, 8, 0.05) for i in range(3)]
    holes = [[(x, max(z, P + 1.0)) for x, z in h] for h in holes]
    m.wall(A, B, P + 1.0, vh, 0.24, "plaster", WHITE, holes)
    for h in holes: m.frame(A, B, h, 0.09, 0.045, GREEN_L)
    for i in range(4): column(m, -W / 2 + 0.25 + cw * i, vy0 + 0.12, P, P + 1.08, 0.12)
    for s in (-1, 1):
        x = s * W / 2; p, q = ((x, vy), (x, vy0)) if s < 0 else ((x, vy0), (x, vy)); h = arch(vd / 2, vd - 0.5, P + 1.0, 1.38, 7, 0.05); m.wall(p, q, P + 1.0, vh, 0.24, "plaster", WHITE, [h]); m.frame(p, q, h, 0.09, 0.045, GREEN_L)
    m.box((0, vy0 + vd / 2, vh + 0.06), (W + 0.30, vd + 0.24, 0.12), "plaster", GREEN_L, 0.03); carpet(m, 0, vy0 + vd / 2 + 0.05, W - 0.5, vd - 0.4, P + 0.02, (0.70, 0.22, 0.24), 3)
    # star frieze and battlements
    for y, z, w in ((vy0 - 0.13, vh - 0.13, W), (vy - 0.012, z1 - 0.30, W)): m.box((0, y, z), (w, 0.03, 0.20), "border", (0.52, 0.90, 0.74), u_m=um("border", 0.2))
    for (p, q), z in ((((-W / 2 - .05, vy0 - .05), (W / 2 + .05, vy0 - .05)), vh + 0.12), (((-W / 2, vy), (W / 2, vy)), z1 + 0.05), (((W / 2, vy), (W / 2, D / 2)), z1 + 0.05), (((-W / 2, D / 2), (-W / 2, vy)), z1 + 0.05)):
        merlons(m, p, q, z, WHITE)
    # domes
    dome(m, 0, 0.05, z1 + 0.05, 1.30, 1.55, GREEN, 0.42, n=24, finial=1.25)
    for s in (-1, 1): dome(m, s * 1.95, 0.05, z1 + 0.05, 0.60, 0.72, GREEN, 0.22, n=14, finial=0.7)
    # corner turrets
    for x, y in ((-W / 2, vy0), (W / 2, vy0), (-W / 2, D / 2)):
        t = vh + 0.35 if y < 0 else z1 + 0.35; m.lathe((x, y, 0.0), [(0.25, 0), (0.25, 0.5), (0.20, 0.58), (0.18, t - 0.12), (0.25, t - 0.04), (0.25, t)], 8, "plaster", WHITE); dome(m, x, y, t, 0.20, 0.30, GREEN, 0.0, n=8, finial=0.4)
    # the minaret stands at the back right corner
    x, y = W / 2 + 0.42, D / 2 - 0.42; m.box((x, y, 0.65), (0.95, 0.95, 1.3), "plaster", WHITE, 0.05); m.box((x, y, 1.33), (1.05, 1.05, 0.10), "plaster", GREEN_L, 0.03)
    m.lathe((x, y, 1.36), [(0.42, 0), (0.38, 0.12), (0.35, 2.55), (0.42, 2.65), (0.60, 2.86), (0.60, 2.96), (0.33, 2.96), (0.31, 4.10), (0.38, 4.18), (0.46, 4.30), (0.46, 4.38)], 8, "plaster", [GREEN_L, WHITE, WHITE, WHITE, GREEN_L, WHITE, WHITE, WHITE, GREEN_L, GREEN_L])
    if not low:
        for i in range(8):
            t = (i + 0.5) * math.pi / 4; m.pole((x + .56 * math.cos(t), y + .56 * math.sin(t), 4.32), (x + .56 * math.cos(t), y + .56 * math.sin(t), 4.60), 0.025, strip="white", tint=WHITE, n=5)
        m.lathe((x, y, 4.58), [(0.60, 0), (0.60, 0.05), (0.52, 0.05), (0.52, 0), (0.60, 0)], 8, "white", GREEN_L)
    for i in range(4 if not low else 2):
        t = -math.pi / 2 + i * math.pi / 2; m.push((x, y, 0), t + math.pi / 2); m.box((0, -0.305, 5.0), (0.20, 0.03, 0.52), "lattice", WHITE); m.pop()
    dome(m, x, y, 5.74, 0.42, 0.62, GREEN, 0.0, n=12, finial=0.85)
    steps(m, 0, vy0 - 0.38, 2.3, 3, P)
    # the board over the arch, pots by the steps
    if not low:
        for s in (-1, 1): pot_plant(m, s * 1.55, vy0 - 0.70, 0, 0.95, PINK)
    return m


# =====================================================================
# Maktab (the little Qur'an school of the concept picture)
# =====================================================================

def maktab(low=False):
    m = Model("maktab" + ("_low" if low else ""), low); W, D = 5.2, 3.7; P = 0.50; H = 2.55; L, R = -W / 2, W / 2; F, K = -D / 2, D / 2; z0, z1 = P, P + H; split = 1.55
    m.box((0, -0.05, P / 2), (W + 0.6, D + 0.7, P), "stone", (0.86, 0.84, 0.82), 0.05, u_m=2.4, skip="bottom"); m.box((0, -0.05, P - 0.01), (W + 0.7, D + 0.8, 0.07), "plaster", CREAM, 0.02)
    v = 0.62
    # brick side with one arched window, then an open hall of three arches
    a, b = (L, F), (R, F); aw = (W - split - 0.15) / 3
    hall = [arch(split + aw * (i + 0.5), aw - 0.24, P, 2.02, 8, 0.05) for i in range(3)]; win = arch(0.80, 0.74, P + 0.60, 1.42, 7)
    m.wall(a, (L + split, F), z0, z1, 0.25, "brick", BRICK, [win], 3.0, v); m.wall((L + split, F), b, z0, z1, 0.25, "plaster", CREAM, [[(x - split, z) for x, z in h] for h in hall], grad=(mul(CREAM, 0.95), CREAM))
    window(m, a, b, 0.80, 0.74, P + 0.60, 1.42, CREAM)
    for h in hall: m.frame(a, b, h, 0.10, 0.05, WHITE)
    for i in range(1, 3): column(m, L + split + aw * i, F - 0.02, P, P + 1.05, 0.10, WHITE)
    lw = [arch(D * f, 0.74, P + 0.60, 1.42, 7) for f in (0.28, 0.72)]; m.wall((L, K), (L, F), z0, z1, 0.25, "brick", BRICK, lw, 3.0, v, inside=CREAM)
    for f in (0.28, 0.72): window(m, (L, K), (L, F), D * f, 0.74, P + 0.60, 1.42, CREAM)
    side = arch(D * 0.40, 1.45, P, 2.02, 8, 0.05); m.wall((R, F), (R, K), z0, z1, 0.25, "brick", BRICK, [side], 3.0, v, inside=CREAM); m.frame((R, F), (R, K), side, 0.12, 0.05, CREAM)
    m.wall((R, K), (L, K), z0, z1, 0.25, "brick", BRICK, [], 3.0, v, inside=CREAM); m.wall((L + split, K - .25), (L + split, F + .25), z0, z1, 0.12, "plaster", CREAM, [], inside=CREAM)
    # cream corner posts and the crown
    for x, y in ((L, F), (R, F), (L, K), (R, K), (L + split, F)): m.box((x, y, (z0 + z1) / 2), (0.24, 0.24, H), "plaster", CREAM, 0.03)
    m.box((0, 0, z1 + 0.07), (W + 0.34, D + 0.34, 0.14), "plaster", CREAM, 0.04); m.box((0, 0, z1 + 0.16), (W + 0.10, D + 0.10, 0.06), "plaster", GREEN_L)
    c = (0.94, 0.62, 0.50); e = 0.14
    for p, q in (((L - e, F - e), (R + e, F - e)), ((R + e, F - e), (R + e, K + e)), ((R + e, K + e), (L - e, K + e)), ((L - e, K + e), (L - e, F - e))): merlons(m, p, q, z1 + 0.13, c, 0.32, 0.27)
    # low square tier, then the dome
    m.box((0, 0, z1 + 0.34), (2.9, 2.5, 0.34), "plaster", CREAM, 0.05); dome(m, 0, 0, z1 + 0.50, 1.22, 1.35, (0.30, 0.70, 0.54), 0.34, CREAM, n=24, finial=1.35)
    # inside: carpet, shelves of books, rehals
    cx = L + split + (W - split) / 2; carpet(m, cx, 0.05, W - split - 0.45, D - 0.65, P + 0.03, (0.58, 0.28, 0.56), 4)
    for x in ((cx - 0.95, cx + 0.80) if not low else (cx,)):
        m.box((x, K - 0.40, P + 0.85), (1.15, 0.30, 1.70), "wood", WOOD_D, 0.02, along='z')
        for z in (0.32, 0.80, 1.28): m.box((x, K - 0.56, P + z + 0.06), (1.0, 0.04, 0.40), "books", WHITE, u_m=um("books", 0.40))
    for i, x in enumerate((cx - 1.10, cx, cx + 1.05)):
        if not low: rehal(m, x, F + 0.62 + 0.10 * (i % 2), P + 0.05, 0.25 - 0.2 * i)
    steps(m, cx - 0.10, F - 0.38, 2.5, 4, P, 0.26, (0.90, 0.88, 0.86))
    if not low:
        for s in (-1, 1): pot_plant(m, cx - 0.10 + s * 1.62, F - 0.75, 0, 1.05, PINK if s < 0 else None)
    return m


# =====================================================================
# Village houses. Same footprint as the old ones: x -2.55..2.55, y -2.7..2.15
# =====================================================================

def shutters(m, a, b, x, w, z0, h, tint, wall=0.18, frame=WOOD, bars=True):
    """A square village window: frame, iron bars, two painted shutters folded open."""
    A, B = Vector((*a, 0)), Vector((*b, 0)); d = (B - A).normalized(); up = Vector((0, 0, 1)); out = d.cross(up); ang = math.atan2(d.y, d.x)
    m.frame(a, b, rect(x, w, z0, h), 0.07, 0.04, frame, "wood"); m.panel(A - out * wall * 0.7, d, up, rect(x, w, z0, h)[::-1], [], "white", (0.13, 0.12, 0.14)); m.box(A + d * x + out * 0.03 + up * (z0 - 0.04), (w + 0.22, 0.14, 0.07), "wood", frame, 0.0, ang)
    if bars and not m.low:
        for i in range(1, 4): p = A + d * (x - w / 2 + w * i / 4) - out * 0.03; m.pole(p + up * z0, p + up * (z0 + h), 0.012, strip="white", tint=GREY, n=5, caps=False)
    for s in (-1, 1): m.box(A + d * (x + s * (w * 0.76 + 0.05)) + out * 0.045 + up * (z0 + h / 2), (w * 0.47, 0.035, h * 1.02), "wood", tint, 0.0, ang, along='z')


def plinth(m, x, y, w, d, h, tint=MUD, band=None):
    """An earth base with soft rounded shoulders."""
    m.box((x, y, h / 2), (w, d, h), "plaster", tint, min(0.10, h * 0.35), u_m=3.0, skip="bottom")
    if band: m.box((x, y, h * 0.30), (w + 0.02, d + 0.02, h * 0.28), "plaster", band, skip="bottom")


def alpona(m, a, b, z, n=7, tint=WHITE, out_by=0.006, s=0.16):
    """White rice-paste flowers painted along a wall."""
    A, B = Vector((*a, 0)), Vector((*b, 0)); d = (B - A).normalized(); L = (B - A).length; up = Vector((0, 0, 1)); o = d.cross(up) * out_by
    if m.low: n = n // 2
    for i in range(n):
        c = A + d * (L * (i + 0.5) / n) + up * z + o
        for k in range(4):
            t = k * math.pi / 2 + (0 if i % 2 else math.pi / 4); e = d * math.cos(t) + up * math.sin(t); f = d * -math.sin(t) + up * math.cos(t)
            q = [c + e * s * 0.15, c + e * s * 0.55 - f * s * 0.24, c + e * s, c + e * s * 0.55 + f * s * 0.24]; m.face(q, [(0, .5)] * 4, "white", tint)


def lamp(m, x, y, z, s=1.0):
    """A hanging hurricane lantern."""
    m.lathe((x, y, z - 0.30 * s), [(0, 0), (0.08 * s, 0.01), (0.08 * s, 0.06 * s), (0.055 * s, 0.07 * s), (0.075 * s, 0.13 * s), (0.055 * s, 0.20 * s), (0.08 * s, 0.21 * s), (0.03 * s, 0.27 * s), (0, 0.28 * s)], 8, "white", [RED, RED, RED, (1, .86, .45), (1, .86, .45), RED, RED, RED]); m.pole((x, y, z - 0.03), (x, y, z), 0.01, n=5, strip="white", tint=GREY, caps=False)


def jar(m, x, y, z, s=1.0, tint=(0.80, 0.44, 0.28)):
    m.lathe((x, y, z), [(0.12 * s, 0), (0.24 * s, 0.10 * s), (0.28 * s, 0.24 * s), (0.20 * s, 0.38 * s), (0.11 * s, 0.43 * s), (0.15 * s, 0.50 * s), (0.10 * s, 0.50 * s), (0, 0.44 * s)], 10, "plaster", tint)


def posts(m, xs, y, z0, z1, r=0.06, strip="bamboo", tint=BAMBOO, brace=True):
    z1 -= 0.06
    for x in xs:
        m.pole((x, y, z0), (x, y, z1), r, strip=strip, tint=tint, n=8, caps=False, u_m=um(strip, 0.14))
        if brace and not m.low:
            for s in (-1, 1): m.pole((x, y, z1 - 0.44), (x + s * 0.30, y, z1 - 0.10), r * 0.6, strip=strip, tint=tint, n=6, caps=False)


def house_tin_a(low=False):
    """Blue corrugated walls, silver gable roof, a deep veranda."""
    m = Model("house_tin_a" + ("_low" if low else ""), low); P = 0.34; W, F, K = 4.5, -1.25, 1.75; a, b = (-W / 2, F), (W / 2, F); H = 2.35; z1 = P + H
    plinth(m, 0, -0.25, 5.05, 4.75, P, MUD, MUD_D); steps(m, 0, -2.58, 1.2, 1, P * 0.55, 0.32, MUD_D)
    dr = rect(W / 2, 0.92, P, 1.86); w1, w2 = rect(0.92, 0.72, P + 0.75, 0.82), rect(W - 0.92, 0.72, P + 0.75, 0.82)
    m.wall(a, b, P, z1, 0.14, "tin", TIN_BLUE, [dr, w1, w2], TIN_U); door(m, a, b, W / 2, 0.92, P, 1.86, "rect", (0.86, 0.52, 0.28), 0.14)
    for x in (0.92, W - 0.92): shutters(m, a, b, x, 0.72, P + 0.75, 0.82, YELLOW)
    for p, q in (((W / 2, F), (W / 2, K)), ((W / 2, K), (-W / 2, K)), ((-W / 2, K), (-W / 2, F))): m.wall(p, q, P, z1, 0.14, "tin", mul(TIN_BLUE, 0.97), [], TIN_U)
    ym = (F + K) / 2; rz = 3.50
    for s in (-1, 1): x = s * W / 2; t = [(0, z1), (K - F, z1), ((K - F) / 2, rz - 0.12)]; m.panel((x, F, 0) if s > 0 else (x, K, 0), (0, s, 0), (0, 0, 1), t, [], "tin", mul(TIN_BLUE, 0.9), TIN_U)
    for x, y in ((-W / 2, F), (W / 2, F), (-W / 2, K), (W / 2, K)): m.box((x, y, (P + z1) / 2), (0.15, 0.15, H), "wood", WOOD_D)
    m.gable(0, ym, W + 0.75, K - F + 0.62, z1 - 0.14, rz, "tin", TIN, 0.04, ridge=0.055, u_m=TIN_U)
    m.slope((-W / 2 - 0.37, -2.72, 2.12), (W / 2 + 0.37, -2.72, 2.12), (W / 2 + 0.37, F - 0.12, z1 - 0.16), (-W / 2 - 0.37, F - 0.12, z1 - 0.16), "tin", mul(TIN, 0.96), 0.04, TIN_U)
    posts(m, (-2.15, -0.78, 0.78, 2.15), -2.48, P, 2.14, 0.065, "wood", WOOD); m.box((0, -2.48, 2.10), (W + 0.4, 0.10, 0.12), "wood", WOOD_D)
    for s in (-1, 1): m.pole((s * 0.85, -2.48, P + 0.62), (s * 2.12, -2.48, P + 0.62), 0.035, tint=WOOD, n=6); [m.pole((s * x, -2.48, P), (s * x, -2.48, P + 0.62), 0.022, tint=WOOD, n=5, caps=False) for x in (1.15, 1.48, 1.81)]
    lamp(m, 0.78, -2.30, 2.02); jar(m, -1.72, -1.62, P, 0.85); jar(m, -1.30, -1.52, P, 0.62, (0.70, 0.36, 0.24)); pot_plant(m, 1.95, -2.86, 0, 0.8, PINK)
    return m


def house_tin_b(low=False):
    """Cream plaster and a red four-sided tin roof (chouchala)."""
    m = Model("house_tin_b" + ("_low" if low else ""), low); P = 0.36; W, F, K = 4.2, -1.05, 1.80; a, b = (-W / 2, F), (W / 2, F); z1 = 2.32; wall = (0.99, 0.90, 0.70)
    plinth(m, 0, -0.20, 5.0, 4.6, P, (0.84, 0.50, 0.38), (0.70, 0.36, 0.27)); steps(m, -0.55, -2.46, 1.25, 2, P, 0.28, STONE)
    dx = 1.55; dr = rect(dx, 0.92, P, 1.84); ws = (0.55, 3.35); hs = [dr] + [rect(x, 0.70, P + 0.78, 0.86) for x in ws]; g = (mul(wall, 0.84), wall)
    m.wall(a, b, P, z1, 0.18, "plaster", wall, hs, grad=g); door(m, a, b, dx, 0.92, P, 1.84, "rect", TIN_GREEN, 0.18)
    for x in ws: shutters(m, a, b, x, 0.70, P + 0.78, 0.86, TIN_GREEN)
    side = [rect(1.4, 0.72, P + 0.78, 0.86)]; m.wall((W / 2, F), (W / 2, K), P, z1, 0.18, "plaster", wall, side, grad=g); shutters(m, (W / 2, F), (W / 2, K), 1.4, 0.72, P + 0.78, 0.86, TIN_GREEN)
    m.wall((W / 2, K), (-W / 2, K), P, z1, 0.18, "plaster", wall, grad=g); m.wall((-W / 2, K), (-W / 2, F), P, z1, 0.18, "plaster", wall, grad=g); m.box((0, F - 0.006, P + 0.16), (W + 0.02, 0.02, 0.30), "plaster", (0.80, 0.42, 0.32)); alpona(m, (-W / 2, F - .02), (W / 2, F - .02), P + 0.17, 13, s=0.11)
    m.hip(0, -0.28, 5.1, 4.86, 2.16, 3.62, 1.7, "tin", TIN_RED, 0.045, TIN_U, 0.06); m.lathe((-0.85, -0.28, 3.58), [(0.08, 0), (0.05, 0.12), (0, 0.24)], 6, "white", GOLD); m.lathe((0.85, -0.28, 3.58), [(0.08, 0), (0.05, 0.12), (0, 0.24)], 6, "white", GOLD)
    posts(m, (-2.1, -1.25, 0.25, 2.1), -2.32, P, 2.22, 0.06, "wood", (0.95, 0.93, 0.86)); m.box((0, -2.32, 2.20), (W + 0.35, 0.09, 0.11), "wood", WOOD)
    m.box((1.25, -1.55, P + 0.34), (1.15, 0.45, 0.06), "wood", WOOD); [m.pole((1.25 + sx * 0.48, -1.55 + sy * 0.16, P), (1.25 + sx * 0.48, -1.55 + sy * 0.16, P + 0.33), 0.03, n=5, tint=WOOD_D, caps=False) for sx in (-1, 1) for sy in (-1, 1)]
    lamp(m, 0.25, -2.16, 2.12); pot_plant(m, -2.05, -2.70, 0, 0.85, YELLOW); pot_plant(m, 0.55, -2.72, 0, 0.7, PINK)
    return m


def house_tin_c(low=False):
    """Green tin, a steeper roof, and a small kitchen leaning on the side."""
    m = Model("house_tin_c" + ("_low" if low else ""), low); P = 0.42; x0, x1, F, K = -2.35, 1.35, -1.15, 1.75; W = x1 - x0; cx = (x0 + x1) / 2; a, b = (x0, F), (x1, F); z1 = P + 2.30
    plinth(m, cx, -0.25, W + 0.55, 4.55, P, MUD, None); plinth(m, 1.95, 0.55, 1.15, 2.5, P * 0.6, MUD_D)
    dr = rect(2.5, 0.88, P, 1.84); w = rect(1.0, 0.80, P + 0.72, 0.84); m.wall(a, b, P, P + 0.62, 0.16, "brick", BRICK, [[(p[0], min(p[1], P + 0.62)) for p in dr]], um("brick", 0.62), 0.62)
    m.wall(a, b, P + 0.62, z1, 0.14, "tin", TIN_GREEN, [[(p[0], max(p[1], P + 0.62)) for p in dr], w], TIN_U); door(m, a, b, 2.5, 0.88, P, 1.84, "rect", (0.90, 0.60, 0.30), 0.14); shutters(m, a, b, 1.0, 0.80, P + 0.72, 0.84, (0.95, 0.90, 0.78))
    for p, q in (((x1, F), (x1, K)), ((x1, K), (x0, K)), ((x0, K), (x0, F))): m.wall(p, q, P, P + 0.62, 0.16, "brick", BRICK, [], um("brick", 0.62), 0.62); m.wall(p, q, P + 0.62, z1, 0.14, "tin", mul(TIN_GREEN, 0.96), [], TIN_U)
    ym = (F + K) / 2; rz = 3.62
    for s, x in ((-1, x0), (1, x1)): m.panel((x, F, 0) if s > 0 else (x, K, 0), (0, s, 0), (0, 0, 1), [(0, z1), (K - F, z1), ((K - F) / 2, rz - 0.12)], [], "wood", WOOD, 2.0)
    for x, y in ((x0, F), (x1, F)): m.box((x, y, (P + z1) / 2), (0.15, 0.15, z1 - P), "wood", WOOD_D)
    m.gable(cx, ym, W + 0.70, K - F + 0.66, z1 - 0.18, rz, "tin", (0.80, 0.86, 0.84), 0.04, ridge=0.055, u_m=TIN_U)
    m.slope((x0 - 0.32, -2.66, 2.10), (x1 + 0.32, -2.66, 2.10), (x1 + 0.32, F - 0.10, z1 - 0.18), (x0 - 0.32, F - 0.10, z1 - 0.18), "tin", TIN_RED, 0.04, TIN_U); posts(m, (x0 + 0.12, cx - 0.2, x1 - 0.12), -2.42, P, 2.14, 0.055)
    # kitchen
    kx = 2.48; m.wall((x1, -0.45), (kx, -0.45), P * 0.6, 1.80, 0.10, "bamboo", BAMBOO, [rect(0.55, 0.62, P * 0.6, 1.36)], um("bamboo", 0.25), 0.25); m.wall((kx, -0.45), (kx, 1.65), P * 0.6, 1.62, 0.10, "bamboo", BAMBOO, [], um("bamboo", 0.25), 0.25); m.wall((kx, 1.65), (x1, 1.65), P * 0.6, 1.80, 0.10, "bamboo", BAMBOO, [], um("bamboo", 0.25), 0.25)
    m.panel((x1 + .02, -0.30, 0), (1, 0, 0), (0, 0, 1), rect(0.55, 0.9, P * 0.6, 1.5)[::-1], [], "white", (0.16, 0.12, 0.11)); m.slope((kx + 0.12, -0.72, 1.60), (kx + 0.12, 1.85, 1.60), (x1 - 0.02, 1.85, 2.12), (x1 - 0.02, -0.72, 2.12), "thatch", THATCH, 0.12, um("thatch", 1.3)); jar(m, 2.32, -0.95, 0, 0.9); jar(m, 1.80, -1.05, 0, 0.62)
    lamp(m, x1 - 0.12, -2.25, 2.02); return m


def house_tin_d(low=False):
    """A brick front with a painted porch roof, a silver gable facing the road."""
    m = Model("house_tin_d" + ("_low" if low else ""), low); P = 0.46; W, F, K = 4.0, -0.95, 1.95; a, b = (-W / 2, F), (W / 2, F); z1 = P + 2.20; v = 0.62
    m.box((0, 0.35, P / 2), (4.7, 3.55, P), "stone", STONE, 0.05, u_m=um("stone", 0.46), skip="bottom"); m.box((0, -1.85, P / 2), (2.5, 1.35, P), "stone", STONE, 0.05, u_m=um("stone", 0.46), skip="bottom"); m.box((0, -1.85, P), (2.6, 1.45, 0.06), "plaster", CREAM); steps(m, 0, -2.50, 1.3, 2, P, 0.24)
    ds = arch(W / 2, 0.95, P, 1.95, 6); ws = [arch(x, 0.66, P + 0.72, 1.05, 6) for x in (0.62, W - 0.62)]
    m.wall(a, b, P, z1, 0.2, "brick", BRICK, [ds] + ws, um("brick", v), v); door(m, a, b, W / 2, 0.95, P, 1.95, "arch", (0.25, 0.50, 0.62), 0.2, CREAM)
    for x in (0.62, W - 0.62): window(m, a, b, x, 0.66, P + 0.72, 1.05, CREAM, wall=0.2)
    for p, q in (((W / 2, F), (W / 2, K)), ((W / 2, K), (-W / 2, K)), ((-W / 2, K), (-W / 2, F))): m.wall(p, q, P, z1, 0.2, "brick", BRICK, [], um("brick", v), v)
    for x, y in ((-W / 2, F), (W / 2, F), (-W / 2, K), (W / 2, K)): m.box((x, y, (P + z1) / 2), (0.24, 0.24, z1 - P), "plaster", CREAM, 0.03)
    # gable turned to the front
    m.push((0, 0, 0), math.pi / 2); ym = 0; cxx = (F + K) / 2; m.gable(cxx, 0, K - F + 0.70, W + 0.80, z1 - 0.16, 3.62, "tin", TIN, 0.045, ridge=0.055, u_m=TIN_U); m.pop()
    m.panel((-W / 2, F, 0), (1, 0, 0), (0, 0, 1), [(0, z1), (W, z1), (W / 2, 3.50)], [arch(W / 2, 0.52, z1 + 0.14, 0.72, 5)], "plaster", CREAM, 3.0); window(m, a, b, W / 2, 0.52, z1 + 0.14, 0.72, TIN_BLUE, wall=0.1, depth=0.04); m.panel((W / 2, K, 0), (-1, 0, 0), (0, 0, 1), [(0, z1), (W, z1), (W / 2, 3.50)], [], "plaster", CREAM)
    # porch
    m.gable(0, -1.80, 2.9, 1.85, 2.32, 2.78, "tin", TIN_BLUE, 0.04, ridge=0.045, u_m=TIN_U); m.box((0, -2.40, 2.30), (2.6, 0.10, 0.12), "wood", WHITE)
    for x in (-1.12, 1.12): column(m, x, -2.40, P, 2.34, 0.085, WHITE)
    for s in (-1, 1): pot_plant(m, s * 1.55, -2.05, 0, 0.9, PINK if s > 0 else YELLOW)
    lamp(m, 0, -2.2, 2.26); return m


def house_mud_a(low=False):
    """Earth walls painted with white alpona, a thick thatched chouchala roof."""
    m = Model("house_mud_a" + ("_low" if low else ""), low); P = 0.42; W, F, K = 4.2, -0.95, 1.80; a, b = (-W / 2, F), (W / 2, F); z1 = 2.26; g = (mul(MUD, 0.80), mul(MUD, 1.08))
    plinth(m, 0, -0.22, 5.0, 4.55, P, mul(MUD, 0.95), MUD_D); steps(m, 0.3, -2.46, 1.1, 2, P, 0.26, MUD_D)
    dx = 2.4; hs = [rect(dx, 0.86, P, 1.70), rect(0.95, 0.66, P + 0.74, 0.70)]; m.wall(a, b, P, z1, 0.26, "plaster", MUD, hs, reveal=MUD_D, inside=MUD_D, grad=g); door(m, a, b, dx, 0.86, P, 1.70, "rect", WOOD, 0.26, WOOD_D); shutters(m, a, b, 0.95, 0.66, P + 0.74, 0.70, WOOD, 0.26, WOOD_D)
    m.wall((W / 2, F), (W / 2, K), P, z1, 0.26, "plaster", MUD, [rect(1.4, 0.62, P + 0.74, 0.70)], reveal=MUD_D, inside=MUD_D, grad=g); shutters(m, (W / 2, F), (W / 2, K), 1.4, 0.62, P + 0.74, 0.70, WOOD, 0.26, WOOD_D); m.wall((W / 2, K), (-W / 2, K), P, 2.08, 0.26, "plaster", MUD, grad=g); m.wall((-W / 2, K), (-W / 2, F), P, z1, 0.26, "plaster", MUD, grad=g)
    for p, q in (((-W / 2, F), (dx - W / 2 - 0.55, F)), ((dx - W / 2 + 0.55, F), (W / 2, F)), ((W / 2, F), (W / 2, K)), ((-W / 2, K), (-W / 2, F))): alpona(m, p, q, P + 0.26, max(2, round((Vector(q) - Vector(p)).length / 0.42)), s=0.17)
    m.hip(0, -0.22, 5.1, 4.86, 2.14, 3.86, 1.35, "thatch", THATCH, 0.24, um("thatch", 2.4), 0.15, 1); posts(m, (-2.1, -0.75, 1.0, 2.1), -2.26, P, 2.10, 0.06)
    jar(m, -1.75, -1.35, P, 1.0); jar(m, -1.22, -1.30, P, 0.7); jar(m, 1.75, -1.32, P, 0.8, (0.66, 0.34, 0.24)); lamp(m, 1.0, -2.10, 2.06)
    return m


def house_mud_b(low=False):
    """A bamboo-mat house with the curved Bengal ridge (do-chala)."""
    m = Model("house_mud_b" + ("_low" if low else ""), low); P = 0.50; W, F, K = 4.1, -0.95, 1.70; a, b = (-W / 2, F), (W / 2, F); z1 = P + 1.95; mat = (0.98, 0.84, 0.54)
    m.box((0, -0.28, P - 0.06), (4.75, 4.1, 0.12), "wood", WOOD, u_m=2.0, skip="bottom"); [m.pole((x, y, 0), (x, y, P - 0.10), 0.09, tint=WOOD_D, n=7, caps=False) for x in (-2.15, -0.7, 0.7, 2.15) for y in (-2.15, -0.2, 1.6)]
    dx = 1.5; hs = [rect(dx, 0.86, P, 1.66), rect(3.15, 0.72, P + 0.72, 0.66)]; u = um("bamboo", 0.28); m.wall(a, b, P, z1, 0.10, "bamboo", mat, hs, u, 0.28); door(m, a, b, dx, 0.86, P, 1.66, "rect", BAMBOO_G, 0.10, WOOD_D); shutters(m, a, b, 3.15, 0.72, P + 0.72, 0.66, BAMBOO_G, 0.10, WOOD_D, False)
    for p, q in (((W / 2, F), (W / 2, K)), ((W / 2, K), (-W / 2, K)), ((-W / 2, K), (-W / 2, F))): m.wall(p, q, P, z1, 0.10, "bamboo", mat, [], u, 0.28)
    for x, y in ((-W / 2, F), (W / 2, F), (-W / 2, K), (W / 2, K), (0.05, F)): m.pole((x, y, P), (x, y, z1 + 0.05), 0.07, strip="bamboo", tint=BAMBOO, n=8, caps=False, u_m=um("bamboo", .14))
    ym = (F + K) / 2 - 0.45
    for s in (-1, 1): x = s * (W / 2 - 0.02); D = K - F; m.panel((x, F, 0) if s > 0 else (x, K, 0), (0, s, 0), (0, 0, 1), [(0, z1), (D, z1), (D * (0.33 if s > 0 else 0.67), 3.10)], [], "bamboo", mat, u, 0.28)
    # the roof bends down at both ends like a boat turned over
    n = 6; xs = [-2.62 + 5.24 * i / n for i in range(n + 1)]; dz = lambda x: -0.42 * (abs(x) / 2.62) ** 2.0
    for x0, x1 in zip(xs, xs[1:]):
        m.slope((x0, -2.62, 1.86 + dz(x0) * .6), (x1, -2.62, 1.86 + dz(x1) * .6), (x1, ym, 3.46 + dz(x1)), (x0, ym, 3.46 + dz(x0)), "thatch", THATCH, 0.20, um("thatch", 2.4)); m.slope((x1, 2.10, 2.0 + dz(x1) * .6), (x0, 2.10, 2.0 + dz(x0) * .6), (x0, ym, 3.46 + dz(x0)), (x1, ym, 3.46 + dz(x1)), "thatch", THATCH, 0.20, um("thatch", 2.4))
        m.pole((x0, ym, 3.46 + dz(x0)), (x1, ym, 3.46 + dz(x1)), 0.14, strip="thatch", tint=mul(THATCH, 0.92), n=8, caps=x0 == xs[0] or x1 == xs[-1])
    posts(m, (-2.1, -1.0, 0.45, 2.1), -2.15, P, 1.98, 0.055)
    for z in (P + 0.32, P + 0.62): m.pole((0.45, -2.15, z), (2.1, -2.15, z), 0.03, strip="bamboo", tint=BAMBOO, n=6); m.pole((-2.1, -2.15, z), (-1.0, -2.15, z), 0.03, strip="bamboo", tint=BAMBOO, n=6)
    for i in range(3): m.box((-0.28, -2.45 - 0.24 * i, P - 0.10 - 0.15 * i), (1.15, 0.24, 0.07), "wood", WOOD)
    jar(m, 1.55, -1.45, P, 0.9); jar(m, 1.05, -1.40, P, 0.6); lamp(m, -1.0, -2.0, 1.92); return m


# =====================================================================
# Shops: counter to the front, about 3.3 x 2.5 like the old stalls
# =====================================================================

def awning(m, x, y0, y1, w, z0, z1, a=RED, b=WHITE, n=8, drop=0.20):
    """A striped cloth, scalloped along the front edge."""
    n = n // 2 if m.low else n; s = w / n
    for i in range(n):
        l, r = x - w / 2 + s * i, x - w / 2 + s * (i + 1); c = a if i % 2 == 0 else b; ym, zm = (y0 + y1) / 2, (z0 + z1) / 2 - 0.05
        for (p, q), (p1, q1) in (((y0, z0), (ym, zm)), ((ym, zm), (y1, z1))):
            f = [(l, p, q), (r, p, q), (r, p1, q1), (l, p1, q1)]; m.face(f, [(0, .5)] * 4, "white", c, True); m.face([(X, Y, Z - 0.015) for X, Y, Z in f][::-1], [(0, .5)] * 4, "white", mul(c, 0.72), True)
        e = [(l, y0, z0), (l, y0 - .01, z0 - drop * 0.6), ((l * 3 + r) / 4, y0 - .01, z0 - drop), ((l + 3 * r) / 4, y0 - .01, z0 - drop), (r, y0 - .01, z0 - drop * 0.6), (r, y0, z0)]; m.face(e, [(0, .5)] * 6, "white", mul(c, 0.94)); m.face([(X, Y + .012, Z) for X, Y, Z in e][::-1], [(0, .5)] * 6, "white", mul(c, 0.70))


def goods(m, xs, y, z, seed=1):
    """Coloured jars and tins in a row."""
    rd = random.Random(seed); cols = [RED, YELLOW, BLUE, GREEN_L, PINK, WHITE, (0.96, 0.56, 0.22)]
    for x in xs:
        c = cols[rd.randrange(len(cols))]
        if rd.random() < 0.55: m.lathe((x, y, z), [(0.085, 0), (0.095, 0.14), (0.07, 0.17), (0.075, 0.21), (0, 0.22)], 7, "white", [mul(c, 0.95), c, mul(c, 0.6), mul(c, 0.6)])
        else: m.box((x, y, z + 0.10), (0.17, 0.13, 0.20), "white", c)


def bananas(m, x, y, z):
    m.pole((x, y, z), (x, y, z + 0.25), 0.012, strip="bamboo", tint=BAMBOO_G, n=5, caps=False)
    for i in range(6 if m.low else 10):
        t = i * 2.4; k = (i % 5) * 0.07; p = Vector((x, y, z - k)); o = Vector((math.cos(t) * 0.12, math.sin(t) * 0.12, 0.05)); m.pole(p, p + o, 0.028, 0.016, strip="white", tint=YELLOW, n=5)


def shop_tea(low=False):
    """The tea stall: a kettle on the fire, biscuit jars, benches in the shade."""
    m = Model("shop_tea" + ("_low" if low else ""), low); plinth(m, 0, 0.05, 3.2, 2.3, 0.16, MUD); F, K = -0.55, 1.0; P = 0.16
    m.wall((1.35, K), (-1.35, K), P, 2.05, 0.08, "bamboo", (0.98, 0.84, 0.54), [], um("bamboo", 0.28), 0.28, inside=None); 
    for s in (-1, 1): p, q = ((s * 1.35, F), (s * 1.35, K)) if s > 0 else ((s * 1.35, K), (s * 1.35, F)); m.wall(p, q, P, 1.15, 0.08, "bamboo", (0.98, 0.84, 0.54), [], um("bamboo", 0.28), 0.28)
    posts(m, (-1.35, 1.35), F, P, 2.22, 0.055, brace=False); posts(m, (-1.35, 1.35), K, P, 2.05, 0.055, brace=False)
    m.gable(0, 0.02, 3.3, 2.55, 2.05, 2.72, "tin", TIN_RED, 0.045, ridge=0.05, u_m=TIN_U)
    posts(m, (-1.35, 1.35), -1.10, 0, 2.12, 0.05, brace=False)
    # counter of planks, painted front
    m.box((0, F, P + 0.42), (2.62, 0.42, 0.84), "wood", TIN_BLUE, 0.02, along='z', u_m=1.6); m.box((0, F - 0.03, P + 0.87), (2.80, 0.56, 0.07), "wood", WOOD, 0.015)
    m.box((0, F - 0.225, P + 0.60), (2.5, 0.02, 0.18), "border", YELLOW, u_m=um("border", .18))
    top = P + 0.905; m.lathe((-0.85, F, top), [(0.20, 0), (0.22, 0.10), (0.17, 0.12)], 9, "plaster", (0.72, 0.36, 0.26)); m.lathe((-0.85, F, top + 0.12), [(0.13, 0), (0.20, 0.07), (0.19, 0.17), (0.09, 0.25), (0.03, 0.27), (0.04, 0.31), (0, 0.33)], 10, "white", GREY); m.pole((-0.70, F, top + 0.20), (-0.52, F - .02, top + 0.33), 0.03, 0.018, strip="white", tint=GREY, n=6)
    goods(m, (-0.22, 0.06, 0.34) if low else (-0.28, -0.05, 0.18, 0.41), F + 0.04, top, 3)
    if not low:
        for i in range(4): m.lathe((0.72 + 0.13 * i, F - 0.08 + 0.10 * (i % 2), top), [(0.035, 0), (0.045, 0.09), (0.03, 0.09)], 6, "white", (0.86, 0.52, 0.26))
        m.box((0, K - 0.22, 1.30), (2.5, 0.24, 0.05), "wood", WOOD_D); goods(m, [-1.05 + 0.26 * i for i in range(9)], K - 0.22, 1.33, 8)
    bananas(m, 1.02, F - 0.28, 1.86); lamp(m, -0.30, -0.95, 2.08)
    for s in ((-1,) if low else (-1, 1)):
        m.box((s * 0.85, -1.40, 0.40), (1.25, 0.28, 0.06), "wood", WOOD, 0.01); [m.box((s * 0.85 + t * 0.48, -1.40, 0.19), (0.07, 0.24, 0.37), "wood", WOOD_D) for t in (-1, 1)]
    return m


def shop_grocery(low=False):
    """The grocer (mudi dokan): a painted wooden box with a striped awning, sacks and baskets."""
    m = Model("shop_grocery" + ("_low" if low else ""), low); P = 0.24; W, F, K = 2.9, -0.50, 1.10; a, b = (-W / 2, F), (W / 2, F); z1 = P + 2.05; c = (0.42, 0.72, 0.66)
    m.box((0, 0.25, P / 2), (3.25, 2.05, P), "stone", STONE, 0.04, u_m=um("stone", .24), skip="bottom"); op = rect(W / 2, 2.35, P + 0.72, 1.10)
    m.wall(a, b, P, z1, 0.10, "wood", c, [op], 2.0, 0.52, reveal=mul(c, 0.8), inside=(0.90, 0.74, 0.50))
    for p, q in (((W / 2, F), (W / 2, K)), ((W / 2, K), (-W / 2, K)), ((-W / 2, K), (-W / 2, F))): m.wall(p, q, P, z1, 0.10, "wood", mul(c, 0.96), [], 2.0, 0.52, inside=(0.90, 0.74, 0.50))
    m.box((0, F - 0.10, P + 0.72), (2.7, 0.46, 0.07), "wood", WOOD, 0.015); m.box((0, F - 0.055, P + 0.36), (2.6, 0.03, 0.30), "border", (0.95, 0.70, 0.40), u_m=um("border", .3))
    m.gable(0, 0.28, 3.3, 2.15, z1 - 0.05, z1 + 0.42, "tin", TIN, 0.045, ridge=0.05, u_m=TIN_U); awning(m, 0, -1.42, F - 0.02, 3.1, 1.78, 2.20, RED, WHITE, 8); posts(m, (-1.48, 1.48), -1.40, 0, 1.78, 0.04, brace=False)
    m.box((0, F - 0.10, z1 + 0.16), (1.9, 0.06, 0.40), "wood", (0.98, 0.86, 0.40), 0.02); m.box((0, F - 0.135, z1 + 0.16), (1.72, 0.02, 0.24), "border", GREEN, u_m=um("border", .24))
    for z in ((P + 0.92, P + 1.38) if not low else (P + 1.1,)): m.box((0, K - 0.26, z), (2.6, 0.26, 0.04), "wood", WOOD_D); goods(m, [-1.15 + (0.24 if not low else 0.42) * i for i in range(10 if not low else 6)], K - 0.26, z + 0.02, int(z * 10))
    goods(m, (-1.05, -0.80, 0.62, 0.90, 1.12) if not low else (-0.95, 0.9), F - 0.06, P + 0.755, 5); bananas(m, -0.35, -0.98, 1.70)
    # baskets of fruit and a sack in front
    fruit = [(YELLOW, -1.05), (RED, -0.45), ((0.56, 0.76, 0.28), 0.15)]
    for col, x in fruit:
        m.lathe((x, -1.02, 0), [(0.16, 0), (0.25, 0.20), (0.26, 0.24), (0.20, 0.23)], 9, "thatch", (0.92, 0.72, 0.46)); 
        for i in range(4 if low else 7): t = i * 2.4; r = 0.0 if i == 0 else 0.13; m.lathe((x + math.cos(t) * r, -1.02 + math.sin(t) * r, 0.20 + (0.07 if i == 0 else 0)), [(0, 0), (0.075, 0.05), (0.07, 0.10), (0, 0.14)], 6, "white", col)
    for x, s in ((0.80, 1.0), (1.22, 0.85)): m.lathe((x, -0.98, 0), [(0.20 * s, 0), (0.25 * s, 0.16 * s), (0.20 * s, 0.38 * s), (0.23 * s, 0.44 * s), (0.15 * s, 0.42 * s), (0, 0.40 * s)], 8, "plaster", [(0.86, 0.74, 0.52)] * 4 + [WHITE])
    return m


# =====================================================================
# The little railway station
# =====================================================================

def station(low=False):
    """A raised platform (12 x 2.6), a red-roofed ticket house and an iron-legged shade."""
    m = Model("station" + ("_low" if low else ""), low); P = 0.42; m.box((0, 0, P / 2), (12.0, 2.7, P), "brick", BRICK, 0.0, u_m=um("brick", P), skip="bottom"); m.box((0, 0, P + 0.02), (12.1, 2.8, 0.07), "plaster", (0.86, 0.83, 0.78), 0.02, u_m=4.0); m.box((0, -1.28, P + 0.06), (12.0, 0.16, 0.012), "white", YELLOW)
    W, F, K = 3.7, -0.35, 1.30; ox = -2.7; a, b = (ox - W / 2, F), (ox + W / 2, F); z0, z1 = P + 0.05, P + 2.45; v = 0.62; c = (0.98, 0.88, 0.62)
    hs = [arch(W / 2, 0.95, z0, 1.95, 6)] + [arch(x, 0.72, z0 + 0.70, 1.15, 6) for x in (0.62, W - 0.62)]; m.wall(a, b, z0, z0 + 0.62, 0.2, "brick", BRICK, [[(p[0], min(p[1], z0 + 0.62)) for p in hs[0]]], um("brick", v), v); m.wall(a, b, z0 + 0.62, z1, 0.2, "plaster", c, [[(p[0], max(p[1], z0 + 0.62)) for p in hs[0]]] + hs[1:]); door(m, a, b, W / 2, 0.95, z0, 1.95, "arch", GREEN, 0.2, CREAM)
    for x in (0.62, W - 0.62): window(m, a, b, x, 0.72, z0 + 0.70, 1.15, WHITE, wall=0.2)
    for p, q in ((b, (b[0], K)), ((b[0], K), (a[0], K)), ((a[0], K), a)): m.wall(p, q, z0, z0 + 0.62, 0.2, "brick", BRICK, [], um("brick", v), v); m.wall(p, q, z0 + 0.62, z1, 0.2, "plaster", c)
    m.hip(ox, (F + K) / 2, W + 0.9, K - F + 1.0, z1 - 0.08, z1 + 1.05, 2.0, "tiles", BRICK, 0.06, um("tiles", 1.0), 0.07, ridge_tint=(0.74, 0.32, 0.22))
    m.box((ox, F - 0.12, z1 - 0.42), (2.2, 0.06, 0.36), "white", (0.16, 0.42, 0.34), 0.0); m.box((ox, F - 0.155, z1 - 0.42), (2.06, 0.01, 0.25), "border", (0.62, 0.95, 0.80), u_m=um("border", .25))
    # platform shade
    sx = 2.35; m.gable(sx, 0.10, 5.6, 2.7, 2.72, 3.28, "tin", TIN_RED, 0.05, ridge=0.05, u_m=TIN_U); 
    for x in (sx - 2.4, sx, sx + 2.4):
        m.pole((x, 0.25, z0), (x, 0.25, 3.0), 0.07, 0.055, strip="white", tint=GREEN, n=8, caps=False); m.lathe((x, 0.25, z0), [(0.13, 0), (0.13, 0.10), (0.07, 0.22)], 8, "white", mul(GREEN, 0.9))
        for s in (-1, 1): m.pole((x, 0.25, 2.30), (x, 0.25 + s * 0.95, 2.74), 0.03, strip="white", tint=GREEN, n=5, caps=False)
    m.box((sx, 0.25, 2.78), (5.2, 0.07, 0.10), "white", GREEN)
    if not low:                                                                  # wooden valance
        for i in range(18): m.box((sx - 2.72 + 0.32 * i, -1.24, 2.62), (0.26, 0.03, 0.22), "white", WHITE if i % 2 else RED)
    for x in ((sx - 1.2, sx + 1.2) if not low else (sx,)):
        m.box((x, 0.05, z0 + 0.42), (1.5, 0.42, 0.06), "wood", WOOD); m.box((x, 0.26, z0 + 0.72), (1.5, 0.05, 0.34), "wood", WOOD); [m.box((x + s * 0.6, 0.08, z0 + 0.20), (0.06, 0.36, 0.40), "white", mul(GREEN, 0.8)) for s in (-1, 1)]
    # name board on two posts (the game writes nothing on it), clock, luggage
    for s in (-1, 1): m.pole((5.35 + s * 0.42, -0.4, z0), (5.35 + s * 0.42, -0.4, 2.05), 0.045, strip="white", tint=WHITE, n=6)
    m.box((5.35, -0.42, 1.72), (1.12, 0.06, 0.55), "white", YELLOW, 0.01); m.box((5.35, -0.455, 1.72), (0.96, 0.01, 0.36), "border", (0.35, 0.55, 0.40), u_m=um("border", .36))
    m.piece(os.path.join(MK, "Prop_Crate.gltf"), {"": ("wood", WOOD)}, (-5.2, 0.35, z0), 0.62, 0.2); m.piece(os.path.join(MK, "Prop_Crate.gltf"), {"": ("wood", mul(WOOD, 0.85))}, (-5.15, 0.40, z0 + 0.62), 0.42, 0.7) if not low else None
    lamp(m, sx - 1.2, -0.6, 2.72); return m


def minaret():
    """The minaret alone (My Village), 5.6 m with its crescent."""
    m = Model("minaret"); m.box((0, 0, 0.65), (0.95, 0.95, 1.3), "plaster", WHITE, 0.05, skip="bottom"); m.box((0, 0, 1.33), (1.05, 1.05, 0.10), "plaster", GREEN_L, 0.03)
    m.lathe((0, 0, 1.36), [(0.42, 0), (0.38, 0.12), (0.35, 1.95), (0.42, 2.05), (0.60, 2.26), (0.60, 2.36), (0.33, 2.36), (0.31, 3.20), (0.38, 3.28), (0.46, 3.40), (0.46, 3.48)], 8, "plaster", [GREEN_L, WHITE, WHITE, WHITE, GREEN_L, WHITE, WHITE, WHITE, GREEN_L, GREEN_L])
    for i in range(4): m.push((0, 0, 0), i * math.pi / 2); m.box((0, -0.305, 4.25), (0.20, 0.03, 0.52), "lattice", WHITE); m.pop()
    dome(m, 0, 0, 4.84, 0.42, 0.62, GREEN, 0.0, n=12, finial=0.85); return m


def rehal_stand():
    m = Model("rehal_stand"); rehal(m, 0, 0, 0); return m


def bookcase():
    """A full bookcase, 1.6 m wide."""
    m = Model("bookcase"); w, h, d = 1.6, 2.0, 0.42
    for s in (-1, 1): m.box((s * w / 2, 0, h / 2), (0.08, d, h), "wood", WOOD, 0.01, along='z')
    m.box((0, d / 2 - 0.02, h / 2), (w, 0.04, h), "wood", WOOD_D, along='z'); m.box((0, 0, h + 0.03), (w + 0.2, d + 0.08, 0.07), "wood", WOOD, 0.015)
    for i in range(4): z = 0.10 + 0.48 * i; m.box((0, 0, z), (w, d, 0.05), "wood", WOOD); m.box((0, 0.02, z + 0.215), (w - 0.10, 0.24, 0.38), "books", WHITE, u_m=um("books", 0.38)) if z < h - 0.3 else None
    return m
