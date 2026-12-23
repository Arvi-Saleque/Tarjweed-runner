"""The land of the Home village: river banks, island, paths, paddy, hills
(home_land) and the river's surface (home_water). Plans below are in Godot
axes (x right, z toward the camera); home_village.gd puts the buildings on
the same spots (keep FOOT in step with it: soft shadow under each)."""
import math
from kit import *

ALL = ["home_land", "home_water"]
# [x, z, half width] along each arm of the river
RIVER = [[(-12, 14, 3.4), (-7.4, 8.2, 3.0), (-2.6, 2.6, 2.4), (0.9, -2.6, 2.3), (2.9, -7.6, 2.4), (6.0, -13.0, 2.8), (10.5, -19.5, 3.6), (24, -26, 6.0), (60, -33, 9.0)],
         [(0.9, -3.2, 1.9), (-2.7, -8.2, 1.8), (-6.4, -13.6, 2.3), (-11.5, -20.0, 3.6), (-24, -25, 5.5), (-60, -30, 8.0)],
         [(-13, -21.5, 3.4), (0, -23.5, 3.0), (12, -21.5, 3.4)]]
PATHS = [([(8.2, 14), (6.9, 9.0), (6.3, 5.6), (7.3, 2.6), (6.6, -0.6), (8.6, -3.8), (10.0, -5.6)], 0.95),
         ([(-9.6, 4.6), (-7.6, 1.6), (-6.0, -0.6), (-4.9, -3.2), (-5.2, -5.6), (-5.1, -6.6)], 0.62),
         ([(-0.5, -10.0), (0.9, -11.4), (-0.4, -12.8), (0.4, -14.6), (0.4, -15.6)], 0.62),
         ([(-6.4, -4.6), (-9.6, -7.0), (-12.6, -8.0)], 0.55)]
FOOT = [(-8.2, -3.0, 2.9, 2.3, 0.42), (-13.4, -12.6, 2.6, 2.5, 0.45), (0.4, -17.4, 2.7, 1.6, 0.0), (13.4, -9.6, 2.4, 1.2, -0.3), (9.2, -8.3, 2.3, 2.3, 0.0), (6.9, -5.6, 1.0, 0.7, 0.3), (13.4, -5.0, 1.0, 0.7, -0.5)]
YARD = (10.2, -6.3, 5.2, 3.6)
PADDY = [(9.4, 3.0, 2.6, 2.0, 0), (12.3, 2.6, 2.5, 2.2, 1), (15.4, 2.4, 2.7, 2.2, 2), (9.9, 0.6, 2.7, 1.7, 1), (13.0, 0.2, 2.7, 1.8, 3), (16.2, -0.1, 2.7, 1.9, 0), (10.6, 5.6, 2.9, 2.2, 3), (13.9, 5.3, 2.9, 2.2, 0), (17.0, 5.0, 2.8, 2.3, 1),
         (-16.5, -30, 6, 3, 0), (-9.5, -31, 6, 3, 1), (-2.5, -30.5, 6, 3, 2), (-20, -34.5, 7, 3.4, 1), (-12, -35, 7, 3.4, 0), (4.8, -30.5, 6, 3, 0), (18, -34, 7, 3.4, 1), (26, -35, 7, 3.4, 0)]


def seg(px, pz, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]; t = max(0, min(1, ((px - a[0]) * dx + (pz - a[1]) * dz) / (dx * dx + dz * dz))); return math.hypot(px - a[0] - t * dx, pz - a[1] - t * dz) - (a[2] + (b[2] - a[2]) * t)


def bank(x, z):
    """Metres to the water's edge: + on land, - in the river."""
    return min(seg(x, z, a, b) for arm in RIVER for a, b in zip(arm, arm[1:])) + 0.22 * math.sin(x * 1.1 + 1.3 * math.sin(z * 0.7)) + 0.12 * math.sin(z * 2.1)


def smooth(a, b, x):
    t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)


def on_island(x, z):
    left = -2.7 + (z + 8.2) * 0.685; right = 2.9 - (z + 7.6) * 0.60; return z < -5.0 and z > -23 and left < x < right


def height(x, z, d=None):
    d = bank(x, z) if d is None else d
    if d < 0: return max(-0.95, d * 0.85)
    h = 0.0
    if on_island(x, z): h += 1.15 * smooth(0.0, 1.5, d) + 0.35 * smooth(1.5, 3.0, d)
    if z < -36: h += smooth(-36, -62, z) * (3.2 + 2.2 * math.sin(x * 0.11 + 1) + 1.6 * math.sin(x * 0.23))
    return h


def noise(x, z):
    return 0.5 + 0.25 * math.sin(x * 0.55 + 2 * math.sin(z * 0.31)) + 0.25 * math.sin(z * 0.63 + 1.7 * math.sin(x * 0.27))


def box_d(x, z, f):
    c, s = math.cos(-f[4]), math.sin(-f[4]); dx, dz = x - f[0], z - f[1]; u, w = c * dx + s * dz, -s * dx + c * dz   # Godot yaw
    qx, qz = abs(u) - f[2], abs(w) - f[3]; return math.hypot(max(qx, 0), max(qz, 0)) + min(max(qx, qz), 0)


def grid():
    xs = [i * 0.8 for i in range(-24, 25)]; z = 14.0; zs = []
    while z > -26: zs.append(z); z -= 0.8
    while z > -66: zs.append(z); z -= 2.6
    x = xs[-1]; st = 1.4
    while x < 64: x += st; st *= 1.35; xs = [-x] + xs + [x]
    P = {}
    for i, x in enumerate(xs):
        for j, z in enumerate(zs):
            a, b = x, z
            for _ in range(3):                                         # corners near the water's edge move onto it
                d = bank(a, b)
                if abs(d) > 0.55 or abs(x) > 20 or z < -26: break
                gx, gz = (bank(a + .05, b) - d) / .05, (bank(a, b + .05) - d) / .05; g = gx * gx + gz * gz + 1e-6; a -= d * gx / g; b -= d * gz / g
            if math.hypot(a - x, b - z) > 0.62: a, b = x, z
            d = bank(a, b); P[i, j] = (a, b, 0.0 if abs(d) < 0.04 else d)
    return xs, zs, P


def grass(x, z, d):
    n = noise(x, z); c = mix((0.40, 0.66, 0.22), (0.62, 0.80, 0.30), n); far = smooth(-22, -60, z); c = mix(c, (0.56, 0.74, 0.50), far * 0.75)
    if on_island(x, z) and d < 1.5: c = mix((0.70, 0.60, 0.44), c, smooth(0.5, 1.45, d))
    k = 1.0
    for f in FOOT: k = min(k, 0.66 + 0.34 * smooth(-0.3, 1.1, box_d(x, z, f)))
    return mul(c, k * (0.90 + 0.10 * smooth(0, 1.2, d)))


def home_land():
    m = Model("home_land"); m.baked = True; xs, zs, P = grid()
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            q = [P[i, j], P[i + 1, j], P[i + 1, j + 1], P[i, j + 1]]
            if max(p[2] for p in q) < -1.1: continue
            pts = [(x, -z, height(x, z, d)) for x, z, d in q]; uv = [(x / 7.0, (0.06 if (j + k) % 2 else 0.94)) for k, (x, z, d) in zip((0, 0, 1, 1), q)]
            # cut each square along the diagonal that follows the water's edge
            t = [(0, 1, 2), (0, 2, 3)] if abs(q[0][2] - q[2][2]) <= abs(q[1][2] - q[3][2]) else [(0, 1, 3), (1, 2, 3)]
            for a in t:
                wet = sum(q[k][2] for k in a) / 3 < -0.02
                col = [mix((0.86, 0.72, 0.46), (0.50, 0.44, 0.34), smooth(0, -0.7, q[k][2])) if wet else grass(*q[k]) for k in a]
                m.face([pts[k] for k in a], [uv[k] for k in a], "plaster", col, True)
    for pts, w in PATHS: path(m, pts, w)
    yard(m)
    for k, (x, z, w, d, kind) in enumerate(PADDY): paddy(m, x, z, w, d, kind, k)
    return m


def catmull(p, f):
    i = min(int(f), len(p) - 2); u = f - i; a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
    return tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u ** 3) for k in (0, 1))


SAND = (0.93, 0.80, 0.55)

def path(m, pts, w):
    n = (len(pts) - 1) * 7; rows = []
    for i in range(n + 1):
        f = (len(pts) - 1) * i / n; x, z = catmull(pts, f); x1, z1 = catmull(pts, min(f + 0.02, len(pts) - 1.0001)); x0, z0 = catmull(pts, max(f - 0.02, 0)); l = math.hypot(x1 - x0, z1 - z0) or 1; nx, nz = -(z1 - z0) / l, (x1 - x0) / l; r = []
        for s, e in ((-1.22, 0), (-1, 1), (0, 1), (1, 1), (1.22, 0)):
            ww = s * w * (1 + 0.12 * math.sin(i * 1.7 + s)); a, b = x + nx * ww, z + nz * ww; r.append(((a, -b, max(height(a, b), 0) + (0.045 if e else 0.012)), mix((0.72, 0.62, 0.36), mul(SAND, 0.94 + 0.08 * math.sin(i * 0.9 + s)), e)))
        rows.append(r)
    for i, (r0, r1) in enumerate(zip(rows, rows[1:])):
        for k in range(4):
            q = [r0[k], r1[k], r1[k + 1], r0[k + 1]]; p = [Vector(a[0]) for a in q]; up = (p[1] - p[0]).cross(p[3] - p[0]).z > 0; uv = [(i * .1, k / 4), ((i + 1) * .1, k / 4), ((i + 1) * .1, (k + 1) / 4), (i * .1, (k + 1) / 4)]; c = [a[1] for a in q]
            m.face(p if up else p[::-1], uv if up else uv[::-1], "plaster", c if up else c[::-1], True)


def yard(m):
    x, z, a, b = YARD; n = 26; P = lambda i, r: (x + math.cos(6.2832 * i / n) * a * r * (1 + .05 * math.sin(i * 2.3)), -z + math.sin(6.2832 * i / n) * b * r * (1 + .05 * math.sin(i * 2.3)))
    shade = lambda p: mul(SAND, min(0.62 + 0.38 * smooth(-0.3, 1.0, box_d(p[0], -p[1], f)) for f in FOOT))
    for i in range(n):
        for r0, r1, c0, c1 in ((0.0, 0.45, 1, 1), (0.45, 0.95, 1, 1), (0.95, 1.06, 1, 0)):
            q = [P(i, r0), P(i, r1), P(i + 1, r1), P(i + 1, r0)]; q = q[1:] if r0 == 0 else q; k = [c0, c1, c1, c0][-len(q):] if r0 else [1, 1, 1]
            m.face([(p[0], p[1], 0.05 if e else 0.012) for p, e in zip(q, k)], [(p[0] * .14, .5 + .4 * math.sin(p[1])) for p in q], "plaster", [shade(p) if e else (0.70, 0.64, 0.36) for p, e in zip(q, k)], True)


def paddy(m, x, z, w, d, kind, k):
    """A bund with rice (or young rice in water) inside."""
    t = 0.10 * math.sin(k * 1.9); m.push((x, -z, 0), t); far = z < -20; h = 0.34 if not far else 0.4
    m.box((0, 0, 0.05), (w + 0.34, d + 0.34, 0.12), "plaster", (0.55, 0.66, 0.30), 0.0, skip="bottom")
    if kind == 3:
        m.box((0, 0, 0.09), (w, d, 0.07), "white", (0.50, 0.76, 0.84), skip="bottom")
        for i in range(int(w / 0.45)):
            for j in range(int(d / 0.45)): a, b = -w / 2 + .3 + i * .45, -d / 2 + .25 + j * .45; m.face([(a - .13, b, .12), (a + .13, b, .12), (a, b, .46)], [(0, 0), (.02, 0), (.01, 1)], "thatch", (0.52, 0.80, 0.26)); m.face([(a + .13, b, .12), (a - .13, b, .12), (a, b, .46)], [(0, 0), (.02, 0), (.01, 1)], "thatch", (0.44, 0.72, 0.22))
    else:
        c = [(0.86, 0.90, 0.34), (0.66, 0.84, 0.30), (0.94, 0.86, 0.38)][kind]; rows = max(3, int(d / (0.34 if not far else 0.8)))
        for j in range(rows):                                             # rice stands in rows, tips lighter
            y0, y1 = -d / 2 + d * j / rows, -d / 2 + d * (j + 1) / rows; ym = (y0 + y1) / 2; hh = h * (0.92 + 0.16 * ((j * 5 + k) % 3) / 2)
            for q, cc in (([(-w / 2, y0, .10), (w / 2, y0, .10), (w / 2, ym, hh), (-w / 2, ym, hh)], 1.0), ([(-w / 2, ym, hh), (w / 2, ym, hh), (w / 2, y1, .10), (-w / 2, y1, .10)], 0.86)):
                m.face(q, [(0, q[0][2] > .2), (w / 2.2, q[1][2] > .2), (w / 2.2, q[2][2] > .2), (0, q[3][2] > .2)], "thatch", [mul(c, (1.06 if p[2] > .2 else 0.62) * cc) for p in q])
        for s in (-1, 1): q = [(s * w / 2, -d / 2, .1), (s * w / 2, d / 2, .1), (s * w / 2, d / 2, h), (s * w / 2, -d / 2, h)]; m.face(q if s > 0 else q[::-1], [(0, 0), (d / 2.2, 0), (d / 2.2, 1), (0, 1)][::s], "thatch", mul(c, 0.8))
    m.pop()


def home_water():
    """COLOR.r = how deep (0 at the edge). The game's shader colours it."""
    m = Model("home_water"); m.baked = True; xs, zs, P = grid()
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            q = [P[i, j], P[i + 1, j], P[i + 1, j + 1], P[i, j + 1]]
            if min(p[2] for p in q) > -0.12: continue
            m.face([(x, -z, -0.26) for x, z, d in q], [(0, .5)] * 4, "white", [(min(1.0, max(0.0, (-d - 0.25) / 2.0)),) * 3 for x, z, d in q], True)
    return m
